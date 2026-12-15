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
*& Report ZFI_BPDOI_PROG
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfi_bpdoi_prog.

TABLES: zfi_vencust_db.

INCLUDE zfi_bpdoiprog_top.
INCLUDE zfi_bpdoiprog_sel.
INCLUDE zfi_bpdoiprog_def.

INITIALIZATION.
  DATA(o_data) = NEW lcl_data( ) ##needed.
  o_data->initialize( ).

AT SELECTION-SCREEN OUTPUT.
  o_data->modify_screen( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_destin.
  o_data->open_destination( ).

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_upfile.
  o_data->open_file( ).

START-OF-SELECTION.

  o_data->log_header( ).

  IF rb_dwn EQ abap_true.
    o_data->get_data( ).
    o_data->filter_data( ).
    o_data->download_file( ).
  ELSEIF rb_upl EQ abap_true.
    o_data->get_file( ).
    o_data->upload_file( ).
  ENDIF.

  o_data->log_footer( ).

END-OF-SELECTION.
  IF NOT rb_dwn IS INITIAL.
    IF o_data->mv_dwn_success EQ abap_true.
      MESSAGE s398(00) WITH TEXT-s01 space space space.     "File Download Success
      LEAVE LIST-PROCESSING.
    ELSE.
      MESSAGE s398(00) WITH TEXT-e01 space space space
        DISPLAY LIKE 'E'.                                   "No data found for selection criteria
      LEAVE LIST-PROCESSING.
    ENDIF.
  ELSE.
    o_data->disp_alvlog( ).
  ENDIF.
