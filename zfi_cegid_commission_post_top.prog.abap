*&---------------------------------------------------------------------*
*&  Include           ZFI_CEGID_COMMISSION_POST_TOP
*&---------------------------------------------------------------------*

************************************************************************
* Revision history                                                     *
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date changed | Reference/description
*&---------------------------------------------------------------------*
*&               |              |
*&---------------------------------------------------------------------*

TABLES: bkpf, bseg, sscrfields.

TYPE-POOLS: slis, abap.

**********************************************************************
* Types
**********************************************************************
TYPES:
  BEGIN OF ty_bkpf,
    bukrs TYPE bukrs,   " Company code
    belnr TYPE belnr_d, " Document number
    gjahr TYPE gjahr,   " Fiscal year
    blart TYPE blart,   " Document type
    bldat TYPE bldat,   " Document date
    budat TYPE budat,   " Posting date
    cpudt TYPE cpudt,   " Entered on
    cputm TYPE cputm,   " Entered at
    xblnr TYPE xblnr,   " Reference number
    bktxt TYPE bktxt,   " Document header text
    waers TYPE waers,   " Currency
    monat TYPE monat,   " Fiscal period
    flag TYPE flag,
  END OF ty_bkpf.

TYPES:
  BEGIN OF ty_cegid_sale,
* HEADER
    document TYPE char24, " Concat. of BUKRS/KUNNR/KOSTL
    bukrs TYPE bukrs,   " Company code
    belnr TYPE belnr_d, " Document number
    gjahr TYPE gjahr,   " Fiscal year
    blart TYPE blart,   " Document type
    bldat TYPE bldat,   " Document date
    budat TYPE budat,   " Posting date
    cpudt TYPE cpudt,   " Entered on
    cputm TYPE cputm,   " Entered at
    xblnr TYPE xblnr,   " Reference number
    bktxt TYPE bktxt,   " Document header text
    waers TYPE waers,   " Currency
    monat TYPE monat,   " Fiscal period
* ITEM
    buzei TYPE buzei, " No. of line item
    bschl TYPE bschl, " Posting key
    shkzg TYPE shkzg, " Debit/Credit
    dmbtr TYPE dmbtr, " Amount in local
    mwskz TYPE mwskz, " Tax code
    sgtxt TYPE sgtxt, " Text
    kunnr TYPE kunnr, " Customer No.
    kostl TYPE kostl, " Cost center
    prctr TYPE prctr, " Profit center
    zfbdt TYPE dzfbdt, " Baseline date
    flag  TYPE flag,
    delta TYPE boolean,
  END OF ty_cegid_sale.

TYPES:
  BEGIN OF ty_fi_doc_header,
    doc_id TYPE i,
    bukrs TYPE bkpf-bukrs,  "Company code
    blart TYPE bkpf-blart,  "Doc. type
    bldat TYPE char10,      "Doc. date
    budat TYPE char10,      "Posting date
    xblnr TYPE bkpf-xblnr,  "Reference
    monat TYPE bkpf-monat,  "Fiscal period (Month of posting date)
    bktxt TYPE bkpf-bktxt,  "Doc. header text
    waers TYPE bkpf-waers,  "Currency
    xmwst TYPE bkpf-xmwst,  "Calculate tax
  END OF ty_fi_doc_header,

  BEGIN OF ty_fi_doc_item,
    doc_id TYPE i,
    item TYPE i,
    bschl TYPE bseg-bschl,  "Posting key
    kunnr TYPE bseg-kunnr,  "Customer
    hkont TYPE bseg-hkont,  "GL account
    dmbtr TYPE char16,      "Amount in LC
    mwskz TYPE bseg-mwskz,  "Tax code
    sgtxt TYPE bseg-sgtxt,  "item text
    kostl TYPE bseg-kostl,  "cost center
    zfbdt TYPE char10,      "Baseline date
    END OF ty_fi_doc_item.

**********************************************************************
* Constants
**********************************************************************
CONSTANTS:
  gc_run(3)   TYPE c           VALUE 'RUN',
  gc_del(7)   TYPE c           VALUE 'DEL_LOG',
  gc_x        TYPE c           VALUE 'X',
  gc_log(3)   TYPE c           VALUE 'LOG',
  gc_onli(4)  TYPE c           VALUE 'ONLI',
  gc_slash    TYPE c           VALUE '/',
  gc_dot      TYPE c           VALUE '.',
  gc_nodata   TYPE c           VALUE '/',

  gc_bukrs    TYPE slis_fieldcat_alv-fieldname VALUE 'BUKRS',
  gc_kunnr    TYPE slis_fieldcat_alv-fieldname VALUE 'KUNNR',
  gc_budat    TYPE slis_fieldcat_alv-fieldname VALUE 'BUDAT',
  gc_cpudt    TYPE slis_fieldcat_alv-fieldname VALUE 'CPUDT',
  gc_cputm    TYPE slis_fieldcat_alv-fieldname VALUE 'CPUTM',

  gc_doc_type TYPE blart VALUE 'DY',

  gc_top        TYPE slis_formname  VALUE 'F_TOP_OF_PAGE',
  gc_logical    TYPE char8          VALUE 'TMP',

  "TVARVC parameter for retrieval of logical file name
  gc_tvarvc_lf  TYPE string         VALUE 'Z_COR035_LOGICAL_FILE',
  gc_dev_code   TYPE char6          VALUE 'COR035'.

* State constants
CONSTANTS:
  gc_c TYPE c VALUE 'C', "COMMISSION POSTING
  gc_d TYPE c VALUE 'D'. "DELTA POSTING
* Item text
CONSTANTS:
  gc_text_delta     TYPE string VALUE '_Delta CC Com Auto Booking',
  gc_text_nondelta  TYPE string VALUE '_CC Com Auto Booking'.

CONSTANTS:
  gc_e TYPE c VALUE 'E',
  gc_s TYPE c VALUE 'S',
  gc_w TYPE c VALUE 'W'.

**********************************************************************
* Global tables
**********************************************************************
DATA:
  gt_log            TYPE STANDARD TABLE OF zcorfi035t_plog,
  gt_bkpf           TYPE STANDARD TABLE OF ty_bkpf,
  gt_cegid_sales    TYPE STANDARD TABLE OF ty_cegid_sale,
  gt_zallca015t_01  TYPE STANDARD TABLE OF zallca015t_01,
  gt_fi_doc_header  TYPE STANDARD TABLE OF ty_fi_doc_header,
  gt_fi_doc_item    TYPE STANDARD TABLE OF ty_fi_doc_item.

**********************************************************************
* Global structures.
**********************************************************************
DATA:
  gs_bbkpf TYPE bbkpf,
  gs_bbseg TYPE bbseg.

**********************************************************************
* Global variables
**********************************************************************
DATA:
  gv_waers        TYPE waers,
  gv_group        TYPE apqi-groupid,
  gv_physout(200) TYPE c,
  gv_message      TYPE bapi_msg,
  gv_logical_file TYPE string,
  gv_dcpfm        TYPE xudcpfm.
*{   INSERT         DS2K902856                                        1
* --> BEGIN OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
 DATA: g_r_bukrs            TYPE RANGE OF bukrs,
       g_r_kokrs            TYPE RANGE OF kokrs.
 CONSTANTS: gc_setname_237 TYPE setleaf-setname     VALUE 'ZFI_SYRUS_CM',
            gc_tvarvc_237  TYPE tvarvc-name         VALUE 'ZE237_DIOR_KOKRS',
            gc_kostlv15    TYPE zallca015t_01-zdata VALUE 'KOSTLV15'.
* <-- END OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
*}   INSERT
