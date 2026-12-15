*&---------------------------------------------------------------------*
*& Program: ZFI_GL_ACCOUNT_REPORT                                      *
*&                                                                     *
*&                                                                     *
*& Description:  The business requirement is to have a specific ALV    *
*&    report that will provide a list of GL accounts for a given Chart *
*&    of account with some CoA-dependent information. There will also  *
*&    be CoCode-dependent information that will be displayed.          *
*&                                                                     *
*&---------------------------------------------------------------------*
*&                                                                     *
*& Date of Creation:  22/09/2014                                       *
*&                                                                     *
*& Author:  Jim Andrada / Arvin Macandili                              *
*&                                                                     *
*& Reference:  DCR0000120 - G/L Account Report                         *
*&                                                                     *
*&---------------------------------------------------------------------*
*& Modification History                                                *
*&                                                                     *
*&---------------------------------------------------------------------*
*& Author           | Date Changed | Reference / Description           *
*&---------------------------------------------------------------------*
*&                  |              |                                   *
*&---------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : vsin_ext
* Date   : 06/10/2022
* Spec   : S/4HANA Code Remediation
*          <DETAILS>
*          - Remediated table SKA1
*          - Added pseudo comment
*-----------------------------------------------------------------------
* Author : jcha_ext
* Date   : 16/11/2022
* Spec   : SAST Modification
*           Add auth check for field BUKRS
*-----------------------------------------------------------------------

REPORT  zfi_gl_account_report.

*&---------------------------------------------------------------------*
*&      Types
*&---------------------------------------------------------------------*
TYPE-POOLS: slis.

TYPES:
  BEGIN OF ty_ska1,
    ktopl TYPE ska1-ktopl,
    saknr TYPE ska1-saknr,
    xbilk TYPE ska1-xbilk,
    xspeb TYPE ska1-xspeb,
  END OF ty_ska1,

  BEGIN OF ty_t001,
    bukrs TYPE t001-bukrs,
    ktopl TYPE t001-ktopl,
  END OF ty_t001,

  BEGIN OF ty_skb1,
    bukrs TYPE skb1-bukrs,
    saknr TYPE skb1-saknr,
    xspeb TYPE skb1-xspeb,
  END OF ty_skb1,

  BEGIN OF ty_out,
    ktopl TYPE ska1-ktopl,
    xbilk TYPE ska1-xbilk,
    saknr TYPE ska1-saknr,
    txt50 TYPE skat-txt50,
    txt20 TYPE skat-txt20,
    xspeb TYPE ska1-xspeb,
    out(3),
  END OF ty_out.

*&---------------------------------------------------------------------*
*&      Internal Tables/Work Areas
*&---------------------------------------------------------------------*
DATA:
  i_ska1     TYPE STANDARD TABLE OF ty_ska1,
  i_t001     TYPE STANDARD TABLE OF ty_t001,
  i_skb1     TYPE STANDARD TABLE OF ty_skb1,
  i_skat     TYPE STANDARD TABLE OF skat,
  i_out      TYPE STANDARD TABLE OF ty_out,
  i_fcat     TYPE lvc_t_fcat,
  i_fcat2    TYPE slis_t_fieldcat_alv,
  i_bukrs    TYPE STANDARD TABLE OF ty_skb1,

  w_bukrs    TYPE ty_skb1,
  w_ska1     TYPE ty_ska1,
  w_t001     TYPE ty_t001,
  w_skb1     TYPE ty_skb1,
  w_skat     TYPE skat,
  w_out      TYPE ty_out,
  w_fcat     LIKE LINE OF i_fcat,
  w_fcat2    TYPE slis_fieldcat_alv,
  w_layout   TYPE slis_layout_alv.

*&---------------------------------------------------------------------*
*&      Variables
*&---------------------------------------------------------------------*
DATA:
  r_dyn_table    TYPE REF TO data,
  r_wa_dyn_table TYPE REF TO data,
  r_cust_ctnr    TYPE REF TO cl_gui_custom_container,
  r_alv_grid     TYPE REF TO cl_gui_alv_grid,
  w_temp         TYPE string.

FIELD-SYMBOLS:
  <t_dyn_table>  TYPE STANDARD TABLE,
  <wa_dyn_table> TYPE ANY,
  <t_cellcolors> TYPE lvc_t_scol,
  <w_field>      TYPE ANY.

*&---------------------------------------------------------------------*
*&      Constants
*&---------------------------------------------------------------------*
CONSTANTS:
  c_x           TYPE c     VALUE 'X',
  c_cdpc        TYPE ktopl VALUE 'CDPC',
  c_y           TYPE c     VALUE 'Y',
  c_n           TYPE c     VALUE 'N',
  c_c           TYPE c     VALUE 'C',
  c_a           TYPE c     VALUE 'A',
  c_b           TYPE c     VALUE 'B',
  c_i           TYPE c     VALUE 'I',
  c_eq(2)       TYPE c     VALUE 'EQ',
  c_na(3)       TYPE c     VALUE 'N/A',
  c_e           TYPE spras VALUE 'E',
  c_f           TYPE spras VALUE 'F',

  c_ktopl(5) VALUE 'KTOPL',
  c_xbilk(5) VALUE 'XBILK',
  c_saknr(5) VALUE 'SAKNR',
  c_txt50(5) VALUE 'TXT50',
  c_txt20(5) VALUE 'TXT20',
  c_xspeb(5) VALUE 'XSPEB',
  c_out(3)   VALUE 'OUT'.


*&---------------------------------------------------------------------*
*&      Selection-Screen
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-t01.
PARAMETERS:
  p_ktopl TYPE ska1-ktopl OBLIGATORY DEFAULT c_cdpc.
SELECT-OPTIONS:
  s_bukrs FOR w_skb1-bukrs,
  s_saknr FOR w_ska1-saknr.
PARAMETERS:
  p_bs    AS CHECKBOX DEFAULT c_x,
  p_pl    AS CHECKBOX DEFAULT c_x.

SELECTION-SCREEN BEGIN OF LINE.
  PARAMETERS: p_xspeb AS CHECKBOX TYPE ska1-xspeb.
  SELECTION-SCREEN COMMENT 3(50) text-c01 FOR FIELD p_xspeb.
SELECTION-SCREEN END OF LINE.

SELECTION-SCREEN END OF BLOCK b1.

*&---------------------------------------------------------------------*
*&      Initialization
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      At Selection-Screen
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN ON p_ktopl.
  PERFORM f_validate_chart_of_account.

AT SELECTION-SCREEN ON s_bukrs.
  PERFORM f_validate_company_code.

AT SELECTION-SCREEN ON s_saknr.
  PERFORM f_validate_gl_account.

AT SELECTION-SCREEN.
  IF p_bs IS INITIAL AND
     p_pl IS INITIAL.
    MESSAGE text-e01 TYPE c_e.
  ENDIF.

*&---------------------------------------------------------------------*
*&      Start of selection
*&---------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM f_auth_check.  "(+) JCHA_EXT 16/11/2022 DS1K900004
  PERFORM f_get_data.
  PERFORM f_build_custom_table.
  PERFORM f_build_output_table.


*&---------------------------------------------------------------------*
*&      End of selection
*&---------------------------------------------------------------------*
END-OF-SELECTION.

*&---------------------------------------------------------------------*
*&      Form  f_validate_chart_of_account
*&---------------------------------------------------------------------*
FORM f_validate_chart_of_account.

  DATA:
    lv_ktopl TYPE t004-ktopl.

  SELECT SINGLE ktopl     "#EC CI_DB_OPERATION_OK[2389136]
    INTO lv_ktopl
    FROM t004
   WHERE ktopl EQ p_ktopl.

  IF sy-subrc NE 0.
    MESSAGE e016(fh) WITH p_ktopl.
  ENDIF.

ENDFORM.                    "f_validate_chart_of_account

*&---------------------------------------------------------------------*
*&      Form  f_validate_company_code
*&---------------------------------------------------------------------*
FORM f_validate_company_code.

  DATA:
    li_t001 TYPE STANDARD TABLE OF ty_t001,
    li_t001_2 TYPE STANDARD TABLE OF ty_t001,
    lw_t001 TYPE ty_t001.

* Check if company code exists
  IF s_bukrs[] IS NOT INITIAL.
    SELECT bukrs
           ktopl
      INTO TABLE li_t001
      FROM t001
     WHERE bukrs IN s_bukrs
     ORDER BY PRIMARY KEY.      " <+> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>

    IF sy-subrc NE 0.
      MESSAGE e101(fr) WITH s_bukrs-low.
    ELSE.
*     Check if company code belongs to the CoA entered
      SELECT bukrs
             ktopl
        INTO TABLE li_t001_2
        FROM t001
         FOR ALL ENTRIES IN li_t001
       WHERE bukrs EQ li_t001-bukrs
         AND ktopl EQ p_ktopl.

      IF sy-subrc NE 0.
        LOOP AT li_t001 INTO lw_t001.
          READ TABLE li_t001_2 WITH KEY bukrs = lw_t001-bukrs
            TRANSPORTING NO FIELDS.
          IF sy-subrc NE 0.
            MESSAGE e527(f5) WITH lw_t001-bukrs p_ktopl.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFORM.                    "f_validate_company_code

*&---------------------------------------------------------------------*
*&      Form  f_validate_gl_account
*&---------------------------------------------------------------------*
FORM f_validate_gl_account.

  DATA:
    li_ska1 TYPE STANDARD TABLE OF ty_ska1.

  IF s_saknr[] IS NOT INITIAL.
*<<<START OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*    SELECT ktopl
*           saknr
*      INTO TABLE li_ska1
*      FROM ska1
*     WHERE ktopl EQ p_ktopl
*       AND saknr IN s_saknr.
    SELECT ktopl    "#EC CI_DB_OPERATION_OK[2389136]
           saknr    "#EC CI_DB_OPERATION_OK[2431747]
      INTO TABLE li_ska1
      FROM ska1
     WHERE ktopl EQ p_ktopl
       AND saknr IN s_saknr
       AND glaccount_type NE 'S'.  "<+> <vsin_ext> <03/10/2022> <DS1K900007>>>>
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>

    IF sy-subrc NE 0.
      MESSAGE e004(fh) WITH s_saknr-low p_ktopl.
    ENDIF.
  ENDIF.

ENDFORM.                    "f_validate_gl_account

*&---------------------------------------------------------------------*
*&      Form  f_get_data
*&---------------------------------------------------------------------*
FORM f_get_data.

  DATA: r_xbilk TYPE RANGE OF xbilk,
        w_xbilk LIKE LINE OF r_xbilk.

  IF p_bs IS NOT INITIAL.
    CLEAR: w_xbilk.
    w_xbilk-sign   = c_i.
    w_xbilk-option = c_eq.
    w_xbilk-low    = c_x.
    APPEND w_xbilk TO r_xbilk.
  ENDIF.

  IF p_pl IS NOT INITIAL.
    CLEAR: w_xbilk.
    w_xbilk-sign   = c_i.
    w_xbilk-option = c_eq.
    w_xbilk-low    = space.
    APPEND w_xbilk TO r_xbilk.
  ENDIF.

* CoA-dependent information
  REFRESH i_ska1.
*<<<START OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*  SELECT ktopl
*         saknr
*         xbilk
*         xspeb
*    INTO TABLE i_ska1
*    FROM ska1
*    WHERE ktopl EQ p_ktopl
*      AND saknr IN s_saknr
*      AND xbilk IN r_xbilk.
   SELECT ktopl    "#EC CI_DB_OPERATION_OK[2431747]
         saknr     "#EC CI_DB_OPERATION_OK[2389136]
         xbilk
         xspeb
    INTO TABLE i_ska1
    FROM ska1
    WHERE ktopl EQ p_ktopl
      AND saknr IN s_saknr
      AND xbilk IN r_xbilk
      AND glaccount_type NE 'S'. "<+> <vsin_ext> <03/10/2022> <DS1K900007>>>>
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>

  IF i_ska1[] IS NOT INITIAL.
    REFRESH i_skat.
    SELECT *
      INTO TABLE i_skat
      FROM skat
       FOR ALL ENTRIES IN i_ska1
     WHERE ( spras EQ c_e OR
             spras EQ sy-langu )
       AND ktopl EQ i_ska1-ktopl
       AND saknr EQ i_ska1-saknr.
  ENDIF.

* CoCode-dependent information
  REFRESH i_t001.
  SELECT bukrs
         ktopl
    INTO TABLE i_t001
    FROM t001
   WHERE bukrs IN s_bukrs
     AND ktopl EQ p_ktopl.

  IF i_t001[] IS NOT INITIAL.
    REFRESH i_skb1.
    SELECT bukrs        "#EC CI_DB_OPERATION_OK[2431747]
           saknr
           xspeb
      INTO TABLE i_skb1
      FROM skb1
       FOR ALL ENTRIES IN i_t001
     WHERE bukrs EQ i_t001-bukrs
*<<<BEGIN OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
*       AND saknr IN s_saknr.
      AND saknr IN s_saknr
      AND fstag <> 'SECC'.
*<<<END OF <MODIFY> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
  ENDIF.

ENDFORM.                    "f_get_data

*&---------------------------------------------------------------------*
*&      Form  f_build_output_table
*&---------------------------------------------------------------------*
FORM f_build_output_table.

  SORT i_ska1 BY             saknr ASCENDING.
  SORT i_skat BY spras ktopl saknr ASCENDING.
  SORT i_skb1 BY             saknr ASCENDING.


  LOOP AT i_ska1 INTO w_ska1.

    CLEAR: <wa_dyn_table>.
    UNASSIGN: <w_field>.


    IF p_xspeb IS NOT INITIAL.
      IF w_ska1-xspeb IS INITIAL.
        CONTINUE.
      ENDIF.
    ENDIF.


    ASSIGN COMPONENT c_ktopl OF STRUCTURE <wa_dyn_table> TO <w_field>.
    <w_field> = w_ska1-ktopl.

    ASSIGN COMPONENT c_saknr OF STRUCTURE <wa_dyn_table> TO <w_field>.
    <w_field> = w_ska1-saknr.

    ASSIGN COMPONENT c_xspeb OF STRUCTURE <wa_dyn_table> TO <w_field>.
    IF w_ska1-xspeb = c_x.
      <w_field> = c_y.
    ELSE.
      <w_field> = c_n.
    ENDIF.

    ASSIGN COMPONENT c_xbilk OF STRUCTURE <wa_dyn_table> TO <w_field>.
    IF w_ska1-xbilk = c_x.
      <w_field> = c_y.
    ELSE.
      <w_field> = c_n.
    ENDIF.


    READ TABLE i_skat INTO w_skat WITH KEY spras = sy-langu
                                           ktopl = p_ktopl
                                           saknr = w_ska1-saknr
                                  BINARY SEARCH.
    IF sy-subrc = 0.

      ASSIGN COMPONENT c_txt50 OF STRUCTURE <wa_dyn_table> TO <w_field>.
      <w_field> = w_skat-txt50.

      ASSIGN COMPONENT c_txt20 OF STRUCTURE <wa_dyn_table> TO <w_field>.
      <w_field> = w_skat-txt20.

    ELSE.
      READ TABLE i_skat INTO w_skat WITH KEY spras = c_e
                                             ktopl = p_ktopl
                                             saknr = w_ska1-saknr
                                    BINARY SEARCH.
      IF sy-subrc = 0.
        ASSIGN COMPONENT c_txt50 OF STRUCTURE <wa_dyn_table> TO <w_field>.
        <w_field> = w_skat-txt50.

        ASSIGN COMPONENT c_txt20 OF STRUCTURE <wa_dyn_table> TO <w_field>.
        <w_field> = w_skat-txt20.
      ENDIF.
    ENDIF.

    LOOP AT i_t001 INTO w_t001.

      ASSIGN COMPONENT w_t001-bukrs OF STRUCTURE <wa_dyn_table> TO <w_field>.

      READ TABLE i_skb1 INTO w_skb1 WITH KEY bukrs = w_t001-bukrs
                                             saknr = w_ska1-saknr.
      IF sy-subrc = 0.
        IF w_skb1-xspeb IS INITIAL.
          <w_field> = c_a.
        ELSE.
          <w_field> = c_b.
        ENDIF.
      ELSE.
        <w_field> = c_na.
      ENDIF.

    ENDLOOP.

    COLLECT <wa_dyn_table> INTO <t_dyn_table>.

  ENDLOOP.

  w_layout-zebra = c_x.
  w_layout-colwidth_optimize = c_x.

  LOOP AT i_fcat INTO w_fcat.

    CLEAR: w_fcat2.
    w_fcat2-col_pos   = sy-tabix.
    w_fcat2-datatype  = w_fcat-inttype.
    w_fcat2-outputlen = w_fcat-outputlen.
    w_fcat2-fieldname = w_fcat-fieldname.
    w_fcat2-seltext_l = w_fcat-seltext.
    APPEND w_fcat2 TO i_fcat2.

  ENDLOOP.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      is_layout          = w_layout
      it_fieldcat        = i_fcat2
      i_save             = 'X'
    TABLES
      t_outtab           = <t_dyn_table>
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.

  IF sy-subrc <> 0.
  ENDIF.

ENDFORM.                    "f_build_output_table

*&---------------------------------------------------------------------*
*&      Form  f_build_custom_table
*&---------------------------------------------------------------------*
FORM f_build_custom_table.

  DATA: w_col   TYPE i VALUE 0,
        w_repid TYPE sy-repid.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_ktopl.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 4.
  w_fcat-coltext   = text-a01.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_xbilk.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 1.
  w_fcat-coltext   = text-a02.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_saknr.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 10.
  w_fcat-coltext   = text-a03.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_txt50.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 50.
  w_fcat-coltext   = text-a04.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_txt20.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 20.
  w_fcat-coltext   = text-a05.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  CLEAR: w_fcat.
  w_fcat-fieldname = c_xspeb.
  w_fcat-inttype   = c_c.
  w_fcat-outputlen = 1.
  w_fcat-coltext   = text-a06.
  w_fcat-seltext   = w_fcat-coltext.
  APPEND w_fcat TO i_fcat.

  i_bukrs[] = i_skb1.
  SORT i_bukrs BY bukrs ASCENDING.
  DELETE ADJACENT DUPLICATES FROM i_bukrs COMPARING bukrs.

  LOOP AT i_t001 INTO w_t001.

    CLEAR: w_fcat.
    w_fcat-fieldname = w_t001-bukrs.
    w_fcat-inttype   = c_c.
    w_fcat-outputlen = 4.
    w_fcat-coltext   = w_t001-bukrs.
    w_fcat-seltext   = w_fcat-coltext.
    APPEND w_fcat TO i_fcat.

  ENDLOOP.


  CALL METHOD cl_alv_table_create=>create_dynamic_table
    EXPORTING
      it_fieldcatalog           = i_fcat
    IMPORTING
      ep_table                  = r_dyn_table
    EXCEPTIONS
      generate_subpool_dir_full = 1
      OTHERS                    = 2.

  ASSIGN r_dyn_table->* TO <t_dyn_table>.
  CREATE DATA r_wa_dyn_table LIKE LINE OF <t_dyn_table>.
  ASSIGN r_wa_dyn_table->* TO <wa_dyn_table>.


ENDFORM.                    "f_build_custom_table
*<<<START OF INSERT JCHA_EXT 16/11/2022 DS1K900004 >>>
FORM f_auth_check.
  IF s_bukrs IS NOT INITIAL.
    SELECT bukrs
      FROM T001
      INTO TABLE @DATA(lt_t001)
      WHERE bukrs IN @s_bukrs.
    IF sy-subrc EQ 0.
      LOOP AT lt_t001 INTO DATA(ls_t001).
         AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
          ID 'BUKRS' FIELD ls_t001-bukrs
          ID 'ACTVT' FIELD '03'.
        IF sy-subrc <> 0.
         MESSAGE s000(zxx_dior_mess) DISPLAY LIKE 'E' WITH 'Company code'  ls_t001-bukrs.
         LEAVE LIST-PROCESSING.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.
ENDFORM.
*<<<END OF INSERT JCHA_EXT 16/11/2022 DS1K900004 >>>
