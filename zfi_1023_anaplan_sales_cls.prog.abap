*&---------------------------------------------------------------------*
*& Include          ZFI_1023_ANAPLAN_SALES_CLS
*&---------------------------------------------------------------------*

CLASS zlcl_sd_invoice DEFINITION FINAL.

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_date,
             sign   TYPE tvarv_sign,
             option TYPE tvarv_opti,
             low    TYPE syst_datum,
             high   TYPE syst_datum,
           END OF ty_date,
           ty_r_date TYPE TABLE OF ty_date.

    TYPES: "ty_r_date  TYPE RANGE OF syst_datum,
      ty_r_bukrs TYPE RANGE OF bukrs,
      ty_r_vbeln TYPE RANGE OF vbeln,
      ty_r_mtart TYPE RANGE OF mtart,
      ty_r_fkart TYPE RANGE OF fkart.

    METHODS:
      constructor IMPORTING iv_path  TYPE zmm_fileextern
                            is_date  TYPE ty_date
                            ir_bukrs TYPE ty_r_bukrs
                            ir_fkart TYPE ty_r_fkart
                            ir_mtart TYPE ty_r_mtart
                            ir_vbeln TYPE ty_r_vbeln,

      m_select_data,
      "Create file under physical file path in character mode
      m_export_file,
      m_logs.

  PROTECTED SECTION.


  PRIVATE SECTION.
*Types
    TYPES: tty_data TYPE STANDARD TABLE OF zfi_c_anaplan_sales.
*Begin of insertion - HCOL_EXT - STF-1012
    TYPES: BEGIN OF ty_discount,
             discountamount1     TYPE zfi_c_anaplan_sales-discountamount1,
             discounttext1       TYPE zfi_c_anaplan_sales-discounttext1,
             discountamount2     TYPE zfi_c_anaplan_sales-discountamount2,
             discounttext2       TYPE zfi_c_anaplan_sales-discounttext2,
             TotalDiscountAmount TYPE zfi_i_anaplan_sales_discount-ConditionAmount,
           END OF ty_discount.
*End of insertion - HCOL_EXT - STF-1012

    "Type to convert the amounts of the CDS View to CHAR (required at file creation)
    TYPES: BEGIN OF ty_amounts,
             BillingQuantity         TYPE char25,             "Quantity
             GrossAmount             TYPE char25,             "Gross Amount (PN10)
             RetailSalesWithoutTax   TYPE char25,             "Net Sales without Tax (PN10 - ZMWS)
             DiscountAmount1         TYPE char25,             "1st Discount Amount(MDxx)
             DiscountAmount2         TYPE char25,             "2nd Discount Amount(MDxx)
             TotalDiscountWithoutTax TYPE char25,             "Total Discount (sum of MDxx)
             NetSalesWithTax         TYPE char25,             "Net Sales with Tax (PN10)
             TaxAmount               TYPE char25,             "Tax Amount (ZMWS)
             NetSalesWithoutTax      TYPE char25,             "Net Sales without Tax (PNET)
             MovingAveragePrice      TYPE char25,             "Moving Average Price  <- +HCOL_EXT - STF-1116
           END OF ty_amounts.

    TYPES:
      BEGIN OF ty_out_msg,
        msgty  TYPE char07,
        msgtxt TYPE bapi_msg,
      END OF ty_out_msg,
      ty_t_out_msg TYPE STANDARD TABLE OF ty_out_msg.

*Constants
    CONSTANTS: ac_cds_extremum    TYPE string            VALUE '-9999999999999999999.999',
               ac_error           TYPE char07            VALUE 'Error  '  ##NO_TEXT,
               ac_info            TYPE char07            VALUE 'Info   '  ##NO_TEXT,
               ac_success         TYPE char07            VALUE 'Success'  ##NO_TEXT,
               ac_csv_separator   TYPE char03            VALUE '";"'      ##NO_TEXT,
               ac_file_extension  TYPE char04            VALUE '.csv'     ##NO_TEXT,
               ac_zinput2_anaplan TYPE zallca015e_input2 VALUE 'ZANAPLAN'  ##NO_TEXT,
               ac_zinput3_ricefw  TYPE zallca015e_input3 VALUE 'FBP_I_1023'  ##NO_TEXT,
               ac_bal_obj         TYPE balobj_d          VALUE 'ZFI'         ##NO_TEXT,
               ac_bal_subobj      TYPE balsubobj         VALUE 'ZANAPLAN'    ##NO_TEXT.

*Tables
    DATA: at_billings TYPE STANDARD TABLE OF zfi_c_anaplan_sales,
          at_pricings TYPE STANDARD TABLE OF zfi_i_anaplan_sales_discount,
          at_out_msg  TYPE ty_t_out_msg VALUE IS INITIAL.

*Ranges
    DATA: ar_date  TYPE ty_r_date,
          ar_bukrs TYPE ty_r_bukrs,
          ar_vbeln TYPE ty_r_vbeln,
          ar_mtart TYPE ty_r_mtart,
          ar_fkart TYPE ty_r_fkart.

*Structures

*Variables
    DATA: av_billnbr  TYPE i,
          av_currency TYPE waers,          "+HCOL_EXT - STF-1064
          av_error    TYPE xfeld,
          av_fname    TYPE string,
          av_fpath    TYPE fileintern.

    METHODS:
*Set default date range.
      m_set_default_date_range,
*Create the file naming
      m_generate_file_name,
*Get file name
      m_get_file_name RETURNING VALUE(rv_fname) TYPE string,
*Get header of the columns
      m_build_csv_header RETURNING VALUE(rv_header) TYPE string,

*      m_format_amounts CHANGING  cs_amounts  TYPE ty_amounts,                  "-HCOL_EXT - STF-1064
      m_format_amounts IMPORTING is_data           TYPE zfi_c_anaplan_sales     "+HCOL_EXT - STF-1064
                       RETURNING VALUE(rs_amounts) TYPE ty_amounts,             "+HCOL_EXT - STF-1064
      "move the sign from the end to the beginning of value
      m_format_sign CHANGING cv_amount TYPE char25,

*Format the current line of the columns
      m_convert_line_to_csv_format IMPORTING is_data        TYPE zfi_c_anaplan_sales
                                   RETURNING VALUE(rv_line) TYPE string,
*Check and update '/' or '\' existance at the end of the path
      m_check_n_update_path,
*Get the path(physical file path) of ROSAP server(folder)
      m_get_path RETURNING VALUE(rv_path) TYPE string,

*Begin of insertion HCOL_EXT - STF-1064 - DS2K920861
      "adjust decimal position of amount depending on currency ref
      " and move the sign from the end to the beginning of amount
      m_format_sign_n_amt CHANGING  cv_amount        TYPE any
                          RETURNING VALUE(rv_amount) TYPE char25,

*To convert the amount based on table TCURX
      m_convert_amount_to_external CHANGING cv_amount TYPE any,
*End of insertion HCOL_EXT - STF-1064 - DS2K920861

      m_collect_msg IMPORTING iv_msgty  TYPE char07
                              iv_msgtxt TYPE bapi_msg.


ENDCLASS.

*&---------------------------------------------------------------------*
*& Class (Implementation) zlcl_sd_invoice
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
CLASS zlcl_sd_invoice IMPLEMENTATION.

*************
**  PUBLIC
*************
*constructor
*m_select_data,
*m_export_file,
*m_logs.
*--------------------------------------------------------------------*
* CONSTRUCTOR
*--------------------------------------------------------------------*
* Contructor of the Class
*--------------------------------------------------------------------*
  METHOD constructor.
**                  IMPORTING iv_path  TYPE zmm_fileextern
*                             is_date  type ty_r_date
**                            ir_bukrs TYPE ty_r_bukrs
*                             ir_vbeln TYPE ty_r_vbeln
*                             ir_mtart TYPE ty_r_mtart
**                            ir_fkart TYPE ty_r_fkart
*
*Paste input parameters to instance attributes
*    DATA(lv_path1) = CONV zmm_fileextern( lv_path ).
    me->av_fpath = iv_path.
    me->ar_bukrs = ir_bukrs.
    me->ar_fkart = ir_fkart.
    me->ar_mtart = ir_mtart.
    me->ar_vbeln = ir_vbeln.

    IF is_date IS NOT INITIAL.
      APPEND is_date TO me->ar_date.
    ENDIF.

    IF me->ar_date[]  IS INITIAL AND
       me->ar_bukrs[] IS INITIAL AND
       me->ar_fkart[] IS INITIAL AND
       me->ar_vbeln[] IS INITIAL.
*      Set default date range from 1st of current month to today's date
      me->m_set_default_date_range( ).
    ENDIF.

  ENDMETHOD.
*--------------------------------------------------------------------*
* M_SELECT_DATA
*--------------------------------------------------------------------*
*
*
*--------------------------------------------------------------------*
  METHOD m_select_data.

    TYPES: BEGIN OF ty_pricing,
             PricingDocument     TYPE knumv,
             BillingDocumentItem TYPE kposn,
           END OF ty_pricing.

    DATA lt_pricings TYPE STANDARD TABLE OF ty_pricing .


    SELECT * FROM zfi_c_anaplan_sales
      INTO TABLE @me->at_billings
      WHERE BillingDocumentType IN @me->ar_fkart
        AND CompanyCode         IN @me->ar_bukrs
        AND TransactionDate     IN @me->ar_date
        AND billingdocument     IN @me->ar_vbeln
        AND ProductType         IN @me->ar_mtart
      ORDER BY transactionid.
    IF sy-subrc = 0.

      lt_pricings = CORRESPONDING #( me->at_billings ).
      SORT lt_pricings BY PricingDocument BillingDocumentItem.
      DELETE ADJACENT DUPLICATES FROM lt_pricings COMPARING PricingDocument BillingDocumentItem.

      SELECT * FROM zfi_i_anaplan_sales_discount "#EC CI_FAE_LINES_ENSURED
        INTO TABLE @me->at_pricings
        FOR ALL ENTRIES IN @lt_pricings
        WHERE PricingDocument     = @lt_pricings-PricingDocument
          AND PricingDocumentItem = @lt_pricings-BillingDocumentItem
        ORDER BY PRIMARY KEY.

    ENDIF.

  ENDMETHOD.
*--------------------------------------------------------------------*
*  M_EXPORT_FILE
*--------------------------------------------------------------------*
*  Method to transfer data to the file and store the file on ROSAP
* under folder path \\svge4-S4HROS001\PROD\ANAPLAN\MIDDLE_EAST\SALES
*--------------------------------------------------------------------*
  METHOD m_export_file.

    CONSTANTS: lc_lang_en TYPE spras VALUE 'E',
               lc_tdid    TYPE tdid VALUE 'ZB03',
               lc_tdobj   TYPE tdobject VALUE 'VBBK'.

    DATA: lt_lines TYPE STANDARD TABLE OF tline.

    DATA: ls_discount_with_tax TYPE ty_discount.

    DATA: lv_tdname TYPE tdobname,
          lv_vbeln  TYPE vbeln,
          lv_data   TYPE string,
          lv_msg    TYPE string.

    CHECK me->at_billings IS NOT INITIAL.

    "Get path
    DATA(lv_fpath) = me->m_get_path( ).

    "Build file name + extension
    DATA(lv_filename) = me->m_get_file_name( ) && me->ac_file_extension.

    "Build alsolute path of file
    DATA(lv_fname) = |{ lv_fpath }| && |{ lv_filename }|.

    IF lv_fpath IS INITIAL.
      RETURN.
    ENDIF.

    TRY.

*File upload (file cteation)
        OPEN DATASET lv_fname FOR OUTPUT IN TEXT MODE ENCODING UTF-8 MESSAGE lv_msg.
        IF sy-subrc <> 0.
          av_error = abap_true.
          MESSAGE e001(zfbp_i_1023) WITH |{ me->av_fname }| INTO DATA(lv_dummy).
          me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                       iv_msgtxt = CONV bapi_msg( lv_dummy ) ).
          RETURN.
        ENDIF.

        "File & is created
        CLEAR lv_dummy.
        MESSAGE s007(zfbp_i_1023) WITH |{ me->av_fname }| INTO lv_dummy.
        me->m_collect_msg( EXPORTING iv_msgty  = me->ac_info
                                     iv_msgtxt = CONV bapi_msg( lv_dummy ) ).

        CLEAR lv_dummy.
        MESSAGE i006(zfbp_i_1023) WITH |{ me->av_fpath }| INTO lv_dummy.
        me->m_collect_msg( EXPORTING iv_msgty  = me->ac_info
                                     iv_msgtxt = CONV bapi_msg( lv_dummy ) ).

        "CSV Header Management
        "Paste column names to csv file
        lv_data = me->m_build_csv_header( ).
        TRANSFER lv_data TO lv_fname.

        LOOP AT me->at_billings ASSIGNING FIELD-SYMBOL(<lfs_billing>).

          "Replace the minimum value(set in CDS View ZFI_I_ANAPLAN_SALES) by zero
          IF <lfs_billing>-grossamount <= ac_cds_extremum.
            CLEAR <lfs_billing>-grossamount.
          ENDIF.
          "Replace the minimum value(set in CDS View ZFI_I_ANAPLAN_SALES) by zero
          IF <lfs_billing>-retailsaleswithouttax <= ac_cds_extremum.
            CLEAR <lfs_billing>-retailsaleswithouttax.
          ENDIF.

          IF lv_vbeln <> <lfs_billing>-billingdocument.
            "Increment billing document counter
            me->av_billnbr = me->av_billnbr + 1.
            lv_vbeln = <lfs_billing>-billingdocument.
          ENDIF.

          "ClientID Management
          IF <lfs_billing>-clientid IS NOT INITIAL.
            lv_tdname = <lfs_billing>-billingdocument.
            CALL FUNCTION 'READ_TEXT'
              EXPORTING
*               CLIENT                  = SY-MANDT
                id                      = lc_tdid
                language                = lc_lang_en
                name                    = lv_tdname
                object                  = lc_tdobj
              TABLES
                lines                   = lt_lines
              EXCEPTIONS
                id                      = 1
                language                = 2
                name                    = 3
                not_found               = 4
                object                  = 5
                reference_check         = 6
                wrong_access_to_archive = 7
                OTHERS                  = 8.
            IF sy-subrc <> 0.
              CLEAR lv_dummy.
              MESSAGE e000(zfbp_i_1023) WITH |{ <lfs_billing>-billingdocument ALPHA = OUT }| INTO lv_dummy.
              me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                           iv_msgtxt = CONV bapi_msg( lv_dummy ) ).

            ELSE.
              <lfs_billing>-clientid = lt_lines[ 1 ]-tdline.
            ENDIF.

          ENDIF.

          DATA: lv_count  TYPE i,
                lv_count2 TYPE i.                                                                 "+HCOL_EXT - STF-1012
          DATA: lv_TotalDiscountWithTax TYPE zfi_i_anaplan_sales_discount-ConditionAmount,
                lfg_higher_price_exception TYPE xfeld.                                            "+HCOL_EXT - STF-1068

          "Discount Management
          "------------------
          LOOP AT me->at_pricings INTO DATA(ls_pricing) WHERE PricingDocument     = <lfs_billing>-pricingdocument
                                                          AND PricingDocumentItem = <lfs_billing>-billingdocumentitem.

            "--------------------
            "Discount without Tax
            "--------------------
            IF ls_pricing-withtaxindicator = abap_false.                                           "+HCOL_EXT - STF-1012
              lv_count = lv_count + 1.

              "1 - Discount1 & Discount2 determination
              "---------------------------------------
              CASE lv_count.
                WHEN 1.
                  "Handle Discount1
                  <lfs_billing>-discountamount1 = ls_pricing-ConditionAmount.
                  <lfs_billing>-discounttext1   = ls_pricing-ConditionTypeText.

                WHEN 2.
                  "Handle Discount2
                  <lfs_billing>-discountamount2 = ls_pricing-ConditionAmount.
                  <lfs_billing>-discounttext2   = ls_pricing-ConditionTypeText.

              ENDCASE.

              "2 - Total Discount determination (without Tax)
              "----------------------------------------------
              <lfs_billing>-TotalDiscountWithoutTax += ls_pricing-ConditionAmount.

*Begin of insertion - HCOL_EXT - STF-1012 - DS2K920001
              "-----------------
              "Discount with Tax
              "-----------------

            ELSE.
              lv_count2 = lv_count2 + 1.

              CASE lv_count2.
                WHEN 1.
                  "Handle Discount1
                  ls_discount_with_tax-discountamount1 = ls_pricing-ConditionAmount.
                  ls_discount_with_tax-discounttext1   = ls_pricing-ConditionTypeText.

                WHEN 2.
                  "Handle Discount2
                  ls_discount_with_tax-discountamount2 = ls_pricing-ConditionAmount.
                  ls_discount_with_tax-discounttext2   = ls_pricing-ConditionTypeText.

              ENDCASE.

              "Total Discount determination (with Tax)
              ls_discount_with_tax-totaldiscountamount += ls_pricing-ConditionAmount.
            ENDIF.
*End of insertion - HCOL_EXT - STF-1012 - DS2K920001

            "Set "Higher Price" exception indicator when condition type = MD05        "+HCOL_EXT - STF-1068
            IF ls_pricing-conditiontype = 'MD05'.                                     "+HCOL_EXT - STF-1068
              lfg_higher_price_exception = abap_true.                                 "+HCOL_EXT - STF-1068
            ENDIF.                                                                    "+HCOL_EXT - STF-1068


          ENDLOOP.
          IF sy-subrc = 0.
*Begin of insertion - HCOL_EXT - STF-1012 - DS2K920001

            "If Higher Price exception is raised, the total discount with tax         "+HCOL_EXT - STF-1068
            "must not be taken in account in Gross Price calculation!                 "+HCOL_EXT - STF-1068
            "->Gross Amount will be calculated later
            IF lfg_higher_price_exception IS NOT INITIAL.                             "+HCOL_EXT - STF-1068
              CLEAR <lfs_billing>-grossamount.                                        "+HCOL_EXT - STF-1068
            ELSE.                                                                     "+HCOL_EXT - STF-1068
              lv_TotalDiscountWithTax = ls_discount_with_tax-totaldiscountamount.
            ENDIF.                                                                    "+HCOL_EXT - STF-1068


            "Discount Determination
            IF <lfs_billing>-discountamount1 IS INITIAL AND <lfs_billing>-TotalDiscountWithoutTax IS INITIAL
              AND ls_discount_with_tax IS NOT INITIAL.
              "Map Gross Discount amounts to Billing Item structure
              <lfs_billing>-discountamount1         = ls_discount_with_tax-discountamount1.
              <lfs_billing>-discounttext1           = ls_discount_with_tax-discounttext1.
              <lfs_billing>-discountamount2         = ls_discount_with_tax-discountamount2.
              <lfs_billing>-discounttext2           = ls_discount_with_tax-discounttext2.
              <lfs_billing>-TotalDiscountWithoutTax = ls_discount_with_tax-totaldiscountamount.
            ENDIF.
*End of insertion - HCOL_EXT - STF-1012 - DS2K920001

            "Discounted Gross Amount determination
            IF <lfs_billing>-grossamount IS INITIAL AND <lfs_billing>-netsaleswithtax IS NOT INITIAL.

              "Gross Amount = Discounted Gross Amount + Total Discount Amount
              IF <lfs_billing>-netsaleswithtax < 0.
                <lfs_billing>-grossamount = <lfs_billing>-netsaleswithtax  - 1 * abs( lv_TotalDiscountWithTax ).    "+HCOL_EXT - STF-1012
              ELSE.
                <lfs_billing>-grossamount = <lfs_billing>-netsaleswithtax  + abs( lv_TotalDiscountWithTax ).        "+HCOL_EXT - STF-1012
              ENDIF.

            ENDIF.

            "Check gross amount consistency and adjust it if needed
            IF abs( <lfs_billing>-grossamount ) < abs( <lfs_billing>-retailsaleswithouttax ).

              "Gross Amount = Discounted Gross Amount + Total Discount Amount
              IF <lfs_billing>-netsaleswithtax < 0.
                <lfs_billing>-grossamount = <lfs_billing>-netsaleswithtax  - 1 * abs( lv_TotalDiscountWithTax ).    "+HCOL_EXT - STF-1012
              ELSE.
                <lfs_billing>-grossamount = <lfs_billing>-netsaleswithtax  + abs( lv_TotalDiscountWithTax ).        "+HCOL_EXT - STF-1012
              ENDIF.
            ENDIF.
*Begin of insertion - HCOL_EXT - STF-1012 - DS2K920001
            "In case of 100% discount, "Full Price" matches to Discount amount
            IF <lfs_billing>-grossamount IS INITIAL.
              <lfs_billing>-grossamount = -1 * lv_TotalDiscountWithTax.                                             "+HCOL_EXT - STF-1012
            ENDIF.
*End of insertion - HCOL_EXT - STF-1012 - DS2K920001
          ELSE.

            "Check and update Full Price (Gross Amount)
            IF <lfs_billing>-grossamount IS INITIAL AND <lfs_billing>-retailsaleswithouttax IS NOT INITIAL.
*Begin of replacement - HCOL_EXT - STF-1012 - DS2K920001
*              <lfs_billing>-grossamount  = <lfs_billing>-retailsaleswithouttax + abs( <lfs_billing>-taxamount ).
              IF <lfs_billing>-retailsaleswithouttax < 0.
                <lfs_billing>-grossamount  = <lfs_billing>-retailsaleswithouttax + - 1 * abs( <lfs_billing>-taxamount ).
              ELSE.
                <lfs_billing>-grossamount  = <lfs_billing>-retailsaleswithouttax + abs( <lfs_billing>-taxamount ).
              ENDIF.
*End of replacement - HCOL_EXT - STF-1012 - DS2K920001
            ENDIF.

          ENDIF.

          "Determine Retail Sales (Net Value)
          IF <lfs_billing>-netsaleswithouttax IS INITIAL.

            CLEAR <lfs_billing>-retailsaleswithouttax.
          ELSEIF <lfs_billing>-retailsaleswithouttax IS INITIAL.
            "Retail Sales = Net Sales without Tax (Net value) + sum of Discount without Tax
            IF <lfs_billing>-netsaleswithouttax < 0.
              <lfs_billing>-retailsaleswithouttax = <lfs_billing>-netsaleswithouttax - 1 * abs( <lfs_billing>-TotalDiscountWithoutTax ).
            ELSE.
              <lfs_billing>-retailsaleswithouttax = <lfs_billing>-netsaleswithouttax + abs( <lfs_billing>-TotalDiscountWithoutTax ).
            ENDIF.
          ENDIF.

*Begin of insertion - HCOL_EXT - STF-1012 - DS2K920001
          "Adjust the sign of Quantity value(i.e Return Invoice)
          IF <lfs_billing>-grossamount < 0.
            <lfs_billing>-billingquantity = -1 * abs( <lfs_billing>-billingquantity ).
          ENDIF.
*End of insertion - HCOL_EXT - STF-1012 - DS2K920001

*          Initialization
          CLEAR: lv_count,
                 lv_count2,                                                                                       "+HCOL_EXT - STF-1012 - DS2K920001
                 ls_discount_with_tax,                                                                            "+HCOL_EXT - STF-1012 - DS2K920001
                 lv_TotalDiscountWithTax,                                                                        "+HCOL_EXT - STF-1012 - DS2K920001
                 lfg_higher_price_exception.                                                                      "+HCOL_EXT - STF-1068 - DS2K920861

          "CSV Column Management
          "---------------------
          "Paste the line of data to the file
          lv_data =  me->m_convert_line_to_csv_format( is_data = <lfs_billing> ).
          TRANSFER lv_data TO lv_fname.

          DELETE me->at_billings.
        ENDLOOP.

        CLOSE DATASET lv_fname.

      CATCH cx_sy_file_open_mode INTO DATA(lo_err).
        av_error = abap_true.
        MESSAGE e001(zfbp_i_1023) WITH |{ me->av_fname }| INTO DATA(lv_dummy2).
        me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                     iv_msgtxt = CONV bapi_msg( lv_dummy2 ) ).
      CATCH cx_sy_file_authority INTO DATA(lo_err1).
        av_error = abap_true.
        MESSAGE e008(zfbp_i_1023) WITH |{ me->av_fname }| INTO lv_dummy2.
        me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                     iv_msgtxt = CONV bapi_msg( lv_dummy2 ) ).
    ENDTRY.

  ENDMETHOD.
*--------------------------------------------------------------------*
* Method M_LOGS
*--------------------------------------------------------------------*
* Display the messages of the process at the final step
*--------------------------------------------------------------------*
  METHOD m_logs.

    DATA lv_icon TYPE icon_l4.

    "REPORT management
    "-----------------

    IF me->av_billnbr IS NOT INITIAL.
      lv_icon = '@0S@'. "Info icon
      MESSAGE i005(zfbp_i_1023) WITH |{ me->av_billnbr }| INTO DATA(lv_dummy).
      WRITE: / lv_icon AS ICON,
               ac_info,                      "
               lv_dummy.
    ENDIF.

    "Item lines
    LOOP AT me->at_out_msg INTO DATA(ls_out_msg).

      CASE ls_out_msg-msgty.
        WHEN me->ac_success.
          lv_icon = '@08@'. "Green icon
        WHEN me->ac_error.
          lv_icon = '@0A@'. "Red icon
        WHEN OTHERS.
          lv_icon = '@0S@'. "Info icon

      ENDCASE.

      WRITE: / lv_icon AS ICON,                                   "Message icon indicator (Green or Red)
               condense( ls_out_msg-msgty ),                      "Message Status (Success or Error)
               condense( ls_out_msg-msgtxt ).                     "Message Text

    ENDLOOP.
    IF sy-subrc <> 0.
*      RSH_USER_SETTING	011	No data found for the current selection
      MESSAGE i004(zfbp_i_1023).
    ENDIF.

  ENDMETHOD.

************
**  PRIVATE
************

*--------------------------------------------------------------------*
*  M_SET_DEFAULT_DATE_RANGE
*--------------------------------------------------------------------*
*  Setter for range of selection date
* NOTE: default range is bteween 1st day of the month to today's date
*--------------------------------------------------------------------*
  METHOD m_set_default_date_range.
*                  IMPORT ir_date type ty_r_date

    me->ar_date = VALUE #( ( sign   = 'I'
                             option = 'BT'
                             low    = |{ sy-datum(6) }01|
                             high   = sy-datum ) ).
  ENDMETHOD.

*--------------------------------------------------------------------*
*  M_GENERATE_FILE_NAME
*--------------------------------------------------------------------*
*  Method to generate the file name depending on:
*  - Generic name
*  - Timestamp (YYYYMMDD_HHMMSS)
*--------------------------------------------------------------------*
  METHOD m_generate_file_name.

    me->av_fname = |S4H_BILLINGS|                     "
                   && '_' && |{ sy-datum }|           "Date stamp
                   && '_' && |{ sy-uzeit }|.          "Time stamp
  ENDMETHOD.
*--------------------------------------------------------------------*
*  M_GET_FILE_NAME
*--------------------------------------------------------------------*
*  Method to get the name of the CSV file
*--------------------------------------------------------------------*
  METHOD m_get_file_name.

    IF me->av_fname IS INITIAL.
      me->m_generate_file_name( ).
    ENDIF.
    "Return file name
    rv_fname = me->av_fname.

  ENDMETHOD.
**--------------------------------------------------------------------*
**  M_BUILD_CSV_HEADER
**--------------------------------------------------------------------*
**  Method to build the header for the CSV file
**--------------------------------------------------------------------*
  METHOD m_build_csv_header.
*             RETURNING VALUE(rv_header) TYPE string,
    DATA lv_column_names TYPE string.

    CONCATENATE:
        'TRANSACTION ID'
        'STORE_REGISTER'
        'STORE'
        'RECEIVING SITE'
        'TRANSACTION_CEGID'
        'TRANSACTION_DATE'
        'PRODUCT_TYPE'
        'MERCHENDISING CATEGORY CODE'
        'MERCHENDISING CATEGORY NAME'
        'PRODUCT HIERARCHY LEVEL1 CODE'
        'PRODUCT HIERARCHY LEVEL1 NAME'
        'PRODUCT HIERARCHY LEVEL2 CODE'
        'PRODUCT HIERARCHY LEVEL2 NAME'
        'PRODUCT HIERARCHY LEVEL3 CODE'
        'PRODUCT HIERARCHY LEVEL3 NAME'
        'PRODUCT HIERARCHY LEVEL4 CODE'
        'PRODUCT HIERARCHY LEVEL4 NAME'
        'FINAL QUANTITY'
        'CURRENCY'
*        'QUANTITY UNIT'
        'DISCOUNT_REASON_1 AMOUNT'
        'DISCOUNT_REASON_1 TEXT'
        'DISCOUNT_REASON_2 AMOUNT'
        'DISCOUNT_REASON_2 TEXT'

        'FULL_PRICE FINAL'
        'RETAIL_SALES_EXCL_TAX FINAL'
        'TOTAL_DISCOUNT_EXCL_TAX FINAL'
        'NET_SALES_INCL_TAX FINAL'
        'TAX_AMOUNT FINAL'
        'NET_SALES_EXCL_TAX FINAL'
        'CUSTOMER_NATIONALITY'
        'LAST_SEASON'
        'DOCUMENT_TYPE'                    "+HCOL_EXT - STF-1012
        'CANCELLED'                        "+HCOL_EXT - STF-1064
        'MOVINGAVERAGEPRICE'               "+HCOL_EXT - STF-1116
    INTO lv_column_names
    SEPARATED BY me->ac_csv_separator.

    "Return of method
    rv_header = '"' && |{ lv_column_names }| && '"'.

  ENDMETHOD.

**--------------------------------------------------------------------*
**  M_CONVERT_LINE_TO_CSV_FORMAT
**--------------------------------------------------------------------*
**  Method to convert the line of the data to CSV format and map the
**  CDS view columns(ZFI_C_ANAPLAN_SALES ) to the structure of the file
**--------------------------------------------------------------------*
  METHOD m_convert_line_to_csv_format.
*                         IMPORTING is_data TYPE zfi_c_anaplan_sales
*                         RETURNING VALUE(rv_line) TYPE string,
    DATA: ls_amounts TYPE ty_amounts.

    DATA lv_data_line TYPE string.

*   Paste input parameter to local variable
    DATA(ls_data) = is_data.

**   Convert all amounts to "char like"                                 "-HCOL_EXT STF-1064
*    MOVE-CORRESPONDING ls_data TO ls_amounts.                          "-HCOL_EXT STF-1064

*   Remove leading blank of converted amounts
*    me->m_format_amounts( CHANGING s_amounts = ls_amounts ).           "-HCOL_EXT STF-1064
    ls_amounts = me->m_format_amounts( EXPORTING is_data  = ls_data ).  "+HCOL_EXT STF-1064

    CONCATENATE:
      ls_data-TransactionId
      ls_data-StoreRegister
      ls_data-Store
      ls_data-ReceivingSite
      ls_data-TransactionCEGID
      ls_data-TransactionDate
      ls_data-ProductType
      ls_data-MerchendisingCategoryCode
      ls_data-MerchendisingCategoryName
      ls_data-ProductHierarchyCodeL1
      ls_data-ProductHierarchyNameL1
      ls_data-ProductHierarchyCodeL2
      ls_data-ProductHierarchyNameL2
      ls_data-ProductHierarchyCodeL3
      ls_data-ProductHierarchyNameL3
      ls_data-ProductHierarchyCodeL4
      ls_data-ProductHierarchyNameL4
      ls_amounts-BillingQuantity          "CHAR Like
      ls_data-currency
*      ls_data-BillingQuantityUnit
      ls_amounts-DiscountAmount1          "CHAR Like
      ls_data-DiscountText1

      ls_amounts-DiscountAmount2          "CHAR Like
      ls_data-DiscountText2

      ls_amounts-GrossAmount              "CHAR Like
      ls_amounts-RetailSalesWithoutTax    "CHAR Like
      ls_amounts-TotalDiscountWithoutTax  "CHAR Like
      ls_amounts-NetSalesWithTax          "CHAR Like
      ls_amounts-TaxAmount                "CHAR Like
      ls_amounts-NetSalesWithoutTax       "CHAR Like
      ls_data-ClientId
      ls_data-LastSeason
      ls_data-billingdocumenttype         "+HCOL_EXT - STF-1012
      ls_data-cancelled                   "+HCOL_EXT - STF-1064
      ls_amounts-MovingAveragePrice       "+HCOL_EXT - STF-1116 -> CHAR Like
      INTO lv_data_line
      SEPARATED BY me->ac_csv_separator.

    "Return of method
    rv_line = '"' && |{ lv_data_line }| && '"'.

  ENDMETHOD.
*  Begin of replacement - HCOL_EXT - STF-1064 - DS2K920861
**--------------------------------------------------------------------*
**  M_FORMAT_AMOUNTS
**--------------------------------------------------------------------*
**  Method to remove leading blank characters on each field amount value
**--------------------------------------------------------------------*
*  METHOD m_format_amounts.
**            CHANGING cs_amounts TYPE ty_amounts.
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-BillingQuantity ).       "Quantity
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-GrossAmount ).           "Gross Amount (PN10)
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-RetailSalesWithoutTax ).    "Net Sales without Tax (PN10 - ZMWS)
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-DiscountAmount1 ).
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-DiscountAmount2 ).
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-TotalDiscountWithoutTax ).
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-NetSalesWithTax ).
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-TaxAmount ).
*    me->m_format_sign( CHANGING cv_amount = cs_amounts-NetSalesWithoutTax ).
*
*  ENDMETHOD.
*--------------------------------------------------------------------*
*  M_FORMAT_AMOUNTS
*--------------------------------------------------------------------*
*  Method to remove leading blank characters on each field amount value
*--------------------------------------------------------------------*
  METHOD m_format_amounts.
*            IMPORTING is_data TYPE zfi_c_anaplan_sales
*            RETURNING rs_amounts TYPE ty_amounts.
*   Paste input parameter to local variable
    DATA(ls_data) = is_data.

*   Set currency of the amounts
    me->av_currency = ls_data-currency.

*   Format the values of quantity fields
    MOVE ls_data-BillingQuantity TO rs_amounts-BillingQuantity.
    me->m_format_sign( CHANGING cv_amount = rs_amounts-BillingQuantity ).                                                "Quantity

*   Format the values of the amount fields
    rs_amounts-GrossAmount              = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-GrossAmount ).           "Gross Amount (PN10)
    rs_amounts-RetailSalesWithoutTax    = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-RetailSalesWithoutTax ). "Net Sales without Tax (PN10 - ZMWS)
    rs_amounts-DiscountAmount1          = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-DiscountAmount1 ).
    rs_amounts-DiscountAmount2          = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-DiscountAmount2 ).
    rs_amounts-TotalDiscountWithoutTax  = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-TotalDiscountWithoutTax ).
    rs_amounts-NetSalesWithTax          = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-NetSalesWithTax ).
    rs_amounts-TaxAmount                = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-TaxAmount ).
    rs_amounts-NetSalesWithoutTax       = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-NetSalesWithoutTax ).
    rs_amounts-MovingAveragePrice       = me->m_format_sign_n_amt( CHANGING cv_amount = ls_data-MovingAveragePrice ).     "+HCOL_EXT - STF-1116
  ENDMETHOD.
*End of replacement - HCOL_EXT - STF-1064 - DS2K920861
*--------------------------------------------------------------------*
*  M_FORMAT_AMOUNTS
*--------------------------------------------------------------------*
*  Method to remove leading blank characters on each field amount value
*--------------------------------------------------------------------*
  METHOD m_format_sign.
*             CHANGING cv_amount TYPE char25
    CONSTANTS: lc_sign TYPE c VALUE '-'.

    SEARCH cv_amount FOR lc_sign.
    IF sy-subrc = 0 AND sy-fdpos <> 0.
      SPLIT cv_amount AT lc_sign INTO cv_amount DATA(lv_dummy).
      CONDENSE cv_amount.
      CONCATENATE lc_sign cv_amount INTO cv_amount.
    ELSE.

      CONDENSE cv_amount.
    ENDIF.

  ENDMETHOD.


*--------------------------------------------------------------------*
*  M_GET_PATH
*--------------------------------------------------------------------*
*  Method to get the target path to save the XML & PDF files
* - Logical file is fetched from customizing table(ZALLCA015T_01)
* - then physical file is determined from the logical file found
*   previously(tcode SFILE).
*--------------------------------------------------------------------*
  METHOD m_get_path.

    IF me->av_fpath IS INITIAL.

      "Fetch file path from customizing table
      SELECT SINGLE zoutput1,
             zoutput2
        FROM zallca015t_01
        INTO @DATA(ls_out)
        WHERE zcode = 'DEV038'
        AND zdomain = 'XX'
        AND zdata   = 'PATH'
        AND zinput1 = @sy-sysid
        AND zinput2 = @me->ac_zinput2_anaplan
        AND zinput3 = @me->ac_zinput3_ricefw.
      IF sy-subrc <> 0.
        av_error = abap_true.
        "No logical file name found in customizing table (zallca015t_01)
        MESSAGE e002(zfbp_i_1023) INTO DATA(lv_dummy).

        me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                     iv_msgtxt = CONV bapi_msg( lv_dummy ) ).

      ELSE.
        DATA lv_file TYPE string.

        "get the logical path.
        CALL FUNCTION 'FILE_GET_NAME'
          EXPORTING
            logical_filename = CONV fileintern( ls_out-zoutput2 )
            operating_system = sy-opsys
          IMPORTING
            file_name        = lv_file
          EXCEPTIONS
            file_not_found   = 1
            OTHERS           = 2.
        IF sy-subrc <> 0.

          av_error = abap_true.
          CLEAR lv_dummy.
          "SG 813 No physical path is configured for logical file name &1
          MESSAGE e003(zfbp_i_1023) WITH ls_out-zoutput2 INTO lv_dummy.

          me->m_collect_msg( EXPORTING iv_msgty  = me->ac_error
                                       iv_msgtxt = CONV bapi_msg( lv_dummy ) ).

        ELSE.
          REPLACE ALL OCCURRENCES OF '???' IN lv_file WITH ls_out-zoutput1.

*          Set file path
          me->av_fpath = lv_file.

        ENDIF.
      ENDIF.

    ENDIF.

    me->m_check_n_update_path( ).

*Return of method
    rv_path = me->av_fpath.

  ENDMETHOD.

  METHOD m_check_n_update_path.
    DATA lv_offset TYPE i VALUE IS INITIAL.

    "Paste input parameter to locale variable
    DATA(lv_path) = me->av_fpath.

    CONDENSE lv_path.

    DATA(lv_nbr) = strlen( lv_path ).
    IF lv_nbr > 0.
      lv_offset = lv_nbr - 1.
    ENDIF.

    IF lv_path+lv_offset(1) <> '/' OR
       lv_path+lv_offset(1) <> '\'.

      SPLIT lv_path AT '\' INTO TABLE DATA(lt_temp).

      IF lines( lt_temp ) > 1.
        lv_path = lv_path && '\'.
      ELSE.
        lv_path = lv_path && '/'.
      ENDIF.

    ENDIF.

*    Return of method
    me->av_fpath = lv_path.

  ENDMETHOD.

  METHOD m_collect_msg.
*                IMPORTING iv_msgty TYPE char07
*                          iv_msgtxt TYPE bapi_msg
    DATA: ls_msg TYPE ty_out_msg.

*  Paste input parameters to local structure
    ls_msg-msgty  = iv_msgty.
    ls_msg-msgtxt = iv_msgtxt.

    APPEND ls_msg TO me->at_out_msg.

  ENDMETHOD.
*Begin of insertion - HCOL_EXT - STF-1064 - DS2K920861
*--------------------------------------------------------------------*
*  M_FORMAT_SIGN_N_AMT
*--------------------------------------------------------------------*
*  Method to:
*  - convert amout in output format based on customizing table TCURX
*  - remove leading blank characters on each field amount value
*--------------------------------------------------------------------*
  METHOD m_format_sign_n_amt.
*             CHANGING cv_amount TYPE any
*             RETURNING VALUE(rv_amount) TYPE char25.
    CONSTANTS: lc_sign TYPE c VALUE '-'.
    DATA: lv_formated_amt TYPE char25.

    FIELD-SYMBOLS: <lfs_amount> TYPE any.

    DATA(lv_amount) = REF #( cv_amount ).
    ASSIGN lv_amount->* TO <lfs_amount>.
    IF sy-subrc = 0.
*     Convert value to external format: shift decimal point depending on currency
      me->m_convert_amount_to_external( CHANGING cv_amount = <lfs_amount> ).

*     Move sign from the end to the beginning of value
      MOVE <lfs_amount> TO lv_formated_amt.
      me->m_format_sign( CHANGING cv_amount = lv_formated_amt ).
    ENDIF.

*    Return of method
    rv_amount = lv_formated_amt.

  ENDMETHOD.
*--------------------------------------------------------------------*
*  M_CONVERT_AMOUNT_TO_EXTERNAL
*--------------------------------------------------------------------*
*  Method to convert the amount based on table TCURX
*  (decimal position is shifted depending on the currency)
*--------------------------------------------------------------------*
  METHOD m_convert_amount_to_external.
*                                  CHANGING cv_amount TYPE any,

    DATA: lv_converted_amount TYPE bapicurr_d,
          lref_data           TYPE REF TO data.
    FIELD-SYMBOLS: <lfs_amount> TYPE any.

    IF me->av_currency IS INITIAL OR
      cv_amount IS INITIAL.
      RETURN.
    ENDIF.

    "Paste input parameters to local variable
    DATA(lv_currency) = me->av_currency.

    lref_data = REF #( cv_amount ).

    ASSIGN lref_data->* TO <lfs_amount>.
    IF sy-subrc = 0.
      CALL FUNCTION 'BAPI_CURRENCY_CONV_TO_EXTERNAL'
        EXPORTING
          currency        = lv_currency
          amount_internal = <lfs_amount>
        IMPORTING
          amount_external = lv_converted_amount.

      "Return of method
      MOVE lv_converted_amount TO cv_amount.
    ENDIF.

  ENDMETHOD.
*End of insertion - HCOL_EXT - STF-1064 - DS2K920861
ENDCLASS.
