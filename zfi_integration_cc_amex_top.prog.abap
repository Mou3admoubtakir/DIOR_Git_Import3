*&---------------------------------------------------------------------*
*&  Include           ZFI_INTEGRATION_CC_AMEX_TOP
*&---------------------------------------------------------------------*
TABLES: t001.

************************************************************************
*  TYPES                                                               *
************************************************************************
TYPES:
  ty_t_bdclm TYPE TABLE OF bdclm,                           "MLF111214+

  BEGIN OF ty_header,
*    index TYPE i,
    bukrs TYPE bbkpf-bukrs,
    blart TYPE bbkpf-blart,
    waers TYPE bbkpf-waers,
    bldat TYPE char10, "bbkpf-bldat,
    budat TYPE char10, "bbkpf-budat,
    xblnr TYPE bbkpf-xblnr,
    bktxt TYPE bbkpf-bktxt,
  END OF ty_header,

  BEGIN OF ty_item,
*    index TYPE i,
    newbs TYPE bbseg-newbs,
    newko TYPE bbseg-newko,
    wrbtr TYPE char20,
    mwskz TYPE bbseg-mwskz,
    kostl TYPE bbseg-kostl,
    zuonr TYPE bbseg-zuonr,
    sgtxt TYPE bbseg-sgtxt,
  END OF ty_item,

  BEGIN OF ty_error,
    fname TYPE c LENGTH 75,
    msg TYPE c LENGTH 200,
  END OF ty_error,

  BEGIN OF ty_list,
    file TYPE string,
    session TYPE apqi-groupid,
    msg TYPE c LENGTH 200,
    filename TYPE rlgrap-filename,
    err_dir TYPE rlgrap-filename,
  END OF ty_list,

  BEGIN OF ty_log,
    filename TYPE eps2filnam,
    sessname TYPE apqi-groupid,
  END OF ty_log,

  BEGIN OF ty_recipient,
    mailtype TYPE char12,
    email TYPE ad_smtpadr,
  END OF ty_recipient.

DATA:
************************************************************************
*  INTERNAL TABLES & WORK AREAS                                        *
************************************************************************
  t_t001 TYPE SORTED TABLE OF t001 WITH UNIQUE KEY bukrs,
  y_t001 TYPE t001,
  r_bukrs TYPE RANGE OF t001-bukrs,
  rwa_bukrs LIKE LINE OF r_bukrs,
  t_recipient TYPE STANDARD TABLE OF ty_recipient,
  y_recipient TYPE ty_recipient,
  t_header TYPE STANDARD TABLE OF ty_header,
  y_header TYPE ty_header,
  t_item TYPE STANDARD TABLE OF ty_item,
  y_item TYPE ty_item,
  y_bgr00 TYPE bgr00,
  y_bbkpf TYPE bbkpf,
  y_bbseg TYPE bbseg,
  t_filelist TYPE STANDARD TABLE OF emg_fileinfo,
  y_filelist TYPE emg_fileinfo,
  t_archived TYPE STANDARD TABLE OF emg_fileinfo,
  y_archived TYPE emg_fileinfo,
  t_err_files TYPE STANDARD TABLE OF emg_fileinfo,
  y_err_files TYPE emg_fileinfo,
  t_processed TYPE STANDARD TABLE OF emg_fileinfo,
  y_processed TYPE emg_fileinfo,
  t_error TYPE STANDARD TABLE OF ty_error,
  y_error TYPE ty_error,
  t_log TYPE STANDARD TABLE OF ty_log,
  y_log TYPE ty_log,
  t_text TYPE bcsy_text,
  y_text LIKE LINE OF t_text,
  t_error_list TYPE STANDARD TABLE OF ty_list,
  y_error_list TYPE ty_list,
  t_error_b4_batch TYPE STANDARD TABLE OF ty_list,
  y_error_b4_batch TYPE ty_list,
  t_error_batch TYPE STANDARD TABLE OF ty_list,
  y_error_batch TYPE ty_list,
  r_qid TYPE RANGE OF apqi-qid,
  rwa_qid LIKE LINE OF r_qid,

************************************************************************
*  GLOBAL VARIABLES                                                    *
************************************************************************
  v_input_filepath TYPE string,
  v_input_filename TYPE string,
  v_batch_filepath TYPE string,
  v_batch_filename TYPE string,
  v_arch_input_filepath TYPE string,
  v_arch_batch_filepath TYPE string,
  v_err_input_filepath TYPE string,
  v_path TYPE temfile-dirname,
  v_archive_path TYPE temfile-dirname,
  v_error_path TYPE temfile-dirname,
  v_sessname TYPE apqi-groupid,
  v_subrc TYPE sysubrc,
  v_tcode TYPE bbkpf-tcode,
  v_time TYPE sy-uzeit,
  v_msg TYPE c LENGTH 100.

************************************************************************
*  CONSTANTS                                                           *
************************************************************************
CONSTANTS:
  c_error    TYPE c       VALUE 'E',
  c_1        TYPE c       VALUE '1',
  c_2        TYPE c       VALUE '2',
  c_b        TYPE c       VALUE 'B',
  c_f        TYPE c       VALUE 'F',
  c_x        TYPE c       VALUE 'X',
  c_sc       TYPE c       VALUE ';',
  c_csv      TYPE char04  VALUE '.csv',
  c_txt      TYPE char04  VALUE '.txt',
  c_nodata   TYPE c       VALUE '/',
  c_bschl_40 TYPE bschl   VALUE '40',
  c_bschl_50 TYPE bschl   VALUE '50',
  c_stgrd_05 TYPE stgrd   VALUE '05',
  c_blart_ta TYPE blart   VALUE 'TA',
  c_in       TYPE c LENGTH 3 VALUE '\In',
  c_arch     TYPE c LENGTH 5 VALUE '\Arch',
  c_err      TYPE c LENGTH 4 VALUE '\Err',
  c_tcode_fb01  TYPE bbkpf-tcode VALUE 'FB01',
  c_tbnam_bbseg TYPE bbseg-tbnam VALUE 'BBSEG'.
