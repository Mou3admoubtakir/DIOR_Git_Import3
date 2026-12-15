FUNCTION z_fi_dmee_poboxlobby.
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
*&  Project       : Accounting & Treasury                              *
*&  Dev.Ref.      : EFI301                                             *
*&  Title         : DMEEX Exit Module for US 'Vendor information' field*
*&  Description   :                                                    *
*&  Creation of an Exit Module :[TREASURY] US: Vendor information to   *
*&  be printed on checks (INC1190147)                                  *
*&  Retrieve PO Box Lobby for vendor address                           *
*&                                                                     *
*&                                                                     *
*&  Author        : HCOL_EXT / Harry COLMAR                            *
*&  Creation Date : 13.03.2025                                         *
*&  Transport Request : DS1K905840 (wk)                                *
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 13.03.2025| DS1K905840 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*
  "* Interface: DMEE Exit Function
  "* Purpose  : Retrieve PO Box Lobby for vendor address
  CONSTANTS: lc_payee_categ TYPE gpa1t_fpm VALUE '11'.

  DATA:
    ls_item  TYPE dmee_paym_if_type,
    ls_fpayh TYPE fpayh.

  FREE: ls_item, ls_fpayh.

*Paste Payment data to local structure
  ls_item  = i_item.
  ls_fpayh = ls_item-fpayh.

  IF ls_fpayh-gpa1t = lc_payee_categ AND   "Payee Categ= Vendor, Creditor
    ls_fpayh-zadnr IS NOT INITIAL.         "Address Number of Vendor

*Get PO Box Lobby
    SELECT po_box_lobby
      FROM adrc
      WHERE addrnumber = @ls_fpayh-zadnr
      ORDER BY date_from, date_to DESCENDING
      INTO @DATA(lv_po_box_lobby)
      UP TO 1 ROWS.
    ENDSELECT.
  ENDIF.

*Return of 'PO Box Lobby' value
  o_value = lv_po_box_lobby.

  CLEAR: lv_po_box_lobby.

ENDFUNCTION.
