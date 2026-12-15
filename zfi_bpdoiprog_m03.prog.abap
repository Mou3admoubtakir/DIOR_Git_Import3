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
*& Include          ZFI_BPDOIPROG_M03
*&---------------------------------------------------------------------*

METHOD process_update_mode.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR ev_error.

  DATA(ls_output) = iw_output.

  ls_logs_tab-zrow = mv_tabix.

  IF ls_output-zsequence IS INITIAL.                        "when sequence is empty, throw error

    IF NOT mv_lfb1_found IS INITIAL.
      ls_logs_tab-zmessage = |{ TEXT-010 } { ls_output-zsuppcust_num } |.
    ELSEIF NOT mv_knb1_found IS INITIAL.
      ls_logs_tab-zmessage = |{ TEXT-011 } { ls_output-zsuppcust_num } |.
    ENDIF.

    "produce error message
    ls_logs_tab-zremarks = |{ TEXT-err }{ TEXT-e10 }|.
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_output-zbukrs IS INITIAL                            "when 1 field or more is empty, throw error
    OR ls_output-zsuppcust_num IS INITIAL
    OR ls_output-zsequence IS INITIAL
    OR ls_output-zvalid_from IS INITIAL
    OR ls_output-zvalid_to IS INITIAL.

    IF ls_output-zbukrs IS INITIAL.
      DATA(lv_missing_field) = c_ccode.
    ELSEIF ls_output-zsuppcust_num IS INITIAL.
      lv_missing_field = c_supcust.
    ELSEIF ls_output-zvalid_from IS INITIAL.
      lv_missing_field = c_validfr.
    ELSEIF ls_output-zvalid_to IS INITIAL.
      lv_missing_field = c_validto.
    ENDIF.

    IF NOT mv_knb1_found IS INITIAL
    AND ls_output-zintent_recd IS INITIAL.
      lv_missing_field = c_intdate.
    ENDIF.

    ls_logs_tab-zmessage = TEXT-e06.                      "produce error message
    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e18 } { lv_missing_field }|.

    APPEND ls_logs_tab
      TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

ENDMETHOD.

METHOD process_update_table.

  DATA ls_logs_tab TYPE ty_logs_tab.

  DATA(ls_output) = iw_output.

  DATA(lv_varkey) = CONV vim_enqkey(
    |{ ls_output-zsequence }| &&
    |{ ls_output-zintent_num }|
  ).

  CALL FUNCTION 'ENQUEUE_E_TABLE'
    EXPORTING
      mode_rstable   = mv_mode
      tabname        = mv_tabname
      varkey         = lv_varkey
    EXCEPTIONS
      foreign_lock   = 1
      system_failure = 2
      OTHERS         = 3.
  IF sy-subrc IS INITIAL.

    fill_other_fields(
      CHANGING
        cw_output = ls_output
    ).

    MODIFY zfi_vencust_db
      FROM ls_output.                               "#EC CI_IMUD_NESTED

    IF sy-subrc IS INITIAL.
      mv_lines_updated = mv_lines_updated + 1.

      ls_logs_tab-zrow = mv_tabix.                          "produce success message

      IF NOT mv_lfb1_found IS INITIAL.
        ls_logs_tab-zmessage = |{ TEXT-010 } { ls_output-zsuppcust_num ALPHA = OUT } |.
      ELSEIF NOT mv_knb1_found IS INITIAL.
        ls_logs_tab-zmessage = |{ TEXT-011 } { ls_output-zsuppcust_num ALPHA = OUT } |.
      ENDIF.

      ls_logs_tab-zremarks = TEXT-s02.
      APPEND ls_logs_tab
        TO gt_logs_tab.

    ENDIF.

    CALL FUNCTION 'DEQUEUE_E_TABLE'
      EXPORTING
        mode_rstable = mv_mode
        tabname      = mv_tabname
        varkey       = lv_varkey.

  ENDIF.

ENDMETHOD.

METHOD find_typo_error.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR ev_error.

  DATA(ls_output) = iw_output.

  DATA(ls_logs_details) = VALUE #(
    gt_logs_details[ zsuppcust_num = ls_output-zsuppcust_num
    zsequence = ls_output-zsequence ]
    OPTIONAL
  ).

  DATA(lv_zsuppcust_num) = |{ ls_logs_details-zsuppcust_num ALPHA = OUT }|.

  ls_logs_tab-zrow = mv_tabix.
  ls_logs_tab-zmessage = |{ mv_entry_type }{ ':' } { lv_zsuppcust_num }|.

  IF ls_logs_details-zcode EQ mv_e05.

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e07 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_logs_details-zcode EQ mv_e04.

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e04 }|.     "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_logs_details-zcode EQ mv_e12.                       "Date overlap

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e12 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_logs_details-zcode EQ mv_e13.                       "Date Valid From is Empty

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e13 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_logs_details-zcode EQ mv_e14.                       "Wrong date format

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e14 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_logs_details-zcode EQ mv_e15.                      "Date Valid To is Empty

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e15 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

ENDMETHOD.

METHOD fill_other_fields.

  DATA(ls_output) = cw_output.

  SELECT partner_guid
    FROM cvi_vend_link
    UP TO 1 ROWS
    INTO @DATA(lv_partner_guid)
      WHERE vendor EQ @ls_output-zsuppcust_num.
  ENDSELECT.
  IF sy-subrc IS INITIAL.

    DATA(lv_zintent_type) = c_vendor.

  ELSE.                                                     "for customer

    SELECT partner_guid
      FROM cvi_cust_link
      UP TO 1 ROWS
      INTO lv_partner_guid
      WHERE customer EQ ls_output-zsuppcust_num.
    ENDSELECT.
    IF sy-subrc IS INITIAL.
      CLEAR lv_zintent_type.
      lv_zintent_type = c_customer.
    ENDIF.

  ENDIF.

  IF NOT lv_partner_guid IS INITIAL.

    SELECT partner
      FROM but000
      UP TO 1 ROWS
      INTO @DATA(lv_partner)
      WHERE partner_guid EQ @lv_partner_guid
      ORDER BY PRIMARY KEY.
    ENDSELECT.
    IF sy-subrc IS INITIAL.
      cw_output-partner_number = lv_partner.
      cw_output-zintent_type = lv_zintent_type.
    ENDIF.

  ENDIF.

ENDMETHOD.

METHOD convert_date_to_internal.

  CLEAR ev_error.

  DATA(lv_file_date) = CONV string( iv_file_date ).         "check for other characters
  TRANSLATE lv_file_date TO UPPER CASE.

  IF NOT lv_file_date CO mv_num_check.
    DATA(lv_invalid_date) = abap_true.
  ENDIF.

  CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
    EXPORTING
      date_external            = iv_file_date
    IMPORTING
      date_internal            = cv_output_date
    EXCEPTIONS
      date_external_is_invalid = 1
      OTHERS                   = 2.
  IF NOT sy-subrc IS INITIAL
    OR NOT lv_invalid_date IS INITIAL
    OR strlen( iv_file_date ) LT 8.

    ev_error = abap_true.

  ENDIF.

ENDMETHOD.

METHOD check_exist_entry.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR ev_error.

  IF NOT rb_upd IS INITIAL.

    IF NOT mt_updvencust[] IS INITIAL.

      DATA(ls_upd_found) = VALUE #( mt_updvencust[
        zsuppcust_num = cw_output-zsuppcust_num
        zsequence = cw_output-zsequence ]
        OPTIONAL
      ).

      IF NOT ls_upd_found-partner_number IS INITIAL.
        cw_output-partner_number = ls_upd_found-partner_number.
      ELSE.
        ev_error = abap_true.
        DATA(lv_not_yet_exist) = abap_true.
      ENDIF.

    ELSE.
      ev_error = abap_true.
    ENDIF.

    IF NOT ev_error IS INITIAL.

      ls_logs_tab-zrow = mv_tabix.

      IF cw_output-zsuppcust_num IS INITIAL.

        ls_logs_tab-zmessage =  c_sup.
        ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-014 } |.
        APPEND ls_logs_tab TO gt_logs_tab.

        RETURN.

      ENDIF.

      IF cw_output-zsequence IS INITIAL.

        ls_logs_tab-zmessage =  c_sequence.
        ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-014 } |.
        APPEND ls_logs_tab TO gt_logs_tab.

        RETURN.

      ENDIF.

      IF NOT lv_not_yet_exist IS INITIAL.

        DATA(lv_zsuppcust_num) = |{ cw_output-zsuppcust_num ALPHA = OUT }|.

        IF NOT mv_lfb1_found IS INITIAL.
          ls_logs_tab-zmessage = |{ TEXT-010 } { lv_zsuppcust_num }|.
        ELSEIF NOT mv_knb1_found IS INITIAL.
          ls_logs_tab-zmessage = |{ TEXT-011 } { lv_zsuppcust_num } |.
        ENDIF.

        ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e19 } |."Entry does not exist in master data
        APPEND ls_logs_tab TO gt_logs_tab.

        RETURN.

      ENDIF.

    ENDIF.

  ENDIF.

ENDMETHOD.
