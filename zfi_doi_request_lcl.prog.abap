*&---------------------------------------------------------------------*
*& Include          ZFI_DOI_REQUEST_LCL
*&---------------------------------------------------------------------*
*-----------------------------------------------------------------------*
* Program Description: Include program for Subroutines/Methods
* Developer: Felix Verba III
* Creation Date: 2024-06-25
* RICEFW/Ref: R002
* Charm: 3000000454
* TR: DS1K904234
*     DS1K904295
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date: YYYY-MM-DD
* Description:
*&---------------------------------------------------------------------*

CLASS lcl_main DEFINITION FINAL.

  PUBLIC SECTION.

    DATA:
      it_bp      TYPE STANDARD TABLE OF ty_bp,
      it_txcode  TYPE STANDARD TABLE OF ty_taxcode,
      it_amount  TYPE STANDARD TABLE OF ty_amount,
      it_text    TYPE STANDARD TABLE OF ty_text,
      it_arecord TYPE STANDARD TABLE OF ty_arecord,
      it_brecord TYPE STANDARD TABLE OF ty_brecord,
      it_zrecord TYPE STANDARD TABLE OF ty_zrecord.

    METHODS:
*"    Initiliaze variables
      m_initialization,
*"    Browse Diretory
      m_browse_local_directory,
*"    Browse Diretory
      m_browse_unix_directory,
*"    Modify Screen
      m_modify_screen,
*"    Fill value list
      m_fill_list_box,
*"    Validate Supplier
      m_validate_supplier, "
*"    Validate input parameter
      m_validate         IMPORTING iv_low  TYPE lifnr
                                   iv_high TYPE lifnr OPTIONAL
                                   iv_text TYPE char30,

*"    Validate Declarant
      m_validate_declarant,
*"    Validate Company code
      m_validate_companycode,
*"    Validate required parameters
      m_validate_required_param,
*"    Validate Directory
      m_validate_directory,
*"    Process data to build table for download
      m_process_data,
**"   Convert to text
      m_convert_to_text
        IMPORTING it_record TYPE STANDARD TABLE
        CHANGING  ct_text   LIKE it_text,
*"    Download data to selected path
      m_download_data
        IMPORTING iv_lpath TYPE localfile
        CHANGING  ct_text  TYPE STANDARD TABLE,
*"    Get business partner with declarant
      m_get_bp
        IMPORTING iv_lifnr     TYPE lifnr     OPTIONAL        "Declarant
                  it_supp      TYPE rng_lifnr OPTIONAL        "Supplier
        CHANGING  ct_bp        LIKE it_bp     OPTIONAL        "Supplier BP
        RETURNING VALUE(rv_bp) TYPE bu_partner,               "Declarant BP
*"    Get Business partner details
      m_get_bp_details
        IMPORTING iv_bp                TYPE bu_partner
        RETURNING VALUE(rw_bp_details) TYPE ty_bp_name,
*"   Get Company Name
      m_get_denom_lfa1
        IMPORTING iv_lifnr       TYPE lifnr
        RETURNING VALUE(rv_name) TYPE name1_gp,
*"    Get Tax code
      m_get_tax_code
        IMPORTING iv_bp            TYPE bu_partner OPTIONAL
                  iv_taxtype       TYPE bptaxtype
                  it_bp            LIKE it_bp      OPTIONAL
        CHANGING  ct_txcode        LIKE it_txcode  OPTIONAL
        RETURNING VALUE(rv_txcode) TYPE bptaxnum,
*"    Get Supplier tax code
      m_get_supp_tax_code
        IMPORTING iv_bukrs              TYPE bukrs
        RETURNING VALUE(rv_supp_txcode) TYPE char16,
*"    Fill Record A
      m_fill_recorda
        IMPORTING iv_suptyp         TYPE char02
        CHANGING  ct_recorda        LIKE it_arecord
        RETURNING VALUE(rw_recorda) TYPE ty_arecord,
*"    Get Declaration Amount
      m_get_amount
        IMPORTING it_bp     LIKE it_bp
        CHANGING  ct_amount LIKE it_amount,
*"   Get denomination
      m_get_denom_t001
        IMPORTING iv_bukrs        TYPE bukrs
        RETURNING VALUE(rv_butxt) TYPE butxt,
*"    Fill Record B
      m_fill_recordb
        IMPORTING iv_txcode           TYPE char16
        CHANGING  ct_recordb          LIKE it_brecord
        RETURNING VALUE(rv_total_rec) TYPE i,
*     Fill Record Z
      m_fill_recordz
        IMPORTING iv_total_rec      TYPE i
        CHANGING  ct_recordz        LIKE it_zrecord
        RETURNING VALUE(rw_recordz) TYPE ty_zrecord.


ENDCLASS.

CLASS lcl_main IMPLEMENTATION.

  METHOD m_get_bp.

    IF iv_lifnr IS NOT INITIAL.

*"    Get Declarant Busines partners
      SELECT SINGLE businesspartner
        FROM i_businesspartnersupplier
        WHERE supplier EQ @iv_lifnr
      INTO @DATA(lv_bp).

      IF sy-subrc EQ 0.
        rv_bp = lv_bp.
      ENDIF.

    ELSEIF it_supp IS NOT INITIAL.

*"    Get Supplier Busines partners
      SELECT supplier,
             businesspartner
        FROM i_businesspartnersupplier
        WHERE supplier IN @so_supp
      INTO TABLE @DATA(lt_bp).

      IF sy-subrc EQ 0.
        ct_bp = lt_bp.
      ENDIF.

    ENDIF.

  ENDMETHOD.

  METHOD m_get_bp_details.

*"  Get Partner details
    SELECT SINGLE partner,
                  type,
                  name_last,
                  name_first,
                  xsexf,
                  xsexm
      FROM but000
     WHERE partner EQ @iv_bp
     INTO @DATA(lw_name).

    IF sy-subrc EQ 0.
      rw_bp_details = lw_name.
    ENDIF.

  ENDMETHOD.

  METHOD m_get_denom_lfa1.

*"  Get Denomination Name
    SELECT SINGLE name1
      FROM lfa1
     WHERE lifnr EQ @iv_lifnr
     INTO @DATA(lv_name1).

    IF sy-subrc EQ 0.
      rv_name = lv_name1.
    ENDIF.

  ENDMETHOD.

  METHOD m_convert_to_text.

    DATA:
      lt_text  TYPE truxs_t_text_data.

    CALL FUNCTION 'SAP_CONVERT_TO_TEX_FORMAT'
      EXPORTING
        i_field_seperator    = c_separator
      TABLES
        i_tab_sap_data       = it_record
      CHANGING
        i_tab_converted_data = lt_text
      EXCEPTIONS
        conversion_failed    = 1
        OTHERS               = 2.

    IF sy-subrc EQ 0.
      APPEND LINES OF lt_text
        TO ct_text.
    ENDIF.

  ENDMETHOD.

  METHOD m_get_tax_code.

    IF iv_bp IS NOT INITIAL.
*"    Get Declarant Tax code
      SELECT SINGLE taxnum
        FROM dfkkbptaxnum
        WHERE partner EQ @iv_bp
          AND taxtype EQ @iv_taxtype
       INTO @DATA(lv_taxnum).

      IF sy-subrc EQ 0.
        rv_txcode = lv_taxnum.
      ENDIF.
    ELSEIF it_bp IS NOT INITIAL.

      DATA(lt_bp) = it_bp.

      SORT lt_bp
        BY businesspartner.

      DELETE ADJACENT DUPLICATES FROM lt_bp
        COMPARING businesspartner.

*"    Get Suppliers Fiscal Codes/Vat
      SELECT partner,
             taxnum
        FROM dfkkbptaxnum
          FOR ALL ENTRIES IN @lt_bp
        WHERE partner EQ @lt_bp-businesspartner
          AND taxtype EQ @iv_taxtype
       INTO TABLE @DATA(lt_taxnum).

      IF sy-subrc EQ 0.
        SORT lt_taxnum
          BY  partner.

        ct_txcode = lt_taxnum.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD m_get_supp_tax_code.

*"  Get supplier Tax Code
    SELECT SINGLE stceg
      FROM t001
     WHERE bukrs EQ @iv_bukrs
     INTO @DATA(lv_stceg).

    IF sy-subrc EQ 0.
      rv_supp_txcode = lv_stceg+2(14).
    ENDIF.

  ENDMETHOD.

  METHOD m_fill_recorda.

    DATA:
      lt_recorda TYPE STANDARD TABLE OF ty_arecord.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

*"  Get Declarant Buiness Partner
    DATA(lv_bp) = lo_main->m_get_bp( iv_lifnr = so_lifnr-low ).
*"  Get Daclarant Suppliers tax code
    DATA(lv_txcode) = lo_main->m_get_tax_code( iv_bp = lv_bp
                                               iv_taxtype = c_taxtype_2 ).    "IT1

    rw_recorda-rectyp    = c_rectyp_a.
*"  Scope of Delivery
    rw_recorda-scope     = c_scoped.
*"  Supplier Type
    rw_recorda-stype     = iv_suptyp.
*"  Suppliers Tax Code - Declarant
    rw_recorda-taxnum    = lv_txcode.
    rw_recorda-fillcont1 = c_filler_a.
    rw_recorda-fillcont2 = '  '.

    APPEND rw_recorda
      TO lt_recorda.

    ct_recorda = lt_recorda.

  ENDMETHOD.

  METHOD m_modify_screen.

    LOOP AT SCREEN.
*"    Disable Unix Path
      IF rb_local IS NOT INITIAL.
        IF screen-group1 EQ c_unix.
          screen-active = 0.
        ENDIF.
      ENDIF.
*"    Disable Local Path
      IF rb_unix IS NOT INITIAL.
        IF screen-group1 EQ c_local.
          screen-active = 0.
        ENDIF.
      ENDIF.
      MODIFY SCREEN.
    ENDLOOP.

  ENDMETHOD.

  METHOD m_fill_list_box.

    DATA:
      lv_name  TYPE vrm_id,
      lt_list  TYPE vrm_values,
      lv_value TYPE vrm_value.

*"  Supplier Type
    lv_name = c_supptyp.

    lv_value-key = c_01.
    lv_value-text = c_01.
    APPEND lv_value TO lt_list.

    lv_value-key = c_10.
    lv_value-text = c_10.
    APPEND lv_value
      TO lt_list.

    CALL FUNCTION 'VRM_SET_VALUES'
      EXPORTING
        id              = lv_name
        values          = lt_list
      EXCEPTIONS
        id_illegal_name = 0
        OTHERS          = 0.

    CLEAR:lv_name,
          lv_value,
          lt_list.

*"  DoI Gender
    lv_name = c_pgendr.

    lv_value-key = c_mgendr.
    lv_value-text = c_mgendr.
    APPEND lv_value TO lt_list.

    lv_value-key = c_fgendr.
    lv_value-text = c_fgendr.
    APPEND lv_value TO lt_list.

    CALL FUNCTION 'VRM_SET_VALUES'
      EXPORTING
        id              = lv_name
        values          = lt_list
      EXCEPTIONS
        id_illegal_name = 0
        OTHERS          = 0.

    CLEAR:lv_name,
          lv_value,
          lt_list.

*"  Tax Payer gender
    lv_name = c_tgendr. " Name should be in UPPER CASE

    lv_value-key = c_mgendr.
    lv_value-text = c_mgendr.
    APPEND lv_value TO lt_list.

    lv_value-key = c_fgendr.
    lv_value-text = c_fgendr.
    APPEND lv_value TO lt_list.


    CALL FUNCTION 'VRM_SET_VALUES'
      EXPORTING
        id              = lv_name
        values          = lt_list
      EXCEPTIONS
        id_illegal_name = 0
        OTHERS          = 0.

  ENDMETHOD.

  METHOD m_validate_supplier.

    DATA lv_text TYPE char30.

*"  is not a valid supplier!
    lv_text = TEXT-m02.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

    LOOP AT so_supp
      INTO DATA(lw_supp).
      lo_main->m_validate( EXPORTING iv_low  = lw_supp-low
                                     iv_high = lw_supp-high
                                     iv_text = lv_text ).
    ENDLOOP.

  ENDMETHOD.

  METHOD m_validate.

    IF iv_low IS NOT INITIAL.
*"    Check low input supplier parameter is valid
      SELECT lifnr
        FROM lfb1
       WHERE lifnr EQ @iv_low
         AND bukrs EQ @p_bukrs
        INTO TABLE @DATA(lt_lifnr).

      IF sy-subrc NE 0.
        MESSAGE s368(00) WITH iv_low iv_text DISPLAY LIKE c_error.
        LEAVE LIST-PROCESSING.
      ENDIF.
    ELSEIF iv_high IS NOT INITIAL.

*"    Check high input supplier parameter is valid
      SELECT lifnr
        FROM lfb1
       WHERE lifnr EQ @iv_high
         AND bukrs EQ @p_bukrs
        INTO TABLE @lt_lifnr.

      IF sy-subrc NE 0.
        MESSAGE s368(00) WITH iv_high iv_text DISPLAY LIKE c_error.
        LEAVE LIST-PROCESSING.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD m_validate_declarant.

    DATA lv_text TYPE char30.

*"  is not a valid declarant!
    lv_text = TEXT-m03.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

    lo_main->m_validate( EXPORTING iv_low  = so_lifnr-low
                                   iv_text = lv_text ).

  ENDMETHOD.

  METHOD m_validate_companycode.

*"  is not a valid company code!

*"  Check low input supplier parameter is valid
    SELECT SINGLE bukrs
      FROM t001
     WHERE bukrs EQ @p_bukrs
      INTO @DATA(lv_bukrs).

    IF sy-subrc NE 0.
      MESSAGE s368(00) WITH p_bukrs TEXT-m10 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

  ENDMETHOD.

  METHOD m_validate_required_param.

    IF p_bukrs IS INITIAL.
*"    Company code is required
      MESSAGE s208(00) WITH  TEXT-m05 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF so_supp[] IS INITIAL.
*"    Supplier is required
      MESSAGE s208(00) WITH TEXT-m06 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_gjahr IS INITIAL.
*"    Year is required
      MESSAGE s208(00) WITH TEXT-m07 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_suptyp IS INITIAL.
*"    Supplier type is required
      MESSAGE s208(00) WITH TEXT-m22 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF so_lifnr[] IS INITIAL.
*"    Declarant is required
      MESSAGE s208(00) WITH TEXT-m08 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_filen IS INITIAL.
*"    Filename is required
      MESSAGE s208(00) WITH TEXT-m09 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF rb_local IS NOT INITIAL.

      IF p_lpath IS INITIAL.
*"      Local path is required
        MESSAGE s208(00) WITH TEXT-m11 DISPLAY LIKE c_error.
        LEAVE LIST-PROCESSING.
      ENDIF.
    ELSE.
      IF p_upath IS INITIAL.
*"     Server path is required
        MESSAGE s208(00) WITH TEXT-m12 DISPLAY LIKE c_error.
        LEAVE LIST-PROCESSING.
      ENDIF.
    ENDIF.

    IF p_fcode IS INITIAL.
*"    Fiscal code is required
      MESSAGE s208(00) WITH TEXT-m13 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_tcode IS INITIAL.
*"    Tax code is required
      MESSAGE s208(00) WITH TEXT-m14 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_charg IS INITIAL.
*"    Charge code is required
      MESSAGE s208(00) WITH TEXT-m15 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_lname IS INITIAL.
*"    Surname is required
      MESSAGE s208(00) WITH TEXT-m16 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_gendr IS INITIAL.
*"    Gender is required
      MESSAGE s208(00) WITH TEXT-m23 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_suptyp IS INITIAL.
*"    Supplier type is required
      MESSAGE s208(00) WITH TEXT-m22 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_gendr IS INITIAL.
*"    Gender is equired
      MESSAGE s208(00) WITH TEXT-m18  DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_bdate IS INITIAL.
*"    Date of birth is required
      MESSAGE s208(00) WITH TEXT-m19 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_munc IS INITIAL.
*"    Municipality of birth is required
      MESSAGE s208(00) WITH TEXT-m20 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

    IF p_prov IS INITIAL.
*"    Province of birth is required
      MESSAGE s208(00) WITH TEXT-m21 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.


  ENDMETHOD.

  METHOD m_validate_directory.

    DATA:
      lv_result TYPE char01,
      lv_lpath  TYPE string.

    lv_lpath = p_lpath.

    IF rb_local IS NOT INITIAL.
      cl_gui_frontend_services=>directory_exist( EXPORTING directory = lv_lpath
                                                 RECEIVING  result = lv_result ).

      IF lv_result  IS INITIAL.
*"      Directory does not exist!
        MESSAGE s208(00) WITH TEXT-m04 DISPLAY LIKE c_error.
        CALL SELECTION-SCREEN 1000.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD m_get_amount.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

    IF it_bp IS NOT INITIAL.

      DATA(lt_bp) = it_bp.

      SORT lt_bp
        BY businesspartner
           supplier.

      DELETE ADJACENT DUPLICATES FROM lt_bp
        COMPARING businesspartner
                  supplier.

*"    Get Declaration amount
      SELECT partner_number,
             zsuppcust_num,
             zsequence,
             zintent_num,
             zamount,
             zvalid_from,
             zvalid_to
        FROM zfi_vencust_db
         FOR ALL ENTRIES IN @lt_bp
       WHERE partner_number EQ @lt_bp-businesspartner
         AND zsuppcust_num  EQ @lt_bp-supplier
       INTO TABLE @DATA(lt_amount).

      IF sy-subrc EQ 0.
        ct_amount = lt_amount.
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD m_get_denom_t001.

*"  Get description
    SELECT SINGLE butxt
      FROM t001
     WHERE bukrs EQ @iv_bukrs
      INTO @DATA(lv_butxt).

    IF sy-subrc EQ 0.
      rv_butxt = lv_butxt.
    ENDIF.

  ENDMETHOD.

  METHOD m_fill_recordb.

    FIELD-SYMBOLS: <fs_recordb> TYPE ty_brecord.

    DATA:
      lt_brecord TYPE STANDARD TABLE OF ty_brecord,
      lt_bp      TYPE STANDARD TABLE OF ty_bp,
      lt_fcode   TYPE STANDARD TABLE OF ty_taxcode,
      lt_vat     TYPE STANDARD TABLE OF ty_taxcode,
      lt_amount  TYPE STANDARD TABLE OF ty_amount,
      lv_date    TYPE dats,
      cw_recordb TYPE ty_brecord.

    DATA:
      lr_lifnr TYPE rng_lifnr,
      lw_lifnr TYPE LINE OF rng_lifnr.

    DATA:
      lv_index       TYPE i,
      lv_amount(16)  TYPE c,
      lv_amount2(16) TYPE c,
      lv_amount3(16) TYPE n.

    DATA:
      lv_tamnt(16)  TYPE c VALUE '0000000000000000'.

    APPEND INITIAL LINE TO lt_brecord
      ASSIGNING <fs_recordb>.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

    DATA(lv_txcode) = lo_main->m_get_supp_tax_code( iv_bukrs = p_bukrs ).

*"   Record type
    <fs_recordb>-rectyp    =  c_rectyp_b.
*"   Tax Code of the declarant
    <fs_recordb>-txcode    = lv_txcode.
*"  Progressive Module
    <fs_recordb>-pmod      = c_pmod.
*"  Manufacturers identifier of Software (the Tax Code)
    <fs_recordb>-mftxcode  = c_mftxcode.

*"  Integrative data
*"  Get Buiness Partner
    DATA(lv_bp) = lo_main->m_get_bp( iv_lifnr = so_lifnr-low  ).

*"  Telematics protocol 2
    <fs_recordb>-telpro2    = 0.
*"  Supplementary Declaration & Telematics protocol 1
    IF rb_init IS NOT INITIAL.
      <fs_recordb>-sdecl    = 0.
      <fs_recordb>-telpro1  = 0.
    ELSE.
      <fs_recordb>-sdecl    = 1.
    ENDIF.
    <fs_recordb>-tvat   = lv_txcode.        "Tax payer Vat

    IF rb_pers EQ abap_true.
*"    Natural Person
      <fs_recordb>-tlname = p_tlname.           "Person Last Name
      <fs_recordb>-tfname = p_tfname.           "Person First Name
      <fs_recordb>-nmunc  = p_tmunc.            "Person Municpality of Birth
      <fs_recordb>-nprov  = p_tprov.            "Person Province of Birth

*"    Format to DDMMYYYY
      lv_date = |{ p_tbdate+6(2) }{ p_bdate+4(2) }{ p_tbdate(4) }|.
      <fs_recordb>-ndob   = lv_date .           "Person Date of Birth
      <fs_recordb>-nsex   = p_tgendr.           "Person Gender
    ELSEIF rb_comp EQ abap_true..
*"    Company Organization
      <fs_recordb>-fcode  = p_fcode.            "Company Fiscal Code
      <fs_recordb>-tcode  = p_tcode.            "Company Tax code of the Declarant
      <fs_recordb>-ccode  = p_charg.            "Company Charge Code
      <fs_recordb>-slname = p_lname.            "Company Last Name
      <fs_recordb>-sfname = p_fname.            "Company First Name
      <fs_recordb>-smunc  = p_munc.             "Company Municpality of Birth
*"    Format to DDMMYYYY
      lv_date = |{ p_bdate+6(2) }{ p_bdate+4(2) }{ p_bdate(4) }|.
      <fs_recordb>-sprov  = p_prov.             "Company Province of Birth
      <fs_recordb>-sdob   = lv_date.            "Company Date of Birth
      <fs_recordb>-ssex   = p_gendr.            "Company Gender

      DATA(lv_butxt) = lo_main->m_get_denom_t001( iv_bukrs = p_bukrs ).
*"  Tax payers data
      <fs_recordb>-tdenom = lv_butxt.         "Denomination
    ENDIF.
*"     Address
    <fs_recordb>-tel      = p_phone.          "Phone
    <fs_recordb>-email    = p_email.          "Email

*"  Declaration
*"  Import
    IF rb_imp IS NOT INITIAL.
      <fs_recordb>-ibox    = 1.               "Import Box
      <fs_recordb>-custom  = 1.               "Customs
      <fs_recordb>-bbox    = 0.
    ELSE. "Aquisition
      <fs_recordb>-bbox    = 1.               "Buy Box
      <fs_recordb>-custom  = 0.               "Customs
      <fs_recordb>-ibox    = 0.
    ENDIF.
    <fs_recordb>-year  = p_gjahr.               "Year

*"  Product Descriptions
*"  Goods and Services
    IF   cb_goods IS NOT INITIAL
    AND  cb_servs IS NOT INITIAL.
      <fs_recordb>-pdesc =  TEXT-003.    "BENI E SERVIZI
*"  Services
    ELSEIF cb_servs IS NOT INITIAL.
      <fs_recordb>-pdesc = TEXT-002.     "SERVIZI
*"  Goods
    ELSEIF cb_goods IS NOT INITIAL.
      <fs_recordb>-pdesc = TEXT-001.     "BENI.
    ENDIF.

*"  Address and the declaration
    CLEAR: lv_bp,
           lv_txcode.

    LOOP AT so_supp
      INTO DATA(ls_supp).
      lw_lifnr-sign   = ls_supp-sign.
      lw_lifnr-option = ls_supp-option.
      lw_lifnr-low    = ls_supp-low.
      lw_lifnr-high   = ls_supp-high.
      APPEND lw_lifnr
        TO lr_lifnr.
    ENDLOOP.

*"  Signature of Declarant
    <fs_recordb>-signd = 1.

*"  Panel A
*"  Plafond Type
    IF rb_fix IS NOT INITIAL.
      <fs_recordb>-ptype  = 1.
    ELSEIF rb_var IS NOT INITIAL.
      <fs_recordb>-ptype  = 2.
    ENDIF.
*"  Annual Vat return Box
    IF cb_avt IS NOT INITIAL.
      <fs_recordb>-avtbox  = 1.
    ELSE.
      <fs_recordb>-avtbox  = 0.
    ENDIF.
*"  Exports
    IF cb_exp IS NOT INITIAL.
      <fs_recordb>-exp  = 1.
    ELSE.
      <fs_recordb>-exp  = 0.
    ENDIF.
*"  Intra-Community Supplies
    IF cb_ics IS NOT INITIAL.
      <fs_recordb>-ics  = 1.
    ELSE.
      <fs_recordb>-ics  = 0.
    ENDIF.
*"  Disposals to San Marino
    IF cb_dsm IS NOT INITIAL.
      <fs_recordb>-dsm  = 1.
    ELSE.
      <fs_recordb>-dsm  = 0.
    ENDIF.
*"  Assimilated operations
    IF cb_aso IS NOT INITIAL.
      <fs_recordb>-aso  = 1.
    ELSE.
      <fs_recordb>-aso  = 0.
    ENDIF.
*"  Extraordinary Transactions
    IF cb_ext IS NOT INITIAL.
      <fs_recordb>-ext  = 1.
    ELSE.
      <fs_recordb>-ext  = 0.
    ENDIF.

*"  Extraordinary Transaction is required if any
*"  ( Exports, Intra-Community Supplies, Disposals to San Marino
*"    Assimilated operations ) is not selected
    IF  cb_exp IS INITIAL
    AND cb_ics IS INITIAL
    AND cb_dsm IS INITIAL
    AND cb_aso IS INITIAL.
      <fs_recordb>-ext  = 1.
    ENDIF.

*"  Tax code of the Intermediary making the transaction
    <fs_recordb>-itcode  = iv_txcode.
*"  Date of Commitment
    CLEAR lv_date.
    lv_date = |{ sy-datum+6(2) }{ sy-datum+4(2) }{ sy-datum(4) }|.
    <fs_recordb>-doc  = lv_date.
*"  Signature of the Intermediary
    <fs_recordb>-isign  = 0.
*"
    <fs_recordb>-fillcont1  = c_filler_a.

*"  Get Declarant Business Partner
    lv_bp = lo_main->m_get_bp(  EXPORTING it_supp    = lr_lifnr
                                CHANGING  ct_bp      = lt_bp ).

*"  Get Declaration Amount
    lo_main->m_get_amount( EXPORTING it_bp = lt_bp
                         CHANGING ct_amount = lt_amount ).

*"  Get Aquisition details
    IF rb_aqui IS NOT INITIAL.
*"    Get Daclarant Suppliers Fiscal code
      lv_txcode = lo_main->m_get_tax_code( EXPORTING it_bp       = lt_bp
                                                     iv_taxtype  = c_taxtype_2      "IT1
                                           CHANGING  ct_txcode   = lt_fcode ).
      IF lt_fcode IS NOT INITIAL.
*"      Get Daclarant Suppliers Vat
        lv_txcode = lo_main->m_get_tax_code( EXPORTING it_bp       = lt_bp
                                                       iv_taxtype  = c_taxtype_1    "IT0
                                             CHANGING  ct_txcode   = lt_vat ).
      ENDIF.
    ENDIF.

    DATA(lt_amount_tmp) = lt_amount.

    CLEAR lt_amount.
    LOOP AT lt_amount_tmp
      ASSIGNING FIELD-SYMBOL(<fs_amount>).
*"    Process only the indicated year
      IF <fs_amount>-zvalid_from(4) NE p_gjahr
      OR <fs_amount>-zvalid_to(4)   NE p_gjahr.
        CONTINUE.
      ENDIF.

      APPEND <fs_amount>
        TO lt_amount.
    ENDLOOP.

    SORT lt_amount
      BY partner_number
         zsuppcust_num
         zsequence
      DESCENDING.

*"  Get only the latest data
    DELETE ADJACENT DUPLICATES FROM lt_amount
       COMPARING partner_number
                 zsuppcust_num.

    LOOP AT lt_bp
      ASSIGNING FIELD-SYMBOL(<fs_bp>).

*"    Get Declaration Amounts
      READ TABLE lt_amount
        ASSIGNING <fs_amount>
        WITH KEY partner_number = <fs_bp>-businesspartner
                 zsuppcust_num  = <fs_bp>-supplier
        BINARY SEARCH.

      IF sy-subrc EQ 0.
        lv_index = lv_index + 1.

        IF lv_index GT 1.
          APPEND <fs_recordb>
            TO lt_brecord.

          CLEAR: <fs_recordb>-adfcode,
                 <fs_recordb>-advat,
                 <fs_recordb>-adlname,
                 <fs_recordb>-adfname,
                 <fs_recordb>-adfdenom.
        ENDIF.

*"      Telenatics protocol to be integrated 1
        IF rb_init IS INITIAL.
          <fs_recordb>-telpro1  = <fs_amount>-zintent_num.
        ENDIF.

*"      Format the amount to EUR
        WRITE <fs_amount>-zamount TO lv_amount2 CURRENCY c_eur.

        lv_amount3 = <fs_amount>-zamount.
        SHIFT lv_amount2 RIGHT DELETING TRAILING space.
        lv_amount = |{ lv_amount3+3(13) }{ lv_amount2+13(3) }|.
        <fs_recordb>-aamt = lv_amount.
      ELSE.
        CONTINUE.
      ENDIF.

      DATA(lw_bp_details) = lo_main->m_get_bp_details( EXPORTING iv_bp = <fs_bp>-businesspartner ).

      TRY.
*"        Get Fiscal Code for the supplier
          DATA(ls_fcode) =  lt_fcode[ partner = <fs_bp>-businesspartner ].

          <fs_recordb>-adfcode = ls_fcode-taxnum(16).

          TRY.
*"            Get Vat for the supplier
              DATA(ls_vat) = lt_vat[ partner = <fs_bp>-businesspartner ].
              <fs_recordb>-advat  = ls_vat-taxnum(16).
            CATCH cx_sy_itab_line_not_found.
*"                Do nothing
          ENDTRY.
        CATCH cx_sy_itab_line_not_found.
*"            Do nothing
      ENDTRY.

*"    Person
      IF lw_bp_details-type EQ c_person.
*"       Last Name
        <fs_recordb>-adlname = lw_bp_details-name_last.
*"       First name
        <fs_recordb>-adfname = lw_bp_details-name_first.

*"      Gender
        IF lw_bp_details-xsexf EQ abap_true.
          <fs_recordb>-adsex  = c_gender_f.       "Female
        ELSEIF lw_bp_details-xsexm EQ abap_true.
          <fs_recordb>-adsex  = c_gender_m.       "Male
        ENDIF.
      ELSE.
        CLEAR lv_butxt.
        lv_butxt = lo_main->m_get_denom_lfa1( iv_lifnr = <fs_bp>-supplier  ).
*"      Company Name
        <fs_recordb>-adfdenom = lv_butxt.
      ENDIF.
*"        Transaction Amount
      <fs_recordb>-tamt  = lv_tamnt.
    ENDLOOP.

    ct_recordb = lt_brecord.

*"  Totalal items
    rv_total_rec = lv_index.

    CLEAR lv_index.

  ENDMETHOD.

  METHOD m_fill_recordz.

    DATA:
      lt_recordz TYPE STANDARD TABLE OF ty_zrecord.

    rw_recordz-rectyp    = c_rectyp_z.
    rw_recordz-totrecb   = iv_total_rec.
    rw_recordz-fillcont1 = c_filler_a.

    APPEND rw_recordz
      TO lt_recordz.

    ct_recordz = lt_recordz.

  ENDMETHOD.

  METHOD m_initialization.

*"  Selection Screen Tab names
    tab1 = TEXT-t03.     "DoI Signer
    tab2 = TEXT-t04.     "DoI Options
    tab3 = TEXT-t07.     "Tax Payer

  ENDMETHOD.

  METHOD m_browse_local_directory.

    DATA:
      lv_title TYPE string.
*"  Browse Local Directory
    lv_title = TEXT-t08.

    cl_gui_frontend_services=>directory_browse( EXPORTING window_title   = lv_title
                                                          initial_folder = c_folder
                                                CHANGING  selected_folder = gv_path ).

    p_lpath = gv_path.

  ENDMETHOD.

  METHOD m_browse_unix_directory.

    CALL FUNCTION '/SAPDMC/LSM_F4_SERVER_FILE'
      EXPORTING
        directory        = ' '
      IMPORTING
        serverfile       = p_upath
      EXCEPTIONS
        canceled_by_user = 1
        OTHERS           = 2.

    IF sy-subrc NE 0.
    ENDIF.

  ENDMETHOD.

  METHOD m_process_data.

    DATA:
      lt_recordb TYPE STANDARD TABLE OF ty_brecord,
      lt_recorda TYPE STANDARD TABLE OF ty_arecord,
      lt_recordz TYPE STANDARD TABLE OF ty_zrecord,
      lt_text    LIKE it_text.

    DATA:
      lv_path   TYPE localfile,
      lv_suptyp TYPE char02,
      lv_user   TYPE string,
      lv_date   TYPE string,
      lv_udate  TYPE char10,
      lv_patht  TYPE string.

    lv_suptyp = p_suptyp.

    DATA(lo_main) = NEW lcl_main( ).    "Class Instance

*"  Get Record A Details
    DATA(lw_recorda) = lo_main->m_fill_recorda( EXPORTING iv_suptyp   = lv_suptyp
                                                CHANGING  ct_recorda  = lt_recorda  ).

*"  Get Record B Details
    DATA(lv_total_rec) = lo_main->m_fill_recordb( EXPORTING  iv_txcode   = lw_recorda-taxnum
                                                   CHANGING  ct_recordb  = lt_recordb ).


*"  Get Record Z Details
    DATA(lw_recordz) = lo_main->m_fill_recordz( EXPORTING iv_total_rec = lv_total_rec
                                                 CHANGING  ct_recordz  = lt_recordz  ).

    IF rb_local IS NOT INITIAL.
*"    Local directory
      lv_path = |{ p_lpath }{ c_slash }{ p_filen }{ c_ext }|.

*"    Download to local directory
*"    Append entries of record A
      lo_main->m_download_data( EXPORTING iv_lpath    = lv_path
                                 CHANGING ct_text     = lt_recorda ).
*"    Append entries of record B
      lo_main->m_download_data( EXPORTING iv_lpath    = lv_path
                                 CHANGING ct_text     = lt_recordb ).
*"    Append entries of record Z
      lo_main->m_download_data( EXPORTING iv_lpath    = lv_path
                                 CHANGING ct_text     = lt_recordz ).
    ELSE.
*"    Unix directory
      lv_path = |{ p_upath }{ c_bslash }{ p_filen }{ c_ext }|.

      OPEN DATASET lv_path FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.

      IF sy-subrc NE 0.
*"      Error accessing file path
        WRITE: / TEXT-m01,
                 lv_path.
        EXIT.
      ENDIF.

*"    Add line of record A
      LOOP AT lt_recorda
        ASSIGNING FIELD-SYMBOL(<fs_recorda>).
        TRANSFER <fs_recorda> TO lv_path.
      ENDLOOP.

*"    Add lines of record B
      LOOP AT lt_recordb
        ASSIGNING FIELD-SYMBOL(<fs_recordb>).
        TRANSFER <fs_recordb> TO lv_path.
      ENDLOOP.

*"    Add line of record Z
      LOOP AT lt_recordz
        ASSIGNING FIELD-SYMBOL(<fs_recordz>).
        TRANSFER <fs_recordz> TO lv_path.
      ENDLOOP.

      CLOSE DATASET lv_path.
    ENDIF.

*"  Get User full name
    SELECT SINGLE name_text
      FROM user_addrs
     WHERE bname EQ @sy-uname
      INTO @DATA(lv_fulln).

    IF sy-subrc EQ 0.
*"    Do Nothing
    ENDIF.

    WRITE sy-datum TO lv_udate.
*"  User
    lv_user  = | { TEXT-004 }{ sy-uname } - { lv_fulln }|.
*"  Date
    lv_date  = | { TEXT-005 }{ lv_udate }|.
*"  Directory
    lv_patht = | { TEXT-006 }{ lv_path }|.

    WRITE: / lv_user,
           / lv_date,
           / lv_patht.


  ENDMETHOD.

  METHOD m_download_data.

    DATA:
      lv_lpath TYPE string.

    lv_lpath = iv_lpath.

    cl_gui_frontend_services=>gui_download( EXPORTING filename = lv_lpath
                                                      filetype = c_filetyp
                                                      append   = abap_true
                                            CHANGING  data_tab = ct_text ).

    IF sy-subrc NE 0.
*"      Error accessing file path!
      MESSAGE s208(00) WITH TEXT-m01 DISPLAY LIKE c_error.
      LEAVE LIST-PROCESSING.
    ENDIF.

  ENDMETHOD.


ENDCLASS.
