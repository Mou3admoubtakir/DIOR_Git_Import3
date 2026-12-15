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
* Charm: 3000000453
* TR: DS1K904387
* Developer: FVER_EXT( Felix Verba III )
* Date: 2024-07-26
* Description: Bug Fix: 1. Fix Dump amount overflow. Change the data element
*                          and catch if amount input bigger than DDIC
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Include          ZFI_BPDOIPROG_M04
*&---------------------------------------------------------------------*
METHOD populate_sequence.

  DATA:
    lv_sequence TYPE zfi_vencust_db-zsequence.

  CLEAR:
    ev_error,
    lv_sequence.

  IF NOT rb_int IS INITIAL.

    DATA(lt_supcust_exist) = mt_updvencust[].

    SORT lt_supcust_exist
      DESCENDING BY zsequence.

    lv_sequence = 1.

    DATA(ls_supcust_exist) = VALUE #( lt_supcust_exist[
      zsuppcust_num = cw_output-zsuppcust_num ]
      OPTIONAL
    ).

    IF NOT ls_supcust_exist-zsuppcust_num IS INITIAL.
      lv_sequence = ls_supcust_exist-zsequence + 1.
    ENDIF.

    cw_output-zsequence = lv_sequence.

  ENDIF.

ENDMETHOD.

METHOD check_file_format.

  DATA ls_fileout TYPE mty_fileout.

  DATA(lt_filetab) = it_filetab.

  DATA(ls_filetab) = VALUE #( lt_filetab[ 1 ] OPTIONAL ).

  SPLIT ls_filetab-line AT cl_abap_char_utilities=>horizontal_tab
    INTO ls_fileout-zbukrs
         ls_fileout-zsuppcust_num
         ls_fileout-zsequence
         ls_fileout-zintent_num
         ls_fileout-zamount
         ls_fileout-zvalid_from
         ls_fileout-zvalid_to
         ls_fileout-zintent_recd.
  IF ls_fileout-zbukrs NE c_ccode.

    MESSAGE s398(00) WITH TEXT-e17 space space space        "produce error message
      DISPLAY LIKE 'E'.                                     "File template is not recognized,
    LEAVE LIST-PROCESSING.                                  "download again and edit the file

  ENDIF.

ENDMETHOD.

METHOD check_amount.

  DATA(ls_logs_details) = is_logs_details.

  DATA(ls_fileout) = iw_fileout.

  DATA(lv_strlen) = strlen( ls_fileout-zamount ).

  DATA(lv_last_third) = lv_strlen - 3.

  IF lv_last_third GE 1.

    DATA(lv_check_char) = CONV string( ls_fileout-zamount+lv_last_third(1) ).
    IF lv_check_char EQ ','
      OR lv_check_char NE '.'.                              "valid entry

      IF ls_fileout-zamount CA '.'.
        REPLACE ALL OCCURRENCES OF '.' IN ls_fileout-zamount WITH space.
      ENDIF.

      IF lv_check_char EQ ','.

        REPLACE ALL OCCURRENCES OF ',' IN ls_fileout-zamount WITH space.

        REPLACE ALL OCCURRENCES OF '"' IN ls_fileout-zamount WITH space.

*"      Begin of Change FVER_EXT 2024-07-23 DS1K904352
*"      Catch dump when invalid format
*        cw_output-zamount = ls_fileout-zamount.
        TRY.
            cw_output-zamount = ls_fileout-zamount.
          CATCH cx_sy_conversion_no_number.
            ls_logs_details-zcode = mv_e04.
            APPEND ls_logs_details
              TO gt_logs_details.
*"      Begin of Change FVER_EXT 2024-07-26 DS1K904387
          CATCH cx_sy_conversion_overflow.
            ls_logs_details-zcode = mv_e04.
            APPEND ls_logs_details
              TO gt_logs_details.
*"      End of Change FVER_EXT 2024-07-26 DS1K904387
        ENDTRY.
*"      End of Change FVER_EXT 2024-07-23 DS1K904352

        cw_output-zamount = cw_output-zamount / 100.        "2 decimal places

      ELSE.
*"      Begin of Change FVER_EXT 2024-07-23 DS1K904352
*"      Catch dump when invalid format
*        cw_output-zamount = ls_fileout-zamount.
        TRY.
            cw_output-zamount = ls_fileout-zamount.
          CATCH cx_sy_conversion_no_number.
            ls_logs_details-zcode = mv_e04.
            APPEND ls_logs_details
              TO gt_logs_details.
*"      Begin of Change FVER_EXT 2024-07-26 DS1K904387
          CATCH cx_sy_conversion_overflow.
            ls_logs_details-zcode = mv_e04.
            APPEND ls_logs_details
              TO gt_logs_details.
*"      End of Change FVER_EXT 2024-07-26 DS1K904387
        ENDTRY.
*"      End of Change FVER_EXT 2024-07-23 DS1K904352
      ENDIF.

    ELSE.
      ls_logs_details-zcode = mv_e04.
      APPEND ls_logs_details
        TO gt_logs_details.
    ENDIF.

  ELSE.

    DATA(lv_zamount) = CONV string( ls_fileout-zamount ).   "check for other characters
    TRANSLATE lv_zamount TO UPPER CASE.

    IF NOT lv_zamount CO mv_num_check.
      ls_logs_details-zcode = mv_e04.
      APPEND ls_logs_details
        TO gt_logs_details.
    ELSE.
      cw_output-zamount = ls_fileout-zamount.
    ENDIF.

  ENDIF.

ENDMETHOD.

METHOD check_date.

  DATA(ls_fileout) = is_fileout.
  DATA(ls_logs_details) = is_logs_details.

  REPLACE ALL OCCURRENCES OF '.' IN ls_fileout-zvalid_from WITH space.
  REPLACE ALL OCCURRENCES OF '.' IN ls_fileout-zvalid_to WITH space.
  REPLACE ALL OCCURRENCES OF '.' IN ls_fileout-zintent_recd WITH space.

  DATA(lv_error) = abap_false.

  convert_date_to_internal(
    EXPORTING
      iv_file_date = ls_fileout-zvalid_from
    IMPORTING
      ev_error = lv_error
    CHANGING
      cv_output_date = cs_output-zvalid_from
  ).
  IF NOT lv_error IS INITIAL.

    IF ls_fileout-zvalid_from IS INITIAL.
      ls_logs_details-zcode = mv_e13.
    ELSE.
      ls_logs_details-zcode = mv_e14.
    ENDIF.

    APPEND ls_logs_details
      TO gt_logs_details.

  ENDIF.

  CLEAR lv_error.
  convert_date_to_internal(
    EXPORTING
      iv_file_date = ls_fileout-zvalid_to
    IMPORTING
      ev_error = lv_error
    CHANGING
      cv_output_date = cs_output-zvalid_to
  ).
  IF NOT lv_error IS INITIAL.

    IF ls_fileout-zvalid_to IS INITIAL.
      ls_logs_details-zcode = mv_e15.
    ELSE.
      ls_logs_details-zcode = mv_e14.
    ENDIF.

    APPEND ls_logs_details
      TO gt_logs_details.
  ENDIF.

  CLEAR lv_error.
  convert_date_to_internal(
    EXPORTING
      iv_file_date = ls_fileout-zintent_recd
    CHANGING
      cv_output_date = cs_output-zintent_recd
  ).
  IF NOT lv_error IS INITIAL
    AND NOT ls_fileout-zintent_recd IS INITIAL.
    ls_logs_details-zcode = mv_e14.
    APPEND ls_logs_details
      TO gt_logs_details.
  ENDIF.

  IF cs_output-zvalid_to LT cs_output-zvalid_from."check dates after conversion
    ls_logs_details-zcode = mv_e14.
    APPEND ls_logs_details
      TO gt_logs_details.
  ENDIF.

ENDMETHOD.

METHOD check_overlap.

  DATA:
    ls_logs_details      TYPE ty_logs_details,
    lv_previous_sequence TYPE zfi_sequence.

  IF NOT gt_output[] IS INITIAL.                            "check overlap for initial mode

    SELECT *                                  "#EC CI_ALL_FIELDS_NEEDED
      FROM zfi_vencust_db
      INTO TABLE @DATA(li_vencusttemp)
      FOR ALL ENTRIES IN @gt_output
      WHERE zsuppcust_num EQ @gt_output-zsuppcust_num.
    IF NOT sy-subrc IS INITIAL.
      CLEAR li_vencusttemp[].
    ENDIF.

  ENDIF.

  DATA(lt_output) = gt_output.

  SORT lt_output
    DESCENDING BY zsuppcust_num zsequence.

  LOOP AT lt_output                                         ##INTO_OK
    INTO DATA(ls_outputtmp).

    CLEAR ls_logs_details.
    ls_logs_details = CORRESPONDING #( ls_outputtmp ).

    DATA(li_vencust) = li_vencusttemp[].

    DELETE li_vencust
      WHERE zsuppcust_num NE ls_outputtmp-zsuppcust_num.

    SORT li_vencust
      DESCENDING BY zsuppcust_num zsequence.

    IF NOT rb_int IS INITIAL.

      DATA(lw_vencust_latest) = VALUE #( li_vencust[ 1 ] OPTIONAL ).

      IF ls_outputtmp-zvalid_from
        LT lw_vencust_latest-zvalid_to.                     "compare date overlaps

        ls_logs_details-zcode = mv_e12.                     "date overlaps

        APPEND ls_logs_details
          TO gt_logs_details.

      ENDIF.

    ELSEIF NOT rb_upd IS INITIAL.

      CLEAR lv_previous_sequence.

      lv_previous_sequence = ls_outputtmp-zsequence - c_prev_sequence.
      IF lv_previous_sequence GE 1.
        DATA(lw_previous_vencust) = VALUE #( li_vencust[
          zsuppcust_num = ls_outputtmp-zsuppcust_num
          zsequence = lv_previous_sequence ]
          OPTIONAL
        ).

        IF NOT lw_previous_vencust-zsuppcust_num IS INITIAL
          AND ls_outputtmp-zvalid_from LT lw_previous_vencust-zvalid_to.

          ls_logs_details-zcode = mv_e12.                   "date overlaps

          APPEND ls_logs_details
            TO gt_logs_details.

        ENDIF.

      ENDIF.

    ENDIF.

  ENDLOOP.

ENDMETHOD.
