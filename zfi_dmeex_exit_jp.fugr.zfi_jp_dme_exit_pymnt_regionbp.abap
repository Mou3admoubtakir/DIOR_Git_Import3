FUNCTION zfi_jp_dme_exit_pymnt_regionbp.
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
*&  Title         : DME Exit for Vendor Region
*&  Description   :
*&  Return the Region text of the vendor
*&  NOTE: default language is english (EN)
*&
*&  Author        : HCOL_EXT / Harry COLMAR
*&  Creation Date : 04.11.2025
*&  Transport Request : DS1K907747 (wk)
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 04.11.2025| DS1K907747 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*
  CONSTANTS: lc_lang_en TYPE spras VALUE 'E'.

  DATA:
    ls_item   TYPE dmee_paym_if_type,
    ls_fpayh  TYPE fpayh..

  DATA lv_region_txt TYPE bezei20.

  FREE: ls_item, lv_region_txt.

*Paste Payment data to local structure
  ls_item  = i_item.
  ls_fpayh = ls_item-fpayh.

  CLEAR o_value.

  IF ls_fpayh-gpa1t = gc_payee_categ AND    "Payee Categ= Vendor, Creditor
     ls_fpayh-gpa1r IS NOT INITIAL.         "Vendor Id

*Get the region text of the vendor(in english)
    SELECT SINGLE b~bezei
      FROM lfa1 AS a
      INNER JOIN t005u AS b
       ON b~land1 = a~land1
      AND b~bland = a~regio
      INTO lv_region_txt
    WHERE a~lifnr = ls_fpayh-gpa1r
      AND b~spras = lc_lang_en.
    IF sy-subrc = 0.
      o_value = lv_region_txt.
    ENDIF.

  ENDIF.

ENDFUNCTION.
