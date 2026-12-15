*&---------------------------------------------------------------------*
*& Report ZFI_GL_MASS_UPL_MAPPING
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfi_gl_mass_upl_mapping.

TYPES:
  BEGIN OF gtyp_input_csv_acc,
    account      TYPE zfi_source_account,
    account_text TYPE zfi_source_account_text,
    saknr        TYPE saknr,
    category     TYPE zfi_source_account_acc_categ,
  END OF gtyp_input_csv_acc,
  BEGIN OF gtyp_input_csv_cc,
    cost_center TYPE zfi_source_cost_center,
    kostl       TYPE kostl,
  END OF gtyp_input_csv_cc,
  BEGIN OF gtyp_input_csv_cust,
    customer TYPE zfi_source_customer,
    kunnr    TYPE kunnr,
  END OF gtyp_input_csv_cust,
  BEGIN OF gtyp_input_csv_tax,
    txcode TYPE zfi_source_txcode,
    mwskz  TYPE mwskz,
  END OF gtyp_input_csv_tax.


DATA:
  gt_rawdata        TYPE truxs_t_text_data,
  gs_rawdata        LIKE LINE OF gt_rawdata,
  gt_input_csv_acc  TYPE STANDARD TABLE OF gtyp_input_csv_acc,
  gs_input_csv_acc  TYPE gtyp_input_csv_acc,
  gt_input_csv_cc   TYPE STANDARD TABLE OF gtyp_input_csv_cc,
  gs_input_csv_cc   TYPE gtyp_input_csv_cc,
  gt_input_csv_cust TYPE STANDARD TABLE OF gtyp_input_csv_cust,
  gs_input_csv_cust TYPE gtyp_input_csv_cust,
  gt_input_csv_tax  TYPE STANDARD TABLE OF gtyp_input_csv_tax,
  gs_input_csv_tax  TYPE gtyp_input_csv_tax,
  gs_map_glaccoun   TYPE zfi_map_glaccoun,
  gs_map_cosc_prc   TYPE zfi_map_cosc_prc,
  gs_map_customer   TYPE zfi_map_customer,
  gs_map_taxcode    TYPE zfi_map_taxcode,
  gv_filename       TYPE  string.


SELECTION-SCREEN: BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-t01.
  PARAMETERS: p_path TYPE zmm_fileextern OBLIGATORY.
SELECTION-SCREEN: END OF BLOCK b1.
SELECTION-SCREEN: BEGIN OF BLOCK b3 WITH FRAME TITLE TEXT-t03.
  PARAMETERS: p_acc  RADIOBUTTON GROUP rb DEFAULT 'X',
              p_cc   RADIOBUTTON GROUP rb,
              p_cust RADIOBUTTON GROUP rb,
              p_tax  RADIOBUTTON GROUP rb.
SELECTION-SCREEN: END OF BLOCK b3.
SELECTION-SCREEN: BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-t02.
  PARAMETERS: p_del AS CHECKBOX.
SELECTION-SCREEN: END OF BLOCK b2.



AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_path.
  PERFORM f_pc_explorer CHANGING p_path.



START-OF-SELECTION.
  gv_filename = p_path.
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = gv_filename
    TABLES
      data_tab                = gt_rawdata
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


END-OF-SELECTION.


  IF p_del IS NOT INITIAL.
    CASE 'X'.
      WHEN p_acc.
        DELETE FROM zfi_map_glaccoun.
      WHEN p_cc.
        DELETE FROM zfi_map_cosc_prc.
      WHEN p_cust.
        DELETE FROM zfi_map_customer.
      WHEN p_tax.
        DELETE FROM zfi_map_taxcode.
    ENDCASE.

    COMMIT WORK AND WAIT.
  ENDIF.


  IF gt_rawdata IS NOT INITIAL.
    CASE 'X'.
      WHEN p_acc.
        PERFORM f_acc.
      WHEN p_cc.
        PERFORM f_cc.
      WHEN p_cust.
        PERFORM f_cust.
      WHEN p_tax.
        PERFORM f_tax.
    ENDCASE.
  ENDIF.



FORM f_acc.

  CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
    EXPORTING
      i_field_seperator    = ';'
      i_line_header        = 'X'
      i_tab_raw_data       = gt_rawdata
    TABLES
      i_tab_converted_data = gt_input_csv_acc
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.

  IF gt_input_csv_acc IS NOT INITIAL.
    LOOP AT gt_input_csv_acc INTO gs_input_csv_acc.
      FREE: gs_map_glaccoun.
      gs_map_glaccoun-mandt = sy-mandt.
      MOVE-CORRESPONDING gs_input_csv_acc TO gs_map_glaccoun.
      UNPACK gs_map_glaccoun-saknr TO gs_map_glaccoun-saknr.
      MODIFY zfi_map_glaccoun FROM gs_map_glaccoun.
      IF sy-subrc IS NOT INITIAL.
        WRITE: / 'Error', gs_input_csv_acc.
      ELSE.
        COMMIT WORK.
        IF sy-subrc IS NOT INITIAL.
          WRITE: / 'Error', gs_input_csv_acc.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.


FORM f_cc.

  CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
    EXPORTING
      i_field_seperator    = ';'
      i_line_header        = 'X'
      i_tab_raw_data       = gt_rawdata
    TABLES
      i_tab_converted_data = gt_input_csv_cc
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.

  IF gt_input_csv_cc IS NOT INITIAL.
    LOOP AT gt_input_csv_cc INTO gs_input_csv_cc.
      FREE: gs_map_cosc_prc.
      gs_map_cosc_prc-mandt = sy-mandt.
      MOVE-CORRESPONDING gs_input_csv_cc TO gs_map_cosc_prc.
      MODIFY zfi_map_cosc_prc FROM gs_map_cosc_prc.
      IF sy-subrc IS NOT INITIAL.
        WRITE: / 'Error', gs_input_csv_cc.
      ELSE.
        COMMIT WORK.
        IF sy-subrc IS NOT INITIAL.
          WRITE: / 'Error', gs_input_csv_cc.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.



FORM f_cust.

  CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
    EXPORTING
      i_field_seperator    = ';'
      i_line_header        = 'X'
      i_tab_raw_data       = gt_rawdata
    TABLES
      i_tab_converted_data = gt_input_csv_cust
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.

  IF gt_input_csv_cust IS NOT INITIAL.
    LOOP AT gt_input_csv_cust INTO gs_input_csv_cust.
      FREE: gs_map_customer.
      gs_map_customer-mandt = sy-mandt.
      MOVE-CORRESPONDING gs_input_csv_cust TO gs_map_customer.
      MODIFY zfi_map_customer FROM gs_map_customer.
      IF sy-subrc IS NOT INITIAL.
        WRITE: / 'Error', gs_input_csv_cust.
      ELSE.
        COMMIT WORK.
        IF sy-subrc IS NOT INITIAL.
          WRITE: / 'Error', gs_input_csv_cust.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.


FORM f_tax.

  CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
    EXPORTING
      i_field_seperator    = ';'
      i_line_header        = 'X'
      i_tab_raw_data       = gt_rawdata
    TABLES
      i_tab_converted_data = gt_input_csv_tax
    EXCEPTIONS
      conversion_failed    = 1
      OTHERS               = 2.

  IF gt_input_csv_tax IS NOT INITIAL.
    LOOP AT gt_input_csv_tax INTO gs_input_csv_tax.
      FREE: gs_map_taxcode.
      gs_map_taxcode-mandt = sy-mandt.
      MOVE-CORRESPONDING gs_input_csv_tax TO gs_map_taxcode.
      MODIFY zfi_map_taxcode FROM gs_map_taxcode.
      IF sy-subrc IS NOT INITIAL.
        WRITE: / 'Error', gs_input_csv_tax.
      ELSE.
        COMMIT WORK.
        IF sy-subrc IS NOT INITIAL.
          WRITE: / 'Error', gs_input_csv_tax.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.



FORM f_pc_explorer  CHANGING p_path.
  DATA:
    lv_path TYPE localfile.

  lv_path = p_path.
  CALL FUNCTION 'F4_FILENAME'
    IMPORTING
      file_name = lv_path.
  p_path = lv_path.

ENDFORM.
