*&---------------------------------------------------------------------*
*& Include          ZFI_CLEARING_AR_AUTO_SCR
*&---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-t01.
  SELECT-OPTIONS:
    s_laufd FOR regup-laufd OBLIGATORY,
    s_blart FOR regup-blart OBLIGATORY,
    s_zbukr FOR regup-zbukr OBLIGATORY,
    s_lifnr FOR regup-lifnr,
    s_bukrs FOR regup-bukrs,
    s_vbund	FOR regup-vbund.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-t02.
  PARAMETERS: p_err RADIOBUTTON GROUP rb DEFAULT 'X',
              p_all RADIOBUTTON GROUP rb.
SELECTION-SCREEN END OF BLOCK b2.


START-OF-SELECTION.
  PERFORM f_get_data.

END-OF-SELECTION.
  IF sy-batch IS NOT INITIAL.
    PERFORM f_clearing_background.
  ELSE.
    CALL SCREEN 0900.
  ENDIF.


*&---------------------------------------------------------------------*
*& Module D0900_PBO OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE d0900_pbo OUTPUT.

  SET PF-STATUS 'D0900'.
  SET TITLEBAR 'D0900'.


  IF go_container IS INITIAL.

    CREATE OBJECT go_container
      EXPORTING
        container_name              = 'CONTAINER'
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5
        OTHERS                      = 6.

    TRY.
        cl_salv_table=>factory(
          EXPORTING
            r_container  = go_container
          IMPORTING
            r_salv_table = go_alv
          CHANGING
            t_table      = gt_regup ).
      CATCH cx_salv_msg .
    ENDTRY.


    go_alv->get_columns( )->set_optimize( abap_true ).

    go_columns = go_alv->get_columns( ).


    TRY.
        go_column ?= go_columns->get_column( 'LAUFD' ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a01.
        gv_m = gv_l = TEXT-a01.
        go_column ?= go_columns->get_column( 'ZBUKR' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        go_column ?= go_columns->get_column( 'LIFNR' ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        go_column ?= go_columns->get_column( 'VBUND' ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a01.
        go_column ?= go_columns->get_column( 'BUKRS' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        go_column ?= go_columns->get_column( 'VBLNR' ).
        go_column->set_key( ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a04.
        gv_m = gv_l = TEXT-a05.
        go_column ?= go_columns->get_column( 'BELNR' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a06.
        go_column ?= go_columns->get_column( 'BUZEI' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a07.
        gv_m = gv_l = TEXT-a08.
        go_column ?= go_columns->get_column( 'GJAHR' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a09.
        gv_m = gv_l = TEXT-a10.
        go_column ?= go_columns->get_column( 'BLART' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a05.
        go_column ?= go_columns->get_column( 'WAERS' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a12.
        gv_m = gv_l = TEXT-a13.
        go_column ?= go_columns->get_column( 'BLART' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a14.
        go_column ?= go_columns->get_column( 'XBLNR' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a15.
        go_column ?= go_columns->get_column( 'WRBTR' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
      CATCH cx_salv_not_found.
    ENDTRY.


    gv_color-col = '4'.
    gv_color-int = '0'.
    gv_color-inv = '0'.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a16.
        go_column ?= go_columns->get_column( 'BUKRS_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a17.
        gv_m = gv_l = TEXT-a18.
        go_column ?= go_columns->get_column( 'BELNR_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a19.
        go_column ?= go_columns->get_column( 'BUZEI_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a20.
        gv_m = gv_l = TEXT-a21.
        go_column ?= go_columns->get_column( 'GJAHR_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a22.
        go_column ?= go_columns->get_column( 'BUDAT_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = TEXT-a23.
        gv_m = gv_l = TEXT-a24.
        go_column ?= go_columns->get_column( 'BLART_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a25.
        go_column ?= go_columns->get_column( 'XBLNR_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        gv_s = gv_m = gv_l = TEXT-a26.
        go_column ?= go_columns->get_column( 'WRBTR_CDC' ).
        go_column->set_short_text( gv_s ).
        go_column->set_medium_text( gv_m ).
        go_column->set_long_text( gv_l ).
        go_column->set_color( gv_color ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        go_column ?= go_columns->get_column( 'SHKZG' ).
        go_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        go_column ?= go_columns->get_column( 'KUNNR_CDC' ).
        go_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.


    go_functions = go_alv->get_functions( ).
    go_functions->set_all( abap_true ).


    go_groups = go_alv->get_sorts( ).


    TRY.
        go_groups->add_sort(
          columnname = 'LAUFD'
          position   = 1
          subtotal   = abap_false
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.

    TRY.
        go_groups->add_sort(
          columnname = 'ZBUKR'
          position   = 2
          subtotal   = abap_false
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.

    TRY.
        go_groups->add_sort(
          columnname = 'LIFNR'
          position   = 3
          subtotal   = abap_false
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.

    TRY.
        go_groups->add_sort(
          columnname = 'VBUND'
          position   = 4
          subtotal   = abap_false
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.

    TRY.
        go_groups->add_sort(
          columnname = 'BUKRS'
          position   = 5
          subtotal   = abap_false
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.


    TRY.
        go_groups->add_sort(
          columnname = 'VBLNR'
          position   = 6
          subtotal   = abap_true
          sequence   = if_salv_c_sort=>sort_up ).
      CATCH cx_salv_not_found cx_salv_data_error cx_salv_existing.
    ENDTRY.

    go_aggrs = go_alv->get_aggregations( ).

    TRY.
        CALL METHOD go_aggrs->add_aggregation
          EXPORTING
            columnname  = 'WRBTR'
            aggregation = if_salv_c_aggregation=>total.
      CATCH cx_salv_data_error.
      CATCH cx_salv_not_found.
      CATCH cx_salv_existing.
    ENDTRY.

    TRY.
        CALL METHOD go_aggrs->add_aggregation
          EXPORTING
            columnname  = 'WRBTR_CDC'
            aggregation = if_salv_c_aggregation=>total.
      CATCH cx_salv_data_error.
      CATCH cx_salv_not_found.
      CATCH cx_salv_existing.
    ENDTRY.


    go_layout = go_alv->get_layout( ).
    ls_layout_key-report = sy-repid.
    go_layout->set_key( ls_layout_key ).
    go_layout->set_save_restriction( ).

    go_display = go_alv->get_display_settings( ).
    go_display->set_striped_pattern( cl_salv_display_settings=>true ).

    go_selections = go_alv->get_selections( ).
    go_selections->set_selection_mode( if_salv_c_selection_mode=>row_column ).

    go_alv->display( ).


  ENDIF.





ENDMODULE.


*&---------------------------------------------------------------------*
*&      Module  D0900_PAI  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE d0900_pai INPUT.

  CASE sy-ucomm.
    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      CALL METHOD cl_gui_cfw=>flush.
      LEAVE TO SCREEN 0.
    WHEN '&CLEAR'.
      PERFORM f_clearing.

      IF gt_log IS NOT INITIAL.
        CALL METHOD cl_gui_cfw=>flush.
        SET PF-STATUS ' '.
        LEAVE TO LIST-PROCESSING AND RETURN TO SCREEN 0.
        LOOP AT gt_log INTO gs_log.
          WRITE: / gs_log.
        ENDLOOP.
      ELSE.
        IF gv_exit IS INITIAL.
          MESSAGE 'Clearing executed'(t14) TYPE 'I'.
          CALL METHOD cl_gui_cfw=>flush.
          LEAVE TO SCREEN 0.
        ENDIF.
      ENDIF.

  ENDCASE.

ENDMODULE.
