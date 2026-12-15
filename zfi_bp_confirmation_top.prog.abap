*&---------------------------------------------------------------------*
*& Include          ZFI_BP_CONFIRMATION_TOP
*&---------------------------------------------------------------------*
TYPES: BEGIN OF gty_msglog.
         INCLUDE        TYPE bal_s_msg.
TYPES msgtext TYPE string.
TYPES  END OF gty_msglog.

TYPES gtty_msglog TYPE STANDARD TABLE OF gty_msglog.

* Batchinputdata of single transaction
DATA: gt_bdcdata TYPE ty_bdcdata,
      gt_msg_log TYPE gtty_msglog.

DATA: gv_log_handle TYPE balloghndl.
