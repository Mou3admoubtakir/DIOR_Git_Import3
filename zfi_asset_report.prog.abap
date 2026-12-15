*&---------------------------------------------------------------------*
*& Program: ZFI_ASSET_REPORT                                           *
*&                                                                     *
*&                                                                     *
*& Description:  Currently, an Excel file is completed manually. The   *
*&    aim of this report is to extract Asset movement data, which can  *
*&    then be analysed in further detail via Excel once extracted.     *
*&                                                                     *
*&---------------------------------------------------------------------*
*&                                                                     *
*& Date of Creation:  03/04/2014                                       *
*&                                                                     *
*& Author:  Jim Andrada                                                *
*&                                                                     *
*& Reference:  DCR0000073 - Asset Report                               *
*&                                                                     *
*&---------------------------------------------------------------------*
*& Modification History                                                *
*&                                                                     *
*&---------------------------------------------------------------------*
*& Author           | Date Changed | Reference / Description           *
*&---------------------------------------------------------------------*
*& Lea Guinto       | 10/06/2015   | Add AINB1 and AINB2 in layout     *
*& (ASAL_EXT)       |              | reports. Add Posting Date in      *
*&                  |              | the selection screen              *
*&                  |              | D1EK907862 - LGU20151006          *
*& Lea Guinto       | 10/15/2015   | Change Posting Date source to     *
*& (ASAL_EXT)       |              | ANEK instead of BSEG              *
*&                  |              | D1EK907862 - LGU20151015          *
*&---------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : vsin_ext
* Date   : 06/10/2022
* Spec   : S/4HANA Code Remediation
*          - Added Order By in Select Statement
*-----------------------------------------------------------------------

REPORT  zfi_asset_report.

*&---------------------------------------------------------------------*
*&      Types
*&---------------------------------------------------------------------*
TYPE-POOLS: slis.

TYPES:
  BEGIN OF ty_bkpf,
    bukrs TYPE bkpf-bukrs,
    belnr TYPE bkpf-belnr,
    gjahr TYPE bkpf-gjahr,
    bldat TYPE bkpf-bldat,
    xblnr TYPE bkpf-xblnr,
    waers TYPE bkpf-waers,
  END OF ty_bkpf,

  BEGIN OF ty_bseg,
    bukrs TYPE bseg-bukrs,
    belnr TYPE bseg-belnr,
    gjahr TYPE bseg-gjahr,
    buzei TYPE bseg-buzei,
    shkzg TYPE bseg-shkzg,
    wrbtr TYPE bseg-wrbtr,
    anln1 TYPE bseg-anln1,
    anln2 TYPE bseg-anln2,
    lifnr TYPE bseg-lifnr,
    menge TYPE bseg-menge,
    meins TYPE bseg-meins,
    bzdat TYPE bseg-bzdat, "Added LGU20151006
  END OF ty_bseg,

  BEGIN OF ty_lfa1,
    lifnr TYPE lfa1-lifnr,
    name1 TYPE lfa1-name1,
  END OF ty_lfa1,

  BEGIN OF ty_anek,
    bukrs TYPE anek-bukrs,
    anln1 TYPE anek-anln1,
    anln2 TYPE anek-anln2,
    gjahr TYPE anek-gjahr,
    lnran TYPE anek-lnran,
    bldat TYPE anek-bldat,
    budat TYPE anek-budat, "Added LGU20151015
  END OF ty_anek,

  BEGIN OF ty_anep,
    bukrs TYPE anep-bukrs,
    belnr TYPE anep-belnr,
    gjahr TYPE anep-gjahr,
    buzei TYPE anep-buzei,
    anln1 TYPE anep-anln1,
    anln2 TYPE anep-anln2,
  END OF ty_anep,

  BEGIN OF ty_anla,
    bukrs  TYPE anla-bukrs,
    anln1  TYPE anla-anln1,
    anln2  TYPE anla-anln2,
    anlkl  TYPE anla-anlkl,
    lifnr  TYPE anla-lifnr,
    spras  TYPE anla-spras,
    txt50  TYPE anla-txt50,
    gdlgrp TYPE anla-gdlgrp,
    ktogr  TYPE anla-ktogr,
    aibn1  TYPE anla-aibn1, "Added LGU20151006
    aibn2  TYPE anla-aibn2, "Added LGU20151006
  END OF ty_anla,

  BEGIN OF ty_anlz,
    bukrs  TYPE anlz-bukrs,
    anln1  TYPE anlz-anln1,
    anln2  TYPE anlz-anln2,
    bdatu  TYPE anlz-bdatu,
    adatu  TYPE anlz-adatu,
    kostl  TYPE bseg-kostl,
  END OF ty_anlz,

  BEGIN OF ty_t095,
    ktopl TYPE t095-ktopl,
    ktogr TYPE t095-ktogr,
    afabe TYPE t095-afabe,
    ktansw TYPE t095-ktansw,
  END OF ty_t095,

  BEGIN OF ty_alv,
    anln1      TYPE anla-anln1,
    anln2      TYPE anla-anln2,
    anlkl      TYPE anla-anlkl,
    txt50      TYPE anlt-txt50,
    gjahr      TYPE bkpf-gjahr,
    menge      TYPE bseg-menge,
    amtpu      TYPE bseg-wrbtr,
    wrbtr      TYPE bseg-wrbtr,
    waers      TYPE bkpf-waers,
    gdlgrp_txt TYPE t087s-gdlgrp_txt,
    bldat      TYPE bkpf-bldat,
    xblnr      TYPE bkpf-xblnr,
    lifnr      TYPE bseg-lifnr,
    name1      TYPE lfa1-name1,
    belnr      TYPE bkpf-belnr,
    kostl      TYPE bseg-kostl,
    aibn1      TYPE anla-aibn1, "Added LGU20151006
    aibn2      TYPE anla-aibn2, "Added LGU20151006
    bzdat      TYPE bseg-bzdat, "Added LGU20151006
  END OF ty_alv,

* ************ BEGIN OF ADDITION LGU20151006 ***********************
  BEGIN OF ty_anln,
    anln1     TYPE bseg-anln1,
    anln2     TYPE bseg-anln2,
    bzdat     TYPE bseg-bzdat,
  END OF ty_anln.
* ************ END OF ADDITION LGU20151006 ***********************

*&---------------------------------------------------------------------*
*&      Internal Tables/Work Areas
*&---------------------------------------------------------------------*
DATA:
  t_bkpf  TYPE STANDARD TABLE OF ty_bkpf,
  t_bseg  TYPE STANDARD TABLE OF ty_bseg,
  t_lfa1  TYPE STANDARD TABLE OF ty_lfa1,
  t_anla  TYPE STANDARD TABLE OF ty_anla,
  t_anek  TYPE STANDARD TABLE OF ty_anek,
  t_anlz  TYPE STANDARD TABLE OF ty_anlz,
  t_anep  TYPE STANDARD TABLE OF ty_anep,
  t_t087s TYPE STANDARD TABLE OF t087s,
  t_t095  TYPE STANDARD TABLE OF ty_t095,
  t_alv   TYPE STANDARD TABLE OF ty_alv,
  t_anln  TYPE STANDARD TABLE OF ty_anln, "Added LGU20151006

  w_bkpf  TYPE ty_bkpf,
  w_bseg  TYPE ty_bseg,
  w_anep  TYPE ty_anep,
  w_lfa1  TYPE ty_lfa1,
  w_anla  TYPE ty_anla,
  w_anlz  TYPE ty_anlz,
  w_t095  TYPE ty_t095,
  w_t087s TYPE t087s,
  w_alv   TYPE ty_alv,
  w_anln  TYPE ty_anln, "Added LGU20151006
  w_anek  TYPE ty_anek. "Added LGU20151015

*For ALV
DATA:
  t_fieldcat TYPE slis_t_fieldcat_alv,
  w_fieldcat TYPE slis_fieldcat_alv,
  w_layout   TYPE slis_layout_alv,
  w_ktopl TYPE ktopl.

RANGES :
r_hkont FOR bseg-hkont.

*&---------------------------------------------------------------------*
*&      Variables
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Constants
*&---------------------------------------------------------------------*
CONSTANTS: c_a TYPE char01 VALUE 'A',
           c_u TYPE char01 VALUE 'U',
           c_s TYPE char01 VALUE 'S',
           c_x TYPE char01 VALUE 'X',
           c_h TYPE shkzg VALUE 'H',
           c_lang_f TYPE sy-langu VALUE 'F',
           c_lang_e TYPE sy-langu VALUE 'E',
           c_gl TYPE hkont VALUE '0000218300'.

*&---------------------------------------------------------------------*
*&      Selection-Screen
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-t01.
PARAMETERS:
  p_bukrs TYPE anla-bukrs OBLIGATORY.
SELECT-OPTIONS:
  s_gjahr FOR w_bkpf-gjahr OBLIGATORY,
  "s_bzdat FOR w_bseg-bzdat, "Removed LGU20151015
  s_bzdat FOR w_anek-budat,  "Added LGU20151015
  s_anln1 FOR w_anla-anln1,
  s_anlkl FOR w_anla-anlkl,
  s_bldat FOR w_bkpf-bldat,
  s_lifnr FOR w_bseg-lifnr,
  s_kostl FOR w_anlz-kostl MATCHCODE OBJECT kost.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-t02.
PARAMETERS:
  p_layout TYPE slis_vari.
SELECTION-SCREEN END OF BLOCK b2.

*&---------------------------------------------------------------------*
*&      Initialization
*&---------------------------------------------------------------------*
INITIALIZATION.
* Get Default ALV Layout
  PERFORM f_get_default_alv_layout.

*&---------------------------------------------------------------------*
*&      At Selection-Screen
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  PERFORM f_check_authorization.
  PERFORM f_validate_alv_layout.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layout.
  PERFORM f_get_alv_layout.

*&---------------------------------------------------------------------*
*&      Start of selection
*&---------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM f_get_data.

*&---------------------------------------------------------------------*
*&      End of selection
*&---------------------------------------------------------------------*
END-OF-SELECTION.
  PERFORM f_process_data.
  PERFORM f_display_alv.

*&---------------------------------------------------------------------*
*&      Form  f_get_default_alv_layout
*&---------------------------------------------------------------------*
FORM f_get_default_alv_layout.

  DATA: lw_variant TYPE disvariant.

  CLEAR lw_variant.
  lw_variant-report = sy-repid.

  CALL FUNCTION 'REUSE_ALV_VARIANT_DEFAULT_GET'
    EXPORTING
      i_save        = c_u
    CHANGING
      cs_variant    = lw_variant
    EXCEPTIONS
      wrong_input   = 1
      not_found     = 2
      program_error = 3
      OTHERS        = 4.

  IF sy-subrc EQ 0.
    p_layout = lw_variant-variant.
  ENDIF.

ENDFORM.                    "f_get_default_alv_layout

*&---------------------------------------------------------------------*
*&      Form  f_check_authorization
*&---------------------------------------------------------------------*
FORM f_check_authorization.

* On Company code
  AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
           ID 'BUKRS' FIELD p_bukrs
           ID 'ACTVT' FIELD '03'.

  IF sy-subrc NE 0.
    MESSAGE e800(fr) WITH p_bukrs.
  ENDIF.

ENDFORM.                    "f_check_authorization

*&---------------------------------------------------------------------*
*&      Form  f_validate_alv_layout
*&---------------------------------------------------------------------*
FORM f_validate_alv_layout.

  DATA: lw_variant TYPE disvariant.

  CLEAR lw_variant.

  IF NOT p_layout IS INITIAL.
    MOVE sy-repid TO lw_variant-report.
    MOVE p_layout TO lw_variant-variant.

    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save     = c_u
      CHANGING
        cs_variant = lw_variant.
  ENDIF.

ENDFORM.                    "f_validate_alv_layout

*&---------------------------------------------------------------------*
*&      Form  f_get_alv_layout
*&---------------------------------------------------------------------*
FORM f_get_alv_layout.

  DATA: lw_variant_i TYPE disvariant,
        lw_variant_e TYPE disvariant,
        lv_exit TYPE c.

  CLEAR: lw_variant_i,
         lw_variant_e.

  lw_variant_i-report = sy-repid.

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = lw_variant_i
      i_save     = c_u
    IMPORTING
      e_exit     = lv_exit
      es_variant = lw_variant_e
    EXCEPTIONS
      not_found  = 2.

  IF sy-subrc EQ 2.
    MESSAGE ID sy-msgid TYPE c_s NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    IF lv_exit EQ space.
      p_layout = lw_variant_e-variant.
    ENDIF.
  ENDIF.

ENDFORM.                    "f_get_alv_layout

*&---------------------------------------------------------------------*
*&      Form  f_get_data
*&---------------------------------------------------------------------*
FORM f_get_data.

* ************ BEGIN OF ADDITION LGU20151006 ***********************
* Check if there is a value in s_bzdat
  IF s_bzdat[] IS NOT INITIAL.
    SELECT anln1 anln2 bzdat
    INTO TABLE t_anln
    FROM bseg
    WHERE bukrs EQ p_bukrs
      AND gjahr IN s_gjahr
*<<<START OF <MODIFY> <vsin_ext> <04/10/2022> <DS1K900007>>>>
*      AND bzdat IN s_bzdat.
      AND bzdat IN s_bzdat
      ORDER BY PRIMARY KEY.
*<<<END OF <MODIFY> <vsin_ext> <04/10/2022> <DS1K900007>>>>
  ENDIF.
* ************ END OF ADDITION LGU20151006 ***********************

* ************ BEGIN OF MODIFICATION LGU20151006 ***********************
* Select the asset data
* If there is a value in s_bzdat, use the values retrieved for ANLN1 & ANLN2 from BSEG table as a criterion
* to retrieve the needed values from ANLA & ANLZ tables
  IF t_anln[] IS NOT INITIAL.

    SORT t_anln BY anln1.
    DELETE ADJACENT DUPLICATES FROM t_anln COMPARING anln1.

    REFRESH t_anla.

    SELECT bukrs
       anln1
       anln2
       anlkl
       lifnr
       spras
       txt50
       gdlgrp
       ktogr
       aibn1
       aibn2
  FROM anla
  INTO TABLE t_anla
  FOR ALL ENTRIES IN t_anln
 WHERE bukrs EQ p_bukrs
   AND anln1 EQ t_anln-anln1
   AND anlkl IN s_anlkl
   AND ( lifnr IN s_lifnr
    OR   lifnr EQ space ).
  ELSE.
    SELECT bukrs
       anln1
       anln2
       anlkl
       lifnr
       spras
       txt50
       gdlgrp
       ktogr
       aibn1
       aibn2
  FROM anla
  INTO TABLE t_anla
 WHERE bukrs EQ p_bukrs
   AND anln1 IN s_anln1
   AND anlkl IN s_anlkl
   AND ( lifnr IN s_lifnr
    OR   lifnr EQ space ).
  ENDIF.
* ************ END OF MODIFICATION LGU20151006 ***********************

  IF NOT t_anla[] IS INITIAL.
    REFRESH t_anlz.
    SELECT bukrs
           anln1
           anln2
           bdatu
           adatu
           kostl
      FROM anlz INTO TABLE t_anlz
      FOR ALL ENTRIES IN t_anla
     WHERE bukrs EQ  t_anla-bukrs
       AND anln1 EQ  t_anla-anln1
       AND anln2 EQ  t_anla-anln2
       AND kostl IN  s_kostl.
  ENDIF.

* Select the accounts used for Asset determination.
  CLEAR w_ktopl.
  SELECT SINGLE ktopl FROM t001 INTO w_ktopl WHERE bukrs = p_bukrs.

  IF NOT t_anla[] IS INITIAL.
    SELECT ktopl
           ktogr
           afabe
           ktansw
      INTO TABLE t_t095
      FROM t095
       FOR ALL ENTRIES IN t_anla
     WHERE ktopl EQ w_ktopl
       AND ktogr EQ t_anla-ktogr
       AND afabe EQ '01'.

    CLEAR r_hkont.
    REFRESH r_hkont.

    LOOP AT t_t095 INTO w_t095.
      r_hkont-low = w_t095-ktansw.
      r_hkont-sign = 'I'.
      r_hkont-option = 'EQ'.
      APPEND r_hkont.
      CLEAR r_hkont.
    ENDLOOP.
  ENDIF.

  IF NOT t_anla[] IS INITIAL.

    SELECT bukrs
           anln1
           anln2
           gjahr
           lnran
           bldat
           budat "Added LGU20151015
      INTO TABLE t_anek
      FROM anek
       FOR ALL ENTRIES IN t_anla
     WHERE bukrs EQ p_bukrs
       AND gjahr IN s_gjahr
       AND anln1 EQ t_anla-anln1
       AND bldat IN s_bldat
       AND budat IN s_bzdat. "Added LGU20151015

    IF NOT t_anek[] IS INITIAL.
      SELECT bukrs
             belnr
             gjahr
             buzei
             anln1
             anln2
        INTO TABLE t_anep
        FROM anep
         FOR ALL ENTRIES IN t_anek
       WHERE bukrs EQ p_bukrs
         AND anln1 EQ t_anek-anln1
         AND anln2 EQ t_anek-anln2
         AND gjahr EQ t_anek-gjahr
         AND lnran EQ t_anek-lnran.
    ENDIF.
  ENDIF.

  IF NOT t_anep[] IS INITIAL.
    SELECT bukrs  "#EC CI_DB_OPERATION_OK[2431747]
           belnr
           gjahr
           buzei
           shkzg
           wrbtr
           anln1
           anln2
           lifnr
           menge
           meins
           bzdat
      INTO TABLE t_bseg
      FROM bseg
       FOR ALL ENTRIES IN t_anep
     WHERE bukrs EQ p_bukrs
       AND gjahr EQ t_anep-gjahr
       AND belnr EQ t_anep-belnr
       AND hkont IN r_hkont
      ORDER BY PRIMARY KEY.      "<+> <vsin_ext> <03/10/2022> <DS1K900007>>>>

  ENDIF.

  IF NOT t_bseg[] IS INITIAL.

  ENDIF.

  IF t_anla[] IS NOT INITIAL.
    SORT t_anla BY bukrs anln1 anln2.

    SELECT lifnr
           name1
      INTO TABLE t_lfa1
      FROM lfa1
       FOR ALL ENTRIES IN t_anla
     WHERE lifnr EQ t_anla-lifnr.

    IF t_lfa1[] IS NOT INITIAL.
      SORT t_lfa1 BY lifnr.
    ENDIF.

    SELECT *
      INTO TABLE t_t087s
      FROM t087s
       FOR ALL ENTRIES IN t_anla
     WHERE ( spras EQ sy-langu OR
             spras EQ c_lang_e OR
             spras EQ c_lang_f )
       AND gdlgrp EQ t_anla-gdlgrp.

    IF t_t087s[] IS NOT INITIAL.
      SORT t_t087s BY spras gdlgrp.
    ENDIF.

    IF t_bseg[] IS NOT INITIAL.
      SORT t_bseg BY bukrs belnr gjahr buzei.

      SELECT lifnr
             name1
        APPENDING TABLE t_lfa1
        FROM lfa1
         FOR ALL ENTRIES IN t_bseg
       WHERE lifnr EQ t_bseg-lifnr.

      IF t_lfa1[] IS NOT INITIAL.
        SORT t_lfa1 BY lifnr.
        DELETE ADJACENT DUPLICATES FROM t_lfa1 COMPARING lifnr.
      ENDIF.

      SELECT bukrs
             belnr
             gjahr
             bldat
             xblnr
             waers
        INTO TABLE t_bkpf
        FROM bkpf
         FOR ALL ENTRIES IN t_bseg
       WHERE bukrs EQ t_bseg-bukrs
         AND belnr EQ t_bseg-belnr
         AND gjahr EQ t_bseg-gjahr
         AND bldat IN s_bldat.

      IF t_bkpf[] IS NOT INITIAL.
        SORT t_bkpf BY bukrs belnr gjahr.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFORM.                    "f_get_data

*&---------------------------------------------------------------------*
*&      Form  f_process_data
*&---------------------------------------------------------------------*
FORM f_process_data.

  LOOP AT t_anla INTO w_anla.

*   Sort criteria
    CLEAR w_t087s.
    READ TABLE t_t087s INTO w_t087s WITH KEY spras = sy-langu
                                             gdlgrp = w_anla-gdlgrp.
    IF sy-subrc NE 0.
      READ TABLE t_t087s INTO w_t087s WITH KEY spras = c_lang_e
                                               gdlgrp = w_anla-gdlgrp.
      IF sy-subrc NE 0.
        READ TABLE t_t087s INTO w_t087s WITH KEY spras = c_lang_f
                                                 gdlgrp = w_anla-gdlgrp.
      ENDIF.
    ENDIF.

*   Fill output table
    CLEAR w_alv.

* ************ BEGIN OF MODIFICATION LGU20151015 ***********************
    IF s_bzdat[] IS NOT INITIAL.
      READ TABLE t_anek INTO w_anek WITH KEY anln1 = w_anla-anln1.

      IF sy-subrc EQ 0.
        w_alv-bzdat = w_anek-budat.
      ENDIF.

    ENDIF.
* ************ END OF MODIFICATION LGU20151015 ***********************

    w_alv-anln1 = w_anla-anln1.
    w_alv-anln2 = w_anla-anln2.
    w_alv-anlkl = w_anla-anlkl.
    w_alv-txt50 = w_anla-txt50.
    w_alv-gdlgrp_txt = w_t087s-gdlgrp_txt.




    LOOP AT t_bseg INTO w_bseg WHERE bukrs EQ w_anla-bukrs
                                 AND anln1 EQ w_anla-anln1
                                 AND anln2 EQ w_anla-anln2.
      CLEAR:
        w_alv-gjahr,
        w_alv-menge,
        w_alv-amtpu,
        w_alv-wrbtr,
        w_alv-waers,
        w_alv-bldat,
        w_alv-xblnr,
        w_alv-lifnr,
        w_alv-name1.

      w_alv-lifnr = w_bseg-lifnr.
      IF w_alv-lifnr IS INITIAL.
        w_alv-lifnr = w_anla-lifnr.
      ENDIF.
      CHECK w_alv-lifnr IN s_lifnr.

      CLEAR w_bkpf.
      READ TABLE t_bkpf INTO w_bkpf WITH KEY bukrs = w_bseg-bukrs
                                             belnr = w_bseg-belnr
                                             gjahr = w_bseg-gjahr.
      CHECK sy-subrc EQ 0.

      CLEAR w_anlz.
      LOOP AT t_anlz INTO w_anlz WHERE bukrs EQ w_anla-bukrs
                                   AND anln1 EQ w_anla-anln1
                                   AND anln2 EQ w_anla-anln2
                                   AND adatu LE w_bkpf-bldat
                                   AND bdatu GE w_bkpf-bldat.
        EXIT.
      ENDLOOP.
      IF sy-subrc NE 0.
        CONTINUE.
      ENDIF.


      CLEAR w_lfa1.
      READ TABLE t_lfa1 INTO w_lfa1 WITH KEY lifnr = w_alv-lifnr.

      w_alv-gjahr = w_bkpf-gjahr.
      w_alv-menge = w_bseg-menge.
      IF w_bseg-menge IS NOT INITIAL.
        w_alv-amtpu = w_bseg-wrbtr / w_bseg-menge. "#EC CI_FLDEXT_OK[2610650]
      ENDIF.
      w_alv-wrbtr = w_bseg-wrbtr.
      IF w_bseg-shkzg EQ c_h.
        w_alv-amtpu = w_alv-amtpu * -1.
        w_alv-wrbtr = w_alv-wrbtr * -1.
      ENDIF.
      w_alv-waers = w_bkpf-waers.
      w_alv-bldat = w_bkpf-bldat.
      w_alv-xblnr = w_bkpf-xblnr.
      w_alv-name1 = w_lfa1-name1.
      w_alv-belnr = w_bkpf-belnr.
      w_alv-kostl = w_anlz-kostl.
      w_alv-aibn1 = w_anla-aibn1.
      w_alv-aibn2 = w_anla-aibn2.
      "w_alv-bzdat = w_bseg-bzdat.
      COLLECT w_alv INTO t_alv.
    ENDLOOP.
  ENDLOOP.

ENDFORM.                    "f_process_data

*&---------------------------------------------------------------------*
*&      Form  f_display_alv
*&---------------------------------------------------------------------*
FORM f_display_alv.

  DATA: lw_variant TYPE disvariant.

  PERFORM f_build_fieldcat.

  w_layout-colwidth_optimize = c_x.
  w_layout-zebra = c_x.

  CLEAR lw_variant.
  lw_variant-report  = sy-repid.
  lw_variant-variant = p_layout.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_buffer_active    = ' '
      i_callback_program = sy-repid
      is_layout          = w_layout
      it_fieldcat        = t_fieldcat[]
      i_save             = c_a
      is_variant         = lw_variant
    TABLES
      t_outtab           = t_alv.

ENDFORM.                    "f_display_alv

*&---------------------------------------------------------------------*
*&      Form  f_build_fieldcat
*&---------------------------------------------------------------------*
FORM f_build_fieldcat.

  DATA: w_col TYPE i.

  CONSTANTS: c_anln1(5)          TYPE c VALUE 'ANLN1',
             c_anln2(5)          TYPE c VALUE 'ANLN2',
             c_anlkl(5)          TYPE c VALUE 'ANLKL',
             c_txt50(5)          TYPE c VALUE 'TXT50',
             c_gjahr(5)          TYPE c VALUE 'GJAHR',
             c_menge(5)          TYPE c VALUE 'MENGE',
             c_amtpu(5)          TYPE c VALUE 'AMTPU',
             c_wrbtr(5)          TYPE c VALUE 'WRBTR',
             c_waers(5)          TYPE c VALUE 'WAERS',
             c_gdlgrp_txt(10)    TYPE c VALUE 'GDLGRP_TXT',
             c_bldat(5)          TYPE c VALUE 'BLDAT',
             c_xblnr(5)          TYPE c VALUE 'XBLNR',
             c_lifnr(5)          TYPE c VALUE 'LIFNR',
             c_name1(5)          TYPE c VALUE 'NAME1',
             c_kostl(5)          TYPE c VALUE 'KOSTL',
             c_bseg(4)           TYPE c VALUE 'BSEG',
             c_aibn1(5)          TYPE c VALUE 'AIBN1', "Added LGU20151006
             c_aibn2(5)          TYPE c VALUE 'AIBN2', "Added LGU20151006
             c_bzdat(5)          TYPE c VALUE 'BZDAT', "Added LGU20151006
             c_tab(5)            TYPE c VALUE 'T_ALV'.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_anln1.
  w_fieldcat-ref_tabname = 'ANLA'.
  w_fieldcat-ref_fieldname = c_anln1.
  w_fieldcat-outputlen = 12.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f01.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_anln2.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f02.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_anlkl.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f03.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_txt50.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f04.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_gjahr.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f05.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos        = w_col.
  w_fieldcat-fieldname      = c_menge.
  w_fieldcat-tabname        = c_tab.
  w_fieldcat-ref_fieldname  = c_menge.
  w_fieldcat-ref_tabname    = c_bseg.
  w_fieldcat-seltext_s      = text-f06.
  w_fieldcat-seltext_m      = text-f06.
  w_fieldcat-seltext_l      = text-f06.
  w_fieldcat-text_fieldname = text-f06.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos        = w_col.
  w_fieldcat-fieldname      = c_amtpu.
  w_fieldcat-tabname        = c_tab.
*  w_fieldcat-ref_fieldname  = c_wrbtr.
*  w_fieldcat-ref_tabname    = c_bseg.
  w_fieldcat-cfieldname     = c_waers.
  w_fieldcat-ctabname       = c_tab.
  w_fieldcat-seltext_s      = text-f07.
  w_fieldcat-seltext_m      = text-f07.
  w_fieldcat-seltext_l      = text-f07.
  w_fieldcat-text_fieldname = text-f07.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos        = w_col.
  w_fieldcat-fieldname      = c_wrbtr.
  w_fieldcat-tabname        = c_tab.
  w_fieldcat-ref_fieldname  = c_wrbtr.
  w_fieldcat-ref_tabname    = c_bseg.
  w_fieldcat-cfieldname     = c_waers.
  w_fieldcat-ctabname       = c_tab.
  w_fieldcat-seltext_s      = text-f08.
  w_fieldcat-seltext_m      = text-f08.
  w_fieldcat-seltext_l      = text-f08.
  w_fieldcat-text_fieldname = text-f08.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_waers.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f09.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_gdlgrp_txt.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f10.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos   = w_col.
  w_fieldcat-fieldname = c_bldat.
  w_fieldcat-tabname   = c_tab.
  w_fieldcat-seltext_l = text-f11.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_xblnr.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f12.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_lifnr.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f13.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_name1.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f14.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_kostl.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f15.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

* ************ BEGIN OF ADDITION LGU20151006 ***********************
  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_aibn1.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f16.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_aibn2.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f17.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.

  w_col = w_col + 1.
  w_fieldcat-col_pos    = w_col.
  w_fieldcat-fieldname  = c_bzdat.
  w_fieldcat-tabname    = c_tab.
  w_fieldcat-seltext_l  = text-f18.
  APPEND w_fieldcat TO t_fieldcat.
  CLEAR w_fieldcat.
* ************ END OF ADDITION LGU20151006 ***********************

ENDFORM.                    "f_build_fieldcat
