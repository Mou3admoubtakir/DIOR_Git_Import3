*&--------------------------------------------------------------------&*
*&  Project       : DIOR SAP FI/CO PROJECT
*&  Dev. ref.     : COR035
*&  Program       : ZFI_CEGID_COMMISSION_POSTING
*&  Title         : Credit Card Commission Auto Booking
*&  Author        : Yves Savang (YSAV_EXT)
*&  Creation date : 08.06.2020
*&--------------------------------------------------------------------&*
*& Purpose of this program
*& -----------------------
*&  The program creates a batch input session
*&  with the transaction code FB01 to post a customer credit memo
*&  or a costumer invoice in the rare cases where there are only returns
*&  to be commissions (most likely delta posting).
*&  One cumulative accounting document should be created for
*&  each company code / AR Account/ Cost centers.
*&
*&--------------------------------------------------------------------&*

************************************************************************
* Revision history                                                     *
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date changed | Reference/description
*&---------------------------------------------------------------------*
*&               |              |
*&---------------------------------------------------------------------*

REPORT zfi_cegid_commission_posting MESSAGE-ID zfi.

INCLUDE zffrsouces.
INCLUDE zfi_cegid_commission_post_top.
INCLUDE zfi_cegid_commission_post_sel.
INCLUDE zfi_cegid_commission_post_f01.

INITIALIZATION.
  SET TITLEBAR 'ZTITLEBAR'.
  SET PF-STATUS 'ZSTATUS'.

AT SELECTION-SCREEN.
  CASE sscrfields-ucomm.
* Runs posting program when buttion Program Run is pressed
    WHEN gc_run.
      PERFORM f000_main." execute main
  ENDCASE.

  CASE sy-ucomm.
* Displays execution history log
    WHEN gc_log.
      PERFORM f_log CHANGING gt_log.
* Fonctionality for background execution (useable F8 execution)
    WHEN gc_onli.
      PERFORM f000_main." execute main
  ENDCASE.
