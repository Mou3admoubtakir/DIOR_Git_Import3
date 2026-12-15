*&---------------------------------------------------------------------*
*&  Include           ZFI_ADYEN_FILE_INTEGRATION_F01
*&---------------------------------------------------------------------*

************************************************************************
* Revision history
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Rev. date    | Reference/description
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 27.01.2021   | DCR5508:
*&               |              | +New checking of batch input status
*&               |              | +English SO10 texts selected only
*&               |              | +Added log info. for authority check
*&               |              | -Changed encoding mode when moving
*&               |              |   file.
*&               |              | Ref.: YSAV_DCR5508
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 17.03.2022   | DCR5895:
*&               |              | (~) splitting document whenever a file
*&               |              | reach 997 item lines.
*&               |              | Ref.: YSAV_DCR5895
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  f_get_sap_dir
*&---------------------------------------------------------------------*
*       F4 search help for repertory fields
*----------------------------------------------------------------------*
*      <--PCV_PATH
*----------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : vsin_ext
* Date   : 05/10/2022
* Spec   : S/4HANA Code Remediation
*          - Added Order By in Select statement
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 21/11/2022
* Spec   : SAST modifications
*        : Add auth check on filepath
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 23/11/2022
* Spec   : S/4HANA Code Remediation
*        : Update Hardcoded System ID
*----------------------------------------------------------------------
* Author : ABAN_EXT
* Date   : 04/01/2023
* Spec   : S/4HANA Code Remediation
*          - added param p_afle to fix issue on SUBMIT RFBIBL00
*-----------------------------------------------------------------------

FORM f_get_sap_dir CHANGING pcv_path.
  DATA: lv_directory TYPE char40.
  CONSTANTS: lc_rosap099 TYPE c LENGTH 17 VALUE '\\SV-CH-ROSAP099\'. "D1E, Q1E, T1E
  CONSTANTS: lc_rosap001 TYPE c LENGTH 17 VALUE '\\SV-CH-ROSAP001\'. "Production

*** BEGIN OF CHANGE APET_EXT 23/11/2022 DS1K900004
*  CASE sy-sysid.
*    WHEN 'D1E'.
*      CONCATENATE lc_rosap099 'DEV' INTO lv_directory.
*    WHEN 'Q1E'.
*      CONCATENATE lc_rosap099 'QUAL' INTO lv_directory.
*    WHEN 'T1E'.
*      CONCATENATE lc_rosap099 'PREPROD' INTO lv_directory.
*    WHEN 'P1E'.
*      CONCATENATE lc_rosap001 'PROD' INTO lv_directory.
*    WHEN OTHERS.
*  ENDCASE.

  DATA: lv_logpath TYPE filename-fileintern,
        lv_path    TYPE string.
  SELECT zoutput1, zoutput2
   FROM zallca015t_01
   UP TO 1 ROWS
   INTO @DATA(ls_logpath)
   WHERE zcode = 'DEV038'
     AND zdomain = 'XX'
     AND zdata = 'PATH'
     AND zinput1 = @sy-sysid
     AND zinput2 = 'ZANAPLAN'
   ORDER BY PRIMARY KEY.
  ENDSELECT.

  IF sy-subrc = 0.
    lv_logpath = ls_logpath-zoutput2.

    CALL FUNCTION 'FILE_GET_NAME'
      EXPORTING
        logical_filename = lv_logpath
      IMPORTING
        file_name        = lv_path
      EXCEPTIONS
        file_not_found   = 1
        OTHERS           = 2.

    IF sy-subrc EQ 0.
      REPLACE ALL OCCURRENCES OF '???' IN lv_path WITH ls_logpath-zoutput1.
      lv_directory = lv_path.
    ENDIF.
  ENDIF.
*** END OF CHANGE APET_EXT 23/11/2022 DS1K900004

  CALL FUNCTION '/SAPDMC/LSM_F4_SERVER_FILE'
    EXPORTING
*     directory        = '\\SV-CH-ROSAP099\DEV'
      directory        = lv_directory
      filemask         = ' '
    IMPORTING
      serverfile       = pcv_path
    EXCEPTIONS
      canceled_by_user = 1
      OTHERS           = 2.
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.
ENDFORM.                    "f_get_sap_dir

*&---------------------------------------------------------------------*
*&      Form  f_select_data
*&---------------------------------------------------------------------*
*       Retrieves general data from database
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_select_data.
  DATA: lt_email_subject  TYPE TABLE OF tline.
  DATA: ls_tline          TYPE tline.
  DATA: ls_customizing    TYPE zallca015t_01.
  DATA: lv_text_name      TYPE tdobname.
  CLEAR gv_email_subject.

* Retrieves customizing date from zallca015t_01
  SELECT *
    FROM zallca015t_01
    INTO TABLE gt_customizing
    WHERE zcode = gc_dev037
    AND zdomain = 'FI'.
  IF sy-subrc EQ 0.
    SORT gt_customizing.
  ENDIF.

* Retrieves user's decimal point format
  SELECT SINGLE dcpfm
  INTO gv_dcpfm
  FROM usr01
  WHERE bname = sy-uname.

*** BEGIN OF YSAV_DCR5895 ++
* Retrieves Posting key info
  SELECT bschl shkzg
    FROM tbsl
    INTO TABLE gt_tbsl
    ORDER BY PRIMARY KEY.   "<+> <vsin_ext> <05/10/2022> <DS1K900007>>>>
  IF sy-subrc EQ 0.
    SORT gt_tbsl.
  ENDIF.
*** END OF YSAV_DCR5895 ++

* Retrieves recipients for error notification from ZCORXF000T_02
  SELECT * FROM zcorxf000t_02
  INTO TABLE gt_email_addresses
    WHERE zcode EQ gc_dev037
    AND   zdomain EQ 'FI'
    AND   zdata EQ 'EMAIL'.
  IF sy-subrc EQ 0.
    SORT gt_email_addresses.
  ELSE.
    "No email address found
    "Print error message: 'No email address found in ZCORXF000T_02'
    IF sy-batch EQ abap_true.
      MESSAGE TEXT-e05 TYPE 'E'.
    ELSE.
      MESSAGE TEXT-e05 TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.


* Gets S010 text for email subject (english text 'E')
  READ TABLE gt_customizing INTO ls_customizing
    WITH KEY  zdata = 'EMAIL'
              zinput1 = 'SUBJECT'.
  IF sy-subrc EQ 0.
    lv_text_name = ls_customizing-zoutput1.
  ENDIF.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      id                      = 'ST'
      language                = 'E'
      name                    = lv_text_name
      object                  = 'TEXT'
*    IMPORTING
*     header                  = ls_header
    TABLES
      lines                   = lt_email_subject
    EXCEPTIONS
      id                      = 1
      language                = 2
      name                    = 3
      not_found               = 4
      object                  = 5
      reference_check         = 6
      wrong_access_to_archive = 7
      OTHERS                  = 8.
  IF sy-subrc EQ 0.
    LOOP AT lt_email_subject INTO ls_tline.
      IF gv_email_subject IS INITIAL.
        CONCATENATE gv_email_subject
            ls_tline-tdline
            INTO gv_email_subject.
      ELSE.
        CONCATENATE gv_email_subject
            ls_tline-tdline
            INTO gv_email_subject
            SEPARATED BY space.
      ENDIF.
    ENDLOOP.
  ELSE.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
           WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

* Gets S010 text for email body (english text 'E')
  CLEAR lv_text_name.
  READ TABLE gt_customizing INTO ls_customizing
    WITH KEY  zdata = 'EMAIL'
              zinput1 = 'BODY'.
  IF sy-subrc EQ 0.
    lv_text_name = ls_customizing-zoutput1.
  ENDIF.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      id                      = 'ST'
      language                = 'E'
      name                    = lv_text_name
      object                  = 'TEXT'
    IMPORTING
      header                  = gs_email_body_header
    TABLES
      lines                   = gt_email_body
    EXCEPTIONS
      id                      = 1
      language                = 2
      name                    = 3
      not_found               = 4
      object                  = 5
      reference_check         = 6
      wrong_access_to_archive = 7
      OTHERS                  = 8.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    "f_select_data


*&---------------------------------------------------------------------*
*&      Form  F_MAIN
*&---------------------------------------------------------------------*
*       Main subroutine.
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_main.

* Checks if selection screen fieds are filled properly
  PERFORM f_check_selscreen_fields.

* Gets file data from source LOCAL or FILE SERVER (ROSAP)
  IF p_rb1 IS NOT INITIAL.
    "From file server repertory. Multiple files may be present.
    PERFORM f_process_server_files.

  ELSE.
    "From user's computer file.
    PERFORM f_process_local_file.

  ENDIF.

ENDFORM.                    " F_MAIN


*&---------------------------------------------------------------------*
*&      Form  F_PROCESS_SERVER_FILES
*&---------------------------------------------------------------------*
*       Processes files from file server.
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
FORM f_process_server_files .
  DATA: lt_server_files   TYPE tty_salfldir.
  DATA: ls_file           TYPE salfldir.
  DATA: lv_groupid        TYPE apqi-groupid.
  DATA: lv_filename_out   TYPE string.
  DATA: ls_log            TYPE ty_file_log.

  DATA: lv_bool_file_moved  TYPE boolean.
  DATA: lv_error            TYPE boolean.
  DATA: lv_authority        TYPE boolean."YSAV_DCR5508 ++

  "Retrieves CSV filepaths from IN repertory
  PERFORM f_get_server_files  USING     p_in
                              CHANGING  lt_server_files.

  IF lt_server_files[] IS NOT INITIAL.

    "Treating each files inside server repertory
    LOOP AT lt_server_files INTO ls_file.
      REFRESH: gt_raw_data, gt_acc_item.
      CLEAR:
        lv_groupid,
        lv_error,
        lv_filename_out,
        gs_acc_header,
        ls_log,
        lv_authority,
        lv_error.                                           "DCR5895 ++

      ls_log-filename = ls_file-name.

      "Gets raw data from CSV server file
      PERFORM f_get_server_file_data  USING     p_in
                                                ls_file
                                      CHANGING  gt_raw_data.

      "Puts raw data into a useable table
      PERFORM f_process_raw_data      USING     gt_raw_data
                                      CHANGING  gs_acc_header
                                                gt_acc_item.

*** BEGIN OF YSAV_DCR5508 ++
      "Checks user's authority on company code
      PERFORM f_authority_check       USING     gs_acc_header-bukrs
                                      CHANGING  lv_authority.
      IF lv_authority EQ abap_true.
*** END OF YSAV_DCR5508 ++
        ls_log-authcheck = abap_true.

        "Batch-input process
        PERFORM f_create_document       USING     gs_acc_header
                                                  gt_acc_item
                                                  ls_file-name
                                        CHANGING  lv_groupid
                                                  lv_error.

        "Adds timestamp to filename out
        PERFORM f_add_timestamp  USING    ls_file-name
                                 CHANGING lv_filename_out.

        "If error in batch-input
        IF lv_error EQ abap_true.
          "FAILURE

          "Adds status to log
          ls_log-integrated = abap_false.

*        "Sends e-mail(s) notifying the client of error in CSV file.
          PERFORM f_notify_error_by_email USING p_in
                                                ls_file-name
                                          CHANGING ls_log-email_sent.

          "Moves CSV file to ERROR repertory
          PERFORM f_move_file USING   p_in            "in repertory
                                      ls_file-name    "in filename
                                      p_error         "out repertory
                                      lv_filename_out "out filename
                              CHANGING ls_log-file_moved.

        ELSE.
          "No error in batch-input.
          "SUCCESS!!!

          "Adds status to log
          ls_log-integrated = abap_true.

          "Moves file to archive repertory.
          PERFORM f_move_file USING   p_in          "in repertory
                                      ls_file-name  "in filename
                                      p_arch        "out repertory
                                      lv_filename_out "out filename
                              CHANGING ls_log-file_moved.

        ENDIF.
*** BEGIN OF YSAV_DCR5508 ++
      ELSE.
        ls_log-authcheck = abap_false.
      ENDIF.
*** END OF YSAV_DCR5508 ++

      APPEND ls_log TO gt_file_log.

    ENDLOOP.

    "End of process
    PERFORM f_show_log.

  ELSE.
    "No suitable files found inside Incoming repertory
    "Shows error message
    IF sy-batch EQ abap_true.
*     BEGIN OF DS1K903027 - ADYEN Integration - do not cancel Job if no file
*     MESSAGE TEXT-e06 TYPE 'E'.
      MESSAGE TEXT-e06 TYPE 'S'.
*     END OF DS1K903027 - ADYEN Integration - do not cancel Job if no file
    ELSE.
      MESSAGE TEXT-e06 TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.

ENDFORM.                    " F_PROCESS_SERVER_FILES

*&---------------------------------------------------------------------*
*&      Form  F_PROCESS_LOCAL_FILE
*&---------------------------------------------------------------------*
*       Only one local file treated. File not moved.
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
FORM f_process_local_file .
  DATA: lv_groupid  TYPE apqi-groupid.
  DATA: lv_error    TYPE boolean.
  DATA: ls_log      TYPE ty_file_log.

  DATA: lv_authority TYPE boolean."YSAV_DCR5508 ++

  "Gets filename from path.
  CALL FUNCTION 'SO_SPLIT_FILE_AND_PATH'
    EXPORTING
      full_name     = p_local
    IMPORTING
      stripped_name = ls_log-filename
*     FILE_PATH     = FILE_PATH
    EXCEPTIONS
      x_error       = 1
      OTHERS        = 2.
  IF sy-subrc <> 0.
*     MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*             WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

  "Reads local CSV file and parse data into internal table
  PERFORM f_get_local_file    USING     p_local
                              CHANGING  gt_raw_data.

  PERFORM f_process_raw_data  USING     gt_raw_data
                              CHANGING  gs_acc_header
                                        gt_acc_item.
*** BEGIN OF YSAV_DCR5508 ++
  "Checks user's authority on company code
  PERFORM f_authority_check       USING     gs_acc_header-bukrs
                                  CHANGING  lv_authority.
  IF lv_authority EQ abap_true.
    ls_log-authcheck = abap_true.
*** END OF YSAV_DCR5508 ++

    PERFORM f_create_document   USING     gs_acc_header
                                          gt_acc_item
                                          ls_log-filename
                                CHANGING  lv_groupid
                                          lv_error.

*    "Checks if batch input has been processed succesfully
*    PERFORM f_check_groupid         USING     lv_groupid
*                                    CHANGING  lv_error.

    "If error in batch-input
    IF lv_error EQ abap_true.
      "FAILURE: NOT INTEGRATED
      ls_log-integrated = abap_false.
    ELSE.
      "SUCESS: INTEGRATED
      ls_log-integrated = abap_true.
    ENDIF.
*** BEGIN OF YSAV_DCR5508 ++
  ELSE.
    ls_log-authcheck = abap_false.
  ENDIF.
*** END OF YSAV_DCR5508 ++

  APPEND ls_log TO gt_file_log.

  "End of process
  PERFORM f_show_log.

ENDFORM.                    " F_PROCESS_LOCAL_FILE

*&---------------------------------------------------------------------*
*&      Form  F_GET_LOCAL_FILEPATH
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--pcv_local text
*----------------------------------------------------------------------*
FORM f_get_local_filepath  CHANGING pcv_local.
  DATA: lt_file_table TYPE filetable.
  DATA: lv_rc         TYPE i.

  CALL METHOD cl_gui_frontend_services=>file_open_dialog
    EXPORTING
*     window_title            =
      default_extension       = 'CSV'
*     default_filename        =
*     file_filter             =
*     with_encoding           =
      initial_directory       = 'C:'
*     multiselection          =
    CHANGING
      file_table              = lt_file_table
      rc                      = lv_rc
*     user_action             =
*     file_encoding           =
    EXCEPTIONS
      file_open_dialog_failed = 1
      cntl_error              = 2
      error_no_gui            = 3
      not_supported_by_gui    = 4
      OTHERS                  = 5.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
               WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSEIF sy-subrc EQ 0.
    READ TABLE lt_file_table INDEX 1 INTO pcv_local.
  ENDIF.

ENDFORM.                    " F_GET_LOCAL_FILEPATH

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_SELSCREEN_FIELDS
*&---------------------------------------------------------------------*
*       Checks if fields are properly filled.
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_check_selscreen_fields .
  DATA: lv_test TYPE i.

  "Choice check
  IF p_rb1 IS NOT INITIAL."Server File

    IF p_in IS INITIAL OR p_arch IS INITIAL OR p_error IS INITIAL.
      " "Please fill all repertory fields" error message
      MESSAGE TEXT-e01 TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.

  ELSE."Local File
    IF p_local IS INITIAL.
      " "Please select a file" error message
      MESSAGE TEXT-e02 TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.

ENDFORM.                    " F_CHECK_SELSCREEN_FIELDS

*&---------------------------------------------------------------------*
*&      Form  F_GET_SERVER_FILES
*&---------------------------------------------------------------------*
*       Gets filenames inside Incoming repertory.
*       WARNING: filenames should be equal or less than 50 characters.
*----------------------------------------------------------------------*
*      -->P_P_IN  text
*      <--P_LT_SERVER_FILES  text
*----------------------------------------------------------------------*
FORM f_get_server_files  USING    puv_in
                         CHANGING pct_server_files TYPE tty_salfldir.
  DATA: ls_filename TYPE salfldir.
  DATA: lv_dir      TYPE salfile-longname.
  DATA: lv_ext      TYPE char10.
  DATA: lv_index    TYPE sy-tabix.


  lv_dir = puv_in.

  "Retrieves all filenames inside Incoming repertory
  CALL FUNCTION 'RZL_READ_DIR_LOCAL'
    EXPORTING
      name               = lv_dir
    TABLES
      file_tbl           = pct_server_files
    EXCEPTIONS
      argument_error     = 1
      not_found          = 2
      no_admin_authority = 3
      OTHERS             = 4.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.

    "Checks each filename
    LOOP AT pct_server_files INTO ls_filename.
      CLEAR lv_ext.
      lv_index = sy-tabix.
      "Checks filename extension
      CALL FUNCTION 'TRINT_FILE_GET_EXTENSION'
        EXPORTING
          filename  = ls_filename-name
          uppercase = 'X'
        IMPORTING
          extension = lv_ext.
      IF lv_ext EQ 'CSV'.
        "Do nothing, keeping file
      ELSE.
        "Delete filename
        DELETE pct_server_files INDEX lv_index.
      ENDIF.

    ENDLOOP.
  ENDIF.

ENDFORM.                    " F_GET_SERVER_FILES

*&---------------------------------------------------------------------*
*&      Form  F_GET_LOCAL_FILE
*&---------------------------------------------------------------------*
*       Gets raw data from local file.
*----------------------------------------------------------------------*
*      -->puv_local       text
*      <--pct_raw_file    text
*----------------------------------------------------------------------*
FORM f_get_local_file  USING    puv_local
                       CHANGING pct_raw_file TYPE tty_raw_data.

  TYPES:
    BEGIN OF ty_tab,
      col1(1000) TYPE c,
    END OF ty_tab,
    tty_tab TYPE TABLE OF ty_tab.

  DATA: lt_tab        TYPE tty_tab.
  DATA: ls_tab        TYPE ty_tab.

  DATA: ls_raw_file   TYPE ty_raw_data.

  DATA: lv_localfile  TYPE string.
  DATA: lv_row        TYPE i VALUE 1.

  lv_localfile = puv_local.

  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = lv_localfile
      has_field_separator     = 'X'
      codepage                = '4110'
    TABLES
      data_tab                = lt_tab
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      OTHERS                  = 17.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
      WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 DISPLAY LIKE 'E'.
  ENDIF.

  LOOP AT lt_tab INTO ls_tab.
    CLEAR ls_raw_file.
    ls_raw_file-row = lv_row.
    ls_raw_file-file = lv_localfile.
    ls_raw_file-col1 = ls_tab-col1.

    APPEND ls_raw_file TO pct_raw_file.
    lv_row = lv_row + 1.
  ENDLOOP.

* Deletes empty lines
  DELETE pct_raw_file WHERE col1 EQ space.

ENDFORM.                    " F_GET_LOCAL_FILE

*&---------------------------------------------------------------------*
*&      Form  F_GET_SERVER_FILE_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->puv_in          Incoming path
*      -->pus_file        Server file information
*      <--pct_raw_file    Raw data from file
*----------------------------------------------------------------------*
FORM f_get_server_file_data  USING    puv_in
                                      pus_file      TYPE salfldir
                             CHANGING pct_raw_file  TYPE tty_raw_data.
  DATA: lv_filepath(512) TYPE c. "localfile.
  DATA: ls_raw_file   TYPE ty_raw_data.
  DATA: lv_row TYPE i VALUE 1.

*** BEGIN OF CHANGE ABAN_EXT 05/01/2023 DS1K900533
*  CONCATENATE puv_in pus_file-name INTO lv_filepath SEPARATED BY '/'.
  " file name logic for both windows and linux
  lv_filepath = SWITCH #( sy-opsys WHEN 'Linux'
               THEN |{ puv_in }{ gc_slash }{ pus_file-name }|
               ELSE |{ puv_in }{ gc_backslash }{ pus_file-name }| ).
*** END OF CHANGE ABAN_EXT 05/01/2023 DS1K900533

  OPEN DATASET lv_filepath FOR INPUT IN TEXT MODE
          ENCODING DEFAULT IGNORING CONVERSION ERRORS.
  IF sy-subrc EQ 0.
    DO.
      READ DATASET lv_filepath INTO ls_raw_file-col1.
      IF sy-subrc NE 0.
        EXIT.
      ENDIF.

      ls_raw_file-file = lv_filepath.
      ls_raw_file-row = lv_row.

      APPEND ls_raw_file TO pct_raw_file.

      lv_row = lv_row + 1.

    ENDDO.
  ENDIF.

  CLOSE DATASET lv_filepath.

* Deletes empty lines
  DELETE pct_raw_file WHERE col1 EQ space.

ENDFORM.                    " F_GET_SERVER_FILE_DATA


*&---------------------------------------------------------------------*
*&      Form  F_PROCESS_RAW_DATA
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->put_raw_data      Raw data from file
*      <--pcs_acc_header    Header data
*      <--put_acc_item      Items data
*----------------------------------------------------------------------*
FORM f_process_raw_data  USING    put_raw_data    TYPE tty_raw_data
                         CHANGING pcs_acc_header  TYPE ty_acc_header
                                  pct_acc_item    TYPE tty_acc_item.

  DATA: ls_raw_data TYPE ty_raw_data.
  DATA: ls_acc_item TYPE ty_acc_item.
  DATA: lo_csv      TYPE REF TO cl_rsda_csv_converter. "CSV handler object

*** BEGIN OF YSAV_DCR5895 ++
  TYPES:
    BEGIN OF lty_csv,
      bschl TYPE bseg-bschl,  "Posting key
      hkont TYPE bseg-hkont,  "Account
      wrbtr TYPE char16,      "Amount in document currency
      mwskz TYPE mwskz,       "Tax code
      xstba TYPE xstba,       "Indicator: Determine tax base?
      kostl TYPE bseg-kostl,  "Cost center
      zuonr TYPE bseg-zuonr,  "Assignment
      sgtxt TYPE bseg-sgtxt,  "Text
    END OF lty_csv.

  DATA: lv_doc_num    TYPE i VALUE 1.
  DATA: lv_line_count TYPE i VALUE 1.
  DATA: ls_csv        TYPE lty_csv.
*** END OF YSAV_DCR5895 ++

* Instantiates CSV handler
  CALL METHOD cl_rsda_csv_converter=>create
    EXPORTING
      i_delimiter = '"'
      i_separator = ';'
    RECEIVING
      r_r_conv    = lo_csv.

  LOOP AT put_raw_data INTO ls_raw_data.
    CLEAR ls_acc_item.
    CASE sy-tabix.
      WHEN 1.
        "Skips header descriptions
        CONTINUE.

      WHEN 2.
        "Parses header data line
        CALL METHOD lo_csv->csv_to_structure
          EXPORTING
            i_data   = ls_raw_data-col1
          IMPORTING
            e_s_data = pcs_acc_header.

      WHEN 3.
        "Skips items description
        CONTINUE.
      WHEN OTHERS.


        "Item line
        CALL METHOD lo_csv->csv_to_structure
          EXPORTING
            i_data   = ls_raw_data-col1
          IMPORTING
            e_s_data = ls_csv. "YSAV_DCR5895 ++
*            e_s_data = ls_acc_item.

        MOVE-CORRESPONDING ls_csv TO ls_acc_item. "YSAV_DCR5895 ++

*** BEGIN OF YSAV_DCR5895 ++
        ls_acc_item-doc_number = lv_doc_num.
        ls_acc_item-item_line  = lv_line_count.
*** END OF YSAV_DCR5895 ++

*&---------------------------------------------------------------------*
*&      Format amount in file: "1234567,89"
*&      User's decimal formats:
*&      Space ‘ ’ "1.234.567,89"
*&      ‘X’ "1,234,567.89"
*&      ‘Y’ "1 234 567,89"
*&---------------------------------------------------------------------*
        "Changing amount format to user's
        CASE gv_dcpfm.
          WHEN '' OR 'Y'.
            "Comma to comma
            "Nothing to change
          WHEN 'X'.
            "Comma to dot
            TRANSLATE ls_acc_item-wrbtr USING ',.'.
        ENDCASE.

        APPEND ls_acc_item TO pct_acc_item.

*** BEGIN OF YSAV_DCR5895 ++
        lv_line_count = 1 + lv_line_count.

        IF lv_line_count > 947.
          "Increments sub doc number
          lv_doc_num = lv_doc_num + 1.
          "Resets line count
          lv_line_count = 1.
        ENDIF.
*** END OF YSAV_DCR5895 ++

    ENDCASE.
  ENDLOOP.

ENDFORM.                    " F_PROCESS_RAW_DATA

*&---------------------------------------------------------------------*
*&      Form  F_CREATE_DOCUMENT
*&---------------------------------------------------------------------*
*       Process
*        · Creates batch input file in ROSAP repertory
*        · Fills data inside batch input file
*        · Creates batch input session with RFBIBL00
*        · Executes created BI session with RSBDCSUB
*----------------------------------------------------------------------*
*      -->P_GS_ACC_HEADER  text
*      -->P_GT_ACC_DOCUMENT  text
*----------------------------------------------------------------------*
FORM f_create_document  USING pus_acc_header  TYPE ty_acc_header
                              put_acc_item    TYPE tty_acc_item
                              puv_filename
                    CHANGING  pcv_groupid     TYPE apqi-groupid
                              pcv_error       TYPE boolean.

  DATA: lv_groupid        TYPE apqi-groupid.
  DATA: lv_physout        TYPE filename-fileextern.
  DATA: ls_bgr0           TYPE bgr00.
  DATA: ls_acc_item       TYPE ty_acc_item.

*** BEGIN OF YSAV_DCR5895 ++
  DATA: lv_sum            TYPE wrbtr.
  DATA: lv_doc            TYPE i.
  DATA: ls_log_item       TYPE ty_log_item.
  DATA: lv_error          TYPE boolean.
  DATA: lv_ref_increment  TYPE n LENGTH 3.

**********************************************************************
* Documents
**********************************************************************
  LOOP AT put_acc_item INTO ls_acc_item.

    AT NEW doc_number.
      CLEAR: ls_log_item.
      CLEAR: lv_groupid.
      CLEAR: lv_physout.



      "Opens batch input session file for writing
      PERFORM f_open_batch_input_file USING     pus_acc_header-bukrs
                                      CHANGING  lv_groupid
                                                lv_physout.

      "Prepares data for the batch input creation
      ls_bgr0-stype  = '0'.
      ls_bgr0-group  = lv_groupid.
      ls_bgr0-mandt  = sy-mandt.
      ls_bgr0-usnam  = sy-uname.
      ls_bgr0-xkeep  = 'X'.
      ls_bgr0-nodata = gc_nodata.
      TRANSFER ls_bgr0 TO lv_physout.

      " Log info for current subdocument
      ls_log_item-filename  = puv_filename.
      ls_log_item-subdoc    = ls_acc_item-doc_number.
      ls_log_item-groupid     = lv_groupid.
**********************************************************************
* Header
**********************************************************************
      "Initialises gs_bbkpf structure with a 'no data' char
      PERFORM f_init_struct USING 'BBKPF'     "Structure type
                                  gc_nodata.

* TY_ACC_HEADER
*    bukrs TYPE bkpf-bukrs,  "Company code
*    blart TYPE bkpf-blart,  "Document type
*    waers TYPE bkpf-waers,  "Currency
*    bldat TYPE char10,      "Document date (date de document)
*    budat TYPE char10,      "Posting date  (date comptable)
*    bktxt TYPE bkpf-bktxt,

      gs_bbkpf-stype = '1'.
      gs_bbkpf-tcode = 'FB01'.
      gs_bbkpf-blart = pus_acc_header-blart.
      gs_bbkpf-bukrs = pus_acc_header-bukrs.
      gs_bbkpf-budat = pus_acc_header-budat.
      gs_bbkpf-bldat = pus_acc_header-bldat.
      gs_bbkpf-waers = pus_acc_header-waers.
      gs_bbkpf-xblnr = pus_acc_header-xblnr.
      gs_bbkpf-bktxt = pus_acc_header-bktxt.

      "Adding increment for subdocument
      lv_ref_increment = ls_acc_item-doc_number.

      IF ls_acc_item-doc_number EQ 1.
        "Adding increment if file has more than 950 lines
        READ TABLE put_acc_item TRANSPORTING NO FIELDS
          WITH KEY doc_number = 2 BINARY SEARCH.
        IF sy-subrc EQ 0.
          CONCATENATE
            pus_acc_header-xblnr
            lv_ref_increment
            INTO gs_bbkpf-xblnr
            SEPARATED BY '_'.
        ENDIF.

      ELSEIF ls_acc_item-doc_number > 1.
        CONCATENATE
          pus_acc_header-xblnr
          lv_ref_increment
          INTO gs_bbkpf-xblnr
          SEPARATED BY '_'.
      ENDIF.

      TRANSFER gs_bbkpf TO lv_physout.

      "Checks if sum has been filled during creation of previous document
      IF lv_sum IS NOT INITIAL.
        IF lv_sum < 0.
          PERFORM f_add_subdocument_line USING lv_physout
                                               gs_bbkpf-waers
                                               lv_sum     "sum of previous subdoc
                                               '50'       "Posting key
                                               puv_filename."SGTXT using filename
        ELSE.
          PERFORM f_add_subdocument_line USING lv_physout
                                               gs_bbkpf-waers
                                               lv_sum     "sum of previous subdoc
                                               '40'       "Posting key
                                               puv_filename."SGTXT using filename

        ENDIF.

*        CLEAR lv_sum.
      ENDIF.
    ENDAT.

    PERFORM f_populate_item_data USING  lv_physout
                                        ls_acc_item
                                        pus_acc_header-waers.

    "Computes sum of subdocument
    PERFORM f_compute_sum USING     ls_acc_item-wrbtr
                                    ls_acc_item-bschl
                          CHANGING  lv_sum.

    AT END OF doc_number.
      lv_doc = ls_acc_item-doc_number + 1.

      "Check if there is another subdocument.
      READ TABLE put_acc_item TRANSPORTING NO FIELDS
        WITH KEY doc_number = lv_doc BINARY SEARCH.
      IF sy-subrc EQ 0.
        IF lv_sum < 0. "If true: add line with posting key 40
          PERFORM f_add_subdocument_line USING lv_physout
                                               gs_bbkpf-waers
                                               lv_sum     "sum of previous subdoc
                                               '40'       "Posting key
                                               puv_filename."SGTXT using filename

        ELSE. "If true: add line with posting key 50
          PERFORM f_add_subdocument_line USING lv_physout
                                               gs_bbkpf-waers
                                               lv_sum     "sum of previous subdoc
                                               '50'       "Posting key
                                               puv_filename."SGTXT using filename

        ENDIF.
      ENDIF. "sy-subrc EQ 0.

      " Closing batch input file
      CLOSE DATASET lv_physout.

      " Creates batch input session
      PERFORM f_execute_rfbibl00 USING lv_physout.

      " Processes created batch input session
      PERFORM f_execute_rsbdcsub USING lv_groupid.

      "Checks if batch input has been processed succesfully
      PERFORM f_check_groupid         USING     lv_groupid
                                      CHANGING  lv_error.

      IF lv_error EQ abap_true.
        ls_log_item-integrated = abap_false.
        pcv_error = lv_error.
      ELSE.
        ls_log_item-integrated = abap_true.
      ENDIF.

      APPEND ls_log_item TO gt_log_items.
    ENDAT.
*** END OF YSAV_DCR5895 ++

  ENDLOOP.


ENDFORM.                    " F_CREATE_DOCUMENT

*&---------------------------------------------------------------------*
*&      Form  F_AUTHORITY_CHECK
*&---------------------------------------------------------------------*
*       Checks user's authority on company code
*----------------------------------------------------------------------*
*      -->puv_bukrs  Company code
*----------------------------------------------------------------------*
FORM f_authority_check  USING    puv_bukrs
                        CHANGING pcv_authority TYPE boolean
                          .
  AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
        ID 'ACTVT' FIELD '02' "02: Change
        ID 'BUKRS' FIELD puv_bukrs.
  IF sy-subrc EQ 0.
    "Check passed
    pcv_authority = abap_true.
  ELSE.
    "Not passed
    pcv_authority = abap_false.
  ENDIF.

ENDFORM.                    " F_AUTHORITY_CHECK

*&---------------------------------------------------------------------*
*&      Form  F_OPEN_BATCH_INPUT_FILE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--pcv_groupid     Group name for batch input
*      <--PCV_PHYSOUT   Physical file for batch input
*----------------------------------------------------------------------*
FORM f_open_batch_input_file  USING    puv_company_code
                              CHANGING pcv_groupid
                                       pcv_physout.


  DATA: ls_customizing  LIKE LINE OF gt_customizing.
  DATA: lv_filepath     TYPE filename-fileintern.
  DATA: lv_filename     TYPE filename-fileintern.
  DATA: lv_groupname    TYPE apqi-groupid.
  DATA: lv_grouplike    TYPE apqi-groupid.

  DATA: lt_groupid      TYPE TABLE OF apqi-groupid.
  DATA: lv_groupid      LIKE LINE OF lt_groupid.

  DATA: lv_counter      TYPE numc3.
  DATA: lv_subrc        TYPE sy-subrc.


* Gets logical filepath
  READ TABLE gt_customizing INTO ls_customizing
    WITH KEY zdata = 'LOGICAL_F' BINARY SEARCH.
  IF sy-subrc EQ 0.
    lv_filepath = ls_customizing-zoutput1.
  ELSE.
    "Prints 'Logical file path not found'
    IF sy-batch EQ abap_true.
      MESSAGE TEXT-e04 TYPE 'E'.
    ELSE.
      MESSAGE TEXT-e04 TYPE 'S' DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.
  ENDIF.

  "Builds beginning of groupid.
  "Example: 0200_ADYEN
  CONCATENATE puv_company_code
*              '_'
              'ADYEN' INTO lv_groupname.
  "
  CONCATENATE lv_groupname '%' INTO lv_grouplike.

* Checks if a batch input using the same group name scheme
* has already been launched
  SELECT groupid
    FROM apqi INTO TABLE lt_groupid
    WHERE datatyp EQ 'BDC'
    AND   mandant EQ sy-mandt
    AND   groupid LIKE lv_grouplike
    AND   progid  EQ 'RFBIBL01'
    AND   userid  EQ sy-uname
    AND   credate EQ sy-datum.
  IF sy-subrc EQ 0.
    SORT lt_groupid DESCENDING.
    READ TABLE lt_groupid INTO lv_groupid INDEX 1.
    lv_counter = lv_groupid+9(3).
*    lv_counter = lv_groupid+10(2).
  ENDIF.
  ADD 1 TO lv_counter.

  "Builds batch-input groupid
  "Examples: 0200_ADYEN01, 0200_ADYEN02
  CONCATENATE lv_groupname lv_counter INTO pcv_groupid.
  CONDENSE pcv_groupid NO-GAPS.

* Opens file
  "Example: 0200_ADYEN01_20210501_150101
  CONCATENATE pcv_groupid '_' sy-datum '_' sy-uzeit
    INTO lv_filename.

  "Gets physical path of logical path
  PERFORM recup_fic_phis USING  lv_filepath
                                space
                                space
                                space
                                'X'
                         CHANGING pcv_physout.
  CONCATENATE pcv_physout lv_filename INTO pcv_physout.

  CONDENSE pcv_physout NO-GAPS.

* Prepares the file for the data to be passed for batch input
  PERFORM open_dataset USING  space
                              pcv_physout
                              _output
                              _text
                        CHANGING lv_subrc.
  IF lv_subrc NE 0.
    MESSAGE e001(00) WITH TEXT-e01 pcv_physout.
  ENDIF.

ENDFORM.                    " F_OPEN_BATCH_INPUT_FILE

*** BEGIN OF YSAV_DCR5895 --
**&---------------------------------------------------------------------*
**&      Form  F_POPULATE_STRUCTURES
**&---------------------------------------------------------------------*
**       text
**----------------------------------------------------------------------*
**      -->P_LV_GROUP  text
**      -->P_LV_PHYSOUT  text
**      -->P_PUS_ACC_HEADER  text
**      -->P_PUT_ACC_ITEM  text
**----------------------------------------------------------------------*
*FORM f_populate_structures  USING    puv_group
*                                     puv_physout
*                                     pus_acc_header TYPE ty_acc_header
*                                     put_acc_item   TYPE tty_acc_item.
*
*  DATA: ls_bgr0     TYPE bgr00.
*  DATA: ls_acc_item TYPE ty_acc_item.
*
**** BEGIN OF YSAV_DCR5895 ++
*  DATA: lv_sum      TYPE wrbtr.
*  DATA: lv_doc      TYPE i.
*  DATA: lv_num      TYPE c LENGTH 1.
*
*  CONSTANTS: gc_temp_account TYPE hkont VALUE '470300'.
**** END OF YSAV_DCR5895 ++
*
**Prepares data for the batch input creation
*  ls_bgr0-stype  = '0'.
*  ls_bgr0-group  = puv_group.
*  ls_bgr0-mandt  = sy-mandt.
*  ls_bgr0-usnam  = sy-uname.
*  ls_bgr0-xkeep  = 'X'.
*  ls_bgr0-nodata = gc_nodata.
*
*  TRANSFER ls_bgr0 TO puv_physout.
*
***********************************************************************
** Header
***********************************************************************
*  "Initialises gs_bbkpf structure with a 'no data' char
*  PERFORM f_init_struct USING 'BBKPF'     "Structure type
*                              gc_nodata.
*
** TY_ACC_HEADER
**    bukrs TYPE bkpf-bukrs,  "Company code
**    blart TYPE bkpf-blart,  "Document type
**    waers TYPE bkpf-waers,  "Currency
**    bldat TYPE char10,      "Document date (date de document)
**    budat TYPE char10,      "Posting date  (date comptable)
**    bktxt TYPE bkpf-bktxt,
*
*  gs_bbkpf-stype = '1'.
*  gs_bbkpf-tcode = 'FB01'.
*  gs_bbkpf-blart = pus_acc_header-blart.
*  gs_bbkpf-bukrs = pus_acc_header-bukrs.
*  gs_bbkpf-budat = pus_acc_header-budat.
*  gs_bbkpf-bldat = pus_acc_header-bldat.
*  gs_bbkpf-waers = pus_acc_header-waers.
*  gs_bbkpf-xblnr = pus_acc_header-xblnr.
*  gs_bbkpf-bktxt = pus_acc_header-bktxt.
*
**  TRANSFER gs_bbkpf TO puv_physout."YSAV_DCR5895 --
*
***********************************************************************
** Items
***********************************************************************
*  LOOP AT put_acc_item INTO ls_acc_item.
*
**** BEGIN OF YSAV_DCR5895 ++
*    AT NEW doc_number.
**      CLEAR: lv_sum.
**      lv_num = ls_acc_item-doc_number.
**      IF ls_acc_item-doc_number EQ 1.
**        READ TABLE put_acc_item TRANSPORTING NO FIELDS
**          WITH KEY doc_number = 2 BINARY SEARCH.
**        IF sy-subrc EQ 0.
**
**          CONCATENATE
**            pus_acc_header-xblnr
**            lv_num INTO gs_bbkpf-xblnr
**            SEPARATED BY '_'.
**        ENDIF.
**
**      ELSEIF ls_acc_item-doc_number > 1.
**        CONCATENATE
**                    pus_acc_header-xblnr
**                    lv_num INTO gs_bbkpf-xblnr
**                    SEPARATED BY '_'.
**      ENDIF.
*
*      TRANSFER gs_bbkpf TO puv_physout.
*
*      "Checks if sum has been filled
*      IF lv_sum IS NOT INITIAL.
*        IF lv_sum < 0.
*          PERFORM f_add_subdocument_line USING puv_physout
*                                               gs_bbkpf-waers
*                                               lv_sum     "sum of previous subdoc
*                                               '50'       "Posting key
*                                               gc_temp_account. "G/L account
*        ELSE.
*          PERFORM f_add_subdocument_line USING puv_physout
*                                               gs_bbkpf-waers
*                                               lv_sum     "sum of previous subdoc
*                                               '40'       "Posting key
*                                               gc_temp_account.  "G/L account
*
*        ENDIF.
*
*        CLEAR lv_sum.
*      ENDIF.
*    ENDAT.
**** END OF YSAV_DCR5895 ++
*
*    PERFORM f_populate_item_data USING  puv_physout
*                                        ls_acc_item
*                                        pus_acc_header-waers.
*
**** BEGIN OF YSAV_DCR5895 ++
*    "Computes sum of subdocument
*    PERFORM f_compute_sum USING     ls_acc_item-wrbtr
*                                    ls_acc_item-bschl
*                          CHANGING  lv_sum.
*
*    AT END OF doc_number.
*      lv_doc = ls_acc_item-doc_number + 1.
*
*      "Check if there is another subdocument.
*      READ TABLE put_acc_item TRANSPORTING NO FIELDS
*        WITH KEY doc_number = lv_doc BINARY SEARCH.
*      IF sy-subrc EQ 0.
*        IF lv_sum < 0. "If true: add line with posting key 40
*          PERFORM f_add_subdocument_line USING puv_physout
*                                               gs_bbkpf-waers
*                                               lv_sum     "sum of previous subdoc
*                                               '40'       "Posting key
*                                               gc_temp_account.  "G/L account
*
*        ELSE. "If true: add line with posting key 50
*          PERFORM f_add_subdocument_line USING puv_physout
*                                               gs_bbkpf-waers
*                                               lv_sum     "sum of previous subdoc
*                                               '50'       "Posting key
*                                               gc_temp_account.  "G/L account
*
*        ENDIF.
*
*      ENDIF.
*    ENDAT.
**** END OF YSAV_DCR5895 ++
*  ENDLOOP.
*
** Closing batch input file
*  CLOSE DATASET puv_physout.
*
*
*ENDFORM.                    " F_POPULATE_STRUCTURES
*** END OF YSAV_DCR5895 --

*&---------------------------------------------------------------------*
*&      Form  F_POPULATE_ITEM_DATA
*&---------------------------------------------------------------------*
*       Fills BSEG data inside batch input file
*----------------------------------------------------------------------*
*      -->puv_physout     Batch input file
*      -->pus_acc_item    Item data
*      -->puv_waers       Document currency
*----------------------------------------------------------------------*
FORM f_populate_item_data  USING    puv_physout
                                    pus_acc_item TYPE ty_acc_item
                                    puv_waers    TYPE waers.


* TY_ACC_ITEM
*    bschl TYPE bseg-bschl,  "Posting key
*    hkont TYPE bseg-hkont,  "Account
*    wrbtr TYPE char16,      "Amount in document currency
*    kostl TYPE bseg-kostl,  "Cost center
*    zuonr TYPE bseg-zuonr,  "Assignment
*    sgtxt TYPE bseg-sgtxt,  "Text

  "Initialises gs_bbseg structure with a 'no data' char
  PERFORM f_init_struct USING 'BBSEG'
                              gc_nodata.

* Batch Input Interface Record Type
  gs_bbseg-stype = '2'.

* Posting Key
  gs_bbseg-newbs = pus_acc_item-bschl.

* G/L Account or Customer Account
  IF pus_acc_item-hkont IS NOT INITIAL.
    gs_bbseg-newko = pus_acc_item-hkont.
  ENDIF.

* Amount
  WRITE pus_acc_item-wrbtr TO gs_bbseg-wrbtr CURRENCY puv_waers.

* Cost center
  IF pus_acc_item-kostl IS NOT INITIAL.
    gs_bbseg-kostl = pus_acc_item-kostl.
  ENDIF.

* Tax code
  IF pus_acc_item-mwskz IS NOT INITIAL.
    gs_bbseg-mwskz = pus_acc_item-mwskz.
  ENDIF.

* Indicator: Determine tax base?
  IF pus_acc_item-xstba IS NOT INITIAL.
    gs_bbseg-xstba = pus_acc_item-xstba.
  ENDIF.

* Assignment
  IF pus_acc_item-zuonr IS NOT INITIAL.
    gs_bbseg-zuonr = pus_acc_item-zuonr.
  ENDIF.

* Text
  IF pus_acc_item-sgtxt IS NOT INITIAL.
    gs_bbseg-sgtxt = pus_acc_item-sgtxt.
  ENDIF.

* Table name
  gs_bbseg-tbnam = 'BBSEG'.

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  TRANSFER gs_bbseg TO puv_physout.
  TRANSFER gs_bbseg                          "#EC CI_FLDEXT_OK[2610650]
   TO puv_physout.                           "#EC CI_FLDEXT_OK[2215424]
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

ENDFORM.                    " F_POPULATE_ITEM_DATA

*** BEGIN OF YSAV_DCR5895 ++
*&---------------------------------------------------------------------*
*&      Form  F_ADD_SUBDOCUMENT_LINE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_PUV_PHYSOUT  text
*      -->P_LV_SUM  text
*      -->P_1761   text
*      -->P_1762   text
*----------------------------------------------------------------------*
FORM f_add_subdocument_line  USING    puv_physout
                                      puv_waers   TYPE waers
                                      puv_sum     TYPE wrbtr
                                      puv_bschl   TYPE bschl
                                      puv_sgtxt.

  DATA: lv_wrbtr_absolute TYPE wrbtr.

  "Makes amount absolute
  IF puv_sum < 0.
    lv_wrbtr_absolute = puv_sum * -1.
  ELSE.
    lv_wrbtr_absolute = puv_sum.
  ENDIF.

* TY_ACC_ITEM
*    bschl TYPE bseg-bschl,  "Posting key
*    hkont TYPE bseg-hkont,  "Account
*    wrbtr TYPE char16,      "Amount in document currency
*    kostl TYPE bseg-kostl,  "Cost center
*    zuonr TYPE bseg-zuonr,  "Assignment
*    sgtxt TYPE bseg-sgtxt,  "Text

  "Initialises gs_bbseg structure with a 'no data' char
  PERFORM f_init_struct USING 'BBSEG'
                              gc_nodata.

* Batch Input Interface Record Type
  gs_bbseg-stype = '2'.

* Posting Key
  gs_bbseg-newbs = puv_bschl.

* G/L Account or Customer Account
  gs_bbseg-newko = gc_temp_account.

* Amount
  WRITE lv_wrbtr_absolute TO gs_bbseg-wrbtr CURRENCY puv_waers.

** Cost center
*  IF pus_acc_item-kostl IS NOT INITIAL.
*    gs_bbseg-kostl = pus_acc_item-kostl.
*  ENDIF.

** Tax code
*  IF pus_acc_item-mwskz IS NOT INITIAL.
*    gs_bbseg-mwskz = pus_acc_item-mwskz.
*  ENDIF.

** Indicator: Determine tax base?
*  IF pus_acc_item-xstba IS NOT INITIAL.
*    gs_bbseg-xstba = pus_acc_item-xstba.
*  ENDIF.

** Assignment
*  IF pus_acc_item-zuonr IS NOT INITIAL.
*    gs_bbseg-zuonr = pus_acc_item-zuonr.
*  ENDIF.
*
* Text
  IF puv_sgtxt IS NOT INITIAL.

    gs_bbseg-sgtxt = puv_sgtxt.
  ENDIF.

* Table name
  gs_bbseg-tbnam = 'BBSEG'.

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  TRANSFER gs_bbseg TO puv_physout.
  TRANSFER gs_bbseg                          "#EC CI_FLDEXT_OK[2610650]
   TO puv_physout.                           "#EC CI_FLDEXT_OK[2215424]
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

ENDFORM.                    " F_ADD_SUBDOCUMENT_LINE
*** END OF YSAV_DCR5895 ++


*&---------------------------------------------------------------------*
*&      Form  f_init_struct
*&---------------------------------------------------------------------*
*       Initializes structure with character
*----------------------------------------------------------------------*
*      -->puv_tabname Structure to be initialized
*      -->puv_nodata  Character used for initialization
*----------------------------------------------------------------------*
FORM f_init_struct  USING puv_tabname TYPE tabname
                          puv_nodata  TYPE c.

  DATA: lv_char(61) TYPE c.
  DATA : BEGIN OF lt_nametab OCCURS 120.
           INCLUDE STRUCTURE ddfield.
  DATA : END OF lt_nametab.

  FIELD-SYMBOLS: <fs_1> TYPE any.

  REFRESH lt_nametab.
* Gets field details
  CALL FUNCTION 'DD_NAMETAB_TO_DDFIELDS'
    EXPORTING
      tabname  = puv_tabname
    TABLES
      ddfields = lt_nametab.

  LOOP AT lt_nametab.
    CONCATENATE 'GS_'
                puv_tabname
                '-'
                lt_nametab-fieldname INTO lv_char.
    ASSIGN (lv_char) TO <fs_1>.
    IF <fs_1> IS ASSIGNED.
      <fs_1> = puv_nodata.
    ENDIF.

  ENDLOOP.
ENDFORM.                    " INIT_STRUCT

*&---------------------------------------------------------------------*
*&      Form  F_EXECUTE_RFBIBL00
*&---------------------------------------------------------------------*
*       Creates batch input session.
*----------------------------------------------------------------------*
*      -->puv_physout  Batch input file
*----------------------------------------------------------------------*
FORM f_execute_rfbibl00  USING puv_physout.
  SUBMIT rfbibl00
      WITH ds_name  =  puv_physout
      WITH callmode = 'B'
      WITH xlog     = 'X'
      WITH p_afle   = 'X' " (+) ABAN_EXT DEFECTXXXX DS1K900518 04.01.2023
      AND RETURN.

*Ensure that data are already in DB
  COMMIT WORK AND WAIT.
ENDFORM.                    " F_EXECUTE_RFBIBL00

*&---------------------------------------------------------------------*
*&      Form  F_EXECUTE_RSBDCSUB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_LV_GROUPID  text
*----------------------------------------------------------------------*
FORM f_execute_rsbdcsub  USING    puv_groupid.
* Populates screen parameters for RSBDCSUB
  DATA: lt_selparam TYPE STANDARD TABLE OF rsparams.
  DATA: ls_selparam LIKE LINE OF lt_selparam.

  CONSTANTS: lc_mappe     TYPE rsparams-selname VALUE 'MAPPE'.
  CONSTANTS: lc_von       TYPE rsparams-selname VALUE 'VON'.
  CONSTANTS: lc_bis       TYPE rsparams-selname VALUE 'BIS'.
  CONSTANTS: lc_z_verarb  TYPE rsparams-selname VALUE 'Z_VERARB'.
  CONSTANTS: lc_fehler    TYPE rsparams-selname VALUE 'FEHLER'.
  CONSTANTS: lc_logall    TYPE rsparams-selname VALUE 'LOGALL'.
  CONSTANTS: lc_p         TYPE rsparams-kind    VALUE 'P'.

  MOVE: lc_mappe      TO ls_selparam-selname.  "Name of directory to be launched
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: puv_groupid   TO ls_selparam-low.


  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_von        TO ls_selparam-selname.
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: sy-datum      TO ls_selparam-low.
  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_bis        TO ls_selparam-selname.
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: sy-datum      TO ls_selparam-low.
  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_z_verarb   TO ls_selparam-selname.  "Exécuter dossier neuf
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: 'X'           TO ls_selparam-low.
  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_fehler     TO ls_selparam-selname.    "Pas Exéc dossier erreur
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: space         TO ls_selparam-low.            "False
  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_logall     TO ls_selparam-selname.  "Protocole étendu ?
  MOVE: lc_p          TO ls_selparam-kind.
  MOVE: 'X'           TO ls_selparam-low.
  APPEND ls_selparam  TO lt_selparam.
  CLEAR ls_selparam.

  SUBMIT rsbdcsub
    WITH SELECTION-TABLE lt_selparam
    AND RETURN.

* Ensures that data are already in DB
  COMMIT WORK AND WAIT.

ENDFORM.                    " F_EXECUTE_RSBDCSUB

*&---------------------------------------------------------------------*
*&      Form  f_notify_error_by_email
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_notify_error_by_email USING  puv_repertory
                                    puv_filename
                              CHANGING pcv_emails_sent.
  CLASS cl_bcs DEFINITION LOAD.
  DATA: lo_send_request        TYPE REF TO cl_bcs            VALUE IS INITIAL.
  DATA: lo_document            TYPE REF TO cl_document_bcs   VALUE IS INITIAL. "document object
  DATA: lo_sender              TYPE REF TO if_sender_bcs     VALUE IS INITIAL. "sender
  DATA: lo_recipient           TYPE REF TO if_recipient_bcs  VALUE IS INITIAL. "recipient
  DATA: lv_email               TYPE adr6-smtp_addr.                            "Email input CUSTO


  DATA: lo_address_bcs  TYPE REF TO cx_address_bcs.
  DATA: lo_send_req_bcs TYPE REF TO cx_send_req_bcs .

  "Email body data
  DATA: lt_email_body   TYPE TABLE OF tline.
  DATA: ls_header       TYPE thead.
  DATA: lv_html_text    TYPE xstring.
  DATA: lt_solix        TYPE solix_tab.
  DATA: lt_htmlline     TYPE TABLE OF htmlline.
  DATA: lv_linecount    TYPE i.

  DATA: lv_short_subject TYPE so_obj_des.
  DATA: lv_message       TYPE bapi_msg.
  DATA: ls_email_address LIKE LINE OF gt_email_addresses.

  FIELD-SYMBOLS: <lfs_lines> TYPE tline.
  FIELD-SYMBOLS: <lfs_text> TYPE soli.

  "Converts fields
  CLEAR gs_email_body.
  gs_email_body-repertory = puv_repertory.
  gs_email_body-filename  = puv_filename.
  lt_email_body[] = gt_email_body[].

  "Replaces symbols inside email body table
  CALL FUNCTION 'INIT_TEXTSYMBOL'.

  CALL FUNCTION 'SET_TEXTSYMBOL'
    EXPORTING
      name    = '&filename&'
      value   = puv_filename
      replace = 'X'.

  DESCRIBE TABLE lt_email_body LINES lv_linecount.
  CALL FUNCTION 'REPLACE_TEXTSYMBOL'
    EXPORTING
      endline   = lv_linecount
      startline = 1
    TABLES
      lines     = lt_email_body.

  "Converts ITF email body into HTML
  CALL FUNCTION 'CONVERT_ITF_TO_HTML'
    EXPORTING
*     I_CODEPAGE     =
      i_header       = gs_email_body_header
*     I_PAGE         = ' '
*     I_WINDOW       = ' '
*     I_SYNTAX_CHECK = ' '
*     I_REPLACE      = 'X'
*     I_PRINT_COMMANDS         = ' '
*     I_HTML_HEADER  = 'X'
*     I_FUNCNAME     = ' '
*     I_TITLE        = ' '
*     I_BACKGROUND   = ' '
*     I_BGCOLOR      = ' '
*     I_UNESCAPE_FORMATS       =
*     I_ESCAPE_SPACES          = ' '
*     I_ENCODING     = ' '
    IMPORTING
      e_html_text    = lv_html_text
    TABLES
      t_itf_text     = lt_email_body
      t_html_text    = lt_htmlline
*     T_CONV_CHARFORMATS       =
*     T_CONV_PARFORMATS        =
    EXCEPTIONS
      syntax_check   = 1
      replace        = 2
      illegal_header = 3
      OTHERS         = 4.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  "Converts HTML to solix for CREATE_DOCUMENT
  CALL METHOD cl_bcs_convert=>xstring_to_solix
    EXPORTING
      iv_xstring = lv_html_text
    RECEIVING
      et_solix   = lt_solix.

  lo_send_request = cl_bcs=>create_persistent( ).

* Sets email subject
  CONCATENATE 'Adyen error:' puv_filename INTO lv_short_subject
    SEPARATED BY space.

* Sets body
  lo_document = cl_document_bcs=>create_document(
    i_type    = 'HTM'               "Type of document HTM, TXT etc
    i_hex     = lt_solix            "email body internal table
    i_subject = lv_short_subject ). "email subject

* Sets long subject (over 50 char.)
  REPLACE '&filename&' IN gv_email_subject WITH puv_filename.
  TRY.
      CALL METHOD lo_send_request->set_message_subject
        EXPORTING
          ip_subject = gv_email_subject.
    CATCH cx_send_req_bcs.
  ENDTRY.

  "Pass the document to send request
  lo_send_request->set_document( lo_document ).

  "Sets sender to send request
  TRY.
      lo_sender = cl_sapuser_bcs=>create( sy-uname ). "sender is the logged in user
      lo_send_request->set_sender( EXPORTING i_sender = lo_sender ).
    CATCH cx_address_bcs INTO lo_address_bcs.
  ENDTRY.


  "Sets recipient(s)
  LOOP AT gt_email_addresses INTO ls_email_address.
    lv_email = ls_email_address-zoutput1.
    lo_recipient = cl_cam_address_bcs=>create_internet_address( lv_email ). "Recipient email
    TRY.
        lo_send_request->add_recipient(
          EXPORTING
            i_recipient = lo_recipient
            i_express   = abap_true ).
      CATCH cx_send_req_bcs INTO lo_send_req_bcs.
    ENDTRY.



  ENDLOOP.

  "Sends email
  TRY.
      CALL METHOD lo_send_request->set_send_immediately
        EXPORTING
*         i_send_immediately = abap_true.
          i_send_immediately = abap_false.

      lo_send_request->send( EXPORTING i_with_error_screen = abap_true ).
      COMMIT WORK.

      IF sy-subrc EQ 0.
        "Prints 'Error with file &filename&: emails sent successfully'
*        lv_message = text-001.
*        REPLACE '&filename&' IN lv_message WITH puv_filename.
*        WRITE :/ lv_message.
*
        pcv_emails_sent = abap_true.

      ENDIF.
    CATCH cx_send_req_bcs INTO lo_send_req_bcs.
  ENDTRY.

ENDFORM.                    "f_notify_error_by_email

*&---------------------------------------------------------------------*
*&      Form  F_CHECK_GROUPID
*&---------------------------------------------------------------------*
*       Checks groupid's (batch input session name) status.
*----------------------------------------------------------------------*
*  -->  puv_groupid   GROUPID from SM35
*  <--  pcv_error
*----------------------------------------------------------------------*
FORM f_check_groupid  USING     puv_groupid
                      CHANGING  pcv_error.
  DATA: lv_status TYPE apqi-qstate.
  DATA: ls_apqi   TYPE apqi.

*** BEGIN OF YSAV_DCR5508 ++
  DATA: lv_end    TYPE boolean.

  "Loops until status Processed or
  WHILE lv_end EQ abap_false.
*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*    SELECT SINGLE qstate
*    FROM apqi INTO lv_status
*    WHERE datatyp EQ 'BDC'
*      AND   mandant EQ sy-mandt
*      AND   groupid EQ puv_groupid
*      AND   progid  EQ 'RFBIBL01'
*      AND   userid  EQ sy-uname
*      AND   credate EQ sy-datum.
    SELECT qstate
    FROM apqi INTO lv_status
    WHERE datatyp EQ 'BDC'
      AND   mandant EQ sy-mandt
      AND   groupid EQ puv_groupid
      AND   progid  EQ 'RFBIBL01'
      AND   userid  EQ sy-uname
      AND   credate EQ sy-datum
      ORDER BY PRIMARY KEY.
      EXIT.
    ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

    IF sy-subrc EQ 0.

      "QSTATE statuses
*  R - Running / In process
*  Y - Ready
*  P - Scheduled
*  S - Released
*  E - Error / Incorrect
*  A - Aborted
*  F - finished
*  Z - put_active
*  X - unknown state

      CASE lv_status.
        WHEN 'R'. "In process
          lv_end = abap_false.
        WHEN 'E'. "Error / Incorrect
          pcv_error = abap_true.
          lv_end = abap_true.
        WHEN 'F'. "Processed
          CLEAR pcv_error.
          lv_end = abap_true.
        WHEN OTHERS.
      ENDCASE.

    ELSE.
      "Batch session not created
      pcv_error = abap_true.
      lv_end = abap_true.
    ENDIF.

    "Waits 1 second before checking again
    WAIT UP TO 1 SECONDS.

  ENDWHILE.
*** END OF YSAV_DCR5508 ++

*** BEGIN OF YSAV_DCR5508 --
*  SELECT SINGLE qstate
*  FROM apqi INTO lv_status
*  WHERE datatyp EQ 'BDC'
*    AND   mandant EQ sy-mandt
*    AND   groupid EQ puv_groupid
*    AND   progid  EQ 'RFBIBL01'
*    AND   userid  EQ sy-uname
*    AND   credate EQ sy-datum.
*  IF sy-subrc EQ 0.
*
*    CASE lv_status.
*      WHEN 'E'. "Error
*        pcv_error = abap_true.
*      WHEN 'F'. "Processed
*        CLEAR pcv_error.
*      WHEN OTHERS.
*    ENDCASE.
*
*  ELSE.
*    "Batch session not created
*    pcv_error = abap_true.
*  ENDIF.
*** END OF YSAV_DCR5508 --

ENDFORM.                    " F_CHECK_GROUPID


*&---------------------------------------------------------------------*
*&      Form  F_MOVE_FILE
*&---------------------------------------------------------------------*
*       Moves file in file server.
*----------------------------------------------------------------------*
*      -->puv_repertory_in
*      -->puv_filename_in
*      -->puv_repertory_out
*      -->puv_filename_out
*----------------------------------------------------------------------*
FORM f_move_file  USING puv_repertory_in
                        puv_filename_in
                        puv_repertory_out
                        puv_filename_out
                  CHANGING pcv_file_moved TYPE boolean.

  pcv_file_moved = abap_true.

  DATA: lv_newfile      TYPE string.
  DATA: lv_oldfile      TYPE string.
  DATA: lv_newline      TYPE string.

*** BEGIN OF CHANGE ABAN_EXT 05/01/2023 DS1K900531
*  CONCATENATE puv_repertory_in
*              puv_filename_in
*              INTO lv_oldfile SEPARATED BY gc_backslash.
*
*  CONCATENATE puv_repertory_out
*              puv_filename_out
*              INTO lv_newfile SEPARATED BY gc_backslash.

  " file name logic for both windows and linux
  lv_oldfile = SWITCH #( sy-opsys WHEN 'Linux'
               THEN |{ puv_repertory_in }{ gc_slash }{ puv_filename_in }|
               ELSE |{ puv_repertory_in }{ gc_backslash }{ puv_filename_in }| ).

  lv_newfile = SWITCH #( sy-opsys WHEN 'Linux'
               THEN |{ puv_repertory_out }{ gc_slash }{ puv_filename_out }|
               ELSE |{ puv_repertory_out }{ gc_backslash }{ puv_filename_out }| ).
*** END OF CHANGE ABAN_EXT 05/01/2023 DS1K900531

  "Opens origin file
*  OPEN DATASET lv_oldfile FOR INPUT IN BINARY MODE."YSAV_DCR5508 --
  OPEN DATASET lv_oldfile FOR INPUT IN TEXT MODE ENCODING UTF-8."YSAV_DCR5508 ++
  IF sy-subrc EQ 0.
    "Opens destination file
*    OPEN DATASET lv_newfile FOR OUTPUT IN BINARY MODE."YSAV_DCR5508 --
    OPEN DATASET lv_newfile FOR OUTPUT IN TEXT MODE ENCODING UTF-8."YSAV_DCR5508 ++
    IF sy-subrc EQ 0.
      DO.
        READ DATASET lv_oldfile INTO lv_newline.
        IF sy-subrc EQ 0.
          TRANSFER lv_newline TO lv_newfile.
        ELSE.
          "End of file

*** BEGIN OF YSAV_DCR5508 --
*          IF lv_newline IS NOT INITIAL.
*            TRANSFER lv_newline TO lv_newfile.
*          ENDIF.
*** END OF YSAV_DCR5508 --

          "Exists DO loop
          EXIT.
        ENDIF.

      ENDDO.

    ENDIF.

    "Closes destination file
    CLOSE DATASET lv_newfile.
  ELSE.
    "Cannot open source file.
*    MESSAGE 'Cannot open source file' TYPE 'E'.
    pcv_file_moved = abap_false.
  ENDIF.

  "Closes origin file
  CLOSE DATASET lv_oldfile.
  "Deletes origin file
  DELETE DATASET lv_oldfile.

ENDFORM.                    " F_MOVE_FILE

*&---------------------------------------------------------------------*
*&      Form  f_show_log
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_show_log.
* Prints selection screen
  DATA: lt_tline              TYPE TABLE OF tline.
  DATA: lv_compteur(8)        TYPE c.
  DATA: lv_message            TYPE string.
  DATA: ls_file_log           TYPE ty_file_log.
  DATA: ls_log_item           TYPE ty_log_item.
  FIELD-SYMBOLS: <fs_tline>   TYPE tline.

  CONSTANTS: lc_yes           TYPE string VALUE 'YES'.
  CONSTANTS: lc_no            TYPE string VALUE 'NO'.

*** BEGIN OF YSAV_DCR5508 ++
  CONSTANTS: lc_pass          TYPE string VALUE 'PASS'.
  CONSTANTS: lc_fail          TYPE string VALUE 'FAIL'.
*** END OF YSAV_DCR5508 ++

  CLEAR: lv_compteur.
  CLEAR: lt_tline[].

  CALL FUNCTION 'PRINT_SELECTIONS'
    EXPORTING
      mode      = 'TABLE'
      rname     = sy-cprog
      rvariante = sy-slset
    TABLES
      infotab   = lt_tline.

  LOOP AT lt_tline ASSIGNING <fs_tline>.
    WRITE <fs_tline>-tdline.
  ENDLOOP.

  "Log header
  NEW-LINE.
  ULINE.

  "Log items
  LOOP AT gt_file_log INTO ls_file_log.
*** BEGIN OF YSAV_DCR5895 --
*    "Filename
*    WRITE AT 1 ls_file_log-filename.
*
**** BEGIN OF YSAV_DCR5508 ++
*    "Auth-check
*    IF ls_file_log-authcheck EQ abap_true.
*      WRITE AT 35 lc_pass.
*    ELSE.
*      WRITE AT 35 lc_fail.
*    ENDIF.
**** END OF YSAV_DCR5508 ++
*
*    "Integrated?
*    IF ls_file_log-integrated EQ abap_true.
*      WRITE AT 48 lc_yes.
*    ELSE.
*      WRITE AT 48 lc_no.
*    ENDIF.
*
*    "Error emails sent?
*    IF ls_file_log-emails_sent EQ abap_true.
*      WRITE AT 61 lc_yes.
*    ELSE.
*      WRITE AT 61 lc_no.
*    ENDIF.
*
*    "File moved?
*    IF ls_file_log-file_moved EQ abap_true.
*      WRITE AT 81 lc_yes.
*    ELSE.
*      WRITE AT 81 lc_no.
*    ENDIF.
*    NEW-LINE.
*** END OF YSAV_DCR5895 --

    "Filename
    WRITE AT 4 'File:'.
    WRITE AT 18 ls_file_log-filename.
    WRITE /.

    WRITE AT 4 'Auth-check:'. "YSAV_DCR5508 ++
    IF ls_file_log-authcheck EQ abap_true.
      WRITE AT 18 ls_file_log-authcheck.
    ENDIF.
    NEW-LINE.

    WRITE AT 4 'Integrated:'.
    IF ls_file_log-authcheck EQ abap_true.
      WRITE AT 18 ls_file_log-integrated.
    ENDIF.
    NEW-LINE.

    WRITE AT 4 'Email sent:'.
    IF ls_file_log-email_sent EQ abap_true.
      WRITE AT 18 ls_file_log-email_sent.
    ENDIF.
    NEW-LINE.

    WRITE AT 4 'File moved:'.
    IF ls_file_log-file_moved EQ abap_true.
      WRITE AT 18 ls_file_log-file_moved.
    ENDIF.

    WRITE /.

    WRITE AT 8 'Batch-input'.
    WRITE AT 22 'Integrated?'.
    NEW-LINE.
    LOOP AT gt_log_items INTO ls_log_item
      WHERE filename = ls_file_log-filename.

      WRITE AT 8 ls_log_item-groupid.
      IF ls_log_item-integrated EQ abap_true.
        WRITE AT 22 lc_yes.
      ELSE.
        WRITE AT 22 lc_no.
      ENDIF.

      NEW-LINE.

    ENDLOOP.
    NEW-LINE.
    ULINE.
  ENDLOOP.

ENDFORM.                    "f_show_log

*&---------------------------------------------------------------------*
*&      Form  f_add_timestamp
*&---------------------------------------------------------------------*
*       Adds timestamp to file name.
*----------------------------------------------------------------------*
*      <--puv_filename
*----------------------------------------------------------------------*
FORM f_add_timestamp  USING    puv_filename
                      CHANGING puv_filename_out TYPE string.

  DATA: lv_timestamp        TYPE timestampl.
  DATA: lv_timestamp_string TYPE string.

*  DATA: lv_filename_ext     TYPE string.
*  DATA: lv_filename         TYPE string.
*  DATA: lv_extension        TYPE string.

  DATA:
    lv_filename_ext TYPE dbmsgora-filename,
    lv_filename     TYPE sdbah-actid,
    lv_extension    TYPE sdbad-funct.

  lv_filename_ext = puv_filename.

  "Gets a timestamp
  GET TIME STAMP FIELD lv_timestamp.
  "Converts timestamp to string
  lv_timestamp_string = lv_timestamp.

  "Keeps only YYYYMMDDhhmmss from timestamp
  lv_timestamp_string = lv_timestamp_string(14).
  CONDENSE lv_timestamp_string.

  "splitting filename from extension
*  CALL FUNCTION 'CH_SPLIT_FILENAME'
*    EXPORTING
*      complete_filename = lv_filename_ext
**     CHECK_DOS_FORMAT  =
*    IMPORTING
**     DRIVE             =
*      extension         = lv_extension
*      name              = lv_filename
**     NAME_WITH_EXT     =
**     PATH              =
*    EXCEPTIONS
*      invalid_drive     = 1
*      invalid_path      = 2
*      OTHERS            = 3.

  CALL FUNCTION 'SPLIT_FILENAME'
    EXPORTING
      long_filename  = lv_filename_ext
    IMPORTING
      pure_filename  = lv_filename
      pure_extension = lv_extension.

  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  "Builds new complete filename
  "Ex.: ADYEN_FILE_TEST.CSV -> ADYEN_FILE_TEST_20210512133542.CSV
  CONCATENATE lv_filename
              '_'
              lv_timestamp_string
              '.'
              lv_extension INTO puv_filename_out.

ENDFORM.                    " f_add_timestamp

*** BEGIN OF YSAV_DCR5895 ++
*&---------------------------------------------------------------------*
*&      Form  F_COMPUTE_SUM
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUV_WRBTR   Amount
*      -->PUV_BSCHL   Posting key
*      <--PCV_SUM     Total amount/sum
*----------------------------------------------------------------------*
FORM f_compute_sum  USING    puv_wrbtr  TYPE char16
                             puv_bschl  TYPE bschl
                    CHANGING pcv_sum    TYPE wrbtr.

  DATA: lv_amount TYPE char16.
  DATA: ls_tbsl   TYPE ty_tbsl.

  lv_amount = puv_wrbtr.

  "Converts amount in user's format to SAP format
  CASE gv_dcpfm.
    WHEN '' OR 'Y'.
      "Comma to dot
      TRANSLATE lv_amount USING ',.'.
    WHEN 'X'.
      "dot to dot
      "Nothing to change
  ENDCASE.

  READ TABLE gt_tbsl INTO ls_tbsl
    WITH KEY bschl = puv_bschl BINARY SEARCH.
  IF sy-subrc EQ 0.
    CASE ls_tbsl-shkzg.
      WHEN 'H'. "Credit (negative)
        pcv_sum = pcv_sum + ( lv_amount * -1 ).
      WHEN 'S'. "Debit (positive)
        pcv_sum = pcv_sum + lv_amount.
    ENDCASE.

  ELSE.

  ENDIF.

ENDFORM.                    " F_COMPUTE_SUM
*** END OF YSAV_DCR5895 ++
*** BEGIN OF CHANGE APET_EXT 22/11/2022 DS1K900004
FORM f_auth_path CHANGING p_in    TYPE any
                          p_arch  TYPE any
                          p_error TYPE any.

  DATA:
    lv_path    TYPE string,
    lv_path1   TYPE string,
    lv_path2   TYPE string,
    lv_logpath TYPE filename-fileintern.

  CONSTANTS: lc_path TYPE string VALUE '*'.

  IF p_rb1 IS NOT INITIAL.

    SELECT zoutput1, zoutput2
      FROM zallca015t_01
      UP TO 1 ROWS
      INTO @DATA(ls_logpath)
      WHERE zcode = 'DEV038'
        AND zdomain = 'XX'
        AND zdata = 'PATH'
        AND zinput1 = @sy-sysid
        AND zinput2 = 'ZADYEN'
      ORDER BY PRIMARY KEY.
    ENDSELECT.

    IF sy-subrc = 0.
      lv_logpath = ls_logpath-zoutput2.
    ENDIF.

    CALL FUNCTION 'FILE_GET_NAME'
      EXPORTING
        logical_filename = lv_logpath
      IMPORTING
        file_name        = lv_path
      EXCEPTIONS
        file_not_found   = 1
        OTHERS           = 2.

    IF sy-subrc EQ 0.
      REPLACE ALL OCCURRENCES OF '???' IN lv_path WITH ls_logpath-zoutput1.
      lv_path1 = to_upper( |{ lv_path }{ lc_path }| ).

      lv_path2 = to_upper( p_in ).
      IF lv_path2 NP lv_path1.
        MESSAGE s001(zxx_dior_mess) DISPLAY LIKE 'E'.
        LEAVE LIST-PROCESSING.
      ENDIF.

      lv_path2 = to_upper( p_arch ).
      IF lv_path2 NP lv_path1.
        MESSAGE s001(zxx_dior_mess) DISPLAY LIKE 'E'.
        LEAVE LIST-PROCESSING.
      ENDIF.

      lv_path2 = to_upper( p_error ).
      IF lv_path2 NP lv_path1.
        MESSAGE s001(zxx_dior_mess) DISPLAY LIKE 'E'.
        LEAVE LIST-PROCESSING.
      ENDIF.

    ELSE.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.
  ENDIF.
ENDFORM.
*** END OF CHANGE APET_EXT 22/11/2022 DS1K900004
