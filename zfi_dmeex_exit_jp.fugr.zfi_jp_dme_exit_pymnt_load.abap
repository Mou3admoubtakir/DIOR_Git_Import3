FUNCTION zfi_jp_dme_exit_pymnt_load.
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
*&  Object Name:   ZFI_JP_DME_EXIT_PYMNT_LOAD
*&---------------------------------------------------------------------*
*&  Project       : Accounting & Treasury
*&  Dev.Ref.      : ACC_E_1004
*&  Title         : DMEEX Exit Module - Load
*&  Description   :
*&  Return "LOAD" information(LOAD + Country + City) in case Payment
*&  Method Supplement of vendor is J1 (IMPORT)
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
  DATA:
    ls_item  TYPE dmee_paym_if_type,
    ls_fpayh TYPE fpayh.

  FREE: ls_item, ls_fpayh.

*Paste Payment data to local structure
  ls_item  = i_item.
  ls_fpayh = ls_item-fpayh.

  IF ls_fpayh-gpa1t = gc_payee_categ AND   "Payee Categ= Vendor, Creditor
     ls_fpayh-gpa1r IS NOT INITIAL AND     "Vendor Id
     ls_fpayh-zbukr IS NOT INITIAL.        "Paying Company Code

    "Fetch Payment Method Supplement from LFB1 table
    SELECT SINGLE uzawe
      FROM lfb1
      INTO @DATA(lv_pymnt_sup)
      WHERE lifnr = @ls_fpayh-gpa1r
        AND bukrs = @ls_fpayh-zbukr.
    IF lv_pymnt_sup = gc_pymt_mt_sup_j1.
*      Then return LOAD in case of 'J1' payment method supplement
      CONCATENATE 'LOAD' ls_fpayh-zland ls_fpayh-zort1 INTO o_value SEPARATED BY space.
    ENDIF.

  ENDIF.



ENDFUNCTION.
