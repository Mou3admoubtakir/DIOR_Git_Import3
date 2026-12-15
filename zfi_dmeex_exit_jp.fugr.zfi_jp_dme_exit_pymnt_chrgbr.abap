FUNCTION zfi_jp_dme_exit_pymnt_chrgbr.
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
*&  Object Name:   ZFI_JP_DME_EXIT_PYMNT_MTDSUPP
*&---------------------------------------------------------------------*
*&  Project       : Accounting & Treasury
*&  Dev.Ref.      : ACC_E_1004
*&  Title         : DME Exit for Vendor Bank Charges
*&  Description   :
*&  Return Bank Charges text depending on Instruction Key of Vendor:
*&  02, 04 --> DEBT
*&  01, 03 --> CRED
*&  empty  --> SHARE
*&
*&  Author        : HCOL_EXT / Harry COLMAR
*&  Creation Date : 30.10.2025
*&  Transport Request : DS1K907747 (wk)
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 30.10.2025| DS1K907747 | HCOL_EXT |  Intial version                 *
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
      WHEN '02' OR '04'.
        o_value = 'DEBT'(003).   "Debit

      WHEN '01' OR '03'.
        o_value = 'CRED'(004).   "Credit

      WHEN ' '.
        o_value = 'SHAR'(005).

      WHEN OTHERS.
        CLEAR o_value.
    ENDCASE.

  ENDIF.

ENDFUNCTION.
