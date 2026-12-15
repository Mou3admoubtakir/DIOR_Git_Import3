FUNCTION ZFI_TW_DME_EXIT_PYMNT_CHRGBR.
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
*&  Object Name:   Z_FI_DMEE_POBOXLOBBY
*&---------------------------------------------------------------------*
*&  Project       : Accounting & Treasury TW -SAPPHIRE                 *
*&  Dev.Ref.      : ACC_E_1004                                         *
*&  Title         : DMEEX Exit Module for TW 'Vendor information' field*
*&  Description   :                                                    *
*&  Exit to manage ChargeBearer for Taiwan
*&                                                                     *
*&                                                                     *
*&  Author        : HCOL_EXT / Harry COLMAR                            *
*&  Creation Date : 19.11.2026                                         *
*&  Transport Request : DS2K923197 (wk)                                *
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 19.11.2026| DS2K923197 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*

DATA:
    ls_item  TYPE dmee_paym_if_type,
    ls_fpayh TYPE fpayh.

  FREE: ls_item, ls_fpayh.

*Paste Payment data to local structure
  ls_item  = i_item.
  ls_fpayh = ls_item-fpayh.

  CLEAR o_value.

  IF ls_fpayh-gpa1t = gc_payee_categ AND   "Payee Categ= Vendor, Creditor
     ls_fpayh-gpa1r IS NOT INITIAL.     "Vendor Id

      SELECT SINGLE dtaws
        FROM lfa1
        INTO @DATA(lv_instruction_key)
        WHERE lifnr = @ls_fpayh-gpa1r.
    CASE lv_instruction_key.    "Instruction Key
      WHEN '01'.
        o_value = 'SHAR'(001).   "SHARED

      WHEN '02'.
        o_value = 'DEBT'(002).   "OUR -> DEBIT

      WHEN ' '.
        o_value = 'SHAR'(001).

      WHEN OTHERS.
        CLEAR o_value.
    ENDCASE.

  ENDIF.




ENDFUNCTION.
