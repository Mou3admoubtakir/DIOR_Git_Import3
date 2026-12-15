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
*& Include          ZFI_BPDOIPROG_M02
*&---------------------------------------------------------------------*

METHOD get_lfb1_knb1.

  CLEAR:
    et_lfb1,
    et_knb1.

  DATA(lt_lfb1_knb1) = gt_output[].

  SORT lt_lfb1_knb1
    ASCENDING BY zsuppcust_num.

  IF NOT lt_lfb1_knb1[] IS INITIAL.
    SELECT lifnr
      FROM lfb1
      INTO TABLE @DATA(lt_lfb1_temp)
      FOR ALL ENTRIES IN @lt_lfb1_knb1
      WHERE lifnr EQ @lt_lfb1_knb1-zsuppcust_num.
    IF sy-subrc IS INITIAL.
      et_lfb1 = CORRESPONDING #( lt_lfb1_temp[] ).
    ENDIF.
  ENDIF.

  IF NOT lt_lfb1_knb1[] IS INITIAL.
    SELECT kunnr
      FROM knb1
      INTO TABLE @DATA(lt_knb1_temp)
      FOR ALL ENTRIES IN @lt_lfb1_knb1
      WHERE kunnr EQ @lt_lfb1_knb1-zsuppcust_num.
    IF sy-subrc IS INITIAL.
      et_knb1 = CORRESPONDING #( lt_knb1_temp[] ).
    ENDIF.
  ENDIF.

ENDMETHOD.

METHOD get_duplicates.

  DATA:
    lv_count     TYPE i,
    ls_duplicate TYPE mty_duplicate.

  CLEAR et_duplicate[].

  DATA(lt_find_duplicate) = gt_output[].

  SORT lt_find_duplicate
    ASCENDING BY zintent_num.

  DELETE lt_find_duplicate
    WHERE zintent_num IS INITIAL.

  LOOP AT lt_find_duplicate ##INTO_OK
    INTO DATA(ls_find_duplicate).

    CLEAR lv_count.

    LOOP AT gt_output ##INTO_OK
      INTO DATA(ls_outt)
      WHERE zintent_num EQ ls_find_duplicate-zintent_num.

      IF lv_count IS INITIAL.
        lv_count = lv_count + 1.
      ELSE.
        CLEAR lv_count.

        ls_duplicate-zintent_num = ls_outt-zintent_num.

        APPEND ls_duplicate
          TO et_duplicate.
        EXIT.
      ENDIF.

    ENDLOOP.

  ENDLOOP.

ENDMETHOD.

METHOD disp_alvlog.

  DATA:
    lo_selections  TYPE REF TO cl_salv_selections,
    lo_alv_toolbar TYPE REF TO cl_salv_functions.

  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = DATA(lo_alv)
        CHANGING
          t_table      = gt_logs_tab ).

      lo_alv->get_columns( )->set_optimize( abap_true ).
      lo_alv_toolbar = lo_alv->get_functions( ).
      lo_alv_toolbar->set_all( abap_true ).

      lo_selections = lo_alv->get_selections( ).

      "set selection mode
      lo_selections->set_selection_mode(
        if_salv_c_selection_mode=>row_column
      ).

      lo_alv->display( ).

    CATCH cx_salv_msg.                                 "#EC NO_HANDLER.
  ENDTRY.
ENDMETHOD.

METHOD filter_data.

  IF NOT rb_sup IS INITIAL.                                 "Supplier
    DELETE gt_output
      WHERE zintent_type NE c_vendor.
  ELSEIF NOT rb_cust IS INITIAL.                            "Customer
    DELETE gt_output
      WHERE zintent_type NE c_customer.
  ENDIF.

  IF NOT s_year[] IS INITIAL.
    DELETE gt_output
      WHERE zvalid_to NOT IN s_year[].
  ENDIF.

ENDMETHOD.

METHOD create_datatab.

  DATA:
    ls_datatab TYPE mty_fileout.

  CLEAR et_datatab[].

  ls_datatab-zbukrs = c_ccode.
  ls_datatab-zsuppcust_num = c_supcust.
  ls_datatab-zsequence = c_sequence.
  ls_datatab-zintent_num = c_intentnum.
  ls_datatab-zamount = c_amount.
  ls_datatab-zvalid_from = c_validfr.
  ls_datatab-zvalid_to = c_validto.
  ls_datatab-zintent_recd = c_intdate.

  APPEND ls_datatab
    TO et_datatab.

  LOOP AT gt_output ##INTO_OK
    INTO DATA(ls_output).                                   "create entries in file

    CLEAR ls_datatab.

    ls_datatab = CORRESPONDING #( ls_output ).

    ls_datatab-zsuppcust_num = |{ ls_datatab-zsuppcust_num ALPHA = OUT }|.
    ls_datatab-zsequence = |{ ls_datatab-zsequence ALPHA = OUT }|.
    ls_datatab-zintent_num = |{ ls_datatab-zintent_num ALPHA = OUT }|.

    WRITE ls_output-zamount
     TO ls_datatab-zamount.

    WRITE ls_output-zvalid_from
     TO ls_datatab-zvalid_from.

    WRITE ls_output-zvalid_to
     TO ls_datatab-zvalid_to.

    WRITE ls_output-zintent_recd
     TO ls_datatab-zintent_recd.

    IF ls_datatab-zintent_recd EQ mv_date_check.
      ls_datatab-zintent_recd = space.
    ENDIF.

    APPEND ls_datatab
      TO et_datatab.

  ENDLOOP.

ENDMETHOD.

METHOD log_header.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR gt_logs_tab.

  ls_logs_tab-zmessage = TEXT-013.
  ls_logs_tab-zremarks = |{ sy-datum } { sy-uzeit } { sy-uname } |.
  APPEND ls_logs_tab TO gt_logs_tab.

ENDMETHOD.

METHOD check_duplicate.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR: ev_error.

  DATA(ls_output) = iw_output.
  DATA(lt_duplicate) = it_duplicate.

  ls_logs_tab-zrow = mv_tabix.
  ls_logs_tab-zmessage = |{ mv_entry_type }{ ':' } { iw_output-zsuppcust_num }|.

  "check for duplicates
  DATA(lv_duplicate_found) = VALUE #( lt_duplicate[
    zintent_num = ls_output-zintent_num ]-zintent_num
    OPTIONAL
  ).
  IF NOT lv_duplicate_found IS INITIAL.                     "duplicate found from file

    ls_logs_tab-zrow = mv_tabix.                            "produce error message
    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e09 }|.
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.

  ENDIF.

ENDMETHOD.

METHOD check_lfb1_knb1.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR :
    ev_error,
    mv_entry_type,
    mv_lfb1_found,
    mv_knb1_found.

  DATA(ls_output) = iw_output.
  DATA(lt_lfb1) = it_lfb1.
  DATA(lt_knb1) = it_knb1.

  DATA(lv_lfb1_found) = VALUE #( lt_lfb1[
    lifnr = ls_output-zsuppcust_num ]-lifnr
    OPTIONAL
  ).
  IF lv_lfb1_found IS INITIAL.

    DATA(lv_knb1_found) = VALUE #( lt_knb1[
      kunnr = ls_output-zsuppcust_num ]-kunnr
      OPTIONAL
    ).
    IF lv_knb1_found IS INITIAL.                            "check to knb1
*"    Begin of Change FVER_EXT 2024-07-23 DS1K904352
*"    Remove leading zeroes
      DATA(lv_supp) = ls_output-zsuppcust_num.
      lv_supp = |{ lv_supp ALPHA = OUT }|.
*"      End of Change FVER_EXT 2024-07-23 DS1K904352

      ls_logs_tab-zrow = mv_tabix.                          "produce error message
      ls_logs_tab-zmessage = TEXT-e16.
*"    Begin of Change FVER_EXT 2024-07-23 DS1K904352
*"    Add Supplier or Customer number in the error log
*      ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-009 }|.
      ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-009 }-{ lv_supp }|.
*"      End of Change FVER_EXT 2024-07-23 DS1K904352
      APPEND ls_logs_tab TO gt_logs_tab.

      ev_error = abap_true.

    ELSE.
      mv_knb1_found = lv_knb1_found.
    ENDIF.

  ELSE.
    mv_lfb1_found = lv_lfb1_found.
  ENDIF.

  IF NOT mv_lfb1_found IS INITIAL.
    mv_entry_type = c_sup.
  ELSEIF NOT mv_knb1_found IS INITIAL.
    mv_entry_type = c_cust.
  ENDIF.

ENDMETHOD.
*"    Begin of Change FVER_EXT 2024-07-23 DS1K904352
METHOD check_dup_supplier.

  DATA:
    ls_logs_tab TYPE ty_logs_tab,
    lv_lines    TYPE i.

  CLEAR :
    ev_error.

  DATA(ls_output) = iw_output.

  DATA(lt_output) = gt_output.
  DATA(lv_supp) = ls_output-zsuppcust_num.
  lv_supp = |{ lv_supp ALPHA = OUT }|.
*"Check if multiple entries
  DELETE lt_output
    WHERE zsuppcust_num NE ls_output-zsuppcust_num.

  DELETE lt_output
    WHERE zbukrs NE ls_output-zbukrs.

  lv_lines = lines( lt_output ).

  IF lv_lines GT 1.
    ls_logs_tab-zrow = mv_tabix.                          "produce error message
    ls_logs_tab-zmessage = TEXT-e16.
    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e21 }-{ lv_supp } { ls_output-zbukrs }|.
    APPEND ls_logs_tab TO gt_logs_tab.
    ev_error = abap_true.
  ENDIF.

ENDMETHOD.
*"      End of Change FVER_EXT 2024-07-23 DS1K904352
METHOD process_initial_mode.

  DATA ls_logs_tab TYPE ty_logs_tab.

  CLEAR ev_error.

  DATA(ls_output) = iw_output.

  ls_logs_tab-zrow = mv_tabix.
  DATA(lv_zsuppcust_num) = |{ ls_output-zsuppcust_num ALPHA = OUT }|.

  IF NOT mv_lfb1_found IS INITIAL.
    ls_logs_tab-zmessage = |{ TEXT-010 } { lv_zsuppcust_num }|.
  ELSEIF NOT mv_knb1_found IS INITIAL.
    ls_logs_tab-zmessage = |{ TEXT-011 } { lv_zsuppcust_num } |.
  ENDIF.

  IF ls_output-zbukrs IS INITIAL.                           "when company code has no value, throw error

    "produce error message
    ls_logs_tab-zremarks = |{ TEXT-err } { c_missing_ccode } |.
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF NOT ls_output-zintent_num IS INITIAL.                  "when intent num has value, throw error

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e08 }|.     "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF NOT ls_output-zsequence IS INITIAL.                    "when sequence num has value, throw error

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e11 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_output-zvalid_from IS INITIAL."when valid from has no value, throw error

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e13 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

  IF ls_output-zvalid_to IS INITIAL."when valid to has no value, throw error

    ls_logs_tab-zremarks = |{ TEXT-err } { TEXT-e15 } |.    "produce error message
    APPEND ls_logs_tab TO gt_logs_tab.

    ev_error = abap_true.
    RETURN.

  ENDIF.

ENDMETHOD.
