*&---------------------------------------------------------------------*
*& Include          ZFI_CLEARING_AR_AUTO_F01
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& Form f_get_data
*&---------------------------------------------------------------------*
FORM f_get_data.

  DATA:
*Begin of insertion - HCOL_EXT - ACCT-753
*NOTE: 'gtyp_regup_x' type includes a range of XBLNR for performance reason
*so header line is required to achieve this..
    gt_regup_tmp        TYPE STANDARD TABLE OF gtyp_regup_x WITH HEADER LINE,
    lr_gjahr            TYPE RANGE OF gjahr,
*End of insertion - HCOL_EXT - ACCT-753
    lr_xblnr            TYPE RANGE OF xblnr1,
    ls_xblnr            LIKE LINE OF lr_xblnr,
    lt_vblnr            TYPE STANDARD TABLE OF vblnr,
    ls_vblnr            TYPE vblnr,
    lt_zclearing_ar_exe TYPE STANDARD TABLE OF zclearing_ar_exe,
    ls_zclearing_ar_exe TYPE zclearing_ar_exe,
    lv_tabix            TYPE sytabix,
    lv_tabix_bkpf_bseg  TYPE sytabix,
    lv_char9            TYPE char9,
    lv_count            TYPE i,
    lv_current          TYPE i.


  FREE:
    gt_regup, gt_bkpf_bseg, lr_xblnr, ls_xblnr.


  cl_progress_indicator=>progress_indicate(
    i_text               = |Getting Payments...|
    i_output_immediately = abap_true ).

  SELECT *
    FROM regup
    INTO CORRESPONDING FIELDS OF TABLE gt_regup
   WHERE laufd IN s_laufd
     AND blart IN s_blart
     AND zbukr IN s_zbukr
     AND lifnr IN s_lifnr
     AND bukrs IN s_bukrs
     AND vbund IN s_vbund
     AND xblnr <> ' '
     AND xvorl =  ' '.


  IF gt_regup IS NOT INITIAL.

    ls_xblnr-sign = 'I'.
    ls_xblnr-option = 'CP'.
    LOOP AT gt_regup INTO gs_regup.
*      IF strlen( gs_regup-xblnr ) <= 9.
*        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
*          EXPORTING
*            input  = gs_regup-xblnr
*          IMPORTING
*            output = lv_char9.
*        ls_xblnr-low = '*' && lv_char9 && '*'.
*      ELSE.
*        ls_xblnr-low = '*' && gs_regup-xblnr && '*'.
*      ENDIF.
*      APPEND ls_xblnr TO lr_xblnr.
*Begin of insertion - HCOL_EXT - ACT-753
      ls_xblnr-sign = 'I'.
      ls_xblnr-option = 'CP'.
      IF strlen( gs_regup-xblnr ) <= 9.
        CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
          EXPORTING
            input  = gs_regup-xblnr
          IMPORTING
            output = lv_char9.
        ls_xblnr-low = '*' && lv_char9 && '*'.
      ELSEIF strlen( gs_regup-xblnr ) < 15.
        ls_xblnr-low = '*' && gs_regup-xblnr && '*'.
      ELSEIF strlen( gs_regup-xblnr ) = 15.
        IF gs_regup-xblnr(1) CO '0123456789'.
          ls_xblnr-low = '*' && gs_regup-xblnr.
        ELSE.
          ls_xblnr-low = gs_regup-xblnr && '*'.
        ENDIF.
      ELSE.
        ls_xblnr-option = 'EQ'.
        ls_xblnr-low = gs_regup-xblnr.
      ENDIF.

      APPEND INITIAL LINE TO gt_regup_tmp ASSIGNING FIELD-SYMBOL(<fs_regup_tmp>).
      MOVE-CORRESPONDING gs_regup TO <fs_regup_tmp>.
      APPEND ls_xblnr TO <fs_regup_tmp>-lr_xblnr.

      APPEND INITIAL LINE TO lr_gjahr ASSIGNING FIELD-SYMBOL(<fs_gjahr>).
      <fs_gjahr>-sign = 'I'.
      <fs_gjahr>-option = 'EQ'.
      <fs_gjahr>-low = gs_regup-gjahr.
*End of insertion - HCOL_EXT - ACT-753
    ENDLOOP.
*    SORT lr_xblnr BY sign option low.                 "-HCOL_EXT - ACT-753

*Begin of insertion - HCOL_EXT
    SORT lr_gjahr BY low.
    DELETE ADJACENT DUPLICATES FROM lr_gjahr COMPARING low.

    DATA(lr_gjahr_tmp) = lr_gjahr.
    LOOP AT lr_gjahr INTO DATA(ls_gjahr).

      "Fiscal Year - 1
      ls_gjahr-low = ls_gjahr-low - 1.
      APPEND ls_gjahr TO lr_gjahr_tmp.
      "Fiscal Year - 2
      ls_gjahr-low = ls_gjahr-low - 1.
      APPEND ls_gjahr TO lr_gjahr_tmp.
    ENDLOOP.
    IF sy-subrc = 0.
      lr_gjahr = lr_gjahr_tmp.
    ENDIF.
    SORT lr_gjahr BY low.
    DELETE ADJACENT DUPLICATES FROM lr_gjahr COMPARING low.
*End of insertion - HCOL_EXT

*Begin of replacement - HCOL_EXT - ACT-753
*    SELECT a~bukrs a~belnr a~gjahr a~blart a~budat a~xblnr b~buzei b~wrbtr b~kunnr b~shkzg
*      INTO CORRESPONDING FIELDS OF TABLE gt_bkpf_bseg
*      FROM bkpf AS a
*      JOIN bseg AS b
*        ON b~bukrs = a~bukrs
*       AND b~belnr = a~belnr
*       FOR ALL ENTRIES IN gt_regup
*     WHERE a~bukrs = '0200'
*       AND b~wrbtr = gt_regup-wrbtr
*       AND b~kunnr <> ' '
*       AND a~xblnr <> ' '.

    SELECT a~bukrs a~belnr a~gjahr a~blart a~budat a~xblnr b~buzei b~wrbtr
      b~kunnr b~shkzg
      INTO CORRESPONDING FIELDS OF TABLE gt_bkpf_bseg
      FROM bkpf AS a
      JOIN bseg AS b
        ON b~bukrs = a~bukrs
       AND b~belnr = a~belnr
       FOR ALL ENTRIES IN gt_regup_tmp
     WHERE a~bukrs = '0200'
       AND a~gjahr IN lr_gjahr
       AND a~xblnr IN gt_regup_tmp-lr_xblnr
       AND b~wrbtr = gt_regup_tmp-wrbtr
       AND b~kunnr <> ' '.
*End of replacement - HCOL_EXT - ACT-753
  ENDIF.

*  LOOP AT gt_bkpf_bseg INTO gs_bkpf_bseg.
*    IF NOT gs_bkpf_bseg-xblnr CO ' 0123456789'.
*      DELETE gt_bkpf_bseg INDEX sy-tabix.
*    ENDIF.
*  ENDLOOP.

**Begin of deletion - HCOL_EXT - ACT-753
*  SORT gt_bkpf_bseg BY xblnr.
*  gt_bkpf_bseg2 = gt_bkpf_bseg.
*  DELETE gt_bkpf_bseg2 WHERE xblnr NOT IN lr_xblnr.
*  gt_bkpf_bseg = gt_bkpf_bseg2.
**End of deletion - HCOL_EXT - ACT-753

*  free: gt_bkpf_bseg.
*  gt_bkpf_bseg = VALUE gtyp_bkpf_bseg_tt( FOR docline IN gt_bkpf_bseg2
*                                WHERE ( xblnr IN lr_xblnr )
*                                   ( docline )
*                                 ).
*Begin of insertion - HCOL_EXT
  DATA(lt_bkpf_bseg) = gt_bkpf_bseg.
  SORT lt_bkpf_bseg BY bukrs belnr gjahr.
  DELETE ADJACENT DUPLICATES FROM lt_bkpf_bseg COMPARING bukrs belnr gjahr.
*End of insertion - HCOL_EXT

  cl_progress_indicator=>progress_indicate(
    i_text               = |Processing...|
    i_output_immediately = abap_true ).

*Begin of replacement - HCOL_EXT
*  IF gt_bkpf_bseg IS NOT INITIAL.
*    SELECT bukrs belnr gjahr kunnr
*      INTO CORRESPONDING FIELDS OF TABLE gt_bseg_kunnr
*      FROM bseg
*       FOR ALL ENTRIES IN gt_bkpf_bseg
*     WHERE bukrs = gt_bkpf_bseg-bukrs
*       AND belnr = gt_bkpf_bseg-belnr
*       AND gjahr = gt_bkpf_bseg-gjahr
*       AND koart = 'D'.
*  ENDIF.
  IF lt_bkpf_bseg IS NOT INITIAL.
    SELECT bukrs belnr gjahr kunnr
      INTO CORRESPONDING FIELDS OF TABLE gt_bseg_kunnr
      FROM bseg
       FOR ALL ENTRIES IN lt_bkpf_bseg
     WHERE bukrs = lt_bkpf_bseg-bukrs
       AND belnr = lt_bkpf_bseg-belnr
       AND gjahr = lt_bkpf_bseg-gjahr
       AND koart = 'D'.
  ENDIF.
*End of replacement - HCOL_EXT

  FREE: lt_vblnr,lt_zclearing_ar_exe.
  lt_vblnr = VALUE #( FOR ls_line1 IN gt_regup ( ls_line1-vblnr ) ).
  SORT lt_vblnr.
  DELETE ADJACENT DUPLICATES FROM lt_vblnr.

  SELECT vblnr
    FROM zclearing_ar_exe
    INTO CORRESPONDING FIELDS OF TABLE lt_zclearing_ar_exe
     FOR ALL ENTRIES IN lt_vblnr
   WHERE vblnr = lt_vblnr-table_line.

  LOOP AT lt_zclearing_ar_exe INTO ls_zclearing_ar_exe.
    DELETE gt_regup WHERE vblnr = ls_zclearing_ar_exe-vblnr.
  ENDLOOP.

  lv_count = 0. lv_current = 0.
  DESCRIBE TABLE gt_regup LINES lv_count.

*  LOOP AT gt_regup INTO gs_regup.                  "-HCOL_EXT - ACCT-753
  LOOP AT gt_regup_tmp ASSIGNING <fs_regup_tmp>.    "+HCOL_EXT - ACCT-753
    MOVE-CORRESPONDING <fs_regup_tmp> TO gs_regup.  "+HCOL_EXT - ACCT-753
    lv_tabix = sy-tabix.

    lv_current = lv_current + 1.
    IF lv_count > 100.
      cl_progress_indicator=>progress_indicate(
        i_text               = |Matching: { lv_current }/{ lv_count }|
        i_output_immediately = abap_true ).
    ENDIF.

*    LOOP AT gt_bkpf_bseg INTO gs_bkpf_bseg.                                        "-HCOL_EXT - ACCT-753
    LOOP AT gt_bkpf_bseg INTO gs_bkpf_bseg WHERE xblnr IN <fs_regup_tmp>-lr_xblnr   "+HCOL_EXT - ACCT-753
                                             AND gjahr IN lr_gjahr                  "+HCOL_EXT - ACCT-753
                                             AND wrbtr = gs_regup-wrbtr.            "+HCOL_EXT - ACCT-753
      lv_tabix_bkpf_bseg = sy-tabix.
      IF gs_bkpf_bseg-xblnr CS gs_regup-xblnr
*                            AND gs_bkpf_bseg-gjahr = gs_regup-gjahr                "-HCOL_EXT - ACT-753
                            AND gs_bkpf_bseg-gjahr IN lr_gjahr                      "+HCOL_EXT - ACT-753
                            AND gs_bkpf_bseg-wrbtr = gs_regup-wrbtr.
        MOVE:
          gs_bkpf_bseg-bukrs TO gs_regup-bukrs_cdc,
          gs_bkpf_bseg-belnr TO gs_regup-belnr_cdc,
          gs_bkpf_bseg-gjahr TO gs_regup-gjahr_cdc,
          gs_bkpf_bseg-blart TO gs_regup-blart_cdc,
          gs_bkpf_bseg-budat TO gs_regup-budat_cdc,
          gs_bkpf_bseg-buzei TO gs_regup-buzei_cdc,
          gs_bkpf_bseg-xblnr TO gs_regup-xblnr_cdc,
          gs_bkpf_bseg-wrbtr TO gs_regup-wrbtr_cdc.
        IF gs_regup-shkzg = 'S'.
          gs_regup-wrbtr = gs_regup-wrbtr * -1.
          gs_regup-wrbtr_cdc = gs_regup-wrbtr_cdc * -1.
        ENDIF.
        MODIFY gt_regup FROM gs_regup INDEX lv_tabix.
        DELETE gt_bkpf_bseg INDEX lv_tabix_bkpf_bseg.
        EXIT.
      ENDIF.
    ENDLOOP.
    READ TABLE gt_bseg_kunnr INTO gs_bseg_kunnr
                   WITH TABLE KEY bukrs = gs_regup-bukrs_cdc
                                  belnr = gs_regup-belnr_cdc
                                  gjahr = gs_regup-gjahr_cdc.
    IF sy-subrc IS INITIAL.
      MOVE: gs_bseg_kunnr-kunnr TO gs_regup-kunnr_cdc.
      MODIFY gt_regup FROM gs_regup INDEX lv_tabix.
    ENDIF.
  ENDLOOP.

*  DELETE gt_regup WHERE belnr_dm IS INITIAL.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_clearing
*&---------------------------------------------------------------------*
FORM f_clearing.

  DATA:
    lo_selections TYPE REF TO cl_salv_selections,
    lt_rows       TYPE salv_t_row,
    ls_rows       TYPE int4,
    lv_question   TYPE char60,
    lv_answer     TYPE char01.

  go_alv->get_metadata( ).
  lt_rows = go_alv->get_selections( )->get_selected_rows( ).

  FREE: gv_exit.
  IF lt_rows IS INITIAL.
    MESSAGE 'Invalid selection'(t10) TYPE 'S' DISPLAY LIKE 'E'.
    gv_exit = abap_true.
  ELSE.
    READ TABLE lt_rows INTO ls_rows INDEX 1.
    READ TABLE gt_regup INTO gs_regup INDEX ls_rows.
    WRITE gs_regup-vblnr TO lv_question LEFT-JUSTIFIED.
    CONCATENATE 'Proceed with Clearing for Payment'(t11) lv_question
            INTO lv_question SEPARATED BY space.
    CONCATENATE lv_question '?' INTO lv_question SEPARATED BY space.
    CALL FUNCTION 'POPUP_TO_CONFIRM'
      EXPORTING
        titlebar              = 'Confirmation'(t12)
        text_question         = lv_question
        default_button        = '2'
        display_cancel_button = ' '
      IMPORTING
        answer                = lv_answer
      EXCEPTIONS
        text_not_found        = 1
        OTHERS                = 2.
    IF sy-subrc <> 0.
      FREE: lv_answer.
    ENDIF.

    IF lv_answer = '1'.
      PERFORM f_updt_assignment USING gs_regup-vblnr.
      IF gt_log IS INITIAL.
        PERFORM f_exec_f_51 USING gs_regup.
      ENDIF.
      IF gt_log IS INITIAL.
        PERFORM f_updt_exec_table USING gs_regup.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_clearing_background
*&---------------------------------------------------------------------*
FORM f_clearing_background.

  DATA:
    lt_vblnr TYPE STANDARD TABLE OF vblnr,
    ls_vblnr TYPE vblnr.

  FREE: lt_vblnr.
  LOOP AT gt_regup INTO gs_regup.
    ls_vblnr = gs_regup-vblnr.
  ENDLOOP.
  SORT lt_vblnr.
  DELETE ADJACENT DUPLICATES FROM lt_vblnr.

  LOOP AT lt_vblnr INTO ls_vblnr.

    READ TABLE gt_regup INTO gs_regup WITH KEY vblnr = ls_vblnr.

    PERFORM f_updt_assignment USING gs_regup-vblnr.
    IF gt_log IS INITIAL.
      PERFORM f_exec_f_51 USING gs_regup.
    ENDIF.
    IF gt_log IS INITIAL.
      PERFORM f_updt_exec_table USING gs_regup.
    ENDIF.

    IF gt_log IS NOT INITIAL.
      LOOP AT gt_log INTO gs_log.
        WRITE: / gs_log.
      ENDLOOP.
    ELSE.
      MESSAGE 'Clearing executed'(t14) TYPE 'I'.
    ENDIF.

  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_updt_assignment
*&---------------------------------------------------------------------*
FORM f_updt_assignment USING p_vblnr.

  TYPES:
    BEGIN OF ltyp_countries,
      bukrs TYPE bukrs,
      landx TYPE landx,
    END OF ltyp_countries.

  DATA:
    lt_countries     TYPE SORTED TABLE OF ltyp_countries WITH UNIQUE KEY bukrs,
    ls_countries     TYPE ltyp_countries,
    lt_accchg        TYPE STANDARD TABLE OF accchg,
    ls_accchg	       TYPE accchg,
    ls_zallca015t_01 TYPE zallca015t_01,
    lv_zinput1       TYPE zallca015e_input1,
    lv_count         TYPE i,
    lv_current       TYPE i.


  IF gv_exit IS NOT INITIAL.
    EXIT.
  ENDIF.

  SELECT a~bukrs b~landx
    INTO TABLE lt_countries
    FROM t001 AS a
    JOIN t005t AS b
      ON b~land1 = a~land1
   WHERE b~spras = 'E'.


  FREE: gt_log.


  lv_count = 0. lv_current = 0.
  LOOP AT gt_regup INTO gs_regup WHERE vblnr = p_vblnr.
    lv_count = lv_count + 1.
  ENDLOOP.


  LOOP AT gt_regup INTO gs_regup WHERE vblnr = p_vblnr.

    IF gs_regup-belnr_cdc IS INITIAL.
      CONTINUE.
    ENDIF.

    lv_current = lv_current + 1.

    IF lv_count > 100 AND ( lv_current MOD 100 = 0 ).
      cl_progress_indicator=>progress_indicate(
        i_text               = |Updating: { lv_current }/{ lv_count }|
        i_output_immediately = abap_true ).
    ENDIF.

    IF gv_newval IS INITIAL.
      lv_zinput1 = gs_regup-bukrs.
      SELECT SINGLE *
        INTO ls_zallca015t_01
        FROM zallca015t_01
       WHERE zcode   = lc_zcode
         AND zdomain = lc_zdomain
         AND zdata   = lc_zdata
         AND zinput1 = lv_zinput1.
    ENDIF.

    READ TABLE lt_countries INTO ls_countries WITH TABLE KEY bukrs = gs_regup-bukrs.
    FREE: lt_accchg, ls_accchg.
    ls_accchg-fdname = 'ZUONR'.
*    gv_newval = 'CD|' && ls_countries-landx && '|' && sy-datum+6(2) && '/' && sy-datum+4(2).
    gv_newval = ls_zallca015t_01-zoutput3 && '|' && 'VRT' && '|' && sy-datum+6(2) && '/' && sy-datum+4(2).

    TRANSLATE gv_newval USING '| '.
    TRANSLATE gv_newval TO UPPER CASE.
    ls_accchg-newval = gv_newval.
    APPEND ls_accchg TO lt_accchg.

    CALL FUNCTION 'FI_DOCUMENT_CHANGE'
      EXPORTING
        i_buzei              = gs_regup-buzei_cdc
        i_bukrs              = gs_regup-bukrs_cdc
        i_belnr              = gs_regup-belnr_cdc
        i_gjahr              = gs_regup-gjahr_cdc
      TABLES
        t_accchg             = lt_accchg
      EXCEPTIONS
        no_reference         = 1
        no_document          = 2
        many_documents       = 3
        wrong_input          = 4
        overwrite_creditcard = 5
        OTHERS               = 6.
    IF sy-subrc <> 0.
      FREE: gs_log.
      gs_log = 'Error updating'(t13) && '|' && gs_regup-bukrs_cdc && '|' && gs_regup-gjahr_cdc && '|'.
      gs_log = gs_log && gs_regup-belnr_cdc && '|' && gs_regup-buzei_cdc.
      TRANSLATE gs_log USING '| '.
      APPEND gs_log TO gt_log.
    ELSE.
      COMMIT WORK.
    ENDIF.

  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_exec_f_51
*&---------------------------------------------------------------------*
FORM f_exec_f_51 USING ps_regup TYPE gtyp_regup.

  CONSTANTS:
    lc_auglv   TYPE auglv VALUE 'EINGZAHL',
    lc_tcode   TYPE sytcode VALUE 'FB05',
    lc_sgfunct TYPE sgfunct_pi VALUE 'C'.

  DATA:
    lv_allgazmd TYPE allgazmd,
    lv_simu     TYPE char1.


  IF sy-batch IS NOT INITIAL.
    lv_allgazmd = 'N'.
  ELSE.
    lv_allgazmd = 'E'.
  ENDIF.

  lv_simu  = abap_false.

  CALL FUNCTION 'Z_POSTING_INTERF_START_AR'
    EXPORTING
      i_client           = sy-mandt
      i_function         = 'C'
      i_mode             = lv_allgazmd
      i_user             = sy-uname
    EXCEPTIONS
      client_incorrect   = 1
      function_invalid   = 2
      group_name_missing = 3
      mode_invalid       = 4
      update_invalid     = 5
      OTHERS             = 6.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  FREE: gt_blntab, gt_ftclear, gt_ftpost, gt_fttax, gv_newko, gv_wrbtr, gv_mult_kunnr.

  PERFORM: f_prepare_ftpost USING ps_regup.

  PERFORM: f_prepare_ftclear USING ps_regup-vblnr.

  IF gv_newko IS INITIAL OR gv_wrbtr IS INITIAL.
    CALL FUNCTION 'Z_POSTING_INTERF_CLEARING_AR'
      EXPORTING
        i_auglv                    = lc_auglv
        i_tcode                    = lc_tcode
        i_sgfunct                  = lc_sgfunct
        i_xsimu                    = lv_simu
        i_xdisplay                 = p_all
        i_mult_kunnr               = gv_mult_kunnr
      TABLES
        t_blntab                   = gt_blntab
        t_ftclear                  = gt_ftclear
        t_ftpost                   = gt_ftpost
        t_fttax                    = gt_fttax
      EXCEPTIONS
        clearing_procedure_invalid = 1
        clearing_procedure_missing = 2
        table_t041a_empty          = 3
        transaction_code_invalid   = 4
        amount_format_error        = 5
        too_many_line_items        = 6
        company_code_invalid       = 7
        screen_not_found           = 8
        no_authorization           = 9
        OTHERS                     = 10.
  ELSE.
    CALL FUNCTION 'Z_POSTING_INTERF_CLEARING_AR'
      EXPORTING
        i_auglv                    = lc_auglv
        i_tcode                    = lc_tcode
        i_sgfunct                  = lc_sgfunct
        i_xsimu                    = lv_simu
        i_xdisplay                 = p_all
        i_newko                    = gv_newko
        i_wrbtr                    = gv_wrbtr
        i_mult_kunnr               = gv_mult_kunnr
      TABLES
        t_blntab                   = gt_blntab
        t_ftclear                  = gt_ftclear
        t_ftpost                   = gt_ftpost
        t_fttax                    = gt_fttax
      EXCEPTIONS
        clearing_procedure_invalid = 1
        clearing_procedure_missing = 2
        table_t041a_empty          = 3
        transaction_code_invalid   = 4
        amount_format_error        = 5
        too_many_line_items        = 6
        company_code_invalid       = 7
        screen_not_found           = 8
        no_authorization           = 9
        OTHERS                     = 10.
  ENDIF.

  IF sy-subrc <> 0 OR gt_blntab IS INITIAL.
    FREE: gs_log.
    gs_log = 'Error exeuting F-51'(t15).
    APPEND gs_log TO gt_log.
  ELSE.
    COMMIT WORK AND WAIT.
    READ TABLE gt_blntab INTO gs_blntab INDEX 1.
    gs_log = 'Cearing document:|'(t16) && gs_blntab-bukrs && '|' && gs_blntab-belnr && '|' && gs_blntab-gjahr.
    TRANSLATE gs_log USING '| '.
    APPEND gs_log TO gt_log.
  ENDIF.

  CALL FUNCTION 'Z_POSTING_INTERF_END_AR'
    EXPORTING
      i_bdcimmed              = 'X'
    EXCEPTIONS
      session_not_processable = 1
      OTHERS                  = 2.

ENDFORM.


FORM f_prepare_ftpost USING ps_regup TYPE gtyp_regup.

  CONSTANTS:
    lc_header   TYPE c VALUE 'K', "Header
    lc_item     TYPE c VALUE 'P', "Item
    lc_doctype  TYPE blart VALUE 'DZ',
    lc_compcode TYPE bukrs VALUE '0200',
    lc_count    TYPE i VALUE '001'.

**Begin of insertion - HCOL_EXT - ACCT-753 -  DS1K905450
*  CONSTANTS:
*    lc_compcode_macau TYPE bukrs VALUE 'OC36',
*    lc_hkd_curr TYPE waers VALUE 'HKD'.
**End of insertion - HCOL_EXT - ACCT-753 - DS1K905450

  DATA:
    ls_zallca015t_01 TYPE zallca015t_01,
    lv_zinput1       TYPE zallca015e_input1,
    lv_date_c        TYPE char10,
    lv_currency      TYPE waers,
    lv_sum           TYPE wrbtr,
    lv_bapicurr      TYPE bapicurr_d.


  CALL FUNCTION 'CONVERT_DATE_TO_EXTERNAL'
    EXPORTING
      date_internal            = sy-datum
    IMPORTING
      date_external            = lv_date_c
    EXCEPTIONS
      date_internal_is_invalid = 1
      OTHERS                   = 2.
  IF sy-subrc <> 0.
    FREE: lv_date_c.
  ENDIF.


  READ TABLE gt_regup INTO gs_regup INDEX 1.
  lv_currency = gs_regup-waers.
*Begin of insertion - HCOL_EXT - ACCT-753 -  DS1K905450
* Force currency to 'HKD  Hong Kong Dollar' (HKD) in case
* company code is 'Christian Dior Macau' (OC36)
*  IF gs_regup-bukrs = lc_compcode_macau.
*    lv_currency = lc_hkd_curr.
*  ENDIF.
*End of insertion - HCOL_EXT - ACCT-753 - DS1K905450
*Begin of insertion - HCOL_EXT - STF-1095 - DS1K910175
  "Update currency depending on the company code in some cases
  PERFORM f_check_n_update_currency USING gs_regup-bukrs
                                    CHANGING lv_currency.
*End of insertion - HCOL_EXT - STF-1095 - DS1K910175
  lv_zinput1 = gs_regup-bukrs.
  SELECT SINGLE *
    INTO ls_zallca015t_01
    FROM zallca015t_01
   WHERE zcode   = lc_zcode
     AND zdomain = lc_zdomain
     AND zdata   = lc_zdata
     AND zinput1 = lv_zinput1.

  IF gs_regup-bukrs = '3U03'.
    gv_newko = ls_zallca015t_01-zoutput2.
    gv_wrbtr = 6.
  ENDIF.

  FREE: lv_sum.
  LOOP AT gt_regup INTO gs_regup WHERE vblnr = ps_regup-vblnr.
    lv_sum = lv_sum + gs_regup-wrbtr.
  ENDLOOP.
  lv_sum = lv_sum - gv_wrbtr.

  CALL FUNCTION 'BAPI_CURRENCY_CONV_TO_EXTERNAL'
    EXPORTING
      currency        = lv_currency
      amount_internal = lv_sum
    IMPORTING
      amount_external = lv_bapicurr.


  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-BLDAT'.
  gs_ftpost-fval  = lv_date_c.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-BUDAT'.
  gs_ftpost-fval  = lv_date_c.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-BLART'.
  gs_ftpost-fval  = lc_doctype.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-BUKRS'.
  gs_ftpost-fval  = lc_compcode.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-WAERS'.
  gs_ftpost-fval  = lv_currency.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-XBLNR'.
  gs_ftpost-fval  = gv_newval.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_header.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BKPF-BKTXT'.
  gs_ftpost-fval  = gv_newval.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.


* Item Data
  gs_ftpost-stype = lc_item.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'RF05A-NEWKO'.
  gs_ftpost-fval  = ls_zallca015t_01-zoutput1.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_item.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'RF05A-NEWBS'.
  gs_ftpost-fval  = '40'.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_item.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BSEG-WRBTR'.
  WRITE lv_bapicurr TO gs_ftpost-fval LEFT-JUSTIFIED.
  SHIFT gs_ftpost-fval LEFT DELETING LEADING space.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

  gs_ftpost-stype = lc_item.
  gs_ftpost-count = lc_count.
  gs_ftpost-fnam  = 'BSEG-VALUT'.
  gs_ftpost-fval  = lv_date_c.
  APPEND gs_ftpost TO gt_ftpost.
  CLEAR gs_ftpost.

*  gs_ftpost-stype = lc_item.
*  gs_ftpost-count = lc_count.
*  gs_ftpost-fnam  = 'BSEG-ZFBDT'.
*  gs_ftpost-fval  = lv_date_c.
*  APPEND gs_ftpost TO gt_ftpost.
*  CLEAR gs_ftpost.

ENDFORM.



FORM f_prepare_ftclear USING p_vblnr.


  CONSTANTS:
    lc_agkoa TYPE koart VALUE 'D', "Customers
    lc_selfd TYPE fld30_f05a VALUE 'BELNR'.

  DATA:
    lt_regup TYPE STANDARD TABLE OF gtyp_regup,
    lt_kunnr TYPE STANDARD TABLE OF kunnr,
    lv_lines TYPE i.


  lt_regup = gt_regup.
  DELETE lt_regup WHERE vblnr <> p_vblnr.

  SELECT kunnr
    INTO TABLE lt_kunnr
    FROM bseg
    FOR ALL ENTRIES IN lt_regup
   WHERE bukrs = lt_regup-bukrs_cdc
     AND belnr = lt_regup-belnr_cdc
     AND gjahr = lt_regup-gjahr_cdc
     AND buzei = lt_regup-buzei_cdc.

  SORT lt_kunnr.
  DELETE ADJACENT DUPLICATES FROM lt_kunnr.
  DESCRIBE TABLE lt_kunnr LINES lv_lines.

  IF lv_lines > 1.
    gv_mult_kunnr = abap_true.
  ENDIF.



  LOOP AT gt_regup INTO gs_regup WHERE vblnr = p_vblnr.

    FREE: gs_ftclear.
    gs_ftclear-agkoa = lc_agkoa.
    gs_ftclear-agkon = gs_regup-kunnr_cdc.
    gs_ftclear-agbuk = gs_regup-bukrs_cdc.
    gs_ftclear-xnops = abap_true.
    gs_ftclear-selfd = lc_selfd.
    CONCATENATE gs_regup-belnr_cdc
                gs_regup-gjahr_cdc
                gs_regup-buzei_cdc INTO gs_ftclear-selvon.
*    gs_ftclear-selbis = gs_regup-belnr_cdc.
    gs_ftclear-selbis = gs_ftclear-selvon.

    APPEND gs_ftclear TO gt_ftclear.
  ENDLOOP.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_updt_exec_table
*&---------------------------------------------------------------------*
FORM f_updt_exec_table USING ps_regup.

  DATA:
    ls_zclearing_ar_exe TYPE zclearing_ar_exe.

  FREE: ls_zclearing_ar_exe.
  MOVE-CORRESPONDING ps_regup TO ls_zclearing_ar_exe.
  ls_zclearing_ar_exe-cpudt	= sy-datum.
  ls_zclearing_ar_exe-cputm	= sy-uzeit.

  MODIFY zclearing_ar_exe FROM ls_zclearing_ar_exe.
  COMMIT WORK AND WAIT.


ENDFORM.
*Begin of insertion - HCOL_EXT - STF-1095 - DS1K910175
*--------------------------------------------------------------------*
* F_CHECK_N_UPDATE_CURRENCY
*--------------------------------------------------------------------*
* Method to substitute the currency depending on the company code
* NOTE: the mapping rules are customized in table ZALLCA015T_01
*--------------------------------------------------------------------*
FORM f_check_n_update_currency USING iv_bukrs TYPE bukrs
                               CHANGING cv_currency TYPE waers.
  DATA lv_zinput1       TYPE zallca015e_input1.

  CHECK iv_bukrs IS NOT INITIAL.

*Paste input parameters to local variables
  lv_zinput1 = iv_bukrs.

*Fetch alternative currency from customizing table if any
  SELECT SINGLE b~waers
    INTO @DATA(lv_currency)
    FROM zallca015t_01 AS a
    INNER JOIN tcurc AS b
    ON b~waers = a~zoutput1
   WHERE zcode   = @lc_zcode
     AND zdomain = @lc_zdomain
     AND zdata   = @gc_zdata_curr
     AND zinput1 = @lv_zinput1.
    IF sy-subrc = 0 AND lv_currency IS NOT INITIAL.
*      Return new currency if found
      cv_currency = lv_currency.
    ENDIF.

ENDFORM.
*End of insertion - HCOL_EXT - STF-1095 - DS1K910175
