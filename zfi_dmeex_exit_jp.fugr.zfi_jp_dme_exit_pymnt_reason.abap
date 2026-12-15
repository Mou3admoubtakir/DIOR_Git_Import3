FUNCTION zfi_jp_dme_exit_pymnt_reason.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_TREE_TYPE) TYPE  DMEE_TREETYPE
*"     VALUE(I_TREE_ID) TYPE  DMEE_TREEID
*"     VALUE(I_ITEM)
*"     VALUE(I_PARAM)
*"     VALUE(I_UPARAM)
*"  EXPORTING
*"     REFERENCE(O_VALUE)
*"     REFERENCE(C_VALUE)
*"     REFERENCE(N_VALUE)
*"     REFERENCE(P_VALUE)
*"  TABLES
*"      I_TAB
*"----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*&  Object Name:   ZFI_JP_DME_EXIT_PYMNT_REASON
*&---------------------------------------------------------------------*
*&  Project       : Accounting & Treasury
*&  Dev.Ref.      : ACC_E_1004
*&  Title         : DMEEX Exit Module
*&  Description   :
*&  Return "Payment Reason" text
*&
*&  Author        : HCOL_EXT / Harry COLMAR
*&  Creation Date : 15.10.2025
*&  Transport Request : DS1K907624 (wk)
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 15.10.2025| DS1K907624 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*

  "* Purpose  :
  CONSTANTS: lc_payee_categ TYPE gpa1t_fpm VALUE '11',
             lc_lang_en     TYPE spras VALUE 'E'.

  DATA:
    ls_item  TYPE dmee_paym_if_type,
    ls_fpayh TYPE fpayh.

  FREE: ls_item, ls_fpayh.

*Paste Payment data to local structure
  ls_item  = i_item.
  ls_fpayh = ls_item-fpayh.

  IF ls_fpayh-gpa1t = lc_payee_categ AND   "Payee Categ= Vendor, Creditor
     ls_fpayh-gpa1r IS NOT INITIAL AND     "Vendor Id
     ls_fpayh-zbukr IS NOT INITIAL.        "Paying Company Code

    "Fetch Payment Reason Text from Payment Reason Codes & Vendor Master tables
    SELECT SINGLE b~descript
      FROM lfb1 AS a
      INNER JOIN farp_payt_rsn_tx AS b
      ON b~payt_rsn = a~paytrsn
      AND b~spras = @lc_lang_en
      INTO @DATA(lv_pymnt_reas_txt)
    WHERE lifnr = @ls_fpayh-gpa1r
      AND bukrs = @ls_fpayh-zbukr.
    IF sy-subrc IS INITIAL.
      "Return Payment Reason Description
      CONCATENATE 'ITEM' lv_pymnt_reas_txt INTO o_value SEPARATED BY space.
    ENDIF.

  ENDIF.


ENDFUNCTION.
