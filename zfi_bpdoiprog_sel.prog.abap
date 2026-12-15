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
*& Include          ZFI_BPDOIPROG_SEL
*&---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK a WITH FRAME TITLE TEXT-001.

  PARAMETERS:
    p_bukrs TYPE bs001-bukrs OBLIGATORY DEFAULT '3U65',     "Company Code
    rb_sup  RADIOBUTTON GROUP r1 DEFAULT 'X',               "Supplier
    rb_cust RADIOBUTTON GROUP r1 .                          "Customer

  SELECT-OPTIONS:
    s_numbr FOR zfi_vencust_db-zsuppcust_num,               "Customer / Supplier Number
    s_year FOR zfi_vencust_db-zvalid_from.                  "Date

  PARAMETERS:
    rb_dwn RADIOBUTTON GROUP r2 USER-COMMAND dwn
      DEFAULT 'X',                                          "Download
    rb_upl RADIOBUTTON GROUP r2.                            "Upload

  SELECTION-SCREEN BEGIN OF BLOCK b WITH FRAME TITLE TEXT-004.
    PARAMETERS:
      p_name   TYPE char50,                                 "File name
      p_destin TYPE localfile DEFAULT 'C:\'.                "File Destination
  SELECTION-SCREEN END OF BLOCK b.

  SELECTION-SCREEN BEGIN OF BLOCK c WITH FRAME TITLE TEXT-004.
    PARAMETERS:
      rb_int   RADIOBUTTON GROUP r3 DEFAULT 'X',            "Initial
      rb_upd   RADIOBUTTON GROUP r3,                        "Update
      p_upfile TYPE localfile.                              "Upload File
  SELECTION-SCREEN END OF BLOCK c.

SELECTION-SCREEN END OF BLOCK a.
