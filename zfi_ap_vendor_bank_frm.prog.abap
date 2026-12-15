*&---------------------------------------------------------------------*
*& Include          ZFI_AP_VENDOR_BANK_FRM
*&---------------------------------------------------------------------*
*--------------------------------------------------------------------*
* FILL_COLNAME
*--------------------------------------------------------------------*
* Paste colmun name title(from text elements) to structure
*--------------------------------------------------------------------*
FORM fill_colname USING    iv_long_txt   TYPE string
                           iv_medium_txt TYPE string
                           iv_small_txt  TYPE string
                  CHANGING cs_colum      TYPE gty_coltxt.

  cs_colum-txt_l = iv_long_txt.
  cs_colum-txt_m = iv_medium_txt.
  cs_colum-txt_s = iv_small_txt.

ENDFORM.
*Begin of insertion - HCOL_EXT DS1K907447
FORM f_select_layout.
  DATA: ls_layout_key  TYPE salv_s_layout_key,
        ls_layout_info TYPE salv_s_layout_info.

  ls_layout_key-report = sy-repid.
  ls_layout_info = cl_salv_layout_service=>f4_layouts( ls_layout_key ).
  p_layout = ls_layout_info-layout.
ENDFORM.

*&---------------------------------------------------------------------*
*& Form f_fetch_data
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_fetch_data.

  TYPES: BEGIN OF ty_tiban_key,
           mandt    TYPE syst_mandt,
           banks    TYPE banks,
           bankl    TYPE bankk,
           bankn    TYPE bankn35,
           bkont    TYPE bkont,
           objectid TYPE cdobjectv,
         END OF ty_tiban_key.

  TYPES: tty_tiban_key TYPE STANDARD TABLE OF ty_tiban_key.

CONSTANTS : lc_max_end_date TYPE syst_datum VALUE '99991231'.

  DATA: lt_tiban_key TYPE tty_tiban_key,
        lt_output    TYPE gtty_output.

  DATA: ls_tiban_key TYPE ty_tiban_key,
        ls_output    TYPE gty_output.

  DATA: lv_bkref TYPE bkref.

  "Fetch General Vendor info from CDS View (Tables: LFA1, LFB1, LFM1, LFBK, BNKA, TIBAN)
  SELECT * FROM zfi_i_vendor_info
    INTO TABLE @DATA(lt_vendor_info)
    WHERE VendorAccountNumber       IN @s_lifnr       "Vendor
      AND CompanyCode               IN @s_burks       "Company Code
      AND PurchaseOrganization      IN @s_ekorg       "Purchase Organization
      AND MaterialGroup             IN @s_matkl       "Material Group
      AND CentralPostingBlock       IN @s_clbck       "Central posting block
      AND PostingBlock4CompanyCode  IN @s_ccbck       "posting block by company code
      AND BankKey                   IN @s_bkkey       "Bank Key
      AND BankAccountNbr            IN @s_bakey       "Bank Account Key
      AND Iban                      IN @s_iban        "Iban
      AND IBANValidityStart         IN @s_vfrom.      "

*Fetch Bank info from Header & Item Document Changes
  DATA(lt_temp) = lt_vendor_info.

  DELETE lt_temp WHERE IBANValidityStart <> lc_max_end_date.
  SORT lt_temp BY BankCountryKey BankKey BankAccountNbr BankControlKey.

  LOOP AT lt_temp INTO DATA(ls_temp) WHERE IBANValidityStart = lc_max_end_date.
    CLEAR ls_tiban_key.
*   Build TIBAN Key (Object ID)
    CALL FUNCTION 'CONVERT_BANK_ACCOUNT_NUMBER'
      EXPORTING
        i_banks      = ls_temp-BankCountryKey
        i_bankk      = ls_temp-BankKey
        i_bankn      = ls_temp-BankAccountNbr
        i_bkont      = ls_temp-BankControlKey
        i_bkref      = ls_temp-BankDetailRef
      IMPORTING
        e_bankn_long = ls_tiban_key-bankn
        e_bkref      = lv_bkref
        e_bkont      = ls_tiban_key-bkont.

    CHECK ls_tiban_key-bankn IS NOT INITIAL.
    ls_tiban_key-mandt = sy-mandt.
    ls_tiban_key-banks = ls_temp-BankCountryKey.
    ls_tiban_key-bankl = ls_temp-BankKey.
    "Map Tiban Key
    ls_tiban_key-objectid = ls_tiban_key.
    "Finally, let's align "Bank account number" & "Bank Control Key"
    "to Vendor Info(LFBK) for later
    ls_tiban_key-bankn = ls_temp-BankAccountNbr.
    ls_tiban_key-bkont = ls_temp-BankControlKey.
    APPEND ls_tiban_key TO lt_tiban_key.
  ENDLOOP.
  IF sy-subrc = 0.
    "Fetch last changes on Bank Data with TIBAN Key found previously
    "for each Vendor
    SORT lt_tiban_key BY banks bankl bankn bkont.
    DELETE ADJACENT DUPLICATES FROM lt_tiban_key.

    SELECT * FROM zfi_i_bank_validity_hist
      INTO TABLE @DATA(lt_bank_validity_hist)
      FOR ALL ENTRIES IN @lt_tiban_key
      WHERE objectclass = 'IBAN'
        AND ( objectid    = @lt_tiban_key-objectid ).
    SORT lt_bank_validity_hist BY objectclass objectid.
  ENDIF.

  lt_output = CORRESPONDING gtty_output( lt_vendor_info ).

  "Add last changed on IBAN to Vendor data (ALV output table)
  LOOP AT lt_output ASSIGNING FIELD-SYMBOL(<lfs_output>).
    CLEAR: ls_tiban_key.
    READ TABLE lt_tiban_key INTO ls_tiban_key
          WITH KEY  banks = <lfs_output>-BankCountryKey
                    bankl = <lfs_output>-BankKey
                    bankn = <lfs_output>-BankAccountNbr
                    bkont = <lfs_output>-BankControlKey
                    BINARY SEARCH.
    IF sy-subrc = 0.
      READ TABLE lt_bank_validity_hist INTO DATA(ls_bank_val_hist)
            WITH KEY objectclass = 'IBAN'
                     objectid = ls_tiban_key-objectid
                     BINARY SEARCH.
      IF sy-subrc = 0.
        MOVE-CORRESPONDING ls_bank_val_hist TO <lfs_output>.
      ENDIF.
    ENDIF.

  ENDLOOP.

*Return of routine
  gt_output = lt_output.

ENDFORM.

*&---------------------------------------------------------------------*
*& Form f_create_alv
*&---------------------------------------------------------------------*
*& Create ALV object then set ALV
*&---------------------------------------------------------------------*
*&      <-- LO_ALV
*&---------------------------------------------------------------------*
FORM f_create_alv  CHANGING co_alv TYPE REF TO cl_salv_table.

  TYPES: BEGIN OF ty_coltxt,
           txt_s TYPE scrtext_s,
           txt_m TYPE SCRTEXT_m,
           txt_l TYPE SCRTEXT_l,
         END OF ty_coltxt.

  DATA: lo_alv          TYPE REF TO cl_salv_table,
        lo_gr_functions TYPE REF TO cl_salv_functions_list.

  DATA: lo_grid        TYPE REF TO cl_salv_form_layout_grid, " Variables for header
        lo_layout_logo TYPE REF TO cl_salv_form_layout_logo,
        lo_content     TYPE REF TO cl_salv_form_element,
        lv_title       TYPE string,
        lv_rows        TYPE string.

  DATA: lo_layout TYPE REF TO cl_salv_layout, " Variables for enabling Save button
        lv_key    TYPE salv_s_layout_key.

  DATA: lo_display TYPE REF TO cl_salv_display_settings. " Variable for layout settings

  DATA: lo_selections TYPE REF TO cl_salv_selections, " Variables for selection mode and column properties
        lo_columns    TYPE REF TO cl_salv_columns,
        lo_column     TYPE REF TO cl_salv_column_table.

*Create ALV Instance from Factory
  TRY.
      CALL METHOD cl_salv_table=>factory
        EXPORTING
          list_display = if_salv_c_bool_sap=>false
        IMPORTING
          r_salv_table = lo_alv
        CHANGING
          t_table      = gt_output.
    CATCH cx_salv_msg.

  ENDTRY.

* Let's show all default buttons of ALV
  lo_gr_functions = lo_alv->get_functions( ).
  lo_gr_functions->set_all( abap_true ).

* Fit the columns
  lo_columns = lo_alv->get_columns( ).
  lo_columns->set_optimize( 'X' ).

* Create header
  DESCRIBE TABLE gt_output LINES lv_rows.
  CONCATENATE 'Total number: ' lv_rows INTO lv_title SEPARATED BY space.

  CREATE OBJECT lo_grid.
  CREATE OBJECT lo_layout_logo.
  lo_grid->create_label( row = 1 column = 1 text = lv_title tooltip = lv_title ).
  lo_layout_logo->set_left_content( lo_grid ).
  lo_content = lo_layout_logo.
  lo_alv->set_top_of_list( lo_content ).

* Apply zebra style to lv_rows
  lo_display = lo_alv->get_display_settings( ).
  lo_display->set_striped_pattern( cl_salv_display_settings=>true ).

* Enable the save layout buttons
  lv_key-report = sy-repid.
  lo_layout = lo_alv->get_layout( ).
  lo_layout->set_key( lv_key ).
  lo_layout->set_save_restriction( if_salv_c_layout=>restrict_none ).
  lo_layout->set_default( abap_true ).
  lo_layout->set_initial_layout( p_layout ).     "+HCOL_EXT DS1K907447

* Enable cell selection mode
  lo_selections = lo_alv->get_selections( ).
  lo_selections->set_selection_mode( if_salv_c_selection_mode=>row_column ).

  DATA ls_colum TYPE ty_coltxt.

  TRY.
*    Column renaming

      PERFORM fill_colname USING    TEXT-c1l TEXT-c1m TEXT-c1s
                           CHANGING ls_colum.

      lo_column ?= lo_columns->get_column( 'FIELDNAME' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

      PERFORM fill_colname USING    TEXT-c2l TEXT-c2m TEXT-c2s
                           CHANGING ls_colum.
      lo_column ?= lo_columns->get_column( 'CHANGEDON' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

      PERFORM fill_colname USING    TEXT-c3l TEXT-c3m TEXT-c3s
                           CHANGING ls_colum.
      lo_column ?= lo_columns->get_column( 'CHANGEDBY' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

      PERFORM fill_colname USING    TEXT-c4l TEXT-c4m TEXT-c4s
                           CHANGING ls_colum.
      lo_column ?= lo_columns->get_column( 'LASTNAME' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

      PERFORM fill_colname USING    TEXT-c5l TEXT-c5m TEXT-c5s
                           CHANGING ls_colum.
      lo_column ?= lo_columns->get_column( 'FIRSTNAME' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

      PERFORM fill_colname USING    TEXT-c6l TEXT-c6m TEXT-c6s
                           CHANGING ls_colum.
      lo_column ?= lo_columns->get_column( 'USERGROUP' ).
      lo_column->set_long_text( ls_colum-txt_l ).
      lo_column->set_medium_text( ls_colum-txt_m ).
      lo_column->set_short_text( ls_colum-txt_s ).

*    Hide unwanted columns by default
      lo_column ?= lo_columns->get_column( 'OBJECTCLASS' ).
      lo_column->set_visible( if_salv_c_bool_sap=>false ).

      lo_column ?= lo_columns->get_column( 'OBJECTID' ).
      lo_column->set_visible( if_salv_c_bool_sap=>false ).

    CATCH cx_salv_not_found.
    CATCH cx_salv_existing.
    CATCH cx_salv_data_error.

  ENDTRY.

  IF lo_alv IS BOUND.
    co_alv = lo_alv.
  ENDIF.

ENDFORM.
*End of insertion - HCOL_EXT DS1K907447
