*&---------------------------------------------------------------------*
*& Include          ZFI_ECOMM_INVOICE_C01
*&---------------------------------------------------------------------*

*----------------------------------------------------------------------*
* Program Description: Printout Form of Ecommerce Customer Invoice & Credit note
* Developer: Jhastler Aero C Abong
* Creation Date: 2024-08-19
* RICEFW/Ref: F_031
* Charm: 3000000594
* TR: DS2K906168
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000001055
* TR: DS2K908976
* Developer: JABO_EXT
* Date: 20.12.2024
* Description: DPO-11023 | DPO-11065 Invoice order - Issues in the PDF
* invoice/credit note (template, missing and wrong data) - F_031
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 	      3000001239
* TR:           DS2K910013
* Developer:    JABO_EXT
* Date:         21.02.2025
* Description:  INC1275125: Wrong server link for PROD
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------* "BEGIN OF: CHANGED BY: JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
* Charm: 	      3000001340
* TR:           DS2K910431
* Developer:    JABO_EXT
* Date:         16.04.2025
* Description:  R6 eCo F_031 - SG/TW Changes
*----------------------------------------------------------------------*
* Charm:        3000001755
* TR:           DS2K913446
* Developer:    AMAT_EXT
* Date:         25.08.2025
* Description:  DPO-17264 F_031 Invoice - Fix billing address
*----------------------------------------------------------------------*
* Charm:        3000001755
* TR:           DS2K913524
* Developer:    AMAT_EXT
* Date:         25.08.2025
* Description:  DPO-17264 F_031 Invoice - Fix billing address
*----------------------------------------------------------------------*
* Charm:        3000001755
* TR:           DS2K913545
* Developer:    AMAT_EXT
* Date:         25.08.2025
* Description:  DPO-17264 F_031 Invoice - Fix billing address
*----------------------------------------------------------------------*
* Charm:        3000001755
* TR:           DS2K914132
* Developer:    RSAG_EXT
* Date:         26.09.2025
* Description:  DPO-16240 F_031 PDF credit note (missing and wrong data) - Lost Parcel
*----------------------------------------------------------------------*
* Charm:        3000002032
* TR:           DS2K914693
* Developer:    MCUE_EXT
* Date:         16.10.2025
* Description:  F_031 title language issue DPO-16240
*----------------------------------------------------------------------*
* Charm:        3000002062
* TR:           DS2K914855
* Developer:    MCUE_EXT
* Date:         23.10.2025
* Description:  S : WB: R6 F031 - Delivery Add DPO-18314
*----------------------------------------------------------------------*
* Charm:        3000002095
* TR:           DS2K914986
* Developer:    MCUE_EXT
* Date:         05.11.2025
* Description:  S : WB: R6 F031 'ZCUS' language input DPO-18402
*----------------------------------------------------------------------*
* Charm:        3000002415
* TR:           DS2K916422
* Developer:    RDEL_EXT
* Date:         10.03.2026
* Description:  F031_DPO-19021 E-Commerce invoice Form
*----------------------------------------------------------------------*

CLASS lcl_ecomm_invoice DEFINITION FINAL.
  PUBLIC SECTION.

    "Constants
    CONSTANTS:
*- Begin of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*
      lc_rathernotsay          TYPE string              VALUE 'RAT.',
*- End of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*
      "Forms
      lc_form_ec_inv           TYPE fpname              VALUE 'ZFI_PRINTOUTS_ECOMM_INVOICE',        "Constant for adobe form ZFI_PRINTOUTS_ECOMM_INVOICE
      lc_form_ec_cnt           TYPE fpname              VALUE 'ZFI_PRINTOUTS_ECOMM_CNOTES',         "Constant for adobe form ZFI_PRINTOUTS_ECOMM_CNOTES

      "Function Modules
      lc_fm_inv(24)            TYPE c                   VALUE 'RV_INVOICE_DOCUMENT_READ',           "Character constant for the FM RV_INVOICE_DOCUMENT_READ
      lc_fm_read(9)            TYPE c                   VALUE 'READ_TEXT',                          "Character constant for the FM READ_TEXT
      lc_fm_jopen(11)          TYPE c                   VALUE 'FP_JOB_OPEN',                        "Character constant for the FM FP_JOB_OPEN
      lc_fm_name(23)           TYPE c                   VALUE 'FP_FUNCTION_MODULE_NAME',            "Character constant for the FM FP_FUNCTION_MODULE_NAME
      lc_fm_nast(23)           TYPE c                   VALUE 'NAST_PROTOCOL_UPDATE',               "Character constant for the FM NAST_PROTOCOL_UPDATE
      lc_fm_jcls(12)           TYPE c                   VALUE 'FP_JOB_CLOSE',                       "Character constant for the FM FP_JOB_CLOSE
      lc_fm_conv_file(22)      TYPE c                   VALUE 'SCMS_XSTRING_TO_BINARY',             "Character constant for the FM SCMS_XSTRING_TO_BINARY
      lc_fm_get_file(13)       TYPE c                   VALUE 'FILE_GET_NAME',                      "Character constant for the FM FILE_GET_NAME
      lc_fm_read_dir(12)       TYPE c                   VALUE 'RZL_READ_DIR',                       "Character constant for the FM RZL_READ_DIR
      lc_fm_sxpg(25)           TYPE c                   VALUE 'SXPG_COMMAND_EXECUTE_LONG',          "Character constant for the FM SXPG_COMMAND_EXECUTE_LONG

      lc_s(1)                  TYPE c                   VALUE 'S',                                  "Character constant for success message type
      lc_e(1)                  TYPE c                   VALUE 'E',                                  "Character constant for error message type
      lc_i                     TYPE c                   VALUE 'I',                                  "Character constant for error message type
      lc_eq                    TYPE string              VALUE 'EQ',                                  "Character constant for error message type
      lc_sep(1)                TYPE c                   VALUE '/',                                  "Character constant for path separator
      lc_flag(1)               TYPE c                   VALUE 'X',                                  "Character constant for flag
      lc_dup(9)                TYPE c                   VALUE 'DUPLICATE',                          "Character constant for Duplicate Printing
      lc_cr(2)                 TYPE c                   VALUE cl_abap_char_utilities=>cr_lf,        "Character constant for new line variable   "change RDEL_EXT 10/03/26 DS2K916422 3000002415
      lc_en                    TYPE spras               VALUE 'E',                                  "Character constant for english language

      lc_ps1                   TYPE sysid               VALUE 'PS1',                                "Constant for PS1 sysid
      lc_pdfpattern(5)         TYPE c                   VALUE '*.pdf',                              "Character constant for .pdf filename pattern
      lc_out_zeco              TYPE nast-kschl          VALUE 'ZECO',                               "Constant for the output type ZECO
      lc_out_zeaz              TYPE nast-kschl          VALUE 'ZEAZ',                               "Constant for the output type ZEAZ
      lc_eco_inv_log_path      TYPE filename-fileintern VALUE 'ZFI_ECO_INVOICE_ARCHIVE_FILE',       "Constant for logical filename of invoice
      lc_eco_inv_log_path_prod TYPE filename-fileintern VALUE 'ZFI_ECO_INVOICE_ARCHIVE_FILE_PROD',  "Constant for logical filename of invoice +JABO_EXT 21.02.2025 DS2K910013 3000001239
      lc_command_dir           TYPE sxpgcolist-name     VALUE 'Z_CREATE_DIR'                        "Constant for custom command name Z_CREATE_DIR
     ,lc_zsdo_deladd           TYPE rvari_vnam          VALUE 'ZSDO_DELADD'
     .

*Start of DS2K914693 by MCUE_EXT on 16.10.2025
    TYPES:
      BEGIN OF lty_tsad3t,
        vbeln      TYPE vbpa-vbeln,
        title_medi TYPE tsad3t-title_medi,
      END OF lty_tsad3t,

      ty_tsad3t TYPE STANDARD TABLE OF lty_tsad3t.
*End of DS2K914693 by MCUE_EXT on 16.10.2025

    "Select Data - Retrieval of values
    DATA: lv_spras         TYPE thead-tdspras,                                             "Local variablefor tdspras
          lv_vkorg         TYPE vbrk-vkorg,                                                "Local variable for vkorg
          lv_name          TYPE thead-tdname,                                              "Local variable for tdname
          ls_vbrk_i        TYPE vbrk,                                                      "Local structure for VBRK
          ls_ecomm_header  TYPE zfi_ecomm_header,                                          "Local structure for Ecomm Header
          ls_ecomm_address TYPE zfi_ecomm_address,                                         "Local structure for Ecomm Address
          ls_ecomm_item    TYPE zfi_ecomm_item,                                            "Local structure for Ecomm Item
          ls_ecomm_sum_pay TYPE zfi_ecomm_sum_pay,                                         "Local structure for Ecomm Summary of Payment
          ls_ecomm_labels  TYPE zfi_ecomm_labels,                                          "Local structure for Ecomm Labels
          lt_item          TYPE zfi_ecomm_titem,                                           "Local internal table for Ecomm Item
          lt_xkomv         TYPE STANDARD TABLE OF komv,                                    "Local internal table for XKOMV
          lt_xvbpa         TYPE STANDARD TABLE OF vbpavb,                                  "Local internal table for XVBPA
          lt_xvbrk         TYPE STANDARD TABLE OF vbrkvb,                                  "Local internal table for XVBRK
          lt_xvbrp         TYPE STANDARD TABLE OF vbrpvb,                                  "Local internal table for XVBRP
          lo_select        TYPE REF TO zcl_fi_ecomm_retrieve_data,                         "Local object for class zcl_fi_ecomm_retrieve_data
*Start of DS2K914132 by RSAG_EXT on 26.09.2025
          lo_tvarvc        TYPE REF TO zcl_tvarvc_om,
*End of DS2K914132 by RSAG_EXT on 26.09.2025
*- Begin of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*
          lv_title_rule    TYPE string,
*- End of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*
*- Begin of Insert AMAT_EXT DS2K913545 2025-08-28 DPO-17264 -*
          lv_off           TYPE i,
          lv_len           TYPE i,
          lt_tsad3t        TYPE ty_tsad3t,                                                "++DS2K914693 by MCUE_EXT on 16.10.2025
*- End of Insert AMAT_EXT DS2K913545 2025-08-28 DPO-17264 -*
          "Form Output - Display/Store to AL11
          l_fm_name        TYPE funcname,                                                  "Local variable for the created FM of the form
          l_form_name      TYPE fpname,                                                    "Local variable for which Form to be used
          l_docparamsfi    TYPE sfpdocparams,                                              "Local structure for Form Parameters
          l_docparams      TYPE sfpoutputparams,                                           "Local structure for Output Parameters
          l_foutput        TYPE fpformoutput,                                              "Local structure for Output of the Form
          l_params         TYPE char1024,                                                  "Local structure for command parameters
          l_status         TYPE extcmdexex-status,                                         "Local structure for parameters of SXPG_COMMAND_EXECUTE
          l_exitcode       TYPE extcmdexex-exitcode,                                       "Local structure for parameters of SXPG_COMMAND_EXECUTE
          lv_billtyp       TYPE vbrk-fkart,                                                "Local variable for billing type
          lv_name3         TYPE edi3036_c,                                                 "Local variable for eStore
          lv_filepath      TYPE char200,                                                   "Local variable for getting the filename from FM FILE_GET_NAME
          lv_log_file      TYPE filename-fileintern,                                       "Local variable for the logical file name
          ls_joboutput     TYPE sfpjoboutput,                                              "Local structure for Return Form Processing
          lt_pdf_attmnt    TYPE solix_tab,                                                 "Local internal table for the PDF attachment
          lt_file_tbl      TYPE STANDARD TABLE OF salfldir,                                "Local internal table for file contents
          lt_exec          TYPE STANDARD TABLE OF btcxpm.                                  "Local internal table for log message from external program to calling program

    "Methods
    METHODS:
      retrieve_data
        IMPORTING
          i_nast TYPE nast,                                                                 "Importing Parameter for Nast
      get_stexts
        IMPORTING
          i_id                   TYPE thead-tdid                                              "Importing Parameter for id
          i_lang                 TYPE thead-tdspras                                           "Importing Parameter for language
          i_obj                  TYPE thead-tdobject                                          "Importing Parameter for object
          i_name                 TYPE thead-tdname                                            "Importing Parameter for name
        EXPORTING
          e_stext_name           TYPE zfi_ecomm_stext-stext_name                              "Exporting Parameter for Customer Name
          e_stext_country        TYPE zfi_ecomm_stext-stext_country                           "Exporting Parameter for OC04 Country
          e_stext_company        TYPE zfi_ecomm_stext-stext_company                           "Exporting Parameter for Company SText
          e_stext_refsales_en    TYPE zfi_ecomm_stext-stext_refsales_en                       "Exporting Parameter for Ref Sales EN
          e_stext_refsales_cn    TYPE zfi_ecomm_stext-stext_refsales_cn                       "Exporting Parameter for Ref Sales CN
          e_stext_cs_relations   TYPE zfi_ecomm_stext-stext_cs_relations                      "Exporting Parameter for Customer Relations
          e_stext_refsales_ae_en TYPE zfi_ecomm_stext-stext_refsales_ae_en                    "RDEL_EXT 10/03/26 DS2K916422 3000002415
          e_stext_refsales_ae_ar TYPE zfi_ecomm_stext-stext_refsales_ae_ar                    "RDEL_EXT 10/03/26 DS2K916422 3000002415
          e_stext_refsales_qr_ae TYPE string                                                  "RDEL_EXT 10/03/26 DS2K916422 3000002415
        CHANGING
          mt_tab                 TYPE tlinet                                                  "Changing Parameter for itab
        EXCEPTIONS
          unable_to_read_text,                                                              "Exceptions Parameter for texts unable to read

      "Start of DS2K914693 by MCUE_EXT on 16.10.2025
      get_tsad3t
        IMPORTING
          i_vbeln  TYPE vbeln
          i_parvw  TYPE parvw
        CHANGING
          m_tsad3t TYPE ty_tsad3t,
      "End of DS2K914693 by MCUE_EXT on 16.10.2025

      "Bgn of DS2K914986 by MCUE_EXT on 05.11.2025
      get_deladd
        IMPORTING
          iv_line1  TYPE tdline
        EXPORTING
          ev_output TYPE tdline,
      "End of DS2K914986 by MCUE_EXT on 05.11.2025

      form_output
        IMPORTING
          i_nast    TYPE nast                                                               "Importing Parameter for Nast
          i_xscreen TYPE char1                                                              "Importing Parameter for screen
        CHANGING
          m_retcode TYPE sysubrc                                                            "Changing Parameter for return code
        EXCEPTIONS
          create_dir_error                                                                  "Exceptions Parameter for error in creating directory
          transfer_file_failed.                                                             "Exceptions Parameter for error in transferring the file to AL11 folder
ENDCLASS.

CLASS lcl_ecomm_invoice IMPLEMENTATION.
**&--------------------------------------------------------------------*
**&      Method  select_data
**&--------------------------------------------------------------------*
**       Retrieval of values
**---------------------------------------------------------------------*
  METHOD retrieve_data.
*Start of DS2K914132 by RSAG_EXT on 26.09.2025
    DATA: lo_tvarvc TYPE REF TO zcl_tvarvc_om
         ,lr_name   TYPE zall_tvarvc_name
         .
*End of DS2K914132 by RSAG_EXT on 26.09.2025


    "Retrieve object key
    ls_vbrk_i-vbeln = i_nast-objky.
    DATA(lv_vstat)  = i_nast-vstat.
*Start of DS2K914132 by RSAG_EXT on 26.09.2025
    lr_name  = VALUE #( sign   = lc_i
                        option = lc_eq
                      (  low   = lc_zsdo_deladd ) ).

    lo_tvarvc = zcl_tvarvc_om=>get_instance( lr_name ).
*End of DS2K914132 by RSAG_EXT on 26.09.2025

    "Retrieve invoice details using document number
    CALL FUNCTION lc_fm_inv "RV_INVOICE_DOCUMENT_READ
      EXPORTING
        vbrk_i       = ls_vbrk_i
      TABLES
        xkomv        = lt_xkomv
        xvbpa        = lt_xvbpa
        xvbrk        = lt_xvbrk
        xvbrp        = lt_xvbrp
      EXCEPTIONS
        no_authority = 0
        OTHERS       = 0.
    ##NEEDED IF sy-subrc <> 0.
    ENDIF.

    "Pass class instance to object
    lo_select = NEW zcl_fi_ecomm_retrieve_data( ).

    "Call method select_data
    lo_select->select_data(
    EXPORTING
      i_cntry   = gs_ecomm_stext-stext_country
      i_vstat   = lv_vstat
      i_vbrk    = ls_vbrk_i
      it_xvbpa  = lt_xvbpa
      it_xvbrk  = lt_xvbrk
      it_xvbrp  = lt_xvbrp ).

    "Get the value of structures and tables from the class
    ls_ecomm_header  = lo_select->gs_ecomm_header.
    ls_ecomm_address = lo_select->gs_ecomm_address.
    lt_item          = lo_select->gt_item.
    ls_ecomm_sum_pay = lo_select->gs_ecomm_sum_pay.
    ls_ecomm_labels  = lo_select->gs_ecomm_labels.
    gs_ecomm_stext   = lo_select->gs_ecomm_stext.
    lv_name3         = lo_select->g_name3.
    lv_billtyp       = lo_select->g_fkart.
    lv_spras         = lo_select->g_lang.
    g_vkorg          = lo_select->g_vkorg. "+JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
*Start of +RDEL_EXT 10/03/26 DS2K916422 3000002415
    CALL FUNCTION c_fm_isola "CONVERSION_EXIT_ISOLA_OUTPUT
      EXPORTING
        input  = lo_select->g_lang
      IMPORTING
        output = g_langu.

    "Call method to retrieve standard texts for Sales Terms(AE) QR
    me->get_stexts(
      EXPORTING
        i_id          = c_txt_id_st
        i_lang        = c_txt_lang_en
        i_name        = c_txt_ae_qr
        i_obj         = c_txt_obj_text
      IMPORTING
        e_stext_refsales_qr_ae = DATA(lv_qr)
      CHANGING
        mt_tab        = gt_stext
      EXCEPTIONS
        unable_to_read_text = 1
     ).

    cl_rstx_barcode_renderer=>qr_code(
      EXPORTING
        i_module_size      = 20
        i_mode             = 'A'
        i_error_correction = 'H'
        i_barcode_text     = lv_qr
      IMPORTING
        e_bitmap           = ls_ecomm_header-ae_qr_code
           ).
*End of +RDEL_EXT 10/03/26 DS2K916422 3000002415 ls_ecomm_header-ae_qr_code

    " BEGIN OF: CHANGED BY: JABO_EXT DPO-11023 DPO-11065
    lv_spras = COND #( WHEN lv_spras NE lc_en
                       THEN lc_en
                       ELSE lv_spras ).
    "Retrieve Customer Name
    DATA(lv_bill_name) = lo_select->g_bill_name.
    ls_ecomm_address-bil_add = |{ condense( lv_bill_name ) }{ lc_cr(1) }{ ls_ecomm_address-bil_add }|.   "change RDEL_EXT 10/03/26 DS2K916422 3000002415

    "Start of DS2K914693 by MCUE_EXT on 16.10.2025
    CLEAR lt_tsad3t[].
    get_tsad3t(
      EXPORTING
        i_vbeln = lo_select->g_vbeln
        i_parvw = 'WE'"equivalent Partner Function of 'SH'
      CHANGING
        m_tsad3t = lt_tsad3t
    ).
    "End of DS2K914693 by MCUE_EXT on 16.10.2025

*Begin of change RDEL_EXT 10/03/26 DS2K916422 3000002415
    DATA(lv_glang) = CONV spras( lo_select->g_lang )."INSERT of DS2K914986 by MCUE_EXT on 05.11.2025
    IF lv_billtyp EQ c_fkart_zeco.
      lv_name = i_nast-objky.

      me->get_stexts(
      EXPORTING
        i_id           = c_txt_id_zcus
        i_lang         = lv_glang "INSERT of DS2K914986 by MCUE_EXT on 05.11.2025
        i_name         = lv_name
        i_obj          = c_txt_obj_vbbk
      IMPORTING
        e_stext_name   = gs_ecomm_stext-stext_name
      CHANGING
        mt_tab         = gt_stext ).
      IF gs_ecomm_stext-stext_name IS INITIAL.
        me->get_stexts(
        EXPORTING
          i_id           = c_txt_id_zcus
          i_lang         = lc_en
          i_name         = lv_name
          i_obj          = c_txt_obj_vbbk
        IMPORTING
          e_stext_name   = gs_ecomm_stext-stext_name
        CHANGING
          mt_tab         = gt_stext ).
      ENDIF.

      IF gs_ecomm_stext-stext_name IS NOT INITIAL.
        ls_ecomm_address-del_add = |{ condense( gs_ecomm_stext-stext_name ) }{ lc_cr(1) }{ ls_ecomm_address-del_add }|.
      ENDIF.
*Start of DS2K914132 by RSAG_EXT on 26.09.2025
    ELSEIF lv_billtyp IN lo_tvarvc->get_range_for_field( lc_zsdo_deladd ).
*End of DS2K914132 by RSAG_EXT on 26.09.2025

      lv_name  = lo_select->g_vbeln.
      me->get_stexts(
      EXPORTING
        i_id           = c_txt_id_zcus
        i_lang         = lv_glang
        i_name         = lv_name
        i_obj          = c_txt_obj_vbbk
      IMPORTING
        e_stext_name   = gs_ecomm_stext-stext_name
      CHANGING
        mt_tab         = gt_stext ).
      IF gs_ecomm_stext-stext_name IS INITIAL.
        me->get_stexts(
        EXPORTING
          i_id           = c_txt_id_zcus
          i_lang         = lc_en
          i_name         = lv_name
          i_obj          = c_txt_obj_vbbk
        IMPORTING
          e_stext_name   = gs_ecomm_stext-stext_name
        CHANGING
          mt_tab         = gt_stext ).
      ENDIF.

      IF gs_ecomm_stext-stext_name IS NOT INITIAL.
        ls_ecomm_address-del_add = |{ condense( gs_ecomm_stext-stext_name ) }{ lc_cr(1) }{ ls_ecomm_address-del_add }|.
      ENDIF.
    ENDIF.
*End of change RDEL_EXT 10/03/26 DS2K916422 3000002415
    " END OF: CHANGED BY: JABO_EXT DPO-11023 DPO-11065
  ENDMETHOD.

**&--------------------------------------------------------------------*
**&      Method  get_stexts
**&--------------------------------------------------------------------*
**       Retrieval of Standard Texts
**---------------------------------------------------------------------*
  METHOD get_stexts.
    "FM to read standard texts
    CALL FUNCTION lc_fm_read "READ_TEXT
      EXPORTING
        id                      = i_id
        language                = i_lang
        name                    = i_name
        object                  = i_obj
      TABLES
        lines                   = mt_tab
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

      IF mt_tab IS NOT INITIAL.
        DATA(lv_line1) = VALUE #( mt_tab[ 1 ]-tdline OPTIONAL ).
        DATA(lv_line2) = VALUE #( mt_tab[ 2 ]-tdline OPTIONAL ).



        "Pass the lines of text to parameters
        CASE i_lang.
          WHEN c_txt_lang_en.
            CASE i_name.
              WHEN c_txt_country.
                e_stext_country       = lv_line1.
              WHEN g_company.
                e_stext_company       = lv_line1 .
                gs_ecomm_stext-stext_regnum = COND #( WHEN g_vkorg EQ g_vkorg_tw
                                              THEN lv_line1
                                              ELSE gs_ecomm_stext-stext_regnum ).
              WHEN c_txt_refsales_en.
                e_stext_refsales_en   = |{ lv_line1 } { lv_line2 }|.
                gs_ecomm_stext-stext_refsales_en1 = e_stext_refsales_en+38(63).
                e_stext_refsales_en   = e_stext_refsales_en(38).
*Begin of +RDEL_EXT 10/03/26 DS2K916422 3000002415
              WHEN c_txt_refsales_ae.
                e_stext_refsales_ae_en = |{ lv_line1 } { lv_line2 }|.
              WHEN c_txt_ae_qr.
                e_stext_refsales_qr_ae = |{ lv_line1 } { lv_line2 }|.
*End of +RDEL_EXT 10/03/26 DS2K916422 3000002415
              WHEN c_txt_cs_relation OR c_txt_cs_relation_ae.   "change RDEL_EXT 10/03/26 DS2K916422 3000002415
                e_stext_cs_relations  = |{ lv_line1 } { lv_line2 }|.
              WHEN lv_name.
*- Begin of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*
                lv_title_rule = VALUE #( gt_tvarvc[ name = c_f031_title_rule ]-low OPTIONAL ).
*- Begin of Change AMAT_EXT DS2K913545 2025-08-28 DPO-17264 -*
                FIND FIRST OCCURRENCE OF lc_rathernotsay IN lv_line1 IGNORING CASE MATCH OFFSET lv_off MATCH LENGTH lv_len.
                IF sy-subrc EQ 0.
                  REPLACE lv_line1+lv_off(lv_len) WITH lv_title_rule INTO lv_line1.
                  CONDENSE lv_line1.
*                ENDIF."Deletion of DS2K914693 by MCUE_EXT on 16.10.2025
*- End of Change AMAT_EXT DS2K913545 2025-08-28 DPO-17264 -*
*- End of Insert AMAT_EXT DS2K913446 2025-08-28 DPO-17264 -*

                  "Start of DS2K914693 by MCUE_EXT on 16.10.2025
                ELSE.
                  IF NOT lt_tsad3t[] IS INITIAL.
                    DATA(ls_tsad3t) = VALUE #( lt_tsad3t[ vbeln = lo_select->g_vbeln ] OPTIONAL ). "#EC CI_STDSEQ
                    IF NOT ls_tsad3t-title_medi IS INITIAL.
                      DATA(lv_period) = '.'.
                      SPLIT lv_line1 AT lv_period INTO DATA(lv_string1) DATA(lv_string2).

                      IF NOT lv_string1 IS INITIAL"++DPO-18314
                        AND NOT lv_string2 IS INITIAL."++DPO-18314 - only translate if there is Title of name
                        CLEAR lv_line1.
                        lv_line1 = |{ ls_tsad3t-title_medi }{ lv_string2 }|.
                      ENDIF.

                    ENDIF.
                  ENDIF.
                ENDIF.
                "End of DS2K914693 by MCUE_EXT on 16.10.2025

                e_stext_name = lv_line1.
              WHEN OTHERS.
            ENDCASE.
          WHEN c_txt_lang_zh.
            CASE i_name.
              WHEN g_company.
                e_stext_company       = lv_line1.
              WHEN c_txt_refsales_cn.
                e_stext_refsales_cn = |{ lv_line1 }|.
                gs_ecomm_stext-stext_refsales_cn1 = e_stext_refsales_cn+12(38).
                e_stext_refsales_cn   = e_stext_refsales_cn(12).
                "Bgn of DS2K914986 by MCUE_EXT on 05.11.2025
              WHEN lv_name.

                DATA(lv_output) = VALUE tdline( ).

                get_deladd(
                  EXPORTING
                    iv_line1 = lv_line1
                  IMPORTING
                    ev_output = lv_output
                ).

                e_stext_name = lv_output.

                "End of DS2K914986 by MCUE_EXT on 05.11.2025
              WHEN OTHERS.
            ENDCASE.
*Begin of +RDEL_EXT 10/03/26 DS2K916422 3000002415
          WHEN c_txt_lang_ar.
            CASE i_name.
              WHEN g_company.
                gs_ecomm_stext-stext_company_ar = lv_line1.
              WHEN c_txt_refsales_ae.
                e_stext_refsales_ae_ar = |{ lv_line1 } { lv_line2 }|.
              WHEN c_txt_cs_relation_ae.
                gs_ecomm_stext-stext_cs_relations_ar  = |{ lv_line1 } { lv_line2 }|.
              WHEN lv_name.
                lv_title_rule = VALUE #( gt_tvarvc[ name = c_f031_title_rule ]-low OPTIONAL ).
                FIND FIRST OCCURRENCE OF lc_rathernotsay IN lv_line1 IGNORING CASE MATCH OFFSET lv_off MATCH LENGTH lv_len.
                IF sy-subrc EQ 0.
                  REPLACE lv_line1+lv_off(lv_len) WITH lv_title_rule INTO lv_line1.
                  CONDENSE lv_line1.
                ELSE.
                  IF NOT lt_tsad3t[] IS INITIAL.
                    CLEAR: ls_tsad3t, lv_string1, lv_string2.
                    ls_tsad3t = VALUE #( lt_tsad3t[ vbeln = lo_select->g_vbeln ] OPTIONAL ). "#EC CI_STDSEQ
                    IF NOT ls_tsad3t-title_medi IS INITIAL.
                      lv_period = '.'.
                      SPLIT lv_line1 AT lv_period INTO lv_string1 lv_string2.

                      IF NOT lv_string1 IS INITIAL
                        AND NOT lv_string2 IS INITIAL.
                        CLEAR lv_line1.
                        lv_line1 = |{ ls_tsad3t-title_medi }{ lv_string2 }|.
                      ENDIF.

                    ENDIF.
                  ENDIF.
                ENDIF.

                e_stext_name = lv_line1.
              WHEN OTHERS.
            ENDCASE.
*End of +RDEL_EXT 10/03/26 DS2K916422 3000002415
          WHEN OTHERS.
        ENDCASE.
        CLEAR: lv_line1, lv_line2.
      ENDIF.
    ENDIF.
  ENDMETHOD.

**&--------------------------------------------------------------------*
**&      Method  form_output
**&--------------------------------------------------------------------*
**       Output of the Form - Display | Email
**---------------------------------------------------------------------*
  METHOD form_output.
    l_docparams-getpdf = SWITCH #( i_nast-kschl
                          WHEN lc_out_zeco
                            THEN space
                          WHEN lc_out_zeaz
                            THEN lc_flag ).

    CALL FUNCTION lc_fm_jopen "FP_JOB_OPEN
      CHANGING
        ie_outputparams = l_docparams
      EXCEPTIONS
        cancel          = 1
        usage_error     = 2
        system_error    = 3
        internal_error  = 4
        OTHERS          = 5.
    IF sy-subrc <> 0.
      m_retcode = sy-subrc.
      RETURN.
    ENDIF.

    "Retrieve which form to process by its billing type and sales org
    l_form_name = COND #( WHEN VALUE #( gt_fkart[ low = |{ lv_billtyp }/{ g_vkorg }/{ g_langu }| ]-high OPTIONAL ) IS NOT INITIAL "+RDEL_EXT 10/03/26 DS2K916422 3000002415
                            THEN VALUE #( gt_fkart[ low = |{ lv_billtyp }/{ g_vkorg }/{ g_langu }| ]-high OPTIONAL )              "+RDEL_EXT 10/03/26 DS2K916422 3000002415
                          ELSE VALUE #( gt_fkart[ low = |{ lv_billtyp }/{ g_vkorg }| ]-high OPTIONAL ) ). "#EC CI_STDSEQ +JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes

    TRY.
        CALL FUNCTION lc_fm_name "FP_FUNCTION_MODULE_NAME
          EXPORTING
            i_name     = l_form_name
          IMPORTING
            e_funcname = l_fm_name.

      CATCH cx_fp_api_repository cx_fp_api_usage cx_fp_api_internal INTO DATA(lv_error).
        MESSAGE lv_error->get_longtext( ) TYPE lc_s DISPLAY LIKE lc_e.
        m_retcode = 99.
        RETURN.
    ENDTRY.

    CALL FUNCTION l_fm_name "l_form_name
      EXPORTING
        /1bcdwb/docparams  = l_docparamsfi
        is_ecomm_labels    = ls_ecomm_labels
        is_ecomm_header    = ls_ecomm_header
        is_ecomm_address   = ls_ecomm_address
        is_ecomm_sum_pay   = ls_ecomm_sum_pay
        is_ecomm_stext     = gs_ecomm_stext
        it_ecomm_item      = lt_item
      IMPORTING
        /1bcdwb/formoutput = l_foutput
      EXCEPTIONS
        formatting_error   = 1
        internal_error     = 2
        send_error         = 3
        user_canceled      = 4
        OTHERS             = 5.
    IF sy-subrc <> 0.
      "error handling
      m_retcode = sy-subrc.
      IF i_xscreen = space.
        CALL FUNCTION lc_fm_nast "NAST_PROTOCOL_UPDATE
          EXPORTING
            msg_arbgb              = syst-msgid
            msg_nr                 = syst-msgno
            msg_ty                 = syst-msgty
            msg_v1                 = syst-msgv1
            msg_v2                 = syst-msgv2
            msg_v3                 = syst-msgv3
            msg_v4                 = syst-msgv4
          EXCEPTIONS
            message_type_not_valid = 0
            no_sy_message          = 0
            OTHERS                 = 0.
      ENDIF.
    ENDIF.

    "------------- STORE FILES TO AL11 -------------
    "To be executed only in output type ZEAZ
    IF i_nast-kschl EQ lc_out_zeaz.
      CALL FUNCTION lc_fm_conv_file "SCMS_XSTRING_TO_BINARY
        EXPORTING
          buffer     = l_foutput-pdf
        TABLES
          binary_tab = lt_pdf_attmnt. "For attachment later
      "BEGIN OF: CHANGED BY: JABO_EXT 21.02.2025 INC1275125 DS2K910013 3000001239
      lv_log_file = COND #( WHEN sy-sysid NE lc_ps1
                            THEN lc_eco_inv_log_path
                            ELSE lc_eco_inv_log_path_prod ).
      "BEGIN OF: CHANGED BY: JABO_EXT 21.02.2025 INC1275125 DS2K910013 3000001239

      DATA(lv_param1) = VALUE #( gt_tvarvc[ name = c_f031_estore low = lv_name3 ]-high OPTIONAL ). "#EC CI_STDSEQ
      DATA(lv_bstkd_e) = lo_select->g_bstkd_e.

      CALL FUNCTION lc_fm_get_file "FILE_GET_NAME
        EXPORTING
          logical_filename = lv_log_file
          operating_system = sy-opsys
          parameter_1      = lv_param1
          parameter_2      = |{ i_nast-objky }-{ lv_bstkd_e }|
        IMPORTING
          file_name        = lv_filepath
        EXCEPTIONS
          file_not_found   = 0
          OTHERS           = 0.

      IF lv_filepath IS NOT INITIAL.
        " Get value of corresponding SYSID from range table gt_syst.
        DATA(lv_sysid) = VALUE #( gt_sysid[ low = sy-sysid ]-high OPTIONAL ).

        "Replace value of corresponding SYSID. Ex. DS2 -> DEV
        lv_filepath = replace( val = lv_filepath sub = lv_filepath+21(3) occ = 0 with = lv_sysid ).

        "Separate the filenames at '/' into table
        SPLIT lv_filepath+1 AT lc_sep INTO TABLE DATA(lt_path).

        "Clear l_params variable.
        CLEAR l_params.

        "Loop at file name - table
        "Check one by one the directories if it exists
        "If not, create it one by one
        LOOP AT lt_path ASSIGNING FIELD-SYMBOL(<lfs_path>).
          l_params = |{ l_params }{ lc_sep }{ <lfs_path> }|.

          "When field-symbol reaches the value of the filename, don't create it as folder
          IF <lfs_path> CP lc_pdfpattern.
            CONTINUE.
          ENDIF.

          "FM to check if the directory is already existing
          CALL FUNCTION lc_fm_read_dir "RZL_READ_DIR
            EXPORTING
              name           = l_params
            TABLES
              file_tbl       = lt_file_tbl
            EXCEPTIONS
              argument_error = 0
              not_found      = 0
              send_error     = 0
              system_failure = 0
              OTHERS         = 0.

          "If it is not, create the directory
          IF lt_file_tbl IS INITIAL.
            CALL FUNCTION lc_fm_sxpg "SXPG_COMMAND_EXECUTE_LONG
              EXPORTING
                commandname                   = lc_command_dir
                operatingsystem               = sy-opsys
                long_params                   = l_params
              IMPORTING
                status                        = l_status
                exitcode                      = l_exitcode
              TABLES
                exec_protocol                 = lt_exec
              EXCEPTIONS
                no_permission                 = 1
                command_not_found             = 2
                parameters_too_long           = 3
                security_risk                 = 4
                wrong_check_call_interface    = 5
                program_start_error           = 6
                program_termination_error     = 7
                x_error                       = 8
                parameter_expected            = 9
                too_many_parameters           = 10
                illegal_command               = 11
                wrong_asynchronous_parameters = 12
                cant_enq_tbtco_entry          = 13
                jobcount_generation_error     = 14
                OTHERS                        = 15.
            IF sy-subrc EQ 0.
              IF l_exitcode NE 0.
                "Raise error if the FM-exitcode returns NE 0
                RAISE create_dir_error.
              ENDIF.
            ELSE.
              "Raise error if the FM-subrc returns NE 0
              RAISE create_dir_error.
            ENDIF.
          ELSE.
            "If it does exists already, proceed with next iteration
            CONTINUE.
          ENDIF.
        ENDLOOP.
        UNASSIGN <lfs_path>.

        "Move file to AL11 folder
        OPEN DATASET l_params FOR OUTPUT IN BINARY MODE.
        IF sy-subrc EQ 0.
          LOOP AT lt_pdf_attmnt INTO DATA(ls_bin).
            TRANSFER ls_bin TO l_params.
          ENDLOOP.
        ELSE.
          RAISE transfer_file_failed.
        ENDIF.
        CLOSE DATASET l_params.
      ENDIF.
    ENDIF.

    CALL FUNCTION lc_fm_jcls "FP_JOB_CLOSE
      IMPORTING
        e_result       = ls_joboutput
      EXCEPTIONS
        usage_error    = 0
        system_error   = 0
        internal_error = 0
        OTHERS         = 0.
    ##NEEDED    IF sy-subrc <> 0.
    ENDIF.
  ENDMETHOD.

  "Start of DS2K914693 by MCUE_EXT on 16.10.2025
  METHOD get_tsad3t.
    CLEAR lt_tsad3t[].

    SELECT DISTINCT vbpa~vbeln,                           "#EC CI_SUBRC
      tsad3t~title_medi
      FROM vbpa AS vbpa
      INNER JOIN adrc AS adrc
      ON vbpa~adrnr EQ adrc~addrnumber
      INNER JOIN tsad3t AS tsad3t                      "#EC CI_BUFFJOIN
      ON tsad3t~langu EQ adrc~langu
        AND tsad3t~title EQ adrc~title
      INTO TABLE @lt_tsad3t
      WHERE vbpa~vbeln EQ @i_vbeln
        AND vbpa~parvw EQ @i_parvw
      ORDER BY vbeln.
    IF sy-subrc IS INITIAL.
      " Do nothing
    ENDIF.

  ENDMETHOD.
  "End of DS2K914693 by MCUE_EXT on 16.10.2025

  "Bgn of DS2K914986 by MCUE_EXT on 05.11.2025
  METHOD get_deladd.

    DATA(lv_line1) = iv_line1.

    DATA(lv_title_rule) = VALUE #( gt_tvarvc[ name = c_f031_title_rule ]-low OPTIONAL ).
    FIND FIRST OCCURRENCE OF lc_rathernotsay IN lv_line1 IGNORING CASE MATCH OFFSET lv_off MATCH LENGTH lv_len.
    IF sy-subrc EQ 0.

      REPLACE lv_line1+lv_off(lv_len) WITH lv_title_rule INTO lv_line1.
      CONDENSE lv_line1.

    ELSE.
      IF NOT lt_tsad3t[] IS INITIAL.
        DATA(ls_tsad3t) = VALUE #( lt_tsad3t[ vbeln = lo_select->g_vbeln ] OPTIONAL ). "#EC CI_STDSEQ
        IF NOT ls_tsad3t-title_medi IS INITIAL.
          DATA(lv_period) = '.'.
          SPLIT lv_line1 AT lv_period INTO DATA(lv_string1) DATA(lv_string2).

          IF NOT lv_string1 IS INITIAL
            AND NOT lv_string2 IS INITIAL."only translate if there is Title of name
            CLEAR lv_line1.
            lv_line1 = |{ ls_tsad3t-title_medi }{ lv_string2 }|.
          ENDIF.

        ENDIF.
      ENDIF.
    ENDIF.

    ev_output = lv_line1.

  ENDMETHOD.
  "End of DS2K914986 by MCUE_EXT on 05.11.2025

ENDCLASS.
