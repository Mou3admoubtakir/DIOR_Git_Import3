*----------------------------------------------------------------------*
* Program Description: Extract and Update Supplier/Customer Master Data
* Developer: MCUE_EXT(Mark L.)
* Creation Date: 2024-07-15
* RICEFW/Ref: Supplier/Customer Master Data
* Charm: 3000000453
* TR: DS1K904232
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000000453
* TR: DS1K904352
* Developer: FVER_EXT( Felix Verba III )
* Date: 2024-07-23
* Description: Bug Fix: 1. Fix Dump if not valid foprmat
*              Change : 1. Remove Overlap Check During initial upload
*                       2. Add Duplicate Check on Supplier-Company code
*                          combination during Initial upload
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Include          ZFI_BPDOIPROG_M01
*&---------------------------------------------------------------------*
METHOD initialize.
  CLEAR : gt_output[].
ENDMETHOD.

METHOD modify_screen.

  LOOP AT SCREEN.

    IF NOT rb_dwn IS INITIAL.
      IF screen-name EQ c_upfile
        OR screen-name EQ c_upftxt
        OR screen-name EQ c_rbint
        OR screen-name EQ c_rbupd
        OR screen-name EQ c_blocka.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

    ELSE.

      IF screen-name EQ c_pname
        OR screen-name EQ c_pdestin
        OR screen-name EQ c_pnamtx
        OR screen-name EQ c_pdestn
        OR screen-name EQ c_blockb.
        screen-active = 0.
        MODIFY SCREEN.
      ENDIF.

      IF screen-name EQ c_bukrtx
        OR screen-name EQ c_rbsup
        OR screen-name EQ c_rbsuptx
        OR screen-name EQ c_rbcust
        OR screen-name EQ c_rbcustx
        OR screen-name EQ c_numtx
        OR screen-name EQ c_optx
        OR screen-name EQ c_yeartx
        OR screen-name EQ c_pyeartx
        OR screen-name EQ c_vnumtx
        OR screen-name EQ c_pvyeartx
        OR screen-name EQ c_pbukrs
        OR screen-name EQ c_numlow
        OR screen-name EQ c_numhigh
        OR screen-name EQ c_yearlow
        OR screen-name EQ c_yearhigh.
        screen-input = 0.
        MODIFY SCREEN.
      ENDIF.
    ENDIF.

  ENDLOOP.

ENDMETHOD.

METHOD open_destination.

  CALL FUNCTION 'TMP_GUI_BROWSE_FOR_FOLDER'
    EXPORTING
      window_title    = space
      initial_folder  = space
    IMPORTING
      selected_folder = p_destin
    EXCEPTIONS
      cntl_error      = 1
      OTHERS          = 2.

  IF NOT sy-subrc IS INITIAL.
    CLEAR p_destin.
  ENDIF.

ENDMETHOD.

METHOD open_file.

  DATA:
    lt_file TYPE filetable,
    lv_rc   TYPE i.

  CLEAR:
    lt_file[],
    lv_rc.

  CALL METHOD cl_gui_frontend_services=>file_open_dialog
    CHANGING
      file_table              = lt_file
      rc                      = lv_rc
    EXCEPTIONS
      file_open_dialog_failed = 1
      cntl_error              = 2
      error_no_gui            = 3
      not_supported_by_gui    = 4
      OTHERS                  = 5.
  IF lv_rc GT 0.
    DATA(ls_file) = VALUE #( lt_file[ 1 ] OPTIONAL ).
    IF sy-subrc IS INITIAL.
      p_upfile = ls_file-filename.
    ENDIF.
  ENDIF.

ENDMETHOD.

METHOD get_data.

  SELECT *                                    "#EC CI_ALL_FIELDS_NEEDED
    FROM zfi_vencust_db
    INTO TABLE @DATA(li_vencustdb)
    WHERE zbukrs EQ @p_bukrs
      AND zsuppcust_num IN @s_numbr.
  IF sy-subrc IS INITIAL.
    gt_output = CORRESPONDING #( li_vencustdb ).
  ENDIF.

ENDMETHOD.

METHOD download_file.

  CHECK NOT gt_output[] IS INITIAL.

  IF p_name IS INITIAL
    OR p_destin IS INITIAL.

    MESSAGE s398(00) WITH TEXT-e02 space space space
      DISPLAY LIKE 'E'.                                     "Please fill in File Name / File Path
    LEAVE LIST-PROCESSING.

  ENDIF.

  DATA(lv_continue) = abap_false.

  CALL FUNCTION 'POPUP_TO_CONFIRM'
    EXPORTING
      titlebar              = TEXT-002
      text_question         = TEXT-003
      default_button        = '2'
      display_cancel_button = ''
    IMPORTING
      answer                = lv_continue
    EXCEPTIONS ##FM_SUBRC_OK
      text_not_found        = 1
      OTHERS                = 2.
  IF lv_continue EQ '2'.

    MESSAGE s398(00) WITH TEXT-e03 space space space
      DISPLAY LIKE 'E'.                                     "Action cancelled
    LEAVE LIST-PROCESSING.

  ENDIF.

  CLEAR mv_dwn_success.

  DATA(lv_filexls) = p_name && mv_xls.
  DATA(lv_filename) = p_destin && '\' && lv_filexls.

  create_datatab(
    IMPORTING
      et_datatab = DATA(lt_datatab)
  ).

  cl_gui_frontend_services=>gui_download(
    EXPORTING
      filename = lv_filename
      filetype = mv_asc
      append = abap_true
      write_field_separator = abap_true
    CHANGING
      data_tab = lt_datatab
  ).
  IF sy-subrc IS INITIAL ##SUBRC_OK.
    mv_dwn_success = abap_true.
  ELSE.
    mv_dwn_success = abap_false.
  ENDIF.

ENDMETHOD.

METHOD get_file.

  DATA:
    ls_fileout      TYPE mty_fileout,
    ls_output       TYPE zfi_vencust_db,
    ls_logs_details TYPE ty_logs_details,
    lt_filetab      TYPE mtt_filetab.

  CLEAR:
    gt_output[],
    gt_logs_details[].

  DATA(lv_file) = CONV string( p_upfile ).

  cl_gui_frontend_services=>gui_upload(
    EXPORTING
      filename = lv_file
    CHANGING
      data_tab = lt_filetab
  ).
  IF sy-subrc IS INITIAL ##SUBRC_OK.

    check_file_format(                                      "check first if file is not corrupted
      EXPORTING
        it_filetab = lt_filetab
    ).

    DELETE lt_filetab
      INDEX 1.

    LOOP AT lt_filetab                                      ##INTO_OK
      INTO DATA(ls_filetab).

      SPLIT ls_filetab-line AT cl_abap_char_utilities=>horizontal_tab
        INTO ls_fileout-zbukrs
             ls_fileout-zsuppcust_num
             ls_fileout-zsequence
             ls_fileout-zintent_num
             ls_fileout-zamount
             ls_fileout-zvalid_from
             ls_fileout-zvalid_to
             ls_fileout-zintent_recd.

      CLEAR ls_output.

      WRITE: ls_fileout-zbukrs TO ls_output-zbukrs.

      ls_output-zsuppcust_num = |{ ls_fileout-zsuppcust_num ALPHA = IN }|.
      ls_output-zsequence = |{ ls_fileout-zsequence ALPHA = IN }|.
      ls_output-zintent_num = |{ ls_fileout-zintent_num ALPHA = OUT }|.

      ls_logs_details = CORRESPONDING #( ls_output ).

      DATA(lv_zsequence) = CONV string( ls_fileout-zsequence ).
      TRANSLATE lv_zsequence TO UPPER CASE.

      IF NOT lv_zsequence CO mv_num_check.
        ls_logs_details-zcode = mv_e05.
        APPEND ls_logs_details
          TO gt_logs_details.
      ENDIF.

      check_amount(
        EXPORTING
          is_logs_details = ls_logs_details
          iw_fileout = ls_fileout
        CHANGING
          cw_output = ls_output
      ).

      check_date(
        EXPORTING
          is_logs_details = ls_logs_details
          is_fileout = ls_fileout
        CHANGING
          cs_output = ls_output
      ).

      APPEND ls_output
        TO gt_output.

    ENDLOOP.

  ENDIF.

ENDMETHOD.

METHOD upload_file.

  CLEAR:
    mt_updvencust[],
    mv_tabix,
    mv_lines_error,
    mv_lines_updated.

  get_lfb1_knb1(
    IMPORTING
      et_lfb1 = DATA(lt_lfb1)
      et_knb1 = DATA(lt_knb1)
  ).

  get_duplicates(
    IMPORTING
      et_duplicate = DATA(lt_duplicate)
  ).

  IF NOT gt_output[] IS INITIAL.
    SELECT partner_number,
        zsuppcust_num,
        zsequence
        FROM zfi_vencust_db
        INTO TABLE @DATA(li_upd_temp)
        FOR ALL ENTRIES IN @gt_output
        WHERE zsuppcust_num EQ @gt_output-zsuppcust_num.
    IF sy-subrc IS INITIAL.
      mt_updvencust = CORRESPONDING #( li_upd_temp[] ).
    ENDIF.
*"  Begin of Change FVER_EXT 2024-07-23 DS1K904352
    DATA(lt_bukrs) = gt_output.

    SORT lt_bukrs
      BY zbukrs.

    DELETE ADJACENT DUPLICATES FROM lt_bukrs
      COMPARING zbukrs.

*"  Get valid Italian company codes
    SELECT bukrs
      FROM t001
        FOR ALL ENTRIES IN @lt_bukrs
      WHERE bukrs EQ @lt_bukrs-zbukrs
        AND land1 EQ 'IT'
      INTO TABLE @DATA(lt_t001).

    IF sy-subrc EQ 0.
    ENDIF.
*"  End of Change FVER_EXT 2024-07-23 DS1K904352
  ENDIF.

*  check_overlap( ).      "FVER_EXT 2024-07-23 DS1K904352

  LOOP AT gt_output
    INTO DATA(ls_output).

    DATA(lv_proceed) = abap_false.
    DATA(lv_error) = abap_false.
    mv_tabix = sy-tabix.

*"  Begin of Change FVER_EXT 2024-07-23 DS1K904352
    DATA ls_logs_tab TYPE ty_logs_tab.
*"  Check valid Italian company codes
    IF line_exists( lt_t001[ bukrs = ls_output-zbukrs ] ).
*"       Do nothing
    ELSE.
      ls_logs_tab-zrow = mv_tabix.                          "produce error message
      ls_logs_tab-zmessage = TEXT-e16.
      ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e20 }-{ ls_output-zbukrs }|.

      APPEND ls_logs_tab TO gt_logs_tab.
      lv_error = abap_true.
    ENDIF.

    IF NOT lv_error IS INITIAL.
      mv_lines_error = mv_lines_error + 1.
      CONTINUE.                                             "move to next entry
    ENDIF.
*"  Check duplicate Supplier Company code combination
    check_dup_supplier(
     EXPORTING
       iw_output = ls_output
     IMPORTING
       ev_error = lv_error
   ).
    IF NOT lv_error IS INITIAL.
      mv_lines_error = mv_lines_error + 1.
      CONTINUE.                                             "move to next entry
    ENDIF.
*"  End of Change FVER_EXT 2024-07-23 DS1K904352

    check_lfb1_knb1(
     EXPORTING
       iw_output = ls_output
       it_lfb1 = lt_lfb1
       it_knb1 = lt_knb1
     IMPORTING
       ev_error = lv_error
   ).
    IF NOT lv_error IS INITIAL.
      mv_lines_error = mv_lines_error + 1.
      CONTINUE.                                             "move to next entry
    ENDIF.

    find_typo_error(
      EXPORTING
        iw_output = ls_output
      IMPORTING
        ev_error = lv_error
    ).
    IF NOT lv_error IS INITIAL.
      mv_lines_error = mv_lines_error + 1.
      CONTINUE.                                             "move to next entry
    ENDIF.

    check_duplicate(
      EXPORTING
        it_duplicate = lt_duplicate
        iw_output = ls_output
      IMPORTING
        ev_error = lv_error
    ).
    IF NOT lv_error IS INITIAL.
      mv_lines_error = mv_lines_error + 1.
      CONTINUE.                                             "move to next entry
    ENDIF.

    IF NOT rb_int IS INITIAL. "Initial mode

      process_initial_mode(
        EXPORTING
          iw_output = ls_output
        IMPORTING
          ev_error = lv_error
      ).
      IF NOT lv_error IS INITIAL.
        mv_lines_error = mv_lines_error + 1.
        CONTINUE.                                           "move to next entry
      ELSE.
        lv_proceed = abap_true.
      ENDIF.

      IF NOT lv_proceed IS INITIAL.                         "populate sequence before update
        populate_sequence(
          IMPORTING
            ev_error = lv_error
          CHANGING
            cw_output = ls_output
        ).
      ENDIF.

      IF NOT lv_error IS INITIAL.
        CLEAR lv_proceed.
        mv_lines_error = mv_lines_error + 1.
        CONTINUE.
      ELSE.
        lv_proceed = abap_true.
      ENDIF.

    ELSEIF NOT rb_upd IS INITIAL.                           "Update mode

      check_exist_entry(
        IMPORTING
          ev_error = lv_error
        CHANGING
          cw_output = ls_output
      ).
      IF NOT lv_error IS INITIAL.
        mv_lines_error = mv_lines_error + 1.
        CONTINUE.
      ENDIF.

      process_update_mode(
        EXPORTING
          iw_output = ls_output
        IMPORTING
          ev_error = lv_error
      ).
      IF NOT lv_error IS INITIAL.
        mv_lines_error = mv_lines_error + 1.
        CONTINUE.                                           "move to next entry
      ELSE.
        lv_proceed = abap_true.
      ENDIF.

    ENDIF.

    IF NOT lv_proceed IS INITIAL.                           "proceed to update entry

      process_update_table(
        EXPORTING
          iw_output = ls_output
      ).

    ENDIF.

  ENDLOOP.

ENDMETHOD.

METHOD log_footer.

  DATA ls_logs_tab TYPE ty_logs_tab.

  ls_logs_tab-zmessage = TEXT-006.
  ls_logs_tab-zremarks = mv_lines_updated.
  APPEND ls_logs_tab TO gt_logs_tab.

  ls_logs_tab-zmessage = TEXT-012.
  ls_logs_tab-zremarks = mv_lines_error.
  APPEND ls_logs_tab TO gt_logs_tab.

ENDMETHOD.
