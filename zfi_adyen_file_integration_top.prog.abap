*&---------------------------------------------------------------------*
*&  Include           ZFI_ADYEN_FILE_INTEGRATION_TOP
*&---------------------------------------------------------------------*

************************************************************************
* Revision history
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Rev. date    | Reference/description
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 27.01.2021   | DCR5508:
*&               |              | +New checking of batch input status
*&               |              | +English SO10 texts selected only
*&               |              | +Added log info. for authority check
*&               |              | -Changed encoding mode when moving
*&               |              |   file.
*&               |              | Ref.: YSAV_DCR5508
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 17.03.2022   | DCR5895:
*&               |              | (~) splitting document whenever a file
*&               |              | reach 997 item lines.
*&               |              | Ref.: YSAV_DCR5895
*&---------------------------------------------------------------------*
*& ABAN_EXT      | 17.08.2022   | DIOR Upgrade
*&                                change of delimeter used for file path
*&---------------------------------------------------------------------*


TYPE-POOLS: abap, line.

**********************************************************************
* Global types
**********************************************************************
TYPES:
  BEGIN OF ty_raw_data,
    row        TYPE i,
    file(75)   TYPE c,
    col1(8048) TYPE c,
  END OF ty_raw_data,

  tty_raw_data TYPE TABLE OF ty_raw_data.

TYPES:
  BEGIN OF ty_acc_header,
    bukrs TYPE bkpf-bukrs,  "Company code
    blart TYPE bkpf-blart,  "Document type
    waers TYPE bkpf-waers,  "Currency
    bldat TYPE char10,      "Document date (date de document)
    budat TYPE char10,      "Posting date  (date comptable)
    xblnr TYPE bkpf-xblnr,  "Reference
    bktxt TYPE bkpf-bktxt,  "Header text
  END OF ty_acc_header,

  BEGIN OF ty_acc_item,
*** BEGIN OF YSAV_DCR5895 ++
    doc_number TYPE i,           "sub-document number
    item_line  TYPE i,           "line of sub-document
*** END OF YSAV_DCR5895 ++

    bschl      TYPE bseg-bschl,  "Posting key
    hkont      TYPE bseg-hkont,  "Account
    wrbtr      TYPE char16,      "Amount in document currency
    mwskz      TYPE mwskz,       "Tax code
    xstba      TYPE xstba,       "Indicator: Determine tax base?
    kostl      TYPE bseg-kostl,  "Cost center
    zuonr      TYPE bseg-zuonr,  "Assignment
    sgtxt      TYPE bseg-sgtxt,  "Text
  END OF ty_acc_item,

  tty_acc_item TYPE TABLE OF ty_acc_item,

  BEGIN OF ty_email_body,
    repertory TYPE string,
    filename  TYPE string,
  END OF ty_email_body,

* Structure for log output
  BEGIN OF ty_file_log,
    filename   TYPE string,  "Filename
    authcheck  TYPE boolean, "Company Auth-Check "YSAV_DCR5508 ++
    integrated TYPE boolean, "File integrated
    email_sent TYPE boolean, "Error notification emails sent
    file_moved TYPE boolean, "File moved
  END OF ty_file_log,

*** BEGIN OF YSAV_DCR5895 ++
  BEGIN OF ty_log_item,
    filename   TYPE string,  "Filename
    subdoc     TYPE i,
    groupid    TYPE apqi-groupid,
    integrated TYPE boolean,
  END OF ty_log_item,

  BEGIN OF ty_tbsl,
    bschl TYPE bschl,   "Filename
    shkzg TYPE shkzg ,  "Company Auth-Check "YSAV_DCR5508 ++
  END OF ty_tbsl.
*** END OF YSAV_DCR5895.

TYPES: tty_salfldir TYPE TABLE OF salfldir.

**********************************************************************
* Global tables
**********************************************************************

DATA: gt_raw_data         TYPE tty_raw_data.
DATA: gt_acc_item         TYPE TABLE OF ty_acc_item.
DATA: gt_customizing      TYPE TABLE OF zallca015t_01. "General custo. data
DATA: gt_email_addresses  TYPE TABLE OF zcorxf000t_02. "Email addresses list

DATA: gt_email_body       TYPE TABLE OF tline.
DATA: gt_file_log         TYPE TABLE OF ty_file_log.

DATA: gt_tbsl             TYPE TABLE OF ty_tbsl. "YSAV_DCR5895 ++
DATA: gt_log_items        TYPE TABLE OF ty_log_item."YSAV_DCR5895 ++
**********************************************************************
* Global structures
**********************************************************************
DATA: gs_acc_header         TYPE ty_acc_header.
DATA: gs_bbkpf              TYPE bbkpf.
DATA: gs_bbseg              TYPE bbseg.
DATA: gs_email_body_header  TYPE thead.
DATA: gs_email_body         TYPE ty_email_body.

**********************************************************************
* Global constants
**********************************************************************
CONSTANTS: gc_nodata        TYPE c VALUE '/'.
CONSTANTS: gc_dev037        TYPE c LENGTH 6 VALUE 'DEV037'.

"File log constants
CONSTANTS: gc_file_success  TYPE c VALUE 'S'.
CONSTANTS: gc_file_error    TYPE c VALUE 'E'.

CONSTANTS: gc_backslash     TYPE c VALUE '\'.
CONSTANTS: gc_slash     TYPE c VALUE '/'. " (+) ABAN_EXT 05/01/2023 DS1K900531

CONSTANTS: gc_temp_account  TYPE hkont VALUE '470300'.

**********************************************************************
* Global variables
**********************************************************************
DATA: gv_dcpfm          TYPE usr01-dcpfm.
DATA: gv_email_subject  TYPE string.
