*&---------------------------------------------------------------------*
*& Include          ZFI_CLEARING_AR_AUTO_TOP
*&---------------------------------------------------------------------*


INCLUDE <icon>.


TABLES:
  regup.


TYPES:
  BEGIN OF gtyp_regup,
    laufd     TYPE laufd,
    zbukr     TYPE dzbukr,
    lifnr     TYPE lifnr,
    vbund     TYPE rassc,
    bukrs     TYPE bukrs,
    vblnr     TYPE vblnr,
    belnr     TYPE belnr_d,
    buzei     TYPE buzei,
    gjahr     TYPE gjahr,
    blart     TYPE blart,
    waers     TYPE waers,
    xblnr     TYPE xblnr1,
    wrbtr     TYPE psbet,
    shkzg     TYPE shkzg,
    bukrs_cdc TYPE bukrs,
    belnr_cdc TYPE belnr_d,
    buzei_cdc TYPE buzei,
    gjahr_cdc TYPE gjahr,
    blart_cdc TYPE blart,
    budat_cdc TYPE budat,
    xblnr_cdc TYPE xblnr1,
    wrbtr_cdc TYPE psbet,
    kunnr_cdc TYPE kunnr,
  END OF gtyp_regup,
  BEGIN OF gtyp_bkpf_bseg,
    bukrs TYPE bukrs,
    belnr TYPE belnr_d,
    gjahr TYPE gjahr,
    blart TYPE blart,
    budat TYPE budat,
    xblnr TYPE xblnr1,
    buzei TYPE buzei,
    wrbtr TYPE psbet,
    shkzg TYPE shkzg,
  END OF gtyp_bkpf_bseg,
  gtyp_bkpf_bseg_tt TYPE TABLE OF gtyp_bkpf_bseg WITH NON-UNIQUE KEY xblnr,
  BEGIN OF gtyp_bseg_kunnr,
    bukrs TYPE bukrs,
    belnr TYPE belnr_d,
    gjahr TYPE gjahr,
    kunnr TYPE kunnr,
  END OF gtyp_bseg_kunnr.

*Begin of insertion - HCOL_EXT - ACCT-753
TYPES: BEGIN OF gtyp_regup_x.
    INCLUDE TYPE gtyp_regup.
    TYPES lr_xblnr TYPE RANGE_T_XBLNR.
TYPES: END OF gtyp_regup_x.
*End of insertion - HCOL_EXT - ACCT-753

CONSTANTS:
  lc_zcode   TYPE zallca015e_code VALUE 'DEV040',
  lc_zdomain TYPE zallca015e_dom  VALUE 'FI',
  lc_zdata   TYPE zallca015e_data VALUE 'ARCLEARING'.

*Currency exeption list: Currency value by Company Code              "+HCOL_EXT - STF-1095
CONSTANTS: gc_zdata_curr TYPE zallca015e_data VALUE 'ARCLEARCUR'.    "+HCOL_EXT - STF-1095


DATA:
  gt_regup      TYPE STANDARD TABLE OF gtyp_regup,
  gs_regup      TYPE gtyp_regup,
  gt_bkpf_bseg  TYPE STANDARD TABLE OF gtyp_bkpf_bseg WITH NON-UNIQUE KEY gjahr wrbtr,
  gt_bkpf_bseg2 TYPE SORTED TABLE OF gtyp_bkpf_bseg WITH NON-UNIQUE KEY xblnr,
  gs_bkpf_bseg  TYPE gtyp_bkpf_bseg,
  gt_bseg_kunnr TYPE SORTED TABLE OF gtyp_bseg_kunnr WITH NON-UNIQUE KEY bukrs belnr gjahr,
  gs_bseg_kunnr TYPE gtyp_bseg_kunnr,
  gt_log        TYPE STANDARD TABLE OF char80,
  gs_log        TYPE char80,
  gt_blntab     TYPE STANDARD TABLE OF blntab,
  gt_ftclear    TYPE STANDARD TABLE OF ftclear,
  gt_ftpost     TYPE STANDARD TABLE OF ftpost,
  gt_ftpost2    TYPE STANDARD TABLE OF ftpost,
  gt_fttax      TYPE STANDARD TABLE OF fttax,
  gs_blntab     TYPE blntab,
  gs_ftclear    TYPE ftclear,
  gs_ftpost     TYPE ftpost,
  gs_fttax      TYPE fttax,
  gv_newval     TYPE newdata,
  gv_newko      TYPE newko,
  gv_wrbtr      TYPE wrbtr,
  gv_mult_kunnr type xfeld.




DATA:
  go_container        TYPE REF TO cl_gui_custom_container,
  go_alv              TYPE REF TO cl_salv_table,
  go_columns          TYPE REF TO cl_salv_columns_table,
  go_column           TYPE REF TO cl_salv_column_table,
  go_display_settings TYPE REF TO cl_salv_display_settings,
  go_func_settings    TYPE REF TO cl_salv_functional_settings,
  go_aggrs            TYPE REF TO cl_salv_aggregations,
  go_groups           TYPE REF TO cl_salv_sorts,
  go_functions        TYPE REF TO cl_salv_functions_list,
  go_events           TYPE REF TO cl_salv_events_table,
  go_layout           TYPE REF TO cl_salv_layout,
  ls_layout_key       TYPE salv_s_layout_key,
  go_display          TYPE REF TO cl_salv_display_settings,
  go_selections       TYPE REF TO cl_salv_selections,
  gv_group_text       TYPE cl_salv_specific_groups=>y_text,
  gv_color            TYPE lvc_s_colo,
  gv_s                TYPE scrtext_s,
  gv_m                TYPE scrtext_m,
  gv_l                TYPE scrtext_l,
  gv_exit             TYPE xfeld.
