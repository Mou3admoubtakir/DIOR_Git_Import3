*&---------------------------------------------------------------------*
*& Include          ZFI_1023_ANAPLAN_SALES_FRM
*&---------------------------------------------------------------------*

*COPIED from include Z_ANAP_PBI_EXTRACT_GLITEMS_F01

FORM f_server_type CHANGING p_server.

  DATA:
    lt_dynp_value_tab TYPE STANDARD TABLE OF dynpread,
    ls_dynp_value_tab TYPE dynpread.

  FREE: p_server, lt_dynp_value_tab.

  FREE: ls_dynp_value_tab.
  ls_dynp_value_tab-fieldname = 'P_PSRV'.
  APPEND ls_dynp_value_tab TO lt_dynp_value_tab.
  FREE: ls_dynp_value_tab.
  ls_dynp_value_tab-fieldname = 'P_ASRV'.
  APPEND ls_dynp_value_tab TO lt_dynp_value_tab.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      dyname               = sy-repid
      dynumb               = sy-dynnr
    TABLES
      dynpfields           = lt_dynp_value_tab
    EXCEPTIONS
      invalid_abapworkarea = 1
      invalid_dynprofield  = 2
      invalid_dynproname   = 3
      invalid_dynpronummer = 4
      invalid_request      = 5
      no_fielddescription  = 6
      invalid_parameter    = 7
      undefind_error       = 8
      OTHERS               = 9.
  IF sy-subrc <> 0.
    "Error
  ENDIF.

  READ TABLE lt_dynp_value_tab INTO ls_dynp_value_tab
                           WITH KEY fieldname = 'P_PSRV'.
  IF sy-subrc IS INITIAL AND ls_dynp_value_tab-fieldvalue IS NOT INITIAL.
    p_server = 'P'.
  ELSE.
    READ TABLE lt_dynp_value_tab INTO ls_dynp_value_tab
                             WITH KEY fieldname = 'P_ASRV'.
    IF sy-subrc IS INITIAL AND ls_dynp_value_tab-fieldvalue IS NOT INITIAL.
      p_server = 'A'.
    ENDIF.
  ENDIF.

ENDFORM.


FORM f_pc_explorer  CHANGING p_path.

  DATA:
    lv_path TYPE string.

  lv_path = p_path.

  CALL METHOD cl_gui_frontend_services=>directory_browse
    CHANGING
      selected_folder = lv_path
    EXCEPTIONS
      OTHERS          = 0.
  IF sy-subrc IS INITIAL.
    p_path = lv_path.
  ENDIF.


ENDFORM.

FORM f_rosap_explorer  CHANGING p_path.

  DATA:
    lv_directory TYPE char40,
    lv_log       TYPE filename-fileintern.

  SELECT zoutput1,
   zoutput2
   UP TO 1 ROWS
   FROM zallca015t_01
   INTO (@DATA(lv_out1), @lv_log)
   WHERE zcode = 'DEV038'
     AND zdomain = 'XX'
     AND zdata = 'PATH'
     AND zinput1 = @sy-sysid
     AND zinput2 = 'ZPB'
   ORDER BY PRIMARY KEY.
  ENDSELECT.
  IF sy-subrc IS INITIAL.
    CALL FUNCTION 'FILE_GET_NAME'
      EXPORTING
        client           = sy-mandt
        operating_system = sy-opsys
        logical_filename = lv_log
      IMPORTING
        file_name        = gv_path
      EXCEPTIONS
        file_not_found   = 1
        OTHERS           = 2.
    IF sy-subrc IS INITIAL .
      REPLACE ALL OCCURRENCES OF '???' IN gv_path WITH lv_out1.
      lv_directory = gv_path.
    ENDIF.
  ENDIF.

  CALL FUNCTION '/SAPDMC/LSM_F4_SERVER_FILE'
    EXPORTING
      directory        = lv_directory
      filemask         = ' '
    IMPORTING
      serverfile       = p_path
    EXCEPTIONS
      canceled_by_user = 1
      OTHERS           = 2.
  IF sy-subrc <> 0.
    FREE: p_path.
  ENDIF.


ENDFORM.

FORM f_check_n_update_path CHANGING cv_path TYPE string.

*  Paste input parameter to locale variable
  DATA(lv_path) = cv_path.

  SPLIT lv_path AT '\' INTO TABLE DATA(lt_temp).
  IF sy-subrc = 0.
    SPLIT lv_path AT '/' INTO TABLE lt_temp.
  ENDIF.


ENDFORM.
