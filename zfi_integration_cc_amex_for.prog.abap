*&---------------------------------------------------------------------*
*&  Include           ZFI_INTEGRATION_CC_AMEX_FOR
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  GET_INPUT_FILES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : vsin_ext
* Date   : 06/10/2022
* Spec   : S/4HANA Code Remediation
*          - Added pseudo comment
*-----------------------------------------------------------------------
* Author : ABAN_EXT
* Date   : 04/01/2023
* Spec   : S/4HANA Code Remediation
*          - added param p_afle to fix issue on SUBMIT RFBIBL00
*-----------------------------------------------------------------------
* Author : JCHA_EXT
* Date   : 07/02/2023
* Spec   : S/4HANA Code Remediation
*          - Added unix path condition
*-----------------------------------------------------------------------
FORM get_input_files .

  DATA:
    lv_logical_fname TYPE fileintern.

  CLEAR: v_msg, v_path.

  v_path = p_path.
*  CALL FUNCTION 'FILE_GET_NAME'
*    EXPORTING
*      logical_filename = lv_logical_fname
*    IMPORTING
*      file_name        = v_path
*    EXCEPTIONS
*      file_not_found   = 1
*      OTHERS           = 2.
*  IF sy-subrc <> 0.
*    "Please correct the logical path in either table
*    "ZPATH or through configuration with t-code FILE
**    MESSAGE i052(zfi) INTO v_msg.
**    MESSAGE i051(zfi) WITH v_msg DISPLAY LIKE c_error.
*    EXIT.
*  ENDIF.

* Get input files from application server directory
  IF v_path IS NOT INITIAL.
    CALL FUNCTION 'ISU_M_GET_FILES_OF_DIR'
      EXPORTING
        x_path        = v_path
      TABLES
        xy_filetab    = t_filelist
      EXCEPTIONS
        no_start      = 1
        no_next       = 2
        no_finish     = 3
        general_error = 4
        OTHERS        = 5.
    IF sy-subrc NE 0.
      REFRESH t_filelist.
    ENDIF.
  ENDIF.

ENDFORM.                    " GET_INPUT_FILES

*&---------------------------------------------------------------------*
*&      Form  get_archived_files
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM get_archived_files.
  CLEAR v_archive_path. REFRESH t_archived.
  v_archive_path = v_path.
*<<START OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  IF sy-opsys = 'Linux'.
  REPLACE '/In' WITH '/Arch' INTO v_archive_path.
  ELSE.
*<<END OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  REPLACE c_in WITH c_arch INTO v_archive_path.
  ENDIF.  "(+)JCHA_EXT 07/02/2023 DDS1K900782

  IF v_archive_path IS NOT INITIAL.
    CALL FUNCTION 'ISU_M_GET_FILES_OF_DIR'
      EXPORTING
        x_path        = v_archive_path
      TABLES
        xy_filetab    = t_archived
      EXCEPTIONS
        no_start      = 1
        no_next       = 2
        no_finish     = 3
        general_error = 4
        OTHERS        = 5.
    IF sy-subrc NE 0.
    ENDIF.
  ENDIF.
ENDFORM.                    "get_archived_files

*&---------------------------------------------------------------------*
*&      Form  get_error_files
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM get_error_files.
  CLEAR v_error_path. REFRESH t_err_files.
  v_error_path = v_path.
*<<START OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  IF sy-opsys = 'Linux'.
  REPLACE '/In' WITH '/Err' INTO v_error_path.
  ELSE.
*<<END OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  REPLACE c_in WITH c_err INTO v_error_path.
  ENDIF.  "(+)JCHA_EXT 07/02/2023 DDS1K900782

  IF v_error_path IS NOT INITIAL.
    CALL FUNCTION 'ISU_M_GET_FILES_OF_DIR'
      EXPORTING
        x_path        = v_error_path
      TABLES
        xy_filetab    = t_err_files
      EXCEPTIONS
        no_start      = 1
        no_next       = 2
        no_finish     = 3
        general_error = 4
        OTHERS        = 5.
    IF sy-subrc NE 0.
    ENDIF.
  ENDIF.
ENDFORM.                    "get_error_files

*&---------------------------------------------------------------------*
*&      Form  process_files
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM process_files.

  DATA:
    lv_subrc TYPE sysubrc,
*    lv_land1 TYPE t001-land1,
    lv_bukrs TYPE t001-bukrs,
    ly_t001 TYPE t001,
    lv_msg TYPE natxt.

  REFRESH:
    r_bukrs,
    r_qid,
    t_processed,
    t_error.

  v_tcode = c_tcode_fb01.
*  SELECT SINGLE land1 FROM t001 INTO lv_land1
*          WHERE bukrs EQ p_bukrs.

  LOOP AT t_filelist INTO y_filelist.
    CHECK y_filelist-name IS NOT INITIAL.
    CHECK y_filelist-name(6) EQ 'CCAMEX'.
    CHECK y_filelist-name CS c_txt.
    CLEAR lv_subrc.

    PERFORM get_file_paths USING y_filelist.

    "Check for duplicate files from Arch folder
    READ TABLE t_archived INTO y_archived
      WITH KEY name = y_filelist-name.
    IF sy-subrc = 0.
      "File & has already been processed
      PERFORM append_error USING y_filelist-name text-009 y_filelist-name.
*      PERFORM error_email_duplicate_file.
      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_list-file.
      APPEND y_error_list TO t_error_list.
      PERFORM transfer_error_file.
      CONTINUE.
    ENDIF.

    "Check for duplicate files from Err folder
    READ TABLE t_err_files INTO y_err_files
      WITH KEY name = y_filelist-name.
    IF sy-subrc = 0.
      "File & has already been processed
      PERFORM append_error USING y_filelist-name text-009 y_filelist-name.
*      PERFORM error_email_duplicate_file.
      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_list-file.
      APPEND y_error_list TO t_error_list.
      PERFORM transfer_error_file.
      CONTINUE.
    ENDIF.

    PERFORM upload_data.
    IF t_header[] IS INITIAL.
      "no data to process. proceed to next file
      PERFORM append_error USING y_filelist-name text-017 y_filelist-name.
*      PERFORM error_email_duplicate_file.
      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_list-file.
      APPEND y_error_list TO t_error_list.
      PERFORM transfer_error_file.
      CONTINUE.
    ENDIF.

    "check company code
    CLEAR: lv_bukrs, lv_msg.
*    lv_bukrs = y_filelist-name+7(4).                        "KHES121118-
*   We take the company present in the file (and not in the file name)
    READ TABLE t_header INTO y_header INDEX 1.               "KHES121118+
    lv_bukrs = y_header-bukrs.                               "KHES121118+

    READ TABLE t_t001 INTO y_t001
          WITH TABLE KEY bukrs = lv_bukrs.
*    SELECT SINGLE * FROM t001
*             INTO ly_t001
*            WHERE bukrs EQ lv_bukrs.

    IF sy-subrc NE 0.
      "Company code & is not defined ( notify system support )
      MESSAGE ID 'F5' TYPE 'E' NUMBER '516' WITH lv_bukrs INTO lv_msg.
*Begin of suppression - KHES121118
*      CLEAR y_error_batch.
*      CONCATENATE y_filelist-dirname
*                  y_filelist-name
*             INTO y_error_batch-file.
*      y_error_batch-session = v_sessname.
*      y_error_batch-msg = lv_msg.
*      APPEND y_error_batch TO t_error_batch.
*      PERFORM append_error USING y_filelist-name lv_msg lv_bukrs.
*      PERFORM transfer_error_file.
*      CLEAR y_error_list.
*      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_list-file.
*      APPEND y_error_list TO t_error_list.
*End of suppression - KHES121118
*      CLEAR y_error_b4_batch.
*      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_b4_batch-file.
*      y_error_b4_batch-filename = y_filelist-name.
*      y_error_b4_batch-err_dir = y_filelist-dirname.
*      REPLACE c_in WITH c_err INTO y_error_b4_batch-err_dir.
*      APPEND y_error_b4_batch TO t_error_b4_batch.
*Begin of insertion - KHES121118
      CLEAR y_error_b4_batch.
      CONCATENATE y_filelist-dirname y_filelist-name INTO y_error_b4_batch-file.
      y_error_b4_batch-filename = y_filelist-name.
      y_error_b4_batch-err_dir = y_filelist-dirname.
*<<START OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
     IF sy-opsys = 'Linux'.
      REPLACE '/In' WITH '/Err' INTO y_error_b4_batch-err_dir.
     ELSE.
*<<END OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
      REPLACE c_in WITH c_err INTO y_error_b4_batch-err_dir.
     ENDIF.  "(+)JCHA_EXT 07/02/2023 DDS1K900782
      APPEND y_error_b4_batch TO t_error_b4_batch.
      PERFORM append_error USING y_filelist-name lv_msg lv_bukrs.
      PERFORM transfer_error_file.
*Begin of insertion - KHES121118

      CONTINUE.
    ELSE.
      "Authorization check
      AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
               ID 'BUKRS' FIELD y_t001-bukrs
               ID 'ACTVT' FIELD '03'.
      IF sy-subrc <> 0.
        DELETE t_t001 FROM y_t001.
* Implement a suitable exception handling here
        MESSAGE i064(fr) WITH y_t001-bukrs DISPLAY LIKE c_error.
        CONTINUE.
      ENDIF.
      CLEAR rwa_bukrs.
      rwa_bukrs = 'IEQ'.
      rwa_bukrs-low = y_t001-bukrs.
      APPEND rwa_bukrs TO r_bukrs.
    ENDIF.

*  CONCATENATE 'CC' lv_land1(2) sy-datum INTO v_sessname.

    "create batch input file to be processed by program RFBIBL00
    PERFORM create_batch_input_file.

    CLEAR v_time.
    v_time = sy-uzeit.
    PERFORM submit_rfbibl00.

    PERFORM control_after_integration CHANGING lv_subrc.
    IF lv_subrc NE 0.
      "delete rfbibl00 file
      DELETE DATASET v_batch_filepath.
      CONTINUE.
    ENDIF.

    PERFORM archive_file.

    CLEAR y_log.
    y_log-filename = v_input_filename.
    y_log-sessname = v_sessname.
    APPEND y_log TO t_log.
    APPEND y_filelist TO t_processed.
  ENDLOOP.
ENDFORM.                    "process_files

*&---------------------------------------------------------------------*
*&      Form  get_file_paths
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PY_FILELIST  text
*----------------------------------------------------------------------*
FORM get_file_paths USING py_filelist TYPE emg_fileinfo.

  CLEAR:
    v_input_filepath,
    v_input_filename,
    v_batch_filepath,
    v_batch_filename,
    v_err_input_filepath,
    v_arch_input_filepath,
    v_arch_batch_filepath.

  v_input_filename = py_filelist-name.
  v_batch_filename = py_filelist-name.
  REPLACE c_txt WITH '.tmp' INTO v_batch_filename.
*  REPLACE c_csv WITH c_txt INTO v_batch_filename.

  "file path of input file
  CONCATENATE py_filelist-dirname
              v_input_filename
         INTO v_input_filepath.
  CONDENSE v_input_filepath.

  "file path of file to be used by program RFBIBL00
  CONCATENATE py_filelist-dirname
              v_batch_filename
         INTO v_batch_filepath.
  CONDENSE v_batch_filepath.

*<<START OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  IF sy-opsys = 'Linux'.

    v_arch_input_filepath = v_input_filepath.
    REPLACE '/In' WITH '/Arch' INTO v_arch_input_filepath.

    v_arch_batch_filepath = v_batch_filepath.
    REPLACE '/In' WITH '/Arch' INTO v_arch_batch_filepath.

     v_err_input_filepath = v_input_filepath.
     REPLACE '/In' WITH '/Err' INTO v_err_input_filepath.

  ELSE.
*<<END OF INSERT JCHA_EXT 07/02/2023 DDS1K900782>>
  "File path for Archive input file
  v_arch_input_filepath = v_input_filepath.
  REPLACE c_in WITH c_arch INTO v_arch_input_filepath.

  "File path for Archive RFBIBL00 file
  v_arch_batch_filepath = v_batch_filepath.
  REPLACE c_in WITH c_arch INTO v_arch_batch_filepath.

  v_err_input_filepath = v_input_filepath.
  REPLACE c_in WITH c_err INTO v_err_input_filepath.
  ENDIF.  "(+)JCHA_EXT 07/02/2023 DDS1K900782

ENDFORM.                    "get_file_paths

*&---------------------------------------------------------------------*
*&      Form  append_error
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_FNAME   text
*      -->PV_MSG     text
*      -->PV_PARAM1  text
*----------------------------------------------------------------------*
FORM append_error USING pv_fname
                        pv_msg
                        pv_param1.
  CLEAR y_error.
  y_error-fname = pv_fname.
  y_error-msg = pv_msg.
  REPLACE '&' WITH pv_param1 INTO y_error-msg.
  CONDENSE y_error-msg.
  APPEND y_error TO t_error.
ENDFORM.                    "append_error

*&---------------------------------------------------------------------*
*&      Form  transfer_error_file
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM transfer_error_file.

  DATA: lw_line TYPE string.

  "transfer input file with error to ERR folder
  OPEN DATASET v_input_filepath FOR INPUT IN TEXT MODE ENCODING DEFAULT.
  IF sy-subrc = 0.
    OPEN DATASET v_err_input_filepath FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
    IF sy-subrc = 0.
      DO.
        READ DATASET v_input_filepath INTO lw_line.
        IF sy-subrc = 0.
          TRANSFER lw_line TO v_err_input_filepath.
        ELSE.
          EXIT.
        ENDIF.
      ENDDO.
    ENDIF.
    CLOSE DATASET v_err_input_filepath.
    CLOSE DATASET v_input_filepath.
    DELETE DATASET v_input_filepath.
  ELSE.
*    WRITE: / 'Error transfer error file'.
  ENDIF.

ENDFORM.                    "transfer_error_file

*&---------------------------------------------------------------------*
*&      Form  upload_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM upload_data.

  DATA:
    lv_index TYPE i,
    lv_dummy TYPE c LENGTH 100,
    lv_content TYPE string,
    lv_ctr TYPE i.

  REFRESH: t_header, t_item.
  CLEAR v_sessname.

  OPEN DATASET v_input_filepath FOR INPUT IN TEXT MODE ENCODING DEFAULT.
  IF sy-subrc = 0.
    DO.
      ADD 1 TO lv_ctr.
      READ DATASET v_input_filepath INTO lv_content.
      IF sy-subrc = 0.
        CHECK lv_content IS NOT INITIAL.
        IF lv_ctr EQ 1.
*          ADD 1 TO lv_index.
          CLEAR y_header.
          SPLIT lv_content AT c_sc
           INTO y_header-bukrs
                y_header-blart
                y_header-waers
                y_header-bldat
                y_header-budat
                y_header-xblnr
                y_header-bktxt
                lv_dummy.
*          y_header-index = lv_index.
          APPEND y_header TO t_header.
        ELSE.
          CLEAR y_item.
          SPLIT lv_content AT c_sc
           INTO y_item-newbs
                y_item-newko
                y_item-wrbtr
                y_item-mwskz
                y_item-kostl
                y_item-zuonr
                y_item-sgtxt
                lv_dummy.
*          y_item-index = lv_index.
          IF lv_ctr EQ 2.
            v_sessname = y_item-sgtxt.
          ENDIF.
          APPEND y_item TO t_item.
        ENDIF.
      ELSE.
        EXIT.
      ENDIF.
    ENDDO.
    CLOSE DATASET v_input_filepath.
  ELSE.
    WRITE: / 'Error opening file: ' , v_input_filepath.
  ENDIF.
ENDFORM.                    "upload_data


*&---------------------------------------------------------------------*
*&      Form  create_batch_input_file
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM create_batch_input_file.

  OPEN DATASET v_batch_filepath FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
  IF sy-subrc = 0.
    PERFORM fill_bgr00.
    LOOP AT t_header INTO y_header.
      "Fill document header data
      PERFORM fill_bbkpf.
      "Fill document item data
      LOOP AT t_item INTO y_item.
*                    WHERE index = y_header-index.
        PERFORM fill_bbseg.
      ENDLOOP.
    ENDLOOP.
    CLOSE DATASET v_batch_filepath.
  ENDIF.
ENDFORM.                    "create_batch_input_file

*&---------------------------------------------------------------------*
*&      Form  fill_bgr00
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM fill_bgr00 .
  CLEAR: y_bgr00.
* Session details
  y_bgr00-stype = 0.
  y_bgr00-usnam = sy-uname.
  y_bgr00-mandt = sy-mandt.
  y_bgr00-group = v_sessname.
  y_bgr00-xkeep = c_x.
  y_bgr00-nodata = c_nodata.
  TRANSFER y_bgr00 TO v_batch_filepath.
ENDFORM.                                                    "fill_bgr00

*&---------------------------------------------------------------------*
*&      Form  fill_bbkpf
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM fill_bbkpf.
  DATA:
    lv_date TYPE dats.

  PERFORM init_struct USING y_bbkpf.
  y_bbkpf-stype = 1.
  MOVE-CORRESPONDING y_header TO y_bbkpf.

* To transfer with the User's default date format
  CLEAR lv_date.
  CONCATENATE y_header-budat+6(4)
              y_header-budat+3(2)
              y_header-budat(2)
         INTO lv_date.
  WRITE lv_date TO y_bbkpf-budat.
  CONDENSE y_bbkpf-budat NO-GAPS.

  CLEAR lv_date.
  CONCATENATE y_header-bldat+6(4)
              y_header-bldat+3(2)
              y_header-bldat(2)
         INTO lv_date.
  WRITE lv_date TO y_bbkpf-bldat.
  CONDENSE y_bbkpf-bldat NO-GAPS.

  y_bbkpf-tcode = v_tcode.
  TRANSFER y_bbkpf TO v_batch_filepath.
ENDFORM.                    "fill_bbkpf

*&---------------------------------------------------------------------*
*&      Form  fill_bbseg
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM fill_bbseg.

  PERFORM init_struct USING y_bbseg.
  y_bbseg-stype = 2.
  MOVE-CORRESPONDING y_item TO y_bbseg.
  y_bbseg-tbnam = c_tbnam_bbseg.

  IF y_bbseg-newbs EQ '01'.
    y_bbseg-skfbt = '0'.
  ENDIF.

*<<<START OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*         TRANSFER y_bbseg TO v_batch_filepath.
        TRANSFER y_bbseg       "#EC CI_FLDEXT_OK[2215424]
        TO v_batch_filepath.   "#EC CI_FLDEXT_OK[2610650]
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
ENDFORM.                    "fill_bbseg

*&---------------------------------------------------------------------*
*&      Form  init_struct
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PY_IN      text
*----------------------------------------------------------------------*
FORM init_struct USING py_in TYPE any.
  FIELD-SYMBOLS: <fs> TYPE ANY.
  DATA:
    lv_cpt  TYPE i,
    lv_type TYPE c.

* / for the blank fields
*<<<START OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*       DESCRIBE FIELD py_in TYPE lv_type COMPONENTS lv_cpt.
        DESCRIBE FIELD py_in TYPE    "#EC CI_FLDEXT_OK[2215424]
        lv_type COMPONENTS lv_cpt.   "#EC CI_FLDEXT_OK[2610650]
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
  DO lv_cpt TIMES.
*<<<START OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*     ASSIGN COMPONENT sy-index OF STRUCTURE py_in TO <fs>.
     ASSIGN COMPONENT sy-index OF STRUCTURE py_in TO <fs>.    "#EC CI_FLDEXT_OK[2610650]
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>

    IF sy-subrc <> 0.
      EXIT.
    ENDIF.
    <fs> = c_nodata.
  ENDDO.

ENDFORM.                    "init_struct

*&---------------------------------------------------------------------*
*&      Form  submit_rfbibl00
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM submit_rfbibl00 .
* Run and create batch input session for Document posting
  SUBMIT rfbibl00
        WITH ds_name EQ v_batch_filepath
        WITH fl_check = ' '
        WITH callmode EQ c_b
        WITH max_comm = 1000
        WITH pa_xprot = c_x
        WITH anz_mode = 'N'
        WITH update = 'S'
        WITH xinf EQ c_x
*        WITH xlog EQ c_x
        WITH p_afle   = 'X' " (+) ABAN_EXT DEFECTXXXX DS1K900518 04.01.2023
        EXPORTING LIST TO MEMORY
        AND RETURN.

* Run the session immediately
  SUBMIT rsbdcsub
        WITH mappe = v_sessname
        WITH z_verarb = c_x
        WITH fehler = space
        EXPORTING LIST TO MEMORY
        AND RETURN.

  COMMIT WORK AND WAIT .
ENDFORM.                    "submit_rfbibl00

*&---------------------------------------------------------------------*
*&      Form  control_after_integration
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_SUBRC   text
*----------------------------------------------------------------------*
FORM control_after_integration CHANGING pv_subrc TYPE sysubrc.
  DATA:
    lt_apqi TYPE STANDARD TABLE OF apqi,
    ly_apqi TYPE apqi,
    lt_bdclm TYPE STANDARD TABLE OF bdclm,
    ly_bdclm TYPE bdclm,
    lv_mstring(480),
    lv_subrc LIKE sy-subrc.

  DATA:
   ly_t100 TYPE t100,
   lv_param1 TYPE c LENGTH 100,
   lv_param2 TYPE c LENGTH 100,
   lv_param3 TYPE c LENGTH 100,
   lv_param4 TYPE c LENGTH 100,
   lv_offset TYPE n LENGTH 2,
   lv_len TYPE i,
   lv_qid TYPE apqi-qid,
   lv_ctr TYPE i.

  WAIT UP TO 2 SECONDS.
  CLEAR lv_ctr.
  DO.
    SELECT * FROM apqi INTO TABLE lt_apqi
      WHERE groupid EQ v_sessname
        AND creator EQ sy-uname
        AND credate EQ sy-datum
        AND cretime LT sy-uzeit.
    IF sy-subrc EQ 0.
      SORT lt_apqi BY cretime DESCENDING.
      READ TABLE lt_apqi INTO ly_apqi INDEX 1.
      EXIT.
    ELSE.
      ADD 1 TO lv_ctr.
      WAIT UP TO 1 SECONDS.
      IF lv_ctr GT 10.
        PERFORM append_error USING y_filelist-name 'Batch session not created' space.
        CLEAR y_error_batch.
        CONCATENATE y_filelist-dirname
                    y_filelist-name
               INTO y_error_batch-file.
        y_error_batch-session = v_sessname.
        APPEND y_error_batch TO t_error_batch.
        PERFORM transfer_error_file.
        pv_subrc = 1.
        EXIT.
      ELSE.
        CONTINUE.
      ENDIF.
    ENDIF.
  ENDDO.

  "wait until apqi-qstate <> 'R'
  IF ly_apqi-qstate = 'R'.
    WHILE ly_apqi-qstate EQ 'R'.
      WAIT UP TO 2 SECONDS.
      lv_qid = ly_apqi-qid.
      SELECT SINGLE * FROM apqi
        INTO ly_apqi
       WHERE qid = lv_qid.
    ENDWHILE.
  ENDIF.

  IF ly_apqi-qstate = 'E'.
    pv_subrc = 1.
    PERFORM get_bdc_session_log USING ly_apqi-qid
                         CHANGING lt_bdclm.

    LOOP AT lt_bdclm INTO ly_bdclm.
      IF ( ly_bdclm-mart EQ 'E' OR ly_bdclm-mart EQ 'A' ) OR
         ( ly_bdclm-mid EQ '00' AND ly_bdclm-mnr EQ '349').
        SELECT SINGLE * FROM t100 INTO ly_t100
                WHERE sprsl = sy-langu
                  AND arbgb = ly_bdclm-mid
                  AND msgnr = ly_bdclm-mnr.
        IF sy-subrc = 0.
          lv_mstring = ly_t100-text.
          CLEAR: lv_len, lv_offset.
          DO ly_bdclm-mparcnt TIMES.
            lv_len = ly_bdclm-mpar+lv_offset(2).
            ADD 2 TO lv_offset.
            IF lv_len NE 0.
              CASE sy-index.
                WHEN 1.
                  lv_param1 = ly_bdclm-mpar+lv_offset(lv_len).
                WHEN 2.
                  lv_param2 = ly_bdclm-mpar+lv_offset(lv_len).
                WHEN 3.
                  lv_param3 = ly_bdclm-mpar+lv_offset(lv_len).
                WHEN 4.
                  lv_param4 = ly_bdclm-mpar+lv_offset(lv_len).
                WHEN OTHERS.
              ENDCASE.
            ENDIF.
            lv_offset = lv_offset + lv_len.
          ENDDO.
          IF lv_mstring CS '&1'.
            REPLACE '&1' WITH lv_param1 INTO lv_mstring.
            REPLACE '&2' WITH lv_param2 INTO lv_mstring.
            REPLACE '&3' WITH lv_param3 INTO lv_mstring.
            REPLACE '&4' WITH lv_param4 INTO lv_mstring.
          ELSE.
            REPLACE '&' WITH lv_param1 INTO lv_mstring.
            REPLACE '&' WITH lv_param2 INTO lv_mstring.
            REPLACE '&' WITH lv_param3 INTO lv_mstring.
            REPLACE '&' WITH lv_param4 INTO lv_mstring.
          ENDIF.
          CONDENSE lv_mstring.
          PERFORM append_error USING y_filelist-name lv_mstring space.
        ENDIF.
      ENDIF.
    ENDLOOP.
    CLEAR y_error_batch.
    CONCATENATE y_filelist-dirname
                y_filelist-name
           INTO y_error_batch-file.
    y_error_batch-session = v_sessname.
    APPEND y_error_batch TO t_error_batch.
    PERFORM transfer_error_file.
  ENDIF.
ENDFORM.                    "control_after_integration

*&---------------------------------------------------------------------*
*&      Form  get_bdc_session_log
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_QID     text
*      -->PT_BDCLM   text
*----------------------------------------------------------------------*
FORM get_bdc_session_log USING pv_qid TYPE apqi-qid
                      CHANGING pt_bdclm TYPE ty_t_bdclm.
  DATA lt_apqltab TYPE TABLE OF apql.
  DATA ls_apqltab TYPE apql.
  DATA lv_fbhandle TYPE rststype-fbhandle.
  REFRESH pt_bdclm.
  CALL FUNCTION 'BDC_PROTOCOL_SELECT_QID'
    EXPORTING
      queue_id     = pv_qid
    TABLES
      apqltab      = lt_apqltab
    EXCEPTIONS
      invalid_data = 1
      OTHERS       = 2.
* A QID log may contain several TemSe IDs for technical reasons,
* just merge them
  LOOP AT lt_apqltab INTO ls_apqltab.
    CALL FUNCTION 'RSTS_OPEN_RLC'
      EXPORTING
        authority = 'BATCH'
        name      = ls_apqltab-temseid
      IMPORTING
        fbhandle  = lv_fbhandle
      EXCEPTIONS
        OTHERS    = 10.
* RSTS_READ appends entries to DATATAB parameter (not emptied)
    CALL FUNCTION 'RSTS_READ'
      EXPORTING
        fbhandle = lv_fbhandle
      TABLES
        datatab  = pt_bdclm
      EXCEPTIONS
        OTHERS   = 5.
    CALL FUNCTION 'RSTS_CLOSE'
      EXPORTING
        fbhandle = lv_fbhandle
      EXCEPTIONS
        OTHERS   = 4.
  ENDLOOP.
ENDFORM.                    "get_bdc_session_log

*&---------------------------------------------------------------------*
*&      Form  archive_file
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM archive_file.

  DATA: lw_line TYPE string.

  "archive input file
  OPEN DATASET v_input_filepath FOR INPUT IN TEXT MODE ENCODING DEFAULT.
  IF sy-subrc = 0.
    OPEN DATASET v_arch_input_filepath FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
    IF sy-subrc = 0.
      DO.
        READ DATASET v_input_filepath INTO lw_line.
        IF sy-subrc = 0.
          TRANSFER lw_line TO v_arch_input_filepath.
        ELSE.
          EXIT.
        ENDIF.
      ENDDO.
    ENDIF.
    CLOSE DATASET v_arch_input_filepath.
    CLOSE DATASET v_input_filepath.
    DELETE DATASET v_input_filepath.
  ELSE.
*    WRITE: / 'Error archiving input file.'.
  ENDIF.

  "delete rfbibl00 file
  DELETE DATASET v_batch_filepath.

ENDFORM.                    "archive_file

*&---------------------------------------------------------------------*
*&      Form  error_email_batch_input
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM error_email_batch_input.

  DATA:
    lv_subject TYPE c LENGTH 255,
    lv_date TYPE char10.

  "Interface provisions Notilus SAP du [date of file integration]
  " – Batch-input en erreur
  CLEAR y_text.
  y_text = text-016.
  WRITE sy-datum TO lv_date.
  REPLACE '&1' WITH lv_date INTO y_text.
  CONDENSE y_text.
  lv_subject = y_text.

  REFRESH t_text.
  "Dear Madam, Dear Sir,
  APPEND text-m01 TO t_text. APPEND '<br>' TO t_text.

  "The interface CC AMEX provisions could not fully process the file in SAP.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  y_text = text-m08.
  REPLACE '&1' WITH space INTO y_text.
  CONDENSE y_text.
  APPEND y_text TO t_text. APPEND '<br>' TO t_text.

  "Errors were detected in the accounting batch-input session
  "[batch input session name].
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  y_text = text-m09.
*  REPLACE '&1' WITH v_sessname INTO y_text.
  CONDENSE y_text.
  APPEND y_text TO t_text. APPEND '<br>' TO t_text.

  LOOP AT t_error_batch INTO y_error_batch.
    CLEAR y_text.
    CONCATENATE 'Session:' y_error_batch-session
           INTO y_text SEPARATED BY space.
    CONDENSE y_text.
    APPEND y_text TO t_text.
*    APPEND '<br>' TO t_text.

    CLEAR y_text.
    CONCATENATE 'File:' y_error_batch-file
           INTO y_text SEPARATED BY space.
    CONDENSE y_text.
    APPEND y_text TO t_text.
    APPEND '<br>' TO t_text.
  ENDLOOP.


  "Thank you to kindly treat the batch-input corresponding folder (transaction SM35).
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  APPEND text-m10 TO t_text. APPEND '<br>' TO t_text.

  LOOP AT t_error_batch INTO y_error_batch WHERE msg IS NOT INITIAL.
    CLEAR y_text.
    CONCATENATE 'Session:' y_error_batch-session
           INTO y_text SEPARATED BY space.
    CONDENSE y_text.
    APPEND y_text TO t_text.
*    APPEND '<br>' TO t_text.

    CLEAR y_text.
    CONCATENATE ' => ' y_error_batch-msg
           INTO y_text SEPARATED BY space.
    CONDENSE y_text.
    APPEND y_text TO t_text.
    APPEND '<br>' TO t_text.
  ENDLOOP.

  "Best regards.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  APPEND text-m05 TO t_text. APPEND '<br>' TO t_text.

  PERFORM send_mail USING lv_subject t_text 'ERRORBATCH'.
ENDFORM.                    "error_email_batch_input

*&---------------------------------------------------------------------*
*&      Form  error_email_duplicate_file
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM error_email_duplicate_file.

  DATA:
    lv_subject TYPE c LENGTH 255,
    lv_date TYPE char10,
    lv_errdir TYPE char100,
    lv_errfile TYPE c LENGTH 150.

  lv_errdir = v_err_input_filepath.
*  REPLACE '&2' WITH sy-sysid(1) INTO lv_errdir.

*  CONCATENATE "'<a href="'
*              lv_errdir
*              y_filelist-name
*              "'">'
*              "y_filelist-name
*              "'</a>'
*         INTO lv_errfile.
  lv_errfile = lv_errdir.
  CONDENSE: lv_errfile, lv_errdir.

  "Integration CC AMEX dans SAP du
  "[date of file intergration] – Fichier en double
  CLEAR y_text.
  y_text = text-014.

  WRITE sy-datum TO lv_date.
  REPLACE '&1' WITH lv_date INTO y_text.
  CONDENSE y_text.
  lv_subject = y_text.

  REFRESH t_text.
  "Dear Madam, Dear Sir,
  APPEND text-m01 TO t_text. APPEND '<br>' TO t_text.


  "The SAP CC AMEX interface has not
  "integrated file [hyperlink of the file] in SAP.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  y_text = text-m02.
*  REPLACE '&1' WITH lv_errfile INTO y_text.
  REPLACE '&1' WITH space INTO y_text.
  APPEND y_text TO t_text. APPEND '<br>' TO t_text.
  LOOP AT t_error_list INTO y_error_list.
    y_text = y_error_list-file.
    CONDENSE y_text.
    APPEND y_text TO t_text.
    APPEND '<br>' TO t_text.
  ENDLOOP.
*  CONDENSE y_text.
*  APPEND y_text TO t_text. APPEND '<br>' TO t_text.

  "A file with the same name has already been integrated.
  "The file was placed in the error directory [full file directory].
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  y_text = text-m03.
*  REPLACE '&1' WITH lv_errdir INTO y_text.
  REPLACE '&1' WITH space INTO y_text.
  CONDENSE y_text.
  APPEND y_text TO t_text. APPEND '<br>' TO t_text.

  "Thank you kindly check the uploaded file.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  APPEND text-m04 TO t_text. APPEND '<br>' TO t_text.

  "Best regards.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  APPEND text-m05 TO t_text. APPEND '<br>' TO t_text.

  PERFORM send_mail USING lv_subject t_text 'ERRORLIST'.
ENDFORM.                    "error_email_duplicate_file

*&---------------------------------------------------------------------*
*&      Form  error_email_before_batch
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM error_email_before_batch.

  DATA:
    lv_subject TYPE c LENGTH 255,
    lv_date TYPE char10,
    lv_errdir TYPE char100,
    lv_errfile TYPE c LENGTH 150.

  lv_errdir = v_err_input_filepath.
  lv_errfile = lv_errdir.
  CONDENSE: lv_errfile, lv_errdir.

  "Integration CC AMEX dans SAP du
  "[date of file intergration] – Fichier en double
  CLEAR y_text.
  y_text = text-015.

  WRITE sy-datum TO lv_date.
  REPLACE '&1' WITH lv_date INTO y_text.
  CONDENSE y_text.
  lv_subject = y_text.

  REFRESH t_text.
  "Dear Madam, Dear Sir,
  APPEND text-m01 TO t_text. APPEND '<br>' TO t_text.

  LOOP AT t_error_b4_batch INTO y_error_b4_batch.
    APPEND space TO t_text. APPEND '<br>' TO t_text.
    "Le fichier & n’a pas été intégré dans SAP. Des erreurs ont été détectées dans la structure des données.
    y_text = text-m16.
    REPLACE '&' WITH y_error_b4_batch-filename INTO y_text.
    CONDENSE y_text.
    APPEND y_text TO t_text. APPEND '<br>' TO t_text.
    "Le fichier a été déposé dans le répertoire error &.
    y_text = text-m17.
    REPLACE '&' WITH y_error_b4_batch-err_dir INTO y_text.
    CONDENSE y_text.
    APPEND y_text TO t_text. APPEND '<br>' TO t_text.
  ENDLOOP.

  "Best regards.
  APPEND space TO t_text. APPEND '<br>' TO t_text.
  APPEND text-m05 TO t_text. APPEND '<br>' TO t_text.

  PERFORM send_mail USING lv_subject t_text 'ERRORLIST'.
ENDFORM.                    "error_email_before_batch

*&---------------------------------------------------------------------*
*&      Form  send_mail
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_SUBJECT text
*      -->PT_TEXT    text
*----------------------------------------------------------------------*
FORM send_mail USING pv_subject TYPE char255
                     pt_text TYPE bcsy_text
                     pv_mailtype TYPE char12.

  DATA: send_request       TYPE REF TO cl_bcs.
  DATA: document           TYPE REF TO cl_document_bcs.
  DATA: sender             TYPE REF TO cl_sapuser_bcs.
  DATA: recipient          TYPE REF TO if_recipient_bcs.
  DATA: bcs_exception      TYPE REF TO cx_bcs.
  DATA: sent_to_all        TYPE os_boolean.
  DATA: lv_doc_size        TYPE so_obj_len.
  DATA: lv_lines           TYPE i.
  DATA: lv_email_add       TYPE adr6-smtp_addr.
  DATA: lv_subject TYPE string.

  CHECK t_recipient[] IS NOT INITIAL.

  TRY.
*     -------- create persistent send request ------------------------
      send_request = cl_bcs=>create_persistent( ).

*     -------- create and set document -------------------------------
*     create document from internal table with text
      DESCRIBE TABLE pt_text LINES lv_lines.

      READ TABLE pt_text INTO y_text INDEX lv_lines.
      IF sy-subrc EQ 0.
        lv_doc_size = ( lv_lines - 1 ) * 255 + STRLEN( y_text ).
      ENDIF.

      document = cl_document_bcs=>create_document(
                      i_type    = 'HTM'
                      i_text    = pt_text
                      i_length  = lv_doc_size
                      i_subject = pv_subject(50) ).

      lv_subject = pv_subject.
      CALL METHOD send_request->set_message_subject(
        ip_subject = lv_subject ).
*     add the attachment to document object
*      document->add_attachment(
*        i_attachment_type    = 'csv'                        "#EC NOTEXT
*        i_attachment_subject = pv_att_subj
*        i_attachment_size    = pv_att_size
*        i_att_content_hex    = pt_att ).

*     add document to send request
      CALL METHOD send_request->set_document( document ).

*     --------- set sender -------------------------------------------
*     note: this is necessary only if you want to set the sender
*           different from actual user (SY-UNAME). Otherwise sender is
*           set automatically with actual user.
      sender = cl_sapuser_bcs=>create( sy-uname ).
      CALL METHOD send_request->set_sender
        EXPORTING
          i_sender = sender.

*     --------- add recipient (e-mail address) -----------------------
*     create recipient
      LOOP AT t_recipient INTO y_recipient WHERE mailtype EQ pv_mailtype.
        recipient = cl_cam_address_bcs=>create_internet_address(
                                         y_recipient-email ).
*     add recipient with its respective attributes to send request
        CALL METHOD send_request->add_recipient
          EXPORTING
            i_recipient = recipient
            i_express   = c_x.
      ENDLOOP.

*     ---------- send document ---------------------------------------
      send_request->set_send_immediately( 'X' ).
      CALL METHOD send_request->send(
        EXPORTING
          i_with_error_screen = 'X'
        RECEIVING
          result              = sent_to_all ).
      IF sent_to_all = 'X'.
*        WRITE text-003.
      ENDIF.

      COMMIT WORK.

* -----------------------------------------------------------
* *                     exception handling
* -----------------------------------------------------------
* * replace this very rudimentary exception handling
* * with your own one !!!
* -----------------------------------------------------------
    CATCH cx_bcs INTO bcs_exception.
*      WRITE: text-001.
*      WRITE: text-002, bcs_exception->error_type.
      EXIT.

  ENDTRY.
ENDFORM.                    "send_mail

*&---------------------------------------------------------------------*
*&      Form  log_report
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM log_report .

* Display the Log report
  SKIP.
  WRITE: / text-002, sy-datum,
         / text-005, sy-uname UNDER sy-datum.
  LOOP AT t_log INTO y_log.
    SKIP.
    WRITE:
      / text-003, y_log-filename UNDER sy-datum,
      / text-004, y_log-sessname UNDER sy-datum.
  ENDLOOP.

  IF t_error[] IS NOT INITIAL.
    SKIP 2.
    WRITE: / text-011.
    LOOP AT t_error INTO y_error.
      SKIP.
      WRITE:
        / text-006, y_error-fname UNDER sy-datum,
        / text-012, y_error-msg UNDER sy-datum.
    ENDLOOP.
  ENDIF.
ENDFORM.                    "log_report

*&---------------------------------------------------------------------*
*&      Form  transfer_files_to_in_folder
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM transfer_files_to_in_folder.
  " to transfer input file from Err into In (only for testing)
  DATA: lw_line TYPE string.
  LOOP AT t_filelist INTO y_filelist.
    CHECK y_filelist-name IS NOT INITIAL.
    CHECK y_filelist-name(6) EQ 'CCAMEX'.
    CHECK y_filelist-name CS c_txt.
    CHECK y_filelist-name CS 'CCAMEX_0200_TOV_00383766_10032017_9490992278'.
    PERFORM get_file_paths USING y_filelist.
    REPLACE 'Arch' WITH 'In' INTO v_arch_input_filepath.
    REPLACE 'Err' WITH 'In' INTO v_arch_input_filepath.
    OPEN DATASET v_input_filepath FOR INPUT IN TEXT MODE ENCODING DEFAULT.
    IF sy-subrc = 0.
      OPEN DATASET v_arch_input_filepath FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
      IF sy-subrc = 0.
        DO.
          READ DATASET v_input_filepath INTO lw_line.
          IF sy-subrc = 0.
            TRANSFER lw_line TO v_arch_input_filepath.
          ELSE.
            EXIT.
          ENDIF.
        ENDDO.
      ENDIF.
      CLOSE DATASET v_arch_input_filepath.
      CLOSE DATASET v_input_filepath.
      DELETE DATASET v_input_filepath.
    ELSE.
      WRITE: / 'Error archiving input file.'.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "transfer_files_to_in_folder

*&---------------------------------------------------------------------*
*&      Form  get_email_recipients
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM get_email_recipients.
  DATA:
    lt_param TYPE STANDARD TABLE OF zallca015t_01,
    ly_param TYPE zallca015t_01,
    lt_rec   TYPE TABLE OF char300,
    ly_rec   TYPE char300,
    lv_bukrs TYPE t001-bukrs.

  CONSTANTS:
    c_cor025 TYPE zallca015t_01-zcode VALUE 'COR025',
    c_maillist TYPE zallca015t_01-zdata VALUE 'MAILLIST'.

  REFRESH t_recipient.

  SELECT * FROM zallca015t_01 INTO TABLE lt_param
          WHERE zcode EQ c_cor025
            AND zdata EQ c_maillist.

  CHECK sy-subrc EQ 0.

  LOOP AT lt_param INTO ly_param.
    CASE ly_param-zinput1.
      WHEN 'ERRORLIST'.
        REFRESH lt_rec.
        SPLIT ly_param-zoutput1 AT ';' INTO TABLE lt_rec.
        LOOP AT lt_rec INTO ly_rec.
          CLEAR y_recipient.
          y_recipient-mailtype = 'ERRORLIST'.
          y_recipient-email = ly_rec.
          APPEND y_recipient TO t_recipient.
        ENDLOOP.
      WHEN 'ERRORBATCH'.
        CLEAR lv_bukrs.
        IF ly_param-zinput2 EQ 'BUKRS'.
          lv_bukrs = ly_param-zoutput2.
          IF lv_bukrs NOT IN r_bukrs.
            CONTINUE.
          ENDIF.
        ENDIF.

        REFRESH lt_rec.
        SPLIT ly_param-zoutput1 AT ';' INTO TABLE lt_rec.
        LOOP AT lt_rec INTO ly_rec.
          CLEAR y_recipient.
          y_recipient-mailtype = 'ERRORBATCH'.
          y_recipient-email = ly_rec.
          APPEND y_recipient TO t_recipient.
        ENDLOOP.
      WHEN OTHERS.
    ENDCASE.

  ENDLOOP.
ENDFORM.                    "get_email_recipients

*Begin of insertion - KHES121118
*&---------------------------------------------------------------------*
*&      Form  FILTER_FILES_EMAIL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM filter_files_email  CHANGING pt_error_list LIKE t_error_list
                                  pt_error_b4_batch LIKE t_error_b4_batch
                                  pt_error_batch LIKE t_error_batch.
  DATA : lv_index TYPE sy-tabix.

*CCAMEX_xxxx_xxxx* files should not generate email notifications
  LOOP AT pt_error_list INTO y_error_list
    WHERE file CP '*CCAMEX_xxxx_xxxx*'.
    lv_index = sy-tabix.
    DELETE pt_error_list INDEX lv_index.
    CLEAR lv_index.
  ENDLOOP.

  LOOP AT pt_error_b4_batch INTO y_error_b4_batch
    WHERE file CP '*CCAMEX_xxxx_xxxx*'.
    lv_index = sy-tabix.
    DELETE pt_error_b4_batch INDEX lv_index.
    CLEAR lv_index.
  ENDLOOP.

  LOOP AT pt_error_batch INTO y_error_batch
    WHERE file CP '*CCAMEX_xxxx_xxxx*'.
    lv_index = sy-tabix.
    DELETE pt_error_batch INDEX lv_index.
    CLEAR lv_index.
  ENDLOOP.

ENDFORM.                    " FILTER_FILES_EMAIL
*End of insertion - KHES121118
