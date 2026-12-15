*----------------------------------------------------------------------*
***INCLUDE ZFI_CREATE_IDOC_COUPA_INT_F01 .
*----------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*                        Change History Log
*----------------------------------------------------------------------*
*   Author      | Date        | Description                            *
*----------------------------------------------------------------------*
*  LTAG_EXT     | 10.03.2020  | DIOR Invoice France                    *
*               |             | Posting Date Update during MEC         *
*               |             | Ref: #D1EK927159                       *
*----------------------------------------------------------------------*
*  YSAV_EXT     | 16.02.2021  | Removal of unwanted CR_LF character.
*               |             |
*               |             | Ref.: YSAV_EXT_DCR5205
*----------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 03/10/2022
* Spec   : S/4HANA Code Remediation
*          Changed Select Single to Select Up to 1 Rows
*          Add Order by Primary Key in Select Statement
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 17/11/2022
* Spec   : SAST modifications
*        : Add auth check on filepath
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 23/11/2022
* Spec   : S/4HANA Code Remediation
*        : Update Hardcoded System ID
*-----------------------------------------------------------------------
* Author : HCOL_EXT - DS1K905832
* Date   : 24.03.2025
* Spec   : EFI302 Populate Budget Holder info in XREF1 field
*        : (only lines where XBILK is empty are updated)
*-----------------------------------------------------------------------

*&---------------------------------------------------------------------*
*&      Form  CREATE_IDOC
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM create_idoc USING pgs_header TYPE gty_header
                                  CHANGING pv_counter TYPE i.

* begin add AELY24072018

  DATA : lv_comp_code     TYPE bukrs.
  DATA : lv_sum_tva       TYPE bapicurr-bapicurr.
  DATA : w_counter_deb    TYPE i.
  DATA : w_counter_fin    TYPE i.
  DATA : lv_tax           TYPE bseg-mwskz.
  DATA : lv_amount        TYPE bseg-wrbtr.
*   begin add AELY05092018
  DATA : lv_waers         TYPE tcurc-waers.
  DATA : lv_tcurx_flag(1) TYPE c.
  DATA : lv_mwsbp(18)     TYPE c.
  DATA : ls_tcurx         TYPE tcurx.
*   end add AELY05092018

  DATA : lt_rtax1u15 TYPE TABLE OF rtax1u15.
  DATA : ls_rtax1u15 TYPE rtax1u15.

  CLEAR : lv_comp_code.
  CLEAR : lv_sum_tva.
  CLEAR : w_counter_deb.
  CLEAR : w_counter_fin.
  CLEAR : gt_taxcode.
  CLEAR : gt_taxcode2.
  CLEAR : gs_zallca015t_01.
* end add AELY24072018

* begin add AELY05092018
  CLEAR : gt_e1bpactx09.
  CLEAR : lv_waers.
  CLEAR : lv_tcurx_flag.
  CLEAR : lv_mwsbp.
  CLEAR : ls_tcurx.
* end add AELY05092018

*  DATA: l_id(6) TYPE c,
*        l_line_id(6) TYPE c,
*        l_line_number(4) TYPE c.

  DATA: lw_zallca015t_02 TYPE zallca015t_02.
  CONSTANTS: lc_zcode     LIKE  zallca015t_02-zcode VALUE 'COR028',
             lc_zdomain   LIKE zallca015t_02-zdomain VALUE 'MM',
             c_obj_type   TYPE zallca015e_data VALUE 'OBJ_TYPE',
*             c_gl_acc_tva   TYPE zallca015e_data VALUE 'GL_ACC_TVA',  "+AELY24072018     "-AELY05092018
             c_obj_sys    TYPE zallca015e_data  VALUE 'OBJ_SYS',
             c_bus_act    TYPE zallca015e_data  VALUE 'BUS_ACT',
             c_username   TYPE zallca015e_data  VALUE 'USERNAME',
             c_doc_type   TYPE zallca015e_data  VALUE 'DOC_TYPE',
             c_mwskz      TYPE zallca015e_data  VALUE 'MWSKZ',
             c_acpi_zterm TYPE zallca015e_data  VALUE 'ACPI_ZTERM',
             c_waers_iso  TYPE zallca015e_data  VALUE 'WAERS_ISO',
             c_waers      TYPE zallca015e_data  VALUE 'WAERS',
             c_edi_direct TYPE zallca015e_data  VALUE 'EDI_DIRECT',
             c_edi_mestyp TYPE zallca015e_data  VALUE 'EDI_MESTYP',
             c_edi_idoctp TYPE zallca015e_data  VALUE 'EDI_IDOCTP',
             c_0200       TYPE bukrs VALUE '0200',
             c_0700       TYPE bukrs VALUE '0700',
             c_0900       TYPE bukrs VALUE '0900',
             c_0800       TYPE bukrs VALUE '0800'.          "DCR2414(+)

  FIELD-SYMBOLS: <fs_field> TYPE any.
  DATA: lv_field TYPE zallca015e_data.

  DATA: l_idocnb  LIKE  edidc-docnum.

* Start of Insert LTAG_EXT 10.03.2020 D1EK927159
  DATA: vl_bukrs  TYPE zkey,
        lv_cocode TYPE bukrs,
        lv_budat  TYPE budat.
* End   of Insert LTAG_EXT 10.03.2020 D1EK927159

  CLEAR pv_counter.
  CLEAR: gst_edidc,
         gst_edidd.

  REFRESH: gt_edidd,
           gt_edidc.

* begin add AELY05092018
  lv_waers = pgs_header-currency.

  SELECT SINGLE * INTO ls_tcurx
    FROM tcurx
   WHERE currkey EQ lv_waers.

  IF sy-subrc EQ 0.
    lv_tcurx_flag = 'X'.
  ENDIF.
* end add AELY05092018

*// Start of Modification - SREY - 22Feb2018
  SELECT * FROM zallca015t_01
    INTO TABLE it_zallca015t_01
    WHERE zcode   EQ lc_zcode
      AND zdomain EQ lc_zdomain
    ORDER BY PRIMARY KEY. " <+> <APET_EXT 03/10/2022 DS1K900004>
  IF sy-subrc EQ 0.
  ENDIF.
*// End of Modification - SREY - 22Feb2018


* BEGIN OF DS1K901826
  CONSTANTS:
    lc_tvarvc_c TYPE rvari_vnam VALUE 'Z_INVCOUPA_TAX_SPLIT_COUNTRY',
    lc_tvarvc_t TYPE rvari_vnam VALUE 'Z_INVCOUPA_TAX_SPLIT_TAX'.
  DATA:
    lr_country    TYPE RANGE OF bukrs,
    ls_country    LIKE LINE OF lr_country,
    lr_tax        TYPE RANGE OF mwskz,
    ls_tax        LIKE LINE OF lr_tax,
    ls_idoc_data  TYPE edi_dd40,
    ls_idoc_data2 TYPE edi_dd40,
    ls_e1bpacgl09 TYPE e1bpacgl09,
    ls_e1bpaccr09 TYPE e1bpaccr09,
    lv_tabix      TYPE sytabix,
    lv_tabix_tc   TYPE sytabix,
    lv_tabix_pr   TYPE sytabix,
    lv_do_nvv     TYPE c,
    lv_tc_nvv     TYPE c,
    lt_ftaxp_s    TYPE TABLE OF ftaxp,
    ls_ftaxp_s    TYPE ftaxp,
    ls_edidd      TYPE edidd,
    ls_edidd2     TYPE edidd,
    lv_mwskz      TYPE mwskz,
    lt_taxcode_t  TYPE TABLE OF ty_taxcode..

  SELECT sign opti AS option low high
    FROM tvarvc
    INTO CORRESPONDING FIELDS OF TABLE lr_country
    WHERE name EQ lc_tvarvc_c.
  LOOP AT lr_country INTO ls_country WHERE sign = ' ' OR option = ' '.
    ls_country-sign = 'I'.
    ls_country-option = 'EQ'.
    MODIFY lr_country FROM ls_country INDEX sy-tabix.
  ENDLOOP.


  SELECT sign opti AS option low high
    FROM tvarvc
    INTO CORRESPONDING FIELDS OF TABLE lr_tax
    WHERE name EQ lc_tvarvc_t.
  LOOP AT lr_tax INTO ls_tax WHERE sign = ' ' OR option = ' '.
    ls_tax-sign = 'I'.
    ls_tax-option = 'EQ'.
    MODIFY lr_tax FROM ls_tax INDEX sy-tabix.
  ENDLOOP.
* END OF DS1K901826

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_obj_type.
  IF sy-subrc = 0.
    gst_e1bpache09-obj_type = wa_zallca015t_01-zoutput1.
  ENDIF.

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_obj_sys.
  IF sy-subrc = 0.
    gst_e1bpache09-obj_sys = wa_zallca015t_01-zoutput1.
  ENDIF.

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_bus_act.
  IF sy-subrc = 0.
    gst_e1bpache09-bus_act = wa_zallca015t_01-zoutput1.
  ENDIF.

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_username.
  IF sy-subrc = 0.
    gst_e1bpache09-username = wa_zallca015t_01-zoutput1.
  ENDIF.

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_doc_type.
  IF sy-subrc = 0.
    gst_e1bpache09-doc_type = wa_zallca015t_01-zoutput1.
  ENDIF.

  gst_e1bpache09-header_txt  = pgs_header-title. ""Coupa CSV file: Header – Title
  REPLACE ALL OCCURRENCES OF '-' IN pgs_header-submitted_at WITH space.
  gst_e1bpache09-doc_date = pgs_header-submitted_at. "Coupa CSV file: Header - Submitted-at
  gst_e1bpache09-ref_doc_no = pgs_header-id. "Coupa CSV file: Header – ID

*  gst_e1bpache09-currency_iso = pgs_header-currency. "'EUR'. "Mapping table: COA – Currency

  READ TABLE gt_lines INTO gs_lines WITH KEY id = pgs_header-id.
  IF sy-subrc = 0.
    gst_e1bpache09-comp_code = gs_lines-chart_of_account(4).  "Mapping table: COA - Company Code
    CLEAR gs_lines.
    lv_comp_code = gst_e1bpache09-comp_code.  "+AELY24072018
  ENDIF.

  CLEAR wa_zallca015t_01.
  READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata   = c_waers
                                                             zinput1 = gst_e1bpache09-comp_code.
  IF sy-subrc = 0.
    "Details for Company Code
    gs_zallca015t_01 = wa_zallca015t_01.  "+AELY24072018
  ENDIF.

*Start of Insert LTAG_EXT 10.03.2020 D1EK927159
*Shift Posting Date if necessary during MEC
  vl_bukrs = lv_comp_code.
  lv_cocode = lv_comp_code.

  CALL FUNCTION 'ZBC_SPECIFIC_ACTIVATE'
    EXPORTING
      task_code            = 'CFI15'
      act_key1             = vl_bukrs  "company code
    EXCEPTIONS
      task_code_missing    = 1
      single_access_failed = 2
      OTHERS               = 3.
  IF sy-subrc EQ 0.
    lv_budat = sy-datum.
    CALL FUNCTION 'ZFI_ACCOUNTING_DATE_SHIFT'
      EXPORTING
        bukrs = lv_cocode
      CHANGING
        budat = lv_budat.

    gst_e1bpache09-pstng_date = lv_budat.

  ELSE.
*End   of Insert LTAG_EXT 10.03.2020 D1EK927159

    gst_e1bpache09-pstng_date = sy-datum. "SAP integration date

*Start of Insert LTAG_EXT 10.03.2020 D1EK927059
  ENDIF.
*End   of Insert LTAG_EXT 10.03.2020 D1EK927059

  gst_edidd-segnam = 'E1BPACHE09'.
  gst_edidd-sdata = gst_e1bpache09.
  APPEND gst_edidd TO gt_edidd.
  CLEAR gst_edidd.

  pv_counter = pv_counter + 1.  "+AELY24072018

*  SORT gt_line2 BY id line_id.   "line_number.
  LOOP AT gt_lines INTO gs_lines WHERE id = pgs_header-id.


    pv_counter = pv_counter + 1.

    "CGL
    gst_e1bpacgl09-itemno_acc =  gs_lines-line_number. "Coupa CSV file: Line – Line-Number + 1 "'0000000001'.
    PERFORM convert_with_zero CHANGING gst_e1bpacgl09-itemno_acc.
    gst_e1bpacgl09-gl_account = gs_lines-account_seg4. " Coupa CSV file: Line – Account-Segmen<t-4

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = gst_e1bpacgl09-gl_account
      IMPORTING
        output = gst_e1bpacgl09-gl_account.

    "gst_e1bpacgl09-tax_code = 'V0'. "Test only.  "Mapping table: COA – VAT Code (cf. § 4)
*    gst_e1bpacgl09-tax_code = wa_zallca015t_01-zoutput2.     "-AELY24072018
* begin add AELY24072018
    IF gs_lines-custom_field4 IS NOT INITIAL.
      gst_e1bpacgl09-tax_code = gs_lines-custom_field4+2(2).
    ELSE.
      gst_e1bpacgl09-tax_code = wa_zallca015t_01-zoutput2.
    ENDIF.

    SELECT SINGLE * FROM t001
      INTO gs_t001
      WHERE bukrs = lv_comp_code.

    IF sy-subrc = 0.

      DATA : lt_ftaxp       TYPE TABLE OF ftaxp.
      DATA : ls_ftaxp       TYPE ftaxp.
      DATA : lv_lines       TYPE i.

      CLEAR : lv_lines.

      CALL FUNCTION 'GET_TAX_PERCENTAGE'
        EXPORTING
          aland   = gs_t001-land1
          datab   = sy-datum
          mwskz   = gst_e1bpacgl09-tax_code
          txjcd   = '*'
        TABLES
          t_ftaxp = lt_ftaxp
        EXCEPTIONS
          OTHERS  = 1.

      IF  sy-subrc = 0
      AND lt_ftaxp[] IS NOT INITIAL.

        lv_lines = lines( lt_ftaxp ).


*       BEGIN OF DS1K901826
        IF lv_comp_code IN lr_country AND gst_e1bpacgl09-tax_code IN lr_tax.
          lt_ftaxp_s[] = lt_ftaxp[].
          lv_mwskz = gst_e1bpacgl09-tax_code.
          lv_amount = gs_lines-amount.
          CALL FUNCTION 'CALCULATE_TAX_FROM_GROSSAMOUNT'
            EXPORTING
              i_bukrs                   = lv_comp_code
              i_mwskz                   = lv_mwskz
              i_waers                   = pgs_header-currency(5)
              i_wrbtr                   = lv_amount
            TABLES
              t_mwdat                   = lt_rtax1u15
            EXCEPTIONS
              bukrs_not_found           = 1
              country_not_found         = 2
              mwskz_not_defined         = 3
              mwskz_not_valid           = 4
              account_not_found         = 5
              different_discount_base   = 6
              different_tax_base        = 7
              txjcd_not_valid           = 8
              not_found                 = 9
              ktosl_not_found           = 10
              kalsm_not_found           = 11
              parameter_error           = 12
              knumh_not_found           = 13
              kschl_not_found           = 14
              unknown_error             = 15
              amounts_too_large_for_tax = 16
              tdt_error                 = 17
              txa_error                 = 18
              OTHERS                    = 19.
          IF sy-subrc <> 0.
            FREE lt_rtax1u15[].
          ENDIF.
          LOOP AT lt_ftaxp INTO ls_ftaxp.
            lv_sum_tva = 0.
            gs_taxcode-id             = pgs_header-id.
            gs_taxcode-line           = gs_lines-line_number.
            READ TABLE lt_rtax1u15 INTO ls_rtax1u15 WITH KEY kschl = ls_ftaxp-kschl.
            IF sy-subrc IS INITIAL.
              gs_taxcode-amountht       = ls_rtax1u15-kawrt.
              gs_taxcode-taxcode        = gst_e1bpacgl09-tax_code.
              gs_taxcode-mwsbp          = ls_rtax1u15-wmwst.
            ENDIF.
            gs_taxcode-comment = ls_ftaxp-kschl.
            append gs_taxcode TO gt_taxcode.
            CLEAR gs_taxcode-line.
            collect gs_taxcode into lt_taxcode_t.
            CLEAR gs_taxcode.
          ENDLOOP.

        ELSE.
*       END OF DS1K901826

          LOOP AT lt_ftaxp INTO ls_ftaxp.

            gs_taxcode-id             = pgs_header-id.
            gs_taxcode-line           = gs_lines-line_number.
            lv_sum_tva                = lv_sum_tva + ( gs_lines-amount - ( gs_lines-amount / ( 1 + ( ls_ftaxp-kbetr / 1000 ) ) ) ).   "gs_lines-amount is TTC amount
            gs_taxcode-taxcode        = gst_e1bpacgl09-tax_code.
            gs_taxcode-mwsbp          = gs_lines-amount - ( gs_lines-amount / ( 1 + ( ls_ftaxp-kbetr / 1000 ) ) ).
* begin add AELY05092018
            IF lv_tcurx_flag IS NOT INITIAL.
              WRITE gs_taxcode-mwsbp TO lv_mwsbp NO-GROUPING ROUND 0 DECIMALS ls_tcurx-currdec.
              gs_taxcode-mwsbp = lv_mwsbp.
            ENDIF.
* end add AELY05092018
            gs_taxcode-amountht       = gs_lines-amount - gs_taxcode-mwsbp.
            APPEND gs_taxcode TO gt_taxcode.
            CLEAR gs_taxcode.

          ENDLOOP.
*       BEGIN OF DS1K901826
        ENDIF.
*       END OF DS1K901826

      ENDIF.

    ENDIF.

* begin delete AELY05092018
*    gt_taxcode2 = gt_taxcode.
*    DELETE ADJACENT DUPLICATES FROM gt_taxcode2 COMPARING ID taxcode.
*    SORT gt_taxcode2 BY taxcode.
* end delete AELY05092018

* end add AELY24072018

    gst_e1bpacgl09-costcenter = gs_lines-account_seg1. "Coupa CSV file: Line – Account-Segment-1
    gst_e1bpacgl09-item_text = gs_lines-description. "Coupa CSV file: Line – Description
    gst_e1bpacgl09-alloc_nmbr = gs_lines-exp_cat_name. "Coupa CSV file: line – Expense-Category-Name

    IF pgs_header-custom_field2 IS NOT INITIAL AND "gs_lines-account_seg4
       ( gst_e1bpache09-comp_code EQ c_0200 OR
         gst_e1bpache09-comp_code EQ c_0700 OR
*         gst_e1bpache09-comp_code EQ c_0900 OR       "-AELY05092018
         gst_e1bpache09-comp_code EQ c_0800 ).              "DCR2414(+)

      gst_e1bpacgl09-orderid = pgs_header-custom_field2.
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = gst_e1bpacgl09-orderid
        IMPORTING
          output = gst_e1bpacgl09-orderid.

    ELSE.
      SHIFT gs_lines-account_seg2 LEFT DELETING LEADING space.
      gst_e1bpacgl09-orderid = gs_lines-account_seg2.
    ENDIF.

*Begin of insertion - HCOL_EXT - PAPI-1772 - DS1K905832
*   Map Budget Holder to BAPI structure
    CONDENSE gs_lines-account_seg6 NO-GAPS.
    gst_e1bpacgl09-ref_key_1 = gs_lines-account_seg6.
*End of insertion - HCOL_EXT - PAPI-1772 - DS1K905832

    gst_edidd-segnam = 'E1BPACGL09'.
    gst_edidd-sdata = gst_e1bpacgl09.
    APPEND gst_edidd TO gt_edidd.
    CLEAR gst_edidd.
    CLEAR gst_e1bpacgl09.

*    ENDIF.
  ENDLOOP. "CGL-UP

* begin add AELY05092018
  gt_taxcode2 = gt_taxcode.
  SORT gt_taxcode2 BY id taxcode.
  DELETE ADJACENT DUPLICATES FROM gt_taxcode2 COMPARING id taxcode.
* end add AELY05092018

  CLEAR gst_e1bpache09.
*  **CAP==================================================================
*  gst_e1bpacap09-itemno_acc =  pv_counter + 1.   "'0000000001'. "gs_lines-line_number + 1. "-AELY24072018
  gst_e1bpacap09-itemno_acc =  pv_counter.   "'0000000001'. "+AELY24072018
  gv_count_vendor = pv_counter.  "+AELY24072018

  PERFORM convert_with_zero CHANGING gst_e1bpacap09-itemno_acc.
  gst_e1bpacap09-vendor_no = pgs_header-custom_field1."exp_by_emp_no. " Coupa CSV file: Header – Custom Field 2

  gst_e1bpacap09-pmnttrms = wa_zallca015t_01-zoutput3.
  "gst_e1bpacap09-pmnttrms = '0001'.

  gst_e1bpacap09-bline_date = sy-datum. "pgs_header-approval_date. " Coupa CSV file: Header –StatusApprobation date

  gst_e1bpacap09-item_text = pgs_header-title. " Coupa CSV file: Header – Title

  gst_edidd-segnam = 'E1BPACAP09'.
  gst_edidd-sdata = gst_e1bpacap09.
  APPEND gst_edidd TO gt_edidd.
  CLEAR: gst_edidd.
  CLEAR gst_e1bpacap09.

* begin add AELY24072018
  pv_counter = pv_counter + 1.

  LOOP AT gt_taxcode2 INTO gs_taxcode WHERE id EQ pgs_header-id.

    CLEAR lv_tax.
    CLEAR lv_amount.
    lv_tax = gs_taxcode-taxcode.

    LOOP AT gt_lines INTO gs_lines
      WHERE id                  EQ pgs_header-id
        AND custom_field4+2(2)  EQ lv_tax.
      lv_amount = lv_amount + gs_lines-amount.
    ENDLOOP.

***************************************************************
*E1BPACTX09 Tax item
***************************************************************
    CLEAR wa_e1bpactx09.
    CLEAR gs_e1bpactx09.      "+AELY05092018

    wa_e1bpactx09-itemno_acc = pv_counter.
    PERFORM convert_with_zero CHANGING wa_e1bpactx09-itemno_acc.

    CALL FUNCTION 'CALCULATE_TAX_FROM_NET_AMOUNT'
      EXPORTING
        i_bukrs           = lv_comp_code
        i_mwskz           = lv_tax
        i_waers           = pgs_header-currency(5)
        i_wrbtr           = lv_amount
      TABLES
        t_mwdat           = lt_rtax1u15
      EXCEPTIONS
        bukrs_not_found   = 1
        country_not_found = 2
        mwskz_not_defined = 3
        mwskz_not_valid   = 4
        ktosl_not_found   = 5
        kalsm_not_found   = 6
        parameter_error   = 7
        knumh_not_found   = 8
        kschl_not_found   = 9
        unknown_error     = 10
        account_not_found = 11
        txjcd_not_valid   = 12
        OTHERS            = 13.
    IF  sy-subrc = 0
    AND lt_rtax1u15[] IS NOT INITIAL.

      LOOP AT lt_rtax1u15 INTO ls_rtax1u15.

*       TVA à 0% on le prend pas en compte
        CHECK ls_rtax1u15-msatz IS NOT INITIAL.

        wa_e1bpactx09-itemno_acc = pv_counter.

        PERFORM convert_with_zero CHANGING wa_e1bpactx09-itemno_acc.
* begin delete AELY05092018
*        CLEAR wa_zallca015t_01.
*
*        READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_gl_acc_tva.
*        IF sy-subrc = 0.
*          wa_e1bpactx09-gl_account = wa_zallca015t_01-zoutput1.
*        ENDIF.
* end delete AELY05092018
        wa_e1bpactx09-gl_account  = ls_rtax1u15-hkont.    "+AELY05092018

        wa_e1bpactx09-cond_key    = ls_rtax1u15-kschl.
        wa_e1bpactx09-acct_key    = ls_rtax1u15-ktosl.
        wa_e1bpactx09-tax_code    = lv_tax.
        wa_e1bpactx09-tax_rate    = 1.

        gst_edidd-segnam = 'E1BPACTX09'.
        gst_edidd-sdata  = wa_e1bpactx09.
        APPEND wa_e1bpactx09 TO gt_e1bpactx09.
        APPEND gst_edidd TO gt_edidd.
        pv_counter = pv_counter + 1.

      ENDLOOP.

    ENDIF.

  ENDLOOP.
*
*  pv_counter = pv_counter - 1.

  wa_zallca015t_01 = gs_zallca015t_01. "work area used after

* end add AELY24072018

*  SORT gt_line2 BY id line_id.
  LOOP AT gt_lines INTO gs_lines WHERE id = pgs_header-id.

*    CLEAR: l_id,
*          l_line_id,
*          l_line_number.
*
*    MOVE: gs_line2-id TO l_id ,
*          gs_line2-line_id TO l_line_id,
*          gs_line2-line_number TO l_line_number.
*
*    SHIFT l_id LEFT DELETING LEADING space.
*    SHIFT l_line_id LEFT DELETING LEADING space.
*    SHIFT l_line_number LEFT DELETING LEADING space.
*
*    READ TABLE gt_lines INTO gs_lines WITH KEY id          = l_id
*                                               line_id     = l_line_id
*                                               line_number = l_line_number
*                                               created_at  = gs_line2-created_at.
*    IF sy-subrc = 0.
**CGL-LOW?=============================================================
    gst_e1bpaccr09-itemno_acc = gs_lines-line_number. "'0000000001'

    PERFORM convert_with_zero CHANGING  gst_e1bpaccr09-itemno_acc.

    " begin add AELY24072018

    CLEAR gs_taxcode.

*   BEGIN OF DS1K901826
    IF lv_comp_code IN lr_country AND lv_tax IN lr_tax.
      gst_e1bpaccr09-amt_doccur = gs_lines-amount.
      LOOP AT gt_taxcode INTO gs_taxcode WHERE id = pgs_header-id
                                           AND line = gs_lines-line_number.
        gst_e1bpaccr09-amt_doccur = gst_e1bpaccr09-amt_doccur - gs_taxcode-mwsbp.
      ENDLOOP.
    ELSE.
*   END OF DS1K901826

      READ TABLE gt_taxcode INTO gs_taxcode
      WITH KEY id   = pgs_header-id
               line = gs_lines-line_number.

      IF sy-subrc EQ 0.
        gst_e1bpaccr09-amt_doccur = gs_lines-amount - gs_taxcode-mwsbp.
      ELSE.
        gst_e1bpaccr09-amt_doccur = gs_lines-amount.
      ENDIF.
      " end add AELY24072018

*   BEGIN OF DS1K901826
    ENDIF.
*   END OF DS1K901826



*    gst_e1bpaccr09-amt_doccur = gs_lines-amount. " Coupa CSV file: Header – total    "-AELY24072018
    gst_e1bpaccr09-currency_iso = pgs_header-currency. " Mapping table: COA – Currency

    gst_edidd-segnam = 'E1BPACCR09'.
    gst_edidd-sdata = gst_e1bpaccr09.
    APPEND gst_edidd TO gt_edidd.
    CLEAR gst_edidd.
    CLEAR gst_e1bpaccr09.
*    ENDIF.
**=================================================================
  ENDLOOP.

**CAP?
  gst_e1bpaccr09-itemno_acc = gv_count_vendor. "'0000000001'. "gs_lines-line_number.  "Coupa CSV file: Line – Line-Number + 1

  PERFORM convert_with_zero CHANGING gst_e1bpaccr09-itemno_acc.
  gst_e1bpaccr09-amt_doccur = gs_header-total. "gs_lines-amount. "Coupa CSV file: Line – Amount
  gst_e1bpaccr09-amt_doccur = gst_e1bpaccr09-amt_doccur * -1.

  SHIFT gst_e1bpaccr09-amt_doccur LEFT DELETING LEADING space.

  gst_e1bpaccr09-currency_iso = pgs_header-currency.

  gst_edidd-segnam = 'E1BPACCR09'.
  gst_edidd-sdata = gst_e1bpaccr09.
  APPEND gst_edidd TO gt_edidd.
  CLEAR: gst_edidd.
  CLEAR gst_e1bpaccr09.

* begin add AELY24072018
**********************************************************************
* >>>     Segment Name for tax amounts E1BPACCR09
**********************************************************************

  w_counter_fin = lines( gt_taxcode2 ).

  if lv_comp_code in lr_country.
  loop at gt_taxcode2 into gs_taxcode.
    if gs_taxcode-taxcode IN lr_tax.
      w_counter_fin  = w_counter_fin  + 1.
    endif.
  endloop.
  endif.

  w_counter_deb = gv_count_vendor + 1.
  w_counter_fin = w_counter_fin + w_counter_deb - 1.

  WHILE w_counter_deb <= w_counter_fin.

    CLEAR : gs_e1bpactx09.
    gst_e1bpaccr09-itemno_acc = w_counter_deb.
    PERFORM convert_with_zero CHANGING gst_e1bpaccr09-itemno_acc.

    READ TABLE gt_e1bpactx09 INTO gs_e1bpactx09 WITH KEY itemno_acc = gst_e1bpaccr09-itemno_acc.

    IF sy-subrc = 0 and gs_e1bpactx09-acct_key <> 'NVV'.

      gst_e1bpaccr09-currency_iso = pgs_header-currency.



*     BEGIN OF DS1K901826
      FREE: lv_do_nvv.
*     END OF DS1K901826

      LOOP AT gt_taxcode INTO gs_taxcode
        WHERE id      = pgs_header-id
          AND taxcode = gs_e1bpactx09-tax_code.

        gst_e1bpaccr09-amt_doccur = gst_e1bpaccr09-amt_doccur + gs_taxcode-mwsbp.
        gst_e1bpaccr09-amt_base   = gst_e1bpaccr09-amt_base + gs_taxcode-amountht.
*       BEGIN OF DS1K901826
        IF lv_comp_code IN lr_country AND gs_taxcode-taxcode IN lr_tax.
          lv_do_nvv = 'X'.
        ENDIF.
*       END OF DS1K901826
      ENDLOOP.

      IF lv_do_nvv IS INITIAL.
        gst_edidd-segnam = 'E1BPACCR09'.
        gst_edidd-sdata = gst_e1bpaccr09.
        APPEND gst_edidd TO gt_edidd.
        CLEAR gst_edidd.
        CLEAR gst_e1bpaccr09.
      ENDIF.

*     BEGIN OF DS1K901826
      IF lv_do_nvv IS NOT INITIAL.
        LOOP AT lt_taxcode_t INTO gs_taxcode WHERE id = pgs_header-id
                                             AND taxcode = gs_e1bpactx09-tax_code.
          lv_tabix_tc = sy-tabix.
          FREE: lv_tc_nvv.
          READ TABLE lt_rtax1u15 INTO ls_rtax1u15 WITH KEY kschl(4) = gs_taxcode-comment(4).
          IF sy-subrc IS INITIAL AND ls_rtax1u15-ktosl = 'NVV'.
            lv_tc_nvv = 'X'.
          ENDIF.
          FREE: gs_taxcode-comment.
          MODIFY gt_taxcode FROM gs_taxcode INDEX lv_tabix_tc.
          FREE: gst_e1bpaccr09.
          IF lv_tc_nvv is INITIAL.
            gst_e1bpaccr09-itemno_acc = w_counter_deb.
            PERFORM convert_with_zero CHANGING gst_e1bpaccr09-itemno_acc.
          ELSE.
            gst_e1bpaccr09-itemno_acc = w_counter_deb + 1.
            PERFORM convert_with_zero CHANGING gst_e1bpaccr09-itemno_acc.
          ENDIF.
          gst_e1bpaccr09-currency_iso = pgs_header-currency.

          gst_e1bpaccr09-amt_doccur = gs_taxcode-mwsbp.
          gst_e1bpaccr09-amt_base   = gs_taxcode-amountht.
          gst_edidd-segnam = 'E1BPACCR09'.
          gst_edidd-sdata = gst_e1bpaccr09.
          APPEND gst_edidd TO gt_edidd.
          CLEAR gst_edidd.
          CLEAR gst_e1bpaccr09.
          IF lv_tc_nvv IS NOT INITIAL.
*           Do Prorata distribution for 6* accounts
            LOOP AT gt_edidd INTO ls_edidd WHERE segnam = 'E1BPACGL09'.
              MOVE ls_edidd-sdata TO gst_e1bpacgl09.
              IF gst_e1bpacgl09-gl_account(5) = '00006'  AND gst_e1bpacgl09-tax_code = gs_taxcode-taxcode.
                LOOP AT gt_edidd INTO ls_edidd2 WHERE segnam = 'E1BPACCR09'.
                  MOVE ls_edidd2-sdata TO ls_e1bpaccr09.
                  lv_tabix_pr = sy-tabix.
                  IF ls_e1bpaccr09-itemno_acc = gst_e1bpacgl09-itemno_acc.
                    ls_e1bpaccr09-amt_doccur = ls_e1bpaccr09-amt_doccur * ( gs_taxcode-mwsbp / gs_taxcode-amountht + 1 ).
                    MOVE ls_e1bpaccr09 TO ls_edidd2-sdata.
                    MODIFY gt_edidd FROM ls_edidd2 INDEX lv_tabix_pr.
                  ENDIF.
                ENDLOOP.
              ENDIF.
            ENDLOOP.
            FREE: gst_edidd, gst_e1bpacgl09.
          ENDIF.

        ENDLOOP.
      ENDIF.
*     END OF DS1K901826

    ENDIF.

    w_counter_deb = w_counter_deb + 1.

  ENDWHILE.
* end add AELY24072018

  IF gt_edidd[] IS NOT INITIAL.

    CLEAR gst_edidc.

    CLEAR wa_zallca015t_01.
    READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_edi_direct.
    IF sy-subrc = 0.
      gst_edidc-direct =  wa_zallca015t_01-zoutput1.
      "gst_edidc-direct =  '2'.
    ENDIF.

    CLEAR wa_zallca015t_01.
    READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_edi_mestyp.
    IF sy-subrc = 0.
      gst_edidc-mestyp = wa_zallca015t_01-zoutput1.
      "gst_edidc-mestyp = 'ACC_DOCUMENT'.
    ENDIF.

    CLEAR wa_zallca015t_01.
    READ TABLE it_zallca015t_01 INTO wa_zallca015t_01 WITH KEY zdata = c_edi_idoctp.
    IF sy-subrc = 0.
      gst_edidc-idoctp = wa_zallca015t_01-zoutput1.
      "gst_edidc-idoctp = 'ACC_DOCUMENT03'.
    ENDIF.
*<<START OF MODIFY APET_EXT 03/10/2022 DS1K900004>>
*    SELECT SINGLE *
*       FROM zallca015t_02
*       INTO lw_zallca015t_02
*       WHERE zcode   = 'DEV030'
*       AND   zdomain = sy-sysid(2).
    SELECT zoutput1,
      zoutput2,
      zoutput3
      UP TO 1 ROWS
      FROM zallca015t_01
      INTO ( @DATA(lv_out1), @DATA(lv_out2), @DATA(lv_out3) )
      WHERE zcode = 'DEV038'
      AND zdomain = 'XX'
      AND zdata = 'IDOC'
      AND zinput1 = @sy-sysid
      AND zinput2 = 'ZFI_CREATE'
      ORDER BY PRIMARY KEY.
    ENDSELECT.
*<<END OF MODIFY APET_EXT 03/10/2022 DS1K900004>>
    IF sy-subrc = 0.
*** BEGIN OF CHANGE APET_EXT 23/11/2022 DS1K900004
*      gst_edidc-rcvpor = lw_zallca015t_02-zdata.
*      gst_edidc-rcvprn = lw_zallca015t_02-zdesc.
*      CASE sy-sysid .
*        WHEN 'D1E'.
*          gst_edidc-sndpor = 'COUPA001'.
*          gst_edidc-sndprn = 'ZCOUPA'.
*          gst_edidc-sndprt = 'LS'.
*          gst_edidc-rcvprt = 'LS'.
*        WHEN 'Q1E'.
*          gst_edidc-sndpor = 'COUPA003'.
*          gst_edidc-sndprn = 'ZCOUPA'.
*          gst_edidc-sndprt = 'LS'.
*          gst_edidc-rcvprt = 'LS'.
*        WHEN 'T1E'.
*          gst_edidc-sndpor = 'COUPA001'.
*          gst_edidc-sndprn = 'ZCOUPA'.
*          gst_edidc-sndprt = 'LS'.
*          gst_edidc-rcvprt = 'LS'.
*        WHEN 'P1E'.
*          gst_edidc-sndpor = 'COUPA001'.
*          gst_edidc-sndprn = 'ZCOUPA'.
*          gst_edidc-sndprt = 'LS'.
*          gst_edidc-rcvprt = 'LS'.
*        WHEN OTHERS  .
*      ENDCASE.
      gst_edidc-rcvpor = lv_out1.
      gst_edidc-rcvprn = lv_out2.
      gst_edidc-sndpor = lv_out3.
      gst_edidc-sndprn = 'ZCOUPA'.
      gst_edidc-sndprt = 'LS'.
      gst_edidc-rcvprt = 'LS'.
*** END OF CHANGE APET_EXT 23/11/2022 DS1K900004
    ENDIF.

    CALL FUNCTION 'IDOC_WRITE_AND_START_INBOUND'
      EXPORTING
        i_edidc        = gst_edidc
        do_commit      = 'X' "space
      IMPORTING
        docnum         = l_idocnb
*       ERROR_BEFORE_CALL_APPLICATION =
      TABLES
        i_edidd        = gt_edidd
      EXCEPTIONS
        idoc_not_saved = 1
        OTHERS         = 2.

    IF sy-subrc <> 0.
      gv_error_indicator = 'X'.
    ELSE.
      READ TABLE gt_edidc INTO gst_edidc INDEX 1.
      IF sy-subrc = 0.
*     Set log data
        syst-msgid = gc_msgclass.
        syst-msgno = '016'.
        syst-msgty = gc_s.
        syst-msgv1 = gst_edidc-docnum.
        PERFORM protocol_update.
      ENDIF.
    ENDIF.
    REFRESH gt_edidd.
    REFRESH gt_edidc.
  ENDIF.

ENDFORM.                    " CREATE_IDOC

*&---------------------------------------------------------------------*
*&      Form  PROCESS_INPUT_FILE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM process_input_file .

  DATA:
    lv_separator TYPE c LENGTH 5 VALUE '&SEP&'.

  CLEAR: t_baby[], w_baby, w_ccode.  "(+)RCA08072019

  gt_tab2[] = gt_tab[]. "ACS070317++

  LOOP AT gt_tab INTO wa_itab.


** Start of INSERT - MLF010217
*    "replace the comma separator because sometimes
*    "comma(,) is used in 'Description' field
*Start of Mod RCA08022019
*    REPLACE ALL OCCURRENCES OF '",' IN wa_itab-col1 WITH lv_separator.
    REPLACE ALL OCCURRENCES OF '"|' IN wa_itab-col1 WITH lv_separator.
*End of Mod RCA08022019
    REPLACE ALL OCCURRENCES OF '"' IN wa_itab-col1 WITH space.
** End of INSERT - MLF010217


    IF wa_itab(8) CP '*Header*'.

      REPLACE ALL OCCURRENCES OF '"' IN wa_itab-col1 WITH space.
* Start of Insert - ACS070317++
      LOOP AT gt_tab2 INTO wa_itab2 FROM sy-tabix.
        IF wa_itab2-col1(10) CP '*Line*'.
          EXIT.
        ELSE.
*Start of Mod RCA08022019
*          REPLACE ALL OCCURRENCES OF '",' IN wa_itab2-col1 WITH lv_separator.
          REPLACE ALL OCCURRENCES OF '"|' IN wa_itab2-col1 WITH lv_separator.
*End of Mod RCA08022019
          REPLACE ALL OCCURRENCES OF '"' IN wa_itab2-col1 WITH space.

          CONCATENATE g_string wa_itab2-col1 INTO g_string.
        ENDIF.
      ENDLOOP.
      IF g_string IS NOT INITIAL.
        CLEAR: wa_itab-col1.
        MOVE g_string TO wa_itab-col1.
        MODIFY gt_tab FROM wa_itab TRANSPORTING col1.
        CLEAR g_string.
      ENDIF.
* End of Insert - ACS070317++

*      SPLIT wa_itab-col1 AT ','    " where comma is ur demiliter
      SPLIT wa_itab-col1 AT lv_separator                    "MLF010217+
      "HEader
      INTO gs_header-record_type
           gs_header-id
           gs_header-created_at
           gs_header-updated_at
           gs_header-title
           gs_header-status
           gs_header-submitted_at
           gs_header-auditor_note
           gs_header-reject_reason
           gs_header-paid
           gs_header-total
           gs_header-audit_score
           gs_header-currency
           gs_header-exp_by_email
           gs_header-exp_by_emp_no
           gs_header-exp_by_id
           gs_header-exp_by_login
           gs_header-exp_by_fullname
           gs_header-created_by_email
           gs_header-created_by_emp_no
           gs_header-created_by_id
           gs_header-created_by_login
           gs_header-created_by_lf
           gs_header-upd_by_email
           gs_header-upd_by_emp_no
           gs_header-upd_by_id
           gs_header-upd_by_login
           gs_header-upd_by_lnam_fnam
           gs_header-event_id
           gs_header-event_status
           gs_header-event_created_at
           gs_header-event_updated_at
           gs_header-event_cr_by_email
           gs_header-event_crea_emp_no
           gs_header-event_crea_by_id
           gs_header-event_by_login
           gs_header-event_lname_fname
           gs_header-event_upd_email
           gs_header-event_upd_empno
           gs_header-event_upd_by_id
           gs_header-event_upd_login
           gs_header-event_upd_by_lf
           gs_header-appr_crea_at
           gs_header-appr_updated_at
           gs_header-position
           gs_header-appr_chain_id
           gs_header-appr_status
           gs_header-approval_date
           gs_header-approval_notes
           gs_header-approval_type
           gs_header-approvable_type
           gs_header-approvable_id
           gs_header-appr_upd_by_email
           gs_header-appr_upd_by_empno
           gs_header-appr_upd_by_id
           gs_header-appr_upd_by_login
           gs_header-appr_by_lf
           gs_header-custom_field1
           gs_header-custom_field2
           gs_header-custom_field3
           gs_header-custom_field4
           gs_header-custom_field5
           gs_header-custom_field6
           gs_header-custom_field7
           gs_header-custom_field8
           gs_header-custom_field9
           gs_header-custom_field10.
      COLLECT gs_header INTO gt_header.
      CLEAR gs_header.
    ENDIF.

    IF wa_itab(6) CP '*Line*'.

*      REPLACE ALL OCCURRENCES OF '"' IN wa_itab-col1 WITH space.
*      SPLIT wa_itab-col1 AT ','    " where comma is ur demiliter

      SPLIT wa_itab-col1 AT lv_separator                    "MLF010217+
     "Line
      INTO gs_lines-record_type
          gs_lines-id
          gs_lines-line_id
          gs_lines-line_number
          gs_lines-po_line_id
          gs_lines-created_at
          gs_lines-updated_at
          gs_lines-description
          gs_lines-merchant
          gs_lines-reason
          gs_lines-amount
          gs_lines-currency
          gs_lines-account_total
          gs_lines-account_currency
          gs_lines-expense_date
          gs_lines-exp_cat_name
          gs_lines-account_code
          gs_lines-account_seg1
          gs_lines-account_seg2
          gs_lines-account_seg3
          gs_lines-account_seg4
          gs_lines-account_seg5
          gs_lines-account_seg6
          gs_lines-account_seg7
          gs_lines-account_seg8
          gs_lines-account_seg9
          gs_lines-account_seg10
          gs_lines-account_seg11
          gs_lines-account_seg12
          gs_lines-account_seg13
          gs_lines-account_seg14
          gs_lines-account_seg15
          gs_lines-account_seg16
          gs_lines-account_seg17
          gs_lines-account_seg18
          gs_lines-account_seg19
          gs_lines-account_seg20
          gs_lines-chart_of_account
          gs_lines-bud_period
          gs_lines-ex_source_name
          gs_lines-ext_source_data
          gs_lines-ext_source_ref
* begin add AELY05092018
          gs_lines-imported_amount
          gs_lines-account_number
          gs_lines-employee_number
          gs_lines-first_name
          gs_lines-last_name
* end add AELY05092018
          gs_lines-custom_field1
          gs_lines-custom_field2
          gs_lines-custom_field3
          gs_lines-custom_field4
          gs_lines-custom_field5
          gs_lines-custom_field6
          gs_lines-custom_field7
          gs_lines-custom_field8
          gs_lines-custom_field9
          gs_lines-custom_field10       "HCOL_EXT (bugfix)
          gs_lines-custom_field11
          gs_lines-custom_field12
          gs_lines-custom_field13
          gs_lines-custom_field14
          gs_lines-custom_field15
          gs_lines-custom_field16
          gs_lines-custom_field17
          gs_lines-custom_field18
          gs_lines-custom_field19
          gs_lines-custom_field20.
      COLLECT gs_lines INTO gt_lines.

*Start of Insert RCA08072019
      CLEAR w_ccode.
      w_ccode = gs_lines-chart_of_account.
      IF w_ccode EQ c_baby.      "Baby Dior CC 0300
        w_baby-inv = gs_lines-id.
        w_baby-count = 1.
        COLLECT w_baby INTO t_baby.
        CLEAR w_baby.
      ENDIF.
*End of Insert RCA08072019
      CLEAR: gs_lines.

    ENDIF.
  ENDLOOP.

  SORT gt_header BY created_at.
  SORT gt_lines  BY created_at.

*Start of Insert RCA08072019
  LOOP AT t_baby INTO w_baby.
    DELETE gt_header WHERE id EQ w_baby-inv.
    DELETE gt_lines  WHERE id EQ w_baby-inv.
  ENDLOOP.
*End of Insert RCA08072019

*Start of Insert RCA25042019
*This will remove invoices with CR from processing/archiving
  IF NOT t_inverr[] IS INITIAL.
    w_send_mail = 'X'.
    SORT t_inverr BY inv.
    DELETE ADJACENT DUPLICATES FROM t_inverr COMPARING inv.
    CLEAR lv_inv.
    LOOP AT t_inverr INTO w_inverr.
      DELETE gt_header WHERE id EQ w_inverr-inv.
      DELETE gt_lines  WHERE id EQ w_inverr-inv.
      DELETE t_archfl WHERE inv EQ w_inverr-inv.
    ENDLOOP.
  ENDIF.

  SORT t_archfl BY file.
  DELETE ADJACENT DUPLICATES FROM t_archfl COMPARING file.
*End of Insert RCA25042019


*  LOOP AT gt_lines INTO gs_lines.
*    MOVE:gs_lines-id TO gs_line2-id,
*          gs_lines-line_id TO gs_line2-line_id,
*          gs_lines-line_number TO gs_line2-line_number,
*          gs_lines-created_at TO gs_line2-created_at.
*    APPEND gs_line2 TO gt_line2.
*    CLEAR: gs_lines,
*            gs_line2.
*  ENDLOOP.

ENDFORM.                    " PROCESS_INPUT_FILE

*&---------------------------------------------------------------------*
*&      Form  GENERATE_IDOC
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_GT_HEADER  text
*      -->P_GT_LINES  text
*----------------------------------------------------------------------*
FORM generate_idoc .

  LOOP AT gt_header  INTO gs_header.
*// Start of Modification - SREY - 22Feb2018
    "REPLACE ALL OCCURRENCES OF 'Ã©' IN gs_header-title WITH 'é'.
*// End of Modification - SREY - 22Feb2018
    " Create Idoc
    PERFORM create_idoc USING gs_header
                        CHANGING gv_counter.
    MODIFY gt_header FROM  gs_header TRANSPORTING title submitted_at.

  ENDLOOP.


ENDFORM.                    " GENERATE_IDOC

*&---------------------------------------------------------------------*
*&      Form  GET_DATA_FROM_FOLDER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM get_data_from_folder .

  DATA: p_filemask(5) TYPE c VALUE '*.csv',
        p_ok          TYPE c.

  DATA: p_filex(512) TYPE c. "localfile.

*** BEGIN OF YSAV_EXT_DCR5205 ++
  DATA: lv_last_line     TYPE i.

  FIELD-SYMBOLS: <fs_tab> TYPE gty_tab.
*** END OF YSAV_EXT_DCR5205 ++

  CLEAR gv_file_counter.
*** BEGIN OF CHANGE APET_EXT 17/11/2022 DS1K900004
  PERFORM f_auth_path CHANGING p_path p_arch.
*** END OF CHANGE APET_EXT 17/11/2022 DS1K900004
  PERFORM directory_contents_get IN PROGRAM /sapdmc/sapllsmw_aux_020
           TABLES gt_file" STRUCTURE GS_FILE
                              USING    p_path
                                       p_filemask
                              CHANGING p_ok.

  IF sy-subrc NE 0.
    MESSAGE i208(00) WITH 'Error in files..' DISPLAY LIKE 'E'.
  ENDIF.
  CHECK p_ok = 'X'.
  ifile[] = gt_file[].

*Start of Insert RCA25042019
*This is to have correct # of files processed
  DELETE ifile WHERE type EQ 'directory'.
*End of Insert RCA25042019

  LOOP AT ifile INTO w_file.

    IF w_file-len IS NOT INITIAL.
      gv_file_counter = gv_file_counter + 1.
      CONCATENATE p_path w_file-name INTO p_filex.
*    CLEAR gt_tab.
*    REFRESH gt_tab.
*      OPEN DATASET p_filex FOR INPUT IN TEXT MODE ENCODING NON-UNICODE.
      OPEN DATASET p_filex FOR INPUT IN TEXT MODE           "MLF010217+
          ENCODING DEFAULT .                                "MLF010217+
      IF sy-subrc = 0.
        CLEAR lv_count.   "(+)RCA25042019
        DO.
          READ DATASET p_filex INTO wa_itab.
          IF sy-subrc <> 0.
            EXIT.
          ENDIF.
*Start of Insert RCA25042019
          CATCH SYSTEM-EXCEPTIONS  string_length_too_large = 1.
*Collate all those with Carriage Return and store into table
*Those saved in the table will no longer be processed
*It will also not be included in the archiving
            CLEAR:
              w_invoice,
              w_inverr,
              w_errfile.
            SPLIT wa_itab AT '"|"'
                     INTO w_invoice-id w_invoice-inv w_invoice-other.
            w_errfile-dir  = p_path.
            w_errfile-file = w_file-name.
            lv_count = lv_count + 1.
            w_errfile-count = lv_count.
            w_errfile-inv = w_invoice-inv.

            w_inverr-count = lv_count.
            w_inverr-inv = w_invoice-inv.


            IF  wa_itab(8) CP '*Header*' OR
                wa_itab(6) CP '*Line*' .
              IF wa_itab CA cl_abap_char_utilities=>cr_lf+0(1).
*** BEGIN OF YSAV_EXT_DCR5205 --
* IT NEVER HAPPENS
*                APPEND w_inverr TO t_inverr.
*                APPEND w_errfile TO t_errfile.
*** END OF YSAV_EXT_DCR5205 --
              ELSEIF  wa_itab CA cl_abap_char_utilities=>newline.
*** BEGIN OF YSAV_EXT_DCR5205 --
* IT NEVER HAPPENS
*                APPEND w_inverr TO t_inverr.
*                APPEND w_errfile TO t_errfile.
*** END OF YSAV_EXT_DCR5205 --
              ELSEIF wa_itab CA cl_abap_char_utilities=>horizontal_tab.
                APPEND w_inverr TO t_inverr.
                APPEND w_errfile TO t_errfile.
              ELSE.
                CLEAR w_archfl.
                w_archfl-file = w_file-name.
                w_archfl-count = 1.
                w_archfl-inv = w_invoice-inv.
                COLLECT w_archfl INTO t_archfl.
              ENDIF.

            ELSE.
              IF NOT wa_itab(12) CP '*RecordType*'.
*** BEGIN OF YSAV_EXT_DCR5205 --
                "PRESENCE OF A SPLIT LINE OR A EMPTY LINE
                "DOES NOTHING

*                w_errfile-inv = w_inverr-inv = w_inv_l.
*                IF NOT w_errfile-inv IS INITIAL.
*                  APPEND w_inverr TO t_inverr.
*                  APPEND w_errfile TO t_errfile.
*                ENDIF.
*** BEGIN OF YSAV_EXT_DCR5205 --
              ENDIF.
            ENDIF.
          ENDCATCH.
          CLEAR w_inv_l.
          w_inv_l =  w_invoice-inv.
*End of Insert RCA25042019

*** BEGIN OF YSAV_EXT_DCR5205 ++
**********************************************************************
* Concatenates lines split by end of line characters
* due to users adding carriage return characters in their comments.
**********************************************************************

          "If line starts with either "Line" or "Header"
          FIND REGEX '^("Line"|"Header"|"RecordType")' IN wa_itab.
          IF sy-subrc EQ 0.
            "Adds line
            APPEND wa_itab TO gt_tab.

          ELSE. "middle of a split line

            "Gets index of split last GT_TAB line
            DESCRIBE TABLE gt_tab LINES lv_last_line.
            READ TABLE gt_tab INDEX lv_last_line ASSIGNING <fs_tab>.
            IF sy-subrc EQ 0.
              "Updates line with subsequent split part
              CONCATENATE <fs_tab> wa_itab INTO <fs_tab> SEPARATED BY space.
            ENDIF.

          ENDIF.

*** END OF YSAV_EXT_DCR5205 ++
*          APPEND wa_itab TO gt_tab.

        ENDDO.
      ENDIF.
      CLOSE DATASET p_filex.
    ENDIF.
  ENDLOOP.


*----------------------------------------------------------------
  "single file
*  OPEN DATASET p_file FOR INPUT IN TEXT MODE ENCODING NON-UNICODE.
*  IF sy-subrc = 8.
*    WRITE:/ 'File' , p_file , 'cannot be opened'.
*    EXIT.
*  ENDIF.
*  WHILE sy-subrc <> 4.
*    READ DATASET p_file INTO wa_itab.
*    APPEND wa_itab TO gt_tab.
*  ENDWHILE.
*  CLOSE DATASET p_file.

ENDFORM.                    " GET_DATA_FROM_FOLDER

*&---------------------------------------------------------------------*
*&      Form  ARCHIVE_FILES
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM archive_files .

  DATA:
    w_source      TYPE  string,
    w_destination TYPE string.


*Start of Insert RCA25042019
  CLEAR:
   w_error,
   t_errentry[],
   w_errentry.
*End of Insert RCA25042019

  CHECK gv_error_indicator = '' AND p_click = 'X'.

  LOOP AT ifile INTO w_file.
    IF w_file-len IS NOT INITIAL.

      CONCATENATE p_path w_file-name INTO w_source.
      CONCATENATE p_arch w_file-name INTO w_destination.

* begin delete AELY05092018
*      OPEN DATASET w_source FOR INPUT IN TEXT MODE ENCODING DEFAULT."NON-UNICODE.
*      OPEN DATASET w_destination FOR OUTPUT IN TEXT MODE ENCODING UTF-8.
**      TRANSFER w_source TO w_destination.
*      DELETE DATASET w_source.
*      CLOSE DATASET w_destination.
*      CLEAR: w_file,
*             w_source,
*             w_destination.
* end delete AELY05092018
* begin add AELY05092018


*Start of Insert RCA25042019
*Check first if there's an entry that will be archived
      READ TABLE t_archfl INTO w_archfl WITH KEY file = w_file-name
                                                 BINARY SEARCH.
      IF sy-subrc NE 0.

*No file is for archiving; hence, Only get data with error
        OPEN DATASET w_source FOR INPUT IN TEXT MODE ENCODING DEFAULT
                        IGNORING CONVERSION ERRORS.
        IF sy-subrc EQ 0.
          DO.
            READ DATASET w_source INTO  wa_itab.
            IF sy-subrc <> 0.
              EXIT.
            ENDIF.

            CLEAR: w_errfile,
                   w_error.
            LOOP AT t_errfile INTO w_errfile WHERE dir EQ w_file-directory
              AND file EQ w_file-name.

              CLEAR w_invoice.
              SPLIT wa_itab AT '"|"'
                         INTO w_invoice-id w_invoice-inv w_invoice-other.

              REPLACE ALL OCCURRENCES OF '"' IN w_invoice-inv WITH space.
              CONDENSE w_invoice-inv.
*Contains Invoice with error
              IF w_errfile-inv EQ w_invoice-inv.
                w_errentry-line =  wa_itab.

*** BEGIN OF YSAV_EXT_DCR5205 --
*                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf+0(1) IN  w_errentry-line WITH space.
*                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN  w_errentry-line WITH space.
*** BEGIN OF YSAV_EXT_DCR5205 --

                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN  w_errentry-line WITH space.
                w_errentry-file = w_file-name.
                APPEND w_errentry TO t_errentry.
                CLEAR  w_errentry.
                w_error = 'X'.
                EXIT.
              ENDIF.

*This is for the next line following CR
              CATCH SYSTEM-EXCEPTIONS  string_length_too_large = 1.   "(+)RCA08022019
                IF NOT ( wa_itab(8) CP '*Header*' OR
                         wa_itab(6) CP '*Line*' ).
                  w_errentry-line = wa_itab.
                  w_errentry-file = w_file-name.
                  APPEND w_errentry TO t_errentry.
                  CLEAR  w_errentry.
                  w_error = 'X'.
                  EXIT.
                ENDIF.
              ENDCATCH.

              IF sy-subrc NE 0.
                w_errentry-line = wa_itab.
*** BEGIN OF YSAV_EXT_DCR5205 --
*                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf+0(1) IN  w_errentry-line WITH space.
*                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN  w_errentry-line WITH space.
*** END OF YSAV_EXT_DCR5205 --
                REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN  w_errentry-line WITH space.
                w_errentry-file = w_file-name.
                APPEND w_errentry TO t_errentry.
                CLEAR  w_errentry.
                w_error = 'X'.
                EXIT.
              ENDIF.
            ENDLOOP.
          ENDDO.
          CLOSE DATASET w_source.
          IF w_error = 'X'.
            DELETE DATASET w_source.
          ENDIF.
        ENDIF.
      ELSE.
*End of Insert RCA25042019

        OPEN DATASET w_destination FOR OUTPUT IN TEXT MODE ENCODING UTF-8.
        IF sy-subrc EQ 0.
          OPEN DATASET w_source FOR INPUT IN TEXT MODE ENCODING DEFAULT."NON-UNICODE.
          IF sy-subrc EQ 0.
            DO.
              READ DATASET w_source INTO wa_itab.
              IF sy-subrc <> 0.
                EXIT.
              ENDIF.

*Start of Mod RCA25042019
*Check for entries with error; If entry has error, do not archive
*Entry with error will later be included in Error File instead

*              TRANSFER wa_itab TO w_destination.
              CLEAR: w_errfile,
                     w_error.
              LOOP AT t_errfile INTO w_errfile WHERE dir EQ w_file-directory
                                                 AND file EQ w_file-name.

                CLEAR w_invoice.
                SPLIT wa_itab AT '"|"'
                           INTO w_invoice-id w_invoice-inv w_invoice-other.

                REPLACE ALL OCCURRENCES OF '"' IN w_invoice-inv WITH space.
                CONDENSE w_invoice-inv.
*Contains Invoice with error
                IF w_errfile-inv EQ w_invoice-inv.
                  w_errentry-line = wa_itab.
*** BEGIN OF YSAV_EXT_DCR5205 --
*                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf+0(1) IN  w_errentry-line WITH space.
*                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN  w_errentry-line WITH space.
*** BEGIN OF YSAV_EXT_DCR5205 --
                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN  w_errentry-line WITH space.
                  w_errentry-file = w_file-name.
                  APPEND w_errentry TO t_errentry.
                  CLEAR  w_errentry.
                  w_error = 'X'.
                  EXIT.
                ENDIF.

*This is for the next line following CR
                CATCH SYSTEM-EXCEPTIONS  string_length_too_large = 1.
                  IF NOT ( wa_itab(8) CP '*Record*' OR
                           wa_itab(8) CP '*Header*' OR
                           wa_itab(6) CP '*Line*' ).
                    w_errentry-line = wa_itab.
                    w_errentry-file = w_file-name.
                    APPEND w_errentry TO t_errentry.
                    CLEAR  w_errentry.
                    w_error = 'X'.
                    EXIT.
                  ENDIF.
                ENDCATCH.

                IF sy-subrc NE 0.
                  w_errentry-line = wa_itab.
*** BEGIN OF YSAV_EXT_DCR5205 --
*                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf+0(1) IN  w_errentry-line WITH space.
*                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN  w_errentry-line WITH space.
*** END OF YSAV_EXT_DCR5205 --
                  REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN  w_errentry-line WITH space.
                  w_errentry-file = w_file-name.
                  APPEND w_errentry TO t_errentry.
                  CLEAR  w_errentry.
                  w_error = 'X'.
                  EXIT.
                ENDIF.
              ENDLOOP.
              IF w_error NE 'X'
             AND NOT t_archfl[] IS INITIAL.
                TRANSFER wa_itab TO w_destination.
              ENDIF.
*End of Mod RCA25042019
            ENDDO.

            DELETE DATASET w_source.
          ENDIF.
          CLOSE DATASET w_destination.
          CLEAR: w_file,
                 w_source,
                 w_destination.
        ENDIF.
*Start of Insert RCA25042019
      ENDIF.
*End of Insert RCA25042019
* end add AELY05092018
    ENDIF.

  ENDLOOP.
  IF sy-subrc = 0.
    MESSAGE s162(00) WITH gv_file_counter 'Files processed..' DISPLAY LIKE 'S'. "208
  ENDIF.

*Start of Insert RCA25042019
*Populate Mail Content
  PERFORM pop_mail_log.

  SORT t_errfile BY file.
  DELETE ADJACENT DUPLICATES FROM t_errfile[] COMPARING file.

*Creation of "error file" (containing entries that encountered error)
  LOOP AT t_errfile INTO w_errfile.
    CONCATENATE w_errfile-dir w_errfile-file INTO w_source.

    REPLACE ALL OCCURRENCES OF '.CSV' IN w_source WITH '.csv'.
    REPLACE ALL OCCURRENCES OF '_e.csv' IN w_source WITH '.csv'.
    REPLACE ALL OCCURRENCES OF '.csv' IN w_source WITH '_e.csv'.

    OPEN DATASET w_source FOR OUTPUT IN TEXT MODE ENCODING UTF-8.
    IF sy-subrc EQ 0.
      LOOP AT t_errentry INTO w_errentry WHERE file EQ w_errfile-file.
*** BEGIN OF YSAV_EXT_DCR5205 --
*        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf+0(1) IN  w_errentry-line WITH space.
*        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN  w_errentry-line WITH space.
*** END OF YSAV_EXT_DCR5205 --
        REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>horizontal_tab IN  w_errentry-line WITH space.
        TRANSFER w_errentry-line TO w_source.
      ENDLOOP.
    ENDIF.
    CLOSE DATASET w_source.
  ENDLOOP.
*End of Insert RCA25042019
ENDFORM.                    " ARCHIVE_FILES

*&---------------------------------------------------------------------*
*&      Form  PROTOCOL_UPDATE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM protocol_update .
  CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
    EXPORTING
      msg_arbgb = syst-msgid
      msg_nr    = syst-msgno
      msg_ty    = syst-msgty
      msg_v1    = syst-msgv1
      msg_v2    = syst-msgv2
      msg_v3    = syst-msgv3
      msg_v4    = syst-msgv4
    EXCEPTIONS
      OTHERS    = 1.
  IF sy-subrc <> 0.
* Error handling will be logged.
  ENDIF.
ENDFORM.                    " PROTOCOL_UPDATE

*&---------------------------------------------------------------------*
*&      Form  CONVERT_WITH_ZERO
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_GST_E1BPACGL09_ITEMNO_ACC  text
*----------------------------------------------------------------------*
FORM convert_with_zero  CHANGING p_itemno_acc TYPE char10.

  CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
    EXPORTING
      input  = p_itemno_acc
    IMPORTING
      output = p_itemno_acc.

ENDFORM.                    " CONVERT_WITH_ZERO

*Start of Insert RCA25042019
*&---------------------------------------------------------------------*
*&      Form  send_email
*&---------------------------------------------------------------------*
FORM send_email.

  DATA:
    send_request      TYPE REF TO cl_bcs,
    document          TYPE REF TO cl_document_bcs,
    sender            TYPE REF TO cl_sapuser_bcs,
    recipient         TYPE REF TO if_recipient_bcs,
    bcs_exception     TYPE REF TO cx_bcs,
    sent_to_all       TYPE os_boolean,
    lv_doc_size       TYPE so_obj_len,
    lv_subject        TYPE string,
    lv_short_subj     TYPE so_obj_des,
    lv_lines          TYPE i,
    lv_outlines       TYPE i,
    lv_errlines       TYPE i,
    lv_email_add      TYPE adr6-smtp_addr,
    lt_recipient      TYPE STANDARD TABLE OF ad_smtpadr,
    ly_recipient      TYPE ad_smtpadr,
    ly_solix          TYPE solix,
    lv_date           TYPE char10,
    lv_binary_content TYPE solix_tab,
    lv_att_size       TYPE so_obj_len,
    lv_att_subj       TYPE sood-objdes.


  IF p_click IS INITIAL.
    PERFORM pop_mail_log.
  ENDIF.

  REFRESH t_param.
  SELECT *
    FROM zallca015t_01
    INTO TABLE t_param
    WHERE zcode   EQ c_zcode
    AND   zdomain EQ c_mm
    AND   zdata   EQ c_coupa
    ORDER BY PRIMARY KEY.  " <+> <APET_EXT 03/10/2022 DS1K900004>

  "get recipient(s)
  READ TABLE t_param INTO y_param
    WITH KEY zinput1 = c_mail_ldif.
  IF sy-subrc EQ 0.
    SPLIT y_param-zoutput1 AT ';' INTO TABLE lt_recipient.
  ENDIF.

  "get email text
  READ TABLE t_param INTO y_param
    WITH KEY zinput1 = c_mail_text.
  IF sy-subrc EQ 0.
    PERFORM create_email_body USING y_param-zoutput1.
  ENDIF.

  PERFORM create_email_att.
  IF w_string_att IS NOT INITIAL.
    TRY.
        cl_bcs_convert=>string_to_solix(
          EXPORTING
            iv_string   = w_string_att
            iv_codepage = '4103'  "suitable for MS Excel, leave empty
            iv_add_bom  = 'x'     "for other doc types
          IMPORTING
            et_solix    = lv_binary_content
            ev_size     = lv_att_size ).
      CATCH cx_bcs.
        MESSAGE e445(so).
    ENDTRY.
  ENDIF.

  TRY.
*     -------- create persistent send request ------------------------
      send_request = cl_bcs=>create_persistent( ).

*     -------- create and set document -------------------------------
      DESCRIBE TABLE t_text LINES lv_lines.

      READ TABLE t_text INTO y_text INDEX lv_lines.
      IF sy-subrc EQ 0.
        lv_doc_size = ( lv_lines - 1 ) * 255 + strlen( y_text ).
      ENDIF.

      lv_subject = TEXT-m02.

      CALL METHOD send_request->set_message_subject
        EXPORTING
          ip_subject = lv_subject.

      lv_short_subj = lv_subject.
      document = cl_document_bcs=>create_document(
        i_type    = 'raw'
        i_text    = t_text
        i_length  = lv_doc_size
        i_subject = lv_short_subj ).

*     add the attachment to document object
      IF lv_binary_content IS NOT INITIAL.
        lv_att_subj = 'attachment'(m03).
        document->add_attachment(
          i_attachment_type    = 'htm'                      "#EC NOTEXT
          i_attachment_subject = lv_att_subj
          i_attachment_size    = lv_att_size
          i_att_content_hex    = lv_binary_content ).
      ENDIF.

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
      LOOP AT lt_recipient INTO ly_recipient.
        lv_email_add = ly_recipient.
        recipient = cl_cam_address_bcs=>create_internet_address(
          lv_email_add ).
*      recipient = cl_sapuser_bcs=>create( ly_recipient ).
*     add recipient with its respective attributes to send request
        CALL METHOD send_request->add_recipient
          EXPORTING
            i_recipient = recipient
            i_express   = c_true.
      ENDLOOP.


*     ---------- send document ---------------------------------------
      send_request->set_send_immediately( c_true ).
      CALL METHOD send_request->send(
        EXPORTING
          i_with_error_screen = c_true
        RECEIVING
          result              = sent_to_all ).
      IF sent_to_all = c_true.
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
ENDFORM.                    "send_email

*&---------------------------------------------------------------------*
*&      Form  create_email_body
*&---------------------------------------------------------------------*
FORM create_email_body USING pv_text_name.
  DATA:
    lv_id     TYPE thead-tdid,
    lv_name   TYPE thead-tdname,
    lv_spras  TYPE thead-tdspras,
    lv_object TYPE thead-tdobject,
    lt_tline  TYPE STANDARD TABLE OF tline,
    ly_tline  TYPE tline.

* create document from internal table with text
  REFRESH t_text.

  lv_id = c_id_st.
  lv_spras = 'FR'.
  lv_name = pv_text_name.
  lv_object = c_object_text.

  CALL FUNCTION 'READ_TEXT'
    EXPORTING
      id                      = lv_id
      language                = lv_spras
      name                    = lv_name
      object                  = lv_object
    TABLES
      lines                   = lt_tline
    EXCEPTIONS
      id                      = 1
      language                = 2
      name                    = 3
      not_found               = 4
      object                  = 5
      reference_check         = 6
      wrong_access_to_archive = 7
      OTHERS                  = 8.


  LOOP AT lt_tline INTO ly_tline.
    APPEND ly_tline-tdline TO t_text.
  ENDLOOP.

ENDFORM.                    "create_email_body

*&---------------------------------------------------------------------*
*&      Form  create_email_att
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM create_email_att.

  DATA:
    lt_list TYPE STANDARD TABLE OF abaplist.



  CLEAR w_string_att.
  CHECK t_write[] IS NOT INITIAL.

  EXPORT t_write FROM t_write[] TO MEMORY ID 'ZSHARE'.

  SUBMIT zmm_invcoupa_split_write
    EXPORTING LIST TO MEMORY AND RETURN.

  CALL FUNCTION 'LIST_FROM_MEMORY'
    TABLES
      listobject = lt_list
    EXCEPTIONS
      not_found  = 1
      OTHERS     = 2.
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.


  DATA:
    lt_html TYPE STANDARD TABLE OF w3html,
    ly_html TYPE w3html.

  CALL FUNCTION 'WWW_HTML_FROM_LISTOBJECT'
    TABLES
      html       = lt_html
      listobject = lt_list.

  LOOP AT lt_html INTO ly_html.
    CONCATENATE w_string_att ly_html
      INTO w_string_att.
  ENDLOOP.

ENDFORM.                    "create_email_att

*&---------------------------------------------------------------------*
*&      Form  pop_mail_log
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM pop_mail_log.

  LOOP AT t_errfile INTO w_errfile.
    CONCATENATE TEXT-e04 w_errfile-file
                 TEXT-e06 w_errfile-inv
            INTO w_write-string
       SEPARATED BY space.

    APPEND w_write TO t_write.
  ENDLOOP.

  SORT t_write.
  DELETE ADJACENT DUPLICATES FROM t_write.

ENDFORM.                    "pop_mail_log
*End of Insert RCA25042019
*** BEGIN OF CHANGE APET_EXT 17/11/2022 DS1K900004
FORM f_auth_path CHANGING p_path TYPE any
                          p_arch TYPE any.
  DATA: lv_path    TYPE string,
        lv_logpath TYPE filename-fileintern.

  CONSTANTS: lc_path TYPE string VALUE '*'.

  SELECT zoutput1, zoutput2
    FROM zallca015t_01
    UP TO 1 ROWS
    INTO @DATA(ls_logpath)
    WHERE zcode = 'DEV038'
      AND zdomain = 'XX'
      AND zdata = 'PATH'
      AND zinput1 = @sy-sysid
      AND zinput2 = 'ZFI_CREATE_IDOC'
    ORDER BY PRIMARY KEY.
  ENDSELECT.

  IF sy-subrc = 0.
    lv_logpath = ls_logpath-zoutput2.
  ENDIF.

  CALL FUNCTION 'FILE_GET_NAME'
    EXPORTING
      client           = sy-mandt
      operating_system = sy-opsys
      logical_filename = lv_logpath
    IMPORTING
      file_name        = lv_path
    EXCEPTIONS
      file_not_found   = 1
      OTHERS           = 2.

  IF sy-subrc EQ 0.
    REPLACE ALL OCCURRENCES OF '???' IN lv_path WITH ls_logpath-zoutput1.
    DATA(lv_path1) = to_upper( |{ lv_path }{ lc_path }| ).

    DATA(lv_path2) = to_upper( p_path ).
    IF lv_path2 NP lv_path1.
      MESSAGE s001(zxx_dior_mess) DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.

    lv_path2 = to_upper( p_arch ).
    IF lv_path2 NP lv_path1.
      MESSAGE s001(zxx_dior_mess) DISPLAY LIKE 'E'.
      LEAVE LIST-PROCESSING.
    ENDIF.

  ELSE.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.
ENDFORM.
*** END OF CHANGE APET_EXT 17/11/2022 DS1K900004
