*&---------------------------------------------------------------------*
*& Include          ZFI_GL_MASSPOSTING_TOP
*&---------------------------------------------------------------------*


CONSTANTS:
  gc_r716_idmc TYPE rvari_vnam VALUE 'ZFI_R_716_IDMC',  "+HCOL_EXT-STF-794-DS1K909481
  c_archive     TYPE string VALUE 'Archive',
  c_inerror     TYPE string VALUE 'In error',
  c_act_hinz(2) TYPE c VALUE '01'.


TYPES:
  BEGIN OF gtyp_errors,
    recnumber     TYPE zfi_map_key,
    bldat	        TYPE bldat,
    budat	        TYPE budat,
    recnr         TYPE sdba_recnr,
    postingk_line TYPE zfi_source_postingk_line,
    xblnr         TYPE xblnr1,
    bktxt         TYPE bktxt,
    error_type    TYPE zfi_source_error_code,
    msg_text      TYPE bapi_msg,
  END OF gtyp_errors,
*Begin of insertion - HCOL_EXT -STF-588 ACCT-847 - DS1K906223
  gtty_errors TYPE STANDARD TABLE OF gtyp_errors,
*End of insertion - HCOL_EXT -STF-588 ACCT-847 - DS1K906223
  BEGIN OF gtyp_log,
    recnumber	TYPE salv_csqt_record_number,
    bldat	    TYPE bldat,
    budat	    TYPE budat,
    recnr     TYPE sdba_recnr,
    type      TYPE bapi_mtype,
    id        TYPE symsgid,
    number    TYPE symsgno,
    message   TYPE bapi_msg,
  END OF gtyp_log,
  BEGIN  OF gtyp_unique,
    bldat     TYPE bldat,
    budat     TYPE budat,
    snumdoc	  TYPE zfi_source_snumdoc,
    recnr     TYPE sdba_recnr,
    ok        TYPE xfeld,
    recnumber	TYPE salv_csqt_record_number,
  END OF gtyp_unique,
  BEGIN OF gty_files,
    directory(75) TYPE c,
    name(75)      TYPE c,
    type(10)      TYPE c,
    len(8)        TYPE p,
    owner(8)      TYPE c,
    mtime(6)      TYPE p,
    mode(9)       TYPE c,
    errno(3)      TYPE c,
    errmsg(40)    TYPE c,
    mod_date      TYPE d,
    mod_time(8)   TYPE c,
    subrc         LIKE sy-subrc,
  END OF gty_files.

*Begin of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025
 INCLUDE zfi_gl_massposting_types IF FOUND.
*End of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025

*Begin of insertion - HCOL_EXT - STF-793 DS1K908911 - 26.01.2026
TYPES: BEGIN OF gty_glaccount_chk,
          bukrs TYPE bukrs,
          saknr TYPE saknr,
          xintb TYPE xintb,
       END OF gty_glaccount_chk,

gtty_glaccount_chk TYPE STANDARD TABLE OF gty_glaccount_chk.
*End of insertion - HCOL_EXT - STF-793 DS1K908911 - 26.01.2026

*Begin of insertion - HCOL_EXT - STF-851 - DS1K909096 - 06.02.2026
TYPES: BEGIN OF gty_lfb1_chk,
          lifnr TYPE lifnr,
          bukrs TYPE bukrs,
          zterm TYPE dzterm,
          guzte TYPE guzte,
       END OF gty_lfb1_chk,

gtty_lfb1_chk TYPE STANDARD TABLE OF gty_lfb1_chk.

TYPES: BEGIN OF gty_t052_chk,
          zterm TYPE dzterm,
          zdart TYPE dzdart,
       END OF gty_t052_chk,

gtty_t052_chk TYPE STANDARD TABLE OF gty_t052_chk.
*End of insertion - HCOL_EXT - STF-851 - DS1K909096 - 06.02.2026

DATA:
  p_fcsv TYPE xfeld VALUE 'X',
  p_ftxt TYPE xfeld,
  p_hedr TYPE xfeld VALUE 'X'.

DATA:
  go_alv1       TYPE REF TO cl_salv_table,
  go_alv2       TYPE REF TO cl_salv_table,
  go_container  TYPE REF TO cl_gui_custom_container,
  go_splitter   TYPE REF TO cl_gui_splitter_container,
  go_grid1      TYPE REF TO cl_gui_container,
  go_grid2      TYPE REF TO cl_gui_container,
  go_function   TYPE REF TO cl_salv_functions,
  go_columns    TYPE REF TO cl_salv_columns_table,
  go_column     TYPE REF TO cl_salv_column_table,
  go_display    TYPE REF TO cl_salv_display_settings,
  gs_color      TYPE lvc_s_colo,
  gv_title      TYPE lvc_title,
  gt_cols       TYPE salv_t_column_ref,
  gs_cols       LIKE LINE OF gt_cols,
  gt_asset_account  TYPE gtty_asset_acc,                  "+HCOL_EXT - ACCT-847
  gt_asset_data TYPE gtty_asset_data,                     "+HCOL_EXT - ACCT-847
  gt_glaccounts TYPE gtty_glaccount_chk,                  "+HCOL_EXT - STF-793
  gt_lfb1       TYPE gtty_lfb1_chk,                       "+HCOL_EXT - STF-851
  gt_t052       TYPE gtty_t052_chk,                       "+HCOL_EXT - STF-851
  gt_map_sav    TYPE gtty_map,                            "+HCOL_EXT - STF-854
  gt_input      TYPE STANDARD TABLE OF zfi_map_input,
  gs_input      TYPE zfi_map_input,
  gs_input2     TYPE zfi_map_input,
  gt_mapped     TYPE STANDARD TABLE OF zfi_map_mapped,
  gs_mapped     TYPE zfi_map_mapped,
  gt_errors     TYPE STANDARD TABLE OF gtyp_errors,
  gs_errors     TYPE gtyp_errors,
  gt_log        TYPE STANDARD TABLE OF gtyp_log,
  gs_log        TYPE gtyp_log,
  gt_unique     TYPE STANDARD TABLE OF gtyp_unique,
  gs_unique     TYPE gtyp_unique,
  gt_doc_values TYPE STANDARD TABLE OF bapiaccr09,
  gt_files      TYPE STANDARD TABLE OF gty_files,
  gs_files      TYPE gty_files,
  gt_logtxt     TYPE STANDARD TABLE OF string,
  gs_logtxt     TYPE string,
  gv_server     TYPE char1,
  gv_path       TYPE eps2filnam,
  gv_inputpath  TYPE rsfilenm,
  gv_serverpath TYPE rstxtlg,
  gv_serverfile TYPE rsawbnobjnm,
  gv_filename   TYPE string,
  gv_skip       TYPE xfeld,
  gv_error_loop TYPE xfeld,
  gv_error_num  TYPE xfeld,
  gv_error_txt  TYPE char120,
  gv_len        TYPE i,
  gv_ok         TYPE xfeld,
  gv_tabix      TYPE sytabix,
  gv_file(200)  TYPE c,
  gv_ext(6)     TYPE c,
  gv_datfm      TYPE xudatfm,
  gv_date_fm_in TYPE tumls_date_format,
  gv_calc_tax   TYPE xfeld.

DATA: gr_idmc TYPE RANGE OF lifnr.   "+HCOL_EXT-STF-794-DS1K909481
