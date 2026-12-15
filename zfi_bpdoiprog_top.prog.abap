*----------------------------------------------------------------------*
* Program Description: Extract and Update Supplier/Customer Master Data
* Developer: MCUE_EXT(Mark L.)
* Creation Date: 2024-07-15
* RICEFW/Ref: Supplier/Customer Master Data
* Charm: 3000000453
* TR: DS1K904232
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date: YYYY-MM-DD
* Description:
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Include          ZFI_BPDOIPROG_TOP
*&---------------------------------------------------------------------*
TYPES:
  BEGIN OF ty_logs_tab,
    zrow     TYPE zfi_rownum,
    zmessage TYPE zfi_message,
    zremarks TYPE zfi_remarks,
  END OF ty_logs_tab,

  BEGIN OF ty_logs_details,
    zsuppcust_num TYPE zfi_vencust_db-zsuppcust_num,
    zsequence     TYPE zfi_vencust_db-zsequence,
    zintent_num   TYPE zfi_vencust_db-zintent_num,
    zcode(3)      TYPE c,
  END OF ty_logs_details.

DATA:
  gt_output       TYPE STANDARD TABLE OF zfi_vencust_db ##needed,
  gt_logs_details TYPE STANDARD TABLE OF ty_logs_details ##needed,
  gt_logs_tab     TYPE STANDARD TABLE OF ty_logs_tab ##needed.
