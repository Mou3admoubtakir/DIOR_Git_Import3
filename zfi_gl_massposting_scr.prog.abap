*&-------------------------------------------------------------------*
*& Include          ZFI_GL_MASSPOSTING_SCR
*&---------------------------------------------------------------------*

  SELECTION-SCREEN: BEGIN OF BLOCK b3 WITH FRAME TITLE TEXT-t03.
    PARAMETERS: p_path TYPE zmm_fileextern OBLIGATORY.
    PARAMETERS: p_psrv RADIOBUTTON GROUP rb DEFAULT 'X',
                p_asrv RADIOBUTTON GROUP rb.
*    SELECTION-SCREEN: SKIP.
*    SELECTION-SCREEN: COMMENT /1(10) TEXT-t25.
*    PARAMETERS: p_fcsv RADIOBUTTON GROUP sp DEFAULT 'X',
*                p_ftxt RADIOBUTTON GROUP sp.
*    PARAMETERS: p_hedr TYPE xfeld DEFAULT 'X'.
  SELECTION-SCREEN: END OF BLOCK b3.
  SELECTION-SCREEN: BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-t01.
    PARAMETERS: p_nomap RADIOBUTTON GROUP rb2 DEFAULT 'X' USER-COMMAND rb2,
                p_okmap RADIOBUTTON GROUP rb2.
    PARAMETERS: p_bukrs TYPE t001-bukrs DEFAULT '3U65'.
  SELECTION-SCREEN: END OF BLOCK b1.
  SELECTION-SCREEN: BEGIN OF BLOCK b4 WITH FRAME TITLE TEXT-t04.
    PARAMETERS: p_fb01 RADIOBUTTON GROUP rb3 DEFAULT 'X' USER-COMMAND rb3,
                p_fbs1 RADIOBUTTON GROUP rb3,
                p_fbb1 RADIOBUTTON GROUP rb3,
                p_fbv1 RADIOBUTTON GROUP rb3.
    SELECTION-SCREEN: SKIP.
    PARAMETERS: p_test AS CHECKBOX DEFAULT 'X'.
  SELECTION-SCREEN: END OF BLOCK b4.



  AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_path.
    PERFORM f_server_type CHANGING gv_server.
    IF gv_server = 'P'.
      PERFORM f_pc_explorer CHANGING p_path.
    ELSEIF gv_server = 'A'.
      PERFORM f_rosap_explorer CHANGING p_path.
    ENDIF.


  AT SELECTION-SCREEN OUTPUT.
    LOOP AT SCREEN.
      IF screen-name CS 'BUKRS'.
        IF p_nomap IS NOT INITIAL.
          FREE: p_bukrs.
          screen-invisible = '1'.
          screen-input = '0'.
          MODIFY SCREEN.
        ELSE.
          p_bukrs = '3U65'.
          screen-invisible = '0'.
          screen-input = '0'.
          MODIFY SCREEN.
        ENDIF.
      ENDIF.
    ENDLOOP.


  START-OF-SELECTION.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*    SELECT SINGLE datfm
*      INTO gv_datfm
*      FROM usr01
*     WHERE bname = sy-uname.
*    CASE gv_datfm.
*      WHEN '1'.
*        gv_date_fm_in = 'DDMY'.
*      WHEN '2' OR '3'.
*        gv_date_fm_in = 'DMDY'.
*      WHEN '4' OR '5' OR '6'.
*        gv_date_fm_in = 'DDMY'.
*      WHEN OTHERS.
*        gv_date_fm_in = 'DYMD'.
*    ENDCASE.
    SELECT SINGLE date_fm from ZFI_I_DATE_FORMAT    "#EC CI_NOWHERE
      INTO @gv_date_fm_in.
*End of replacement - HCOL_EXT - STF-1164

    IF p_nomap IS NOT INITIAL.
      FREE: p_bukrs.
    ELSE.
      p_bukrs = '3U65'.
    ENDIF.
    FREE: gv_skip.
    FREE: gt_input, gt_mapped, gt_errors.
    IF p_psrv IS NOT INITIAL.
      gv_server = 'P'.
    ELSEIF p_asrv IS NOT INITIAL.
      gv_server = 'A'.
    ENDIF.
    IF gv_server = 'A'.
      gv_inputpath = p_path.
      gv_len = strlen( gv_inputpath ).
      IF gv_len > 1.
        gv_len = gv_len - 1.
      ENDIF.
      IF gv_inputpath+gv_len <> '/'.
        gv_inputpath = gv_inputpath && '/'.
      ENDIF.
      CALL FUNCTION 'RSDS_SPLIT_PATH_TO_FILENAME'
        EXPORTING
          i_filepath = gv_inputpath
        IMPORTING
          e_pathname = gv_serverpath
          e_filename = gv_serverfile.
      IF gv_serverpath IS INITIAL.
        MESSAGE s000(zmm) WITH 'Invalid server path'(t13) DISPLAY LIKE 'E'.
        gv_skip = abap_true.
        EXIT.
      ENDIF.
      IF gv_serverfile IS NOT INITIAL.
        MESSAGE s000(zmm) WITH 'Invalid filename'(t14) DISPLAY LIKE 'E'.
        gv_skip = abap_true.
        EXIT.
      ENDIF.

      PERFORM directory_contents_get IN PROGRAM /sapdmc/sapllsmw_aux_020
                                     TABLES gt_files
                                      USING p_path
                                            '*'
                                   CHANGING gv_ok.

      IF sy-subrc IS NOT INITIAL OR gv_ok IS INITIAL.
        MESSAGE s000(zmm) WITH 'No records to process'(t21) DISPLAY LIKE 'E'.
        gv_skip = abap_true.
        EXIT.
      ELSE.
        LOOP AT gt_files INTO gs_files.
          gv_tabix = sy-tabix.
          TRANSLATE gs_files-name TO UPPER CASE.
          IF gs_files-name(10) <> 'VENDITE_AR'.
            DELETE gt_files INDEX gv_tabix.
          ELSE.
            FREE: gv_ext.
            CALL FUNCTION 'TRINT_FILE_GET_EXTENSION'
              EXPORTING
                filename  = gs_files-name
                uppercase = 'X'
              IMPORTING
                extension = gv_ext.
            IF gv_ext <> 'CSV' AND gv_ext <> 'TXT'.
              DELETE gt_files INDEX gv_tabix.
            ENDIF.
          ENDIF.
        ENDLOOP.
        IF gt_files IS INITIAL.
          MESSAGE s000(zmm) WITH 'No records to process'(t21) DISPLAY LIKE 'E'.
          gv_skip = abap_true.
          EXIT.
        ENDIF.
        SORT gt_files BY name.
        IF sy-batch IS INITIAL.
          LOOP AT gt_files INTO gs_files.
            IF sy-tabix > 1.
              DELETE gt_files INDEX sy-tabix.
            ENDIF.
          ENDLOOP.
          READ TABLE gt_files INTO gs_files INDEX 1.
          TRANSLATE gs_files-name TO UPPER CASE.
          MESSAGE i004(zmm) WITH 'Multiple files found. Using'(t22) gs_files-name.
        ENDIF.
      ENDIF.
    ENDIF.

    IF gv_server = 'P'.
      gv_filename = p_path.
      gv_file = gv_filename.
      FREE: gv_ext.
      CALL FUNCTION 'TRINT_FILE_GET_EXTENSION'
        EXPORTING
          filename  = gv_file
          uppercase = 'X'
        IMPORTING
          extension = gv_ext.
      IF gv_ext <> 'CSV' AND gv_ext <> 'TXT'.
        MESSAGE s000(zmm) WITH 'Invalid filename'(t14) DISPLAY LIKE 'E'.
        gv_skip = abap_true.
        EXIT.
      ENDIF.
      IF gv_skip IS INITIAL.
        IF p_okmap IS NOT INITIAL.
          PERFORM f_read_file USING 'X' gv_filename.
          IF gt_input IS INITIAL.
            MESSAGE s000(zmm) WITH 'No records to process'(t21) DISPLAY LIKE 'E'.
            gv_skip = abap_true.
          ENDIF.
        ELSE.
          PERFORM f_read_file USING ' ' gv_filename.
          IF gt_mapped IS INITIAL.
            MESSAGE s000(zmm) WITH 'No records to process'(t08) DISPLAY LIKE 'E'.
            gv_skip = abap_true.
          ENDIF.
          IF p_fb01 IS NOT INITIAL.
            gv_ok = abap_true.
            LOOP AT gt_mapped INTO gs_mapped WHERE postingk_line = '1'
                                               AND ( stgrd IS NOT INITIAL
                                                     OR stodt IS NOT INITIAL ).
              FREE: gv_ok.
              EXIT.
            ENDLOOP.
            IF gv_ok IS INITIAL.
              MESSAGE s000(zmm) WITH 'Reason+Date for Rev.Post. must be empty for FB01'(t09) DISPLAY LIKE 'E'.
              gv_skip = abap_true.
            ENDIF.
          ELSEIF p_fbs1 IS NOT INITIAL.
            gv_ok = abap_true.
            LOOP AT gt_mapped INTO gs_mapped WHERE postingk_line = '1'
                                               AND ( stgrd IS INITIAL
                                                     OR stodt IS INITIAL ).
              FREE: gv_ok.
              EXIT.
            ENDLOOP.
            IF gv_ok IS INITIAL.
              MESSAGE s000(zmm) WITH 'Reason+Date for Rev.Post. must be filled for FBS1'(t10) DISPLAY LIKE 'E'.
              gv_skip = abap_true.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.


  END-OF-SELECTION.
    CHECK gv_skip IS INITIAL.

    IF gv_server = 'P'.
      IF p_okmap IS NOT INITIAL.
        PERFORM f_map USING 'X'.
      ELSE.
        PERFORM f_map USING ' '.
      ENDIF.
      IF gv_error_num IS NOT INITIAL.
        MESSAGE s000(zmm) WITH gv_error_txt DISPLAY LIKE 'E'.
        EXIT.
      ENDIF.
      IF gt_errors IS NOT INITIAL.
        IF p_okmap IS NOT INITIAL.
          PERFORM f_alv_errors USING 'X'.
        ELSE.
          PERFORM f_alv_errors USING ' '.
        ENDIF.
      ELSE.
        PERFORM f_alv.
      ENDIF.

    ELSE.  "gv_server = 'A'.

      FREE: gs_logtxt, gv_error_loop.
      LOOP AT gt_files INTO gs_files.
        FREE: gs_logtxt.
        APPEND gs_logtxt TO gt_logtxt.
        APPEND gs_logtxt TO gt_logtxt.
        gv_filename = gv_inputpath && gs_files-name.
        TRANSLATE gs_files-name TO UPPER CASE.
        CONCATENATE 'FILENAME:'(t15) gv_filename INTO gs_logtxt SEPARATED BY space.
        APPEND gs_logtxt TO gt_logtxt.
        gs_logtxt = sy-uline.
        APPEND gs_logtxt TO gt_logtxt.
        gs_logtxt = '->Mapping/Verification'(t16).
        APPEND gs_logtxt TO gt_logtxt.

        FREE: gt_input, gt_mapped,gt_errors, gt_log,gv_skip, gv_error_num.
        IF p_okmap IS NOT INITIAL.
          PERFORM f_read_file USING 'X' gv_filename.
          IF gt_input IS INITIAL.
            IF sy-batch IS INITIAL.
              MESSAGE s004(zmm) WITH gs_files-name 'No records to process'(t21) DISPLAY LIKE 'E'.
            ELSE.
              MOVE 'No records to process'(t21) TO gs_logtxt.
              APPEND gs_logtxt TO gt_logtxt.
              gv_skip = abap_true.
            ENDIF.
          ENDIF.
        ELSE.
          PERFORM f_read_file USING ' ' gv_filename.
          IF gt_mapped IS INITIAL.
            IF sy-batch IS INITIAL.
              MESSAGE s004(zmm) WITH  gs_files-name 'No records to process'(t08) DISPLAY LIKE 'E'.
            ELSE.
              MOVE 'No records to process'(t08) TO gs_logtxt.
              APPEND gs_logtxt TO gt_logtxt.
            ENDIF.
            gv_skip = abap_true.
          ENDIF.
          IF p_fb01 IS NOT INITIAL.
            gv_ok = abap_true.
            LOOP AT gt_mapped INTO gs_mapped WHERE postingk_line = '1'
                                               AND ( stgrd IS NOT INITIAL
                                                     OR stodt IS NOT INITIAL ).
              FREE: gv_ok.
              EXIT.
            ENDLOOP.
            IF gv_ok IS INITIAL.
              IF sy-batch IS INITIAL.
                MESSAGE s004(zmm) WITH gs_files-name 'Reason+Date for Rev.Post. must be empty for FB01'(t09) DISPLAY LIKE 'E'.
              ELSE.
                MOVE 'Reason+Date for Rev.Post. must be empty for FB01'(t09) TO gs_logtxt.
                APPEND gs_logtxt TO gt_logtxt.
              ENDIF.
              gv_skip = abap_true.
            ENDIF.
          ELSEIF p_fbs1 IS NOT INITIAL.
            gv_ok = abap_true.
            LOOP AT gt_mapped INTO gs_mapped WHERE postingk_line = '1'
                                               AND ( stgrd IS INITIAL
                                                     OR stodt IS INITIAL ).
              FREE: gv_ok.
              EXIT.
            ENDLOOP.
            IF gv_ok IS INITIAL.
              IF sy-batch IS INITIAL.
                MESSAGE s004(zmm) WITH 'Reason+Date for Rev.Post. must be filled for FBS1'(t10) DISPLAY LIKE 'E'.
              ELSE.
                MOVE 'Reason+Date for Rev.Post. must be filled for FBS1'(t10) TO gs_logtxt.
                APPEND gs_logtxt TO gt_logtxt.
              ENDIF.
              gv_skip = abap_true.
            ENDIF.
          ENDIF.
        ENDIF.


        IF NOT gv_skip IS INITIAL.
          gv_error_loop = abap_true.
        ENDIF.

        IF gv_skip IS NOT INITIAL.
          IF sy-batch IS INITIAL.
            CONTINUE.
          ENDIF.
        ELSE.

          IF p_okmap IS NOT INITIAL.
            PERFORM f_map USING 'X'.
          ELSE.
            PERFORM f_map USING ' '.
          ENDIF.


          IF NOT gv_error_num IS INITIAL.
            gv_error_loop = abap_true.
          ENDIF.
          IF gv_error_num IS NOT INITIAL.
            IF sy-batch IS INITIAL.
              MESSAGE s000(zmm) WITH gv_error_txt DISPLAY LIKE 'E'.
              EXIT.
            ELSE.
              MESSAGE s000(zmm) WITH gv_error_txt INTO gs_logtxt.
              APPEND gs_logtxt TO gt_logtxt.
              IF p_test IS INITIAL.
*               Move to "In Error" folder
                PERFORM f_move_file USING gv_inputpath gs_files-name c_inerror.
              ENDIF.
            ENDIF.
          ENDIF.

          IF sy-batch IS INITIAL.
            IF gt_errors IS NOT INITIAL.
              IF p_okmap IS NOT INITIAL.
                PERFORM f_alv_errors USING 'X'.
              ELSE.
                PERFORM f_alv_errors USING ' '.
              ENDIF.
            ELSE.
              PERFORM f_alv.
            ENDIF.
          ELSE.
            IF gt_errors IS NOT INITIAL OR gv_error_num IS NOT INITIAL.
              LOOP AT gt_errors INTO gs_errors.
                gv_error_loop = abap_true.
                FREE: gs_logtxt.
                gs_logtxt = gs_logtxt && gs_errors-recnumber && '||'.
                gs_logtxt = gs_logtxt && gs_errors-bldat && '||'.
                gs_logtxt = gs_logtxt && gs_errors-budat && '||'.
                gs_logtxt = gs_logtxt && gs_errors-recnr && '||'.
                gs_logtxt = gs_logtxt && gs_errors-postingk_line && '||'.
                gs_logtxt = gs_logtxt && gs_errors-xblnr && '||'.
                gs_logtxt = gs_logtxt && gs_errors-bktxt && '||'.
                gs_logtxt = gs_logtxt && gs_errors-error_type && '||'.
                gs_logtxt = gs_logtxt && gs_errors-msg_text && '||'.
                TRANSLATE gs_logtxt  USING '| '.
                APPEND gs_logtxt TO gt_logtxt.
              ENDLOOP.
              IF p_test IS INITIAL.
*                 Move to Error folder
                PERFORM f_move_file USING gv_inputpath gs_files-name c_inerror.
              ENDIF.
            ELSE.
              gs_logtxt = 'No errors in Mapping/Verification step'(t17).
              APPEND gs_logtxt TO gt_logtxt.
              IF p_test IS INITIAL.
                gs_logtxt = '->Posting'(t18).
                APPEND gs_logtxt TO gt_logtxt.
                PERFORM f_post.
                LOOP AT gt_log INTO gs_log.
                  gv_error_loop = abap_true.
                  FREE: gs_logtxt.
                  gs_logtxt = gs_logtxt && gs_log-recnumber && '||'.
                  gs_logtxt = gs_logtxt && gs_log-bldat && '||'.
                  gs_logtxt = gs_logtxt && gs_log-budat && '||'.
                  gs_logtxt = gs_logtxt && gs_log-recnr && '||'.
                  gs_logtxt = gs_logtxt && gs_log-type && '||'.
                  gs_logtxt = gs_logtxt && gs_log-id && '||'.
                  gs_logtxt = gs_logtxt && gs_log-number && '||'.
                  gs_logtxt = gs_logtxt && gs_log-message && '||'.
                  TRANSLATE gs_logtxt  USING '| '.
                  APPEND gs_logtxt TO gt_logtxt.
                ENDLOOP.
                READ TABLE gt_log WITH KEY type = 'E' TRANSPORTING NO FIELDS.
                IF sy-subrc IS INITIAL.
*                   Move to "In Error" folder
                  PERFORM f_move_file USING gv_inputpath gs_files-name c_inerror.
                ELSE.
*                   Move to "Archive" folder
                  PERFORM f_move_file USING gv_inputpath gs_files-name c_archive.
                ENDIF.

              ENDIF.

            ENDIF.

          ENDIF.
*
        ENDIF.

        IF gv_error_loop IS NOT INITIAL.
        ENDIF.

      ENDLOOP.

      FREE: gs_logtxt.
      APPEND gs_logtxt TO gt_logtxt.
      APPEND gs_logtxt TO gt_logtxt.
      APPEND gs_logtxt TO gt_logtxt.

      gs_logtxt = 'END OF PROCESSING'(t20).
      APPEND gs_logtxt TO gt_logtxt.

      IF sy-batch IS NOT INITIAL.
        PERFORM f_log_batch.
      ENDIF.
    ENDIF.




*&---------------------------------------------------------------------*
*& Module STATUS_9000 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
  MODULE status_9000 OUTPUT.

    DATA: lt_tab_excl TYPE TABLE OF sy-ucomm.

    FREE: lt_tab_excl.
    APPEND '&MAP' TO lt_tab_excl.

    IF p_test IS INITIAL AND gt_errors IS INITIAL.
      SET PF-STATUS 'STATUS' EXCLUDING lt_tab_excl.
    ELSE.
      SET PF-STATUS 'STATUS0' EXCLUDING lt_tab_excl.
    ENDIF.

    SET TITLEBAR '9000'.

    CREATE OBJECT go_container
      EXPORTING
        container_name = 'CCONTAINER'.

    IF p_okmap IS NOT INITIAL.
      CREATE OBJECT go_splitter
        EXPORTING
          parent  = go_container
          rows    = 2
          columns = 1.

      CALL METHOD go_splitter->get_container
        EXPORTING
          row       = 1
          column    = 1
        RECEIVING
          container = go_grid1.

      CALL METHOD go_splitter->get_container
        EXPORTING
          row       = 2
          column    = 1
        RECEIVING
          container = go_grid2.


      cl_salv_table=>factory(
        EXPORTING
          r_container  = go_grid1
        IMPORTING
          r_salv_table = go_alv1
        CHANGING
          t_table      = gt_input
      ).

      go_function = go_alv1->get_functions( ).
      go_function->set_all( abap_true ).
      go_function->remove_function( name = '&ABC' ).
      go_function->remove_function( name = '&AQW' ).
      go_function->remove_function( name = '&AUF' ).
      go_function->remove_function( name = '&AVERAGE' ).
      go_function->remove_function( name = '&COL0' ).
      go_function->remove_function( name = '&COUNT' ).
      go_function->remove_function( name = '&DETAIL' ).
      go_function->remove_function( name = '&FIND' ).
      go_function->remove_function( name = '&FIND_MORE' ).
      go_function->remove_function( name = '&GRAPH' ).
      go_function->remove_function( name = '&HTML' ).
      go_function->remove_function( name = '&LOAD' ).
      go_function->remove_function( name = '&MAINTAIN' ).
      go_function->remove_function( name = '&MAXIMUM' ).
      go_function->remove_function( name = '&MINIMUM' ).
      go_function->remove_function( name = '&ML' ).
      go_function->remove_function( name = '&PC' ).
      go_function->remove_function( name = '&PRINT_BACK' ).
      go_function->remove_function( name = '&PRINT_BACK_PREVIEW' ).
      go_function->remove_function( name = '&SAVE' ).
      go_function->remove_function( name = '&SEND' ).
      go_function->remove_function( name = '&SUBTOT' ).
      go_function->remove_function( name = '&SUMC' ).
      go_function->remove_function( name = '&VCRYSTAL' ).
      go_function->remove_function( name = '&VEXCEL' ).
      go_function->remove_function( name = '&VGRID' ).
      go_function->remove_function( name = '&VLOTUS' ).
      go_function->remove_function( name = '&XINT' ).
      go_function->remove_function( name = '&XML' ).
      go_function->remove_function( name = '&XXL' ).

      go_columns = go_alv1->get_columns( ).
*      go_columns->set_optimize( 'X' ).



      gt_cols = go_columns->get( ).
      LOOP AT gt_cols INTO gs_cols.
        IF gs_cols-columnname = 'RECNUMBER'.
          go_column ?= go_columns->get_column( gs_cols-columnname ).
          go_column->set_optimized( abap_false ).
          go_column->set_output_length( '12' ).
        ELSE.
          go_column ?= go_columns->get_column( gs_cols-columnname ).
          go_column->set_optimized( abap_true ).
        ENDIF.
      ENDLOOP.

      TRY.
          go_column ?= go_columns->get_column( 'RECNUMBER' ).
          gs_color-col = 3.
          gs_color-int = 1.
          CALL METHOD go_column->set_color
            EXPORTING
              value = gs_color.
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          go_column ?= go_columns->get_column( 'BLDAT' ).
          go_column->set_key( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          go_column ?= go_columns->get_column( 'BUDAT' ).
          go_column->set_key( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.

      TRY.
          go_column ?= go_columns->get_column( 'RECNR' ).
          go_column->set_key( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.

      MOVE 'Source file contents' TO gv_title.
      go_display = go_alv1->get_display_settings( ).
      go_display->set_striped_pattern( if_salv_c_bool_sap=>true ).
      go_display->set_list_header( gv_title ).

      CALL METHOD go_alv1->display.





*---
      cl_salv_table=>factory(
        EXPORTING
          r_container  = go_grid2
        IMPORTING
          r_salv_table = go_alv2
        CHANGING
          t_table      = gt_mapped
      ).


    ELSE.

      cl_salv_table=>factory(
        EXPORTING
          r_container  = go_container
        IMPORTING
          r_salv_table = go_alv2
        CHANGING
          t_table      = gt_mapped
      ).

    ENDIF.



    go_function = go_alv2->get_functions( ).
    go_function->set_all( abap_true ).
    go_function->remove_function( name = '&ABC' ).
    go_function->remove_function( name = '&AQW' ).
    go_function->remove_function( name = '&AUF' ).
    go_function->remove_function( name = '&AVERAGE' ).
    go_function->remove_function( name = '&COL0' ).
    go_function->remove_function( name = '&COUNT' ).
    go_function->remove_function( name = '&DETAIL' ).
    go_function->remove_function( name = '&FIND' ).
    go_function->remove_function( name = '&FIND_MORE' ).
    go_function->remove_function( name = '&GRAPH' ).
    go_function->remove_function( name = '&HTML' ).
    go_function->remove_function( name = '&LOAD' ).
    go_function->remove_function( name = '&MAINTAIN' ).
    go_function->remove_function( name = '&MAXIMUM' ).
    go_function->remove_function( name = '&MINIMUM' ).
    go_function->remove_function( name = '&ML' ).
    go_function->remove_function( name = '&PC' ).
    go_function->remove_function( name = '&PRINT_BACK' ).
    go_function->remove_function( name = '&PRINT_BACK_PREVIEW' ).
    go_function->remove_function( name = '&SAVE' ).
    go_function->remove_function( name = '&SEND' ).
    go_function->remove_function( name = '&SUBTOT' ).
    go_function->remove_function( name = '&SUMC' ).
    go_function->remove_function( name = '&VCRYSTAL' ).
    go_function->remove_function( name = '&VEXCEL' ).
    go_function->remove_function( name = '&VGRID' ).
    go_function->remove_function( name = '&VLOTUS' ).
    go_function->remove_function( name = '&XINT' ).
    go_function->remove_function( name = '&XML' ).
    go_function->remove_function( name = '&XXL' ).

    go_columns = go_alv2->get_columns( ).
*    go_columns->set_optimize( 'X' ).



    gt_cols = go_columns->get( ).
    LOOP AT gt_cols INTO gs_cols.
      IF gs_cols-columnname = 'RECNUMBER'.
        go_column ?= go_columns->get_column( gs_cols-columnname ).
        go_column->set_optimized( abap_false ).
        go_column->set_output_length( '12' ).
      ELSE.
        go_column ?= go_columns->get_column( gs_cols-columnname ).
        go_column->set_optimized( abap_true ).
      ENDIF.
    ENDLOOP.


    TRY.
        go_column ?= go_columns->get_column( 'RECNUMBER' ).
        gs_color-col = 3.
        gs_color-int = 1.
        CALL METHOD go_column->set_color
          EXPORTING
            value = gs_color.
      CATCH cx_salv_not_found.
    ENDTRY.

*    TRY.
*        go_column ?= go_columns->get_column( 'BLDAT' ).
*        go_column->set_key( abap_true ).
*      CATCH cx_salv_not_found.
*    ENDTRY.
*
*    TRY.
*        go_column ?= go_columns->get_column( 'BUDAT' ).
*        go_column->set_key( abap_true ).
*      CATCH cx_salv_not_found.
*    ENDTRY.

    MOVE 'Prepared for Posting' TO gv_title.

    go_display = go_alv2->get_display_settings( ).
    go_display->set_striped_pattern( if_salv_c_bool_sap=>true ).
    go_display->set_list_header( gv_title ).

    CALL METHOD go_alv2->display.


  ENDMODULE.


*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_9000  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
  MODULE user_command_9000 INPUT.

    CALL METHOD cl_gui_cfw=>dispatch.

    CASE sy-ucomm.
      WHEN '&F03'.  "Back
        LEAVE TO SCREEN 0.
      WHEN '&F15'.  "Exit
        LEAVE TO SCREEN 0.
      WHEN '&F12'.  "Cancel
        LEAVE TO SCREEN 0.
      WHEN '&POST'.
        PERFORM f_post.
        IF gv_server = 'A'.
          READ TABLE gt_log WITH KEY type = 'E' TRANSPORTING NO FIELDS.
          IF sy-subrc IS INITIAL.
            PERFORM f_move_file USING gv_inputpath gs_files-name c_inerror.
          ELSE.
*           Move to "Archive" folder
            PERFORM f_move_file USING gv_inputpath gs_files-name c_archive.
          ENDIF.
        ENDIF.
    ENDCASE.


  ENDMODULE.
