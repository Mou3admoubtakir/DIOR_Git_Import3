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
*& Include          ZFI_BPDOIPROG_DEF
*&---------------------------------------------------------------------*
CLASS lcl_data DEFINITION FINAL.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF mty_fileout,
        zbukrs        TYPE string,
        zsuppcust_num TYPE string,
        zsequence     TYPE char30,
        zintent_num   TYPE string,
        zamount       TYPE char30,
        zvalid_from   TYPE char30,
        zvalid_to     TYPE char30,
        zintent_recd  TYPE char30,
      END OF mty_fileout,

      BEGIN OF mty_filetab,
        line(1000) TYPE c,
      END OF mty_filetab,

      BEGIN OF mty_lfb1,
        lifnr TYPE lfb1-lifnr,
      END OF mty_lfb1,

      BEGIN OF mty_knb1,
        kunnr TYPE knb1-kunnr,
      END OF mty_knb1,

      BEGIN OF mty_duplicate,
        zintent_num TYPE zfi_vencust_db-zintent_num,
      END OF mty_duplicate,

      BEGIN OF mty_exist_entry,
        partner_number TYPE zfi_vencust_db-partner_number,
        zsuppcust_num  TYPE zfi_vencust_db-zsuppcust_num,
        zsequence      TYPE zfi_vencust_db-zsequence,
      END OF mty_exist_entry,

      mtt_filetab     TYPE STANDARD TABLE OF mty_filetab,
      mtt_lfb1        TYPE STANDARD TABLE OF mty_lfb1,
      mtt_knb1        TYPE STANDARD TABLE OF mty_knb1,
      mtt_duplicate   TYPE STANDARD TABLE OF mty_duplicate,
      mtt_fileout     TYPE STANDARD TABLE OF mty_fileout,
      mtt_exist_entry TYPE STANDARD TABLE OF mty_exist_entry.

    CONSTANTS:
      c_prev_sequence TYPE zfi_sequence VALUE 00000001,
      c_sequence      TYPE zfi_bptype VALUE 'Sequence' ##NO_TEXT,
      c_sup           TYPE zfi_bptype VALUE 'Supplier' ##NO_TEXT,
      c_cust          TYPE zfi_bptype VALUE 'Customer' ##NO_TEXT,
      c_vendor        TYPE zfi_bptype VALUE 'VENDOR' ##NO_TEXT,
      c_customer      TYPE zfi_bptype VALUE 'CUSTOMER' ##NO_TEXT,
      c_missing_ccode TYPE string VALUE 'Missing Company Code' ##NO_TEXT,
      c_ccode         TYPE string VALUE 'Company Code' ##NO_TEXT,
      c_supcust       TYPE string VALUE 'Supplier/Customer' ##NO_TEXT,
      c_intentnum     TYPE string VALUE 'Intent number' ##NO_TEXT,
      c_amount        TYPE string VALUE 'Amount (plafond)' ##NO_TEXT,
      c_validfr       TYPE string VALUE 'Valid from' ##NO_TEXT,
      c_validto       TYPE string VALUE 'Valid to' ##NO_TEXT,
      c_intdate       TYPE string VALUE 'Intent receipt date' ##NO_TEXT.


    CONSTANTS:"screen fields
      c_upfile(30)   TYPE c VALUE 'P_UPFILE',
      c_upftxt(30)   TYPE c VALUE '%_P_UPFILE_%_APP_%-TEXT',
      c_rbint(10)    TYPE c VALUE 'RB_INT',
      c_rbupd(10)    TYPE c VALUE 'RB_UPD',
      c_blocka(30)   TYPE c VALUE '%B004012_BLOCK_1000',

      c_pname(30)    TYPE c VALUE 'P_NAME',
      c_pdestin(30)  TYPE c VALUE 'P_DESTIN',
      c_pnamtx(30)   TYPE c VALUE '%_P_NAME_%_APP_%-TEXT',
      c_pdestn(30)   TYPE c VALUE '%_P_DESTIN_%_APP_%-TEXT',
      c_blockb(30)   TYPE c VALUE '%B004008_BLOCK_1000',

      c_bukrtx(40)   TYPE c VALUE '%_P_BUKRS_%_APP_%-TEXT',
      c_rbsup(10)    TYPE c VALUE 'RB_SUP',
      c_rbsuptx(40)  TYPE c VALUE '%_RB_SUP_%_APP_%-TEXT',
      c_rbcust(10)   TYPE c VALUE 'RB_CUST',
      c_rbcustx(40)  TYPE c VALUE '%_RB_CUST_%_APP_%-TEXT',
      c_numtx(40)    TYPE c VALUE '%_S_NUMBR_%_APP_%-TEXT',
      c_optx(40)     TYPE c VALUE '%_S_NUMBR_%_APP_%-OPTI_PUSH',
      c_yeartx(40)   TYPE c VALUE '%_S_YEAR_%_APP_%-TEXT',
      c_pyeartx(40)  TYPE c VALUE '%_S_YEAR_%_APP_%-OPTI_PUSH',
      c_vnumtx(40)   TYPE c VALUE '%_S_NUMBR_%_APP_%-VALU_PUSH',
      c_pvyeartx(40) TYPE c VALUE '%_S_YEAR_%_APP_%-VALU_PUSH',
      c_pbukrs(30)   TYPE c VALUE 'P_BUKRS',
      c_numlow(30)   TYPE c VALUE 'S_NUMBR-LOW',
      c_numhigh(30)  TYPE c VALUE 'S_NUMBR-HIGH',
      c_yearlow(30)  TYPE c VALUE 'S_YEAR-LOW',
      c_yearhigh(30) TYPE c VALUE 'S_YEAR-HIGH'.

    DATA:
      mv_tabix         TYPE sy-tabix,
      mv_lines_updated TYPE i,
      mv_lines_error   TYPE i,
      mv_dwn_success   TYPE c,
      mv_lfb1_found    TYPE lfb1-lifnr,
      mv_knb1_found    TYPE knb1-kunnr,
      mv_asc(10)       TYPE c VALUE 'ASC' ##NO_TEXT,
      mv_xls           TYPE string VALUE '.xls' ##NO_TEXT,
      mv_num_check     TYPE string VALUE '0123456789',
      mv_date_check    TYPE string VALUE '00.00.0000',
      mv_entry_type    TYPE string,

      mv_mode          TYPE char1 VALUE 'E',
      mv_e04           TYPE char3 VALUE 'E04',
      mv_e05           TYPE char3 VALUE 'E05',
      mv_e12           TYPE char3 VALUE 'E12',
      mv_e13           TYPE char3 VALUE 'E13',
      mv_e14           TYPE char3 VALUE 'E14',
      mv_e15           TYPE char3 VALUE 'E15',
      mv_tabname       TYPE tabname VALUE 'ZFI_VENCUST_DB',
      mt_updvencust    TYPE mtt_exist_entry.

    METHODS:
      initialize,

      modify_screen,

      log_header,

      log_footer,

      open_destination,

      open_file,

      get_data,

      filter_data,

      download_file,

      get_file,

      upload_file,

      check_overlap,

      check_file_format
        IMPORTING
          it_filetab TYPE mtt_filetab,

      convert_date_to_internal
        IMPORTING
          iv_file_date   TYPE char30
        EXPORTING
          ev_error       TYPE c
        CHANGING
          cv_output_date TYPE sy-datum,

      get_lfb1_knb1
        EXPORTING
          et_lfb1 TYPE mtt_lfb1
          et_knb1 TYPE mtt_knb1,

      get_duplicates
        EXPORTING
          et_duplicate TYPE mtt_duplicate,

      check_amount
        IMPORTING
          is_logs_details TYPE ty_logs_details
          iw_fileout      TYPE mty_fileout
        CHANGING
          cw_output       TYPE zfi_vencust_db,

      check_date
        IMPORTING
          is_logs_details TYPE ty_logs_details
          is_fileout      TYPE mty_fileout
        CHANGING
          cs_output       TYPE zfi_vencust_db,

      find_typo_error
        IMPORTING
          iw_output TYPE zfi_vencust_db
        EXPORTING
          ev_error  TYPE c,

      check_duplicate
        IMPORTING
          iw_output    TYPE zfi_vencust_db
          it_duplicate TYPE mtt_duplicate
        EXPORTING
          ev_error     TYPE c,

      check_lfb1_knb1
        IMPORTING
          iw_output TYPE zfi_vencust_db
          it_lfb1   TYPE mtt_lfb1
          it_knb1   TYPE mtt_knb1
        EXPORTING
          ev_error  TYPE c,
*"  Begin of Change FVER_EXT 2024-07-23 DS1K904352
*"    Check for duplicate Supplier Company code combination
      check_dup_supplier
        IMPORTING
          iw_output TYPE zfi_vencust_db
        EXPORTING
          ev_error  TYPE c,
*"  End of Change FVER_EXT 2024-07-23 DS1K904352
      process_initial_mode
        IMPORTING
          iw_output TYPE zfi_vencust_db
        EXPORTING
          ev_error  TYPE c,

      populate_sequence
        EXPORTING
          ev_error  TYPE c
        CHANGING
          cw_output TYPE zfi_vencust_db,

      check_exist_entry
        EXPORTING
          ev_error  TYPE c
        CHANGING
          cw_output TYPE zfi_vencust_db,

      process_update_mode
        IMPORTING
          iw_output TYPE zfi_vencust_db
        EXPORTING
          ev_error  TYPE c,

      process_update_table
        IMPORTING
          iw_output TYPE zfi_vencust_db,

      fill_other_fields
        CHANGING
          cw_output TYPE zfi_vencust_db,

      create_datatab
        EXPORTING
          et_datatab TYPE mtt_fileout,

      disp_alvlog.

ENDCLASS.

CLASS lcl_data IMPLEMENTATION.
  INCLUDE zfi_bpdoiprog_m01.
  INCLUDE zfi_bpdoiprog_m02.
  INCLUDE zfi_bpdoiprog_m03.
  INCLUDE zfi_bpdoiprog_m04.
ENDCLASS.
