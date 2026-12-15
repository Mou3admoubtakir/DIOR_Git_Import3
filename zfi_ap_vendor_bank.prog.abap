*&---------------------------------------------------------------------*
*&  Object Name:   ZFI_AP_VENDOR_BANK
*&---------------------------------------------------------------------*
*&  Project       : FI AP
*&  Dev.Ref.      : Jira ACCT-1091 / STF-663
*&  Charm         : 3000001468
*&  Title         : Vendor General Data
*&  Description   : program to replace old query called "QUE_AROD_EX_01:
*&  - "Table join" of infoset ZFI_AP06 is replaced by a new CDs view
*&     ZFI_I_VENDOR_INFO
*&  - New columns are added to ALV to track changes on vendor bank info
*&    such as Ctry/Reg, Key, Account of Bank, IBAN and Control Key.
*&    A dedicated CDS view ZFI_I_BANK_VALIDITY_HIST is created to fetch
*&    the IBAN data
*&
*&  Author        : HCOL_EXT / Harry COLMAR                            *
*&  Creation Date : 28.08.2025                                         *
*&  Transport Request : DS1K906380 (wk)                                *
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 28.08.2025| DS1K906380 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*
*& 26.09.2025| DS1K907447 | HCOL_EXT |  handle ALV layout              *
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Report ZFI_AP_VENDOR_BANK
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfi_ap_vendor_bank.


INCLUDE zfi_ap_vendor_bank_top.
INCLUDE zfi_ap_vendor_bank_scr.
INCLUDE zfi_ap_vendor_bank_frm.

INITIALIZATION.


START-OF-SELECTION.

  PERFORM f_fetch_data.
  PERFORM f_create_alv CHANGING go_alv.

  IF go_alv IS BOUND.
    "Display ALV
    go_alv->display( ).
  ENDIF.
