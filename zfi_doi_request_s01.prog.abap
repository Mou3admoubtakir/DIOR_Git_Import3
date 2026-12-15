*&---------------------------------------------------------------------*
*& Include          ZFI_DOI_REQUEST_S01
*&---------------------------------------------------------------------*
*-----------------------------------------------------------------------*
* Program Description: Include program for Selection Screen
* Developer: Felix Verba III
* Creation Date: 2024-06-25
* RICEFW/Ref: R002
* Charm: 3000000454
* TR: DS1K904234
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date: YYYY-MM-DD
* Description:
*&---------------------------------------------------------------------*

** Selection Screen----------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK gen WITH FRAME TITLE TEXT-t01.
  PARAMETERS:
    p_bukrs  TYPE t001-bukrs DEFAULT '3U65'.                                    "Company Code
  SELECT-OPTIONS:
    so_supp  FOR lfb1-lifnr.                                                    "Supplier


  PARAMETERS:
    p_gjahr  TYPE bkpf-gjahr,                                                   "Year
    p_suptyp(2) AS LISTBOX VISIBLE LENGTH 05 DEFAULT '01'.                      "Supplier Type

  SELECT-OPTIONS:
    so_lifnr  FOR lfb1-lifnr NO-EXTENSION NO INTERVALS.                         "Declarant


*"Initial or Update
  PARAMETERS:
    rb_init  RADIOBUTTON GROUP g1 DEFAULT 'X',                                  "Initial
    rb_integ RADIOBUTTON GROUP g1.                                              "Integrative

  SELECTION-SCREEN BEGIN OF BLOCK dir WITH FRAME TITLE TEXT-t02.
*"Local dir or Unix dir
    PARAMETERS:
      rb_local RADIOBUTTON GROUP g2 USER-COMMAND usr DEFAULT 'X'  MODIF ID mod, "Local Path
      rb_unix  RADIOBUTTON GROUP g2 MODIF ID mod.                               "Unix Directory

*"File Path
    PARAMETERS:
      p_filen TYPE rlgrap-filename              DEFAULT 'DoI.txt',              "File Name
      p_lpath TYPE localfile       MODIF ID loc DEFAULT 'C:\',                  "Local Filepath
      p_upath TYPE rlgrap-filename MODIF ID unx DEFAULT '/tmp'.                 "Unix Filepath
  SELECTION-SCREEN END OF BLOCK dir.
SELECTION-SCREEN END OF BLOCK gen.

*"Tabbed Blocks
SELECTION-SCREEN BEGIN OF TABBED BLOCK tb1 FOR 15 LINES.
  SELECTION-SCREEN: TAB (12) tab1 USER-COMMAND tab1 DEFAULT SCREEN 1001,        "DoI Signer
  TAB (12) tab2 USER-COMMAND tab2 DEFAULT SCREEN 1002,                          "DoI Options
  TAB (12) tab3 USER-COMMAND tab3 DEFAULT SCREEN 1003.                          "Tax Payer
SELECTION-SCREEN END OF BLOCK tb1.

*"DoI Signer
SELECTION-SCREEN BEGIN OF SCREEN 1001 AS SUBSCREEN.
  PARAMETERS:
    p_fcode TYPE char16,                                  "Fiscal code
    p_tcode TYPE char11,                                  "Tax Code
    p_charg TYPE char02 DEFAULT '01',                     "Charge Code
    p_lname TYPE ad_name1,                                "Surname
    p_fname TYPE ad_name1,                                "First Name
    p_gendr AS LISTBOX VISIBLE LENGTH 05 DEFAULT 'M',     "Gender
    p_bdate TYPE sy-datum,                                "Date of Birth
    p_munc  TYPE ad_township,                             "Municipality of foreign birth
    p_prov  TYPE char02,                                  "Abbreviation of the province of birth
    p_phone TYPE char12,                                  "Phone
    p_email TYPE ad_smtpadr.                              "Email address

SELECTION-SCREEN END OF SCREEN 1001.

*"DoI Options
SELECTION-SCREEN BEGIN OF SCREEN 1002 AS SUBSCREEN.
  PARAMETERS:
    rb_imp  RADIOBUTTON GROUP g3 DEFAULT 'X',                   "Import
    rb_aqui RADIOBUTTON GROUP g3.                               "Aquisitions

  SELECTION-SCREEN BEGIN OF BLOCK prd WITH FRAME TITLE TEXT-t06.
    PARAMETERS:
      cb_servs AS CHECKBOX,                                     "Services
      cb_goods AS CHECKBOX.                                     "Goods
  SELECTION-SCREEN END OF BLOCK prd.

  SELECTION-SCREEN BEGIN OF BLOCK plf WITH FRAME TITLE TEXT-t05.
    PARAMETERS:
      rb_fix RADIOBUTTON GROUP g4 DEFAULT 'X',                  "Fix
      rb_var RADIOBUTTON GROUP g4.                              "Variable
  SELECTION-SCREEN END OF BLOCK plf.

  PARAMETERS:
    cb_avt AS CHECKBOX,                                         "Annual Vat Return Box
    cb_exp AS CHECKBOX,                                         "Export
    cb_ics AS CHECKBOX,                                         "Intra-Community supplies
    cb_dsm AS CHECKBOX,                                         "Disposals to San Marino
    cb_aso AS CHECKBOX,                                         "Assimilated operations
    cb_ext AS CHECKBOX.                                         "Extraordinary transactions
SELECTION-SCREEN END OF SCREEN 1002.

*"Tax Payer
SELECTION-SCREEN BEGIN OF SCREEN 1003 AS SUBSCREEN.
  PARAMETERS:
    rb_comp  RADIOBUTTON GROUP g5 DEFAULT 'X',                 "Company
    rb_pers  RADIOBUTTON GROUP g5,                             "Natural Person
    p_tlname TYPE ad_name1,                                    "Last Name
    p_tfname TYPE ad_name1,                                    "First Name
    p_tmunc  TYPE ad_township,                                 "Municipality of birth
    p_tprov  TYPE char02,                                      "Province of Birth
    p_tbdate TYPE sy-datum,                                    "Date of birth
    p_tgendr  AS LISTBOX VISIBLE LENGTH 05 DEFAULT 'M'.        "Gender
SELECTION-SCREEN END OF SCREEN 1003  .
