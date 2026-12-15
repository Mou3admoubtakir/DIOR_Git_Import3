*&---------------------------------------------------------------------*
*& Include          ZFI_AP_REPORT_BANK_TOP
*&---------------------------------------------------------------------*
*TYPES: BEGIN OF ty_tiban_key,
*         mandt    TYPE syst_mandt,
*         banks    TYPE banks,
*         bankl    TYPE bankk,
*         bankn    TYPE bankn35,
*         bkont    TYPE bkont,
*         objectid TYPE cdobjectv,
*       END OF ty_tiban_key.
*
*TYPES: tty_tiban_key TYPE STANDARD TABLE OF ty_tiban_key.

TYPES: BEGIN OF gty_output.
         INCLUDE TYPE zfi_i_vendor_info.
         INCLUDE TYPE zfi_i_bank_validity_hist.
TYPES:  END OF  gty_output.

TYPES: gtty_output TYPE STANDARD TABLE OF gty_output.

DATA: gt_output    TYPE gtty_output.

DATA go_alv        TYPE REF TO cl_salv_table.

TYPES: BEGIN OF gty_coltxt,
         txt_s TYPE scrtext_s,
         txt_m TYPE SCRTEXT_m,
         txt_l TYPE SCRTEXT_l,
       END OF gty_coltxt.
*
*DATA: lt_tiban_key TYPE tty_tiban_key,
*      lt_output    TYPE tty_output.
*
*DATA: ls_tiban_key TYPE ty_tiban_key,
*      ls_output    TYPE tty_output.
*
*DATA: lv_bkref TYPE bkref.

*DATA: lo_alv          TYPE REF TO cl_salv_table,
*      lo_gr_functions TYPE REF TO cl_salv_functions_list.
*
*DATA: lo_grid        TYPE REF TO cl_salv_form_layout_grid, " Variables for header
*      lo_layout_logo TYPE REF TO cl_salv_form_layout_logo,
*      lo_content     TYPE REF TO cl_salv_form_element,
*      lv_title       TYPE string,
*      lv_rows        TYPE string.
*
*DATA: lo_layout TYPE REF TO cl_salv_layout, " Variables for enabling Save button
*      lv_key    TYPE salv_s_layout_key.
*
*DATA: lo_display TYPE REF TO cl_salv_display_settings. " Variable for layout settings
*
*DATA: lo_selections TYPE REF TO cl_salv_selections, " Variables for selection mode and column properties
*      lo_columns    TYPE REF TO cl_salv_columns,
*      lo_column     TYPE REF TO cl_salv_column_table.
