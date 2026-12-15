FUNCTION zfi_retrieve_payment_method.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(INPUT) OPTIONAL
*"     REFERENCE(INPUT1) OPTIONAL
*"     REFERENCE(INPUT_DEPID) OPTIONAL
*"     REFERENCE(LANGU) OPTIONAL
*"     REFERENCE(EXCH) TYPE  BOOLEAN OPTIONAL
*"     REFERENCE(NETWR) TYPE  NETWR OPTIONAL
*"     REFERENCE(FKART) TYPE  FKART OPTIONAL
*"     REFERENCE(PRICE_CODE) TYPE  ZSD_CODE DEFAULT 'A'
*"     REFERENCE(IM_VBDKR) TYPE  VBDKR OPTIONAL
*"     REFERENCE(IM_BSART) TYPE  BSART OPTIONAL
*"  EXPORTING
*"     REFERENCE(OUTPUT)
*"  CHANGING
*"     REFERENCE(CH_BSEG) TYPE  BSEG OPTIONAL
*"----------------------------------------------------------------------
* Program Desc: F_031 Retrieval of Payment Method
* Developer:      JABO_EXT
* Creation Date:  14.10.2024
* RICEFW/Ref:     F_031
* Charm:          3000000594
* TR:             DS2K906168
*----------------------------------------------------------------------*
* Revision History
* Charm:        3000001077
* TR:           DS2K909138
* Developer:    JABO_EXT
* Date:         20.12.2024
* Description:  DPO-11904
*----------------------------------------------------------------------*
* Revision History
* Charm:        3000001093
* TR:           DS2K909253
* Developer:    JABO_EXT
* Date:         06.01.2025
* Description:  DPO-11946
*----------------------------------------------------------------------*
* Revision History
* Charm:        3000001106
* TR:           DS2K909307
* Developer:    JABO_EXT
* Date:         08.01.2025
* Description:  DPO-11023
*----------------------------------------------------------------------*
* Revision History
* Charm:        3000001123
* TR:           DS2K909401
* Developer:    JABO_EXT
* Date:         13.01.2025
* Description:  DPO-11023
*----------------------------------------------------------------------*
* Charm:        3000001110
* TR:           DS2K909318 - Workbench; DS2K909320 - Customizing
* Developer:    CCUS_EXT
* Date:         2025-01-08
* Description:  DPO-11959
*----------------------------------------------------------------------*
* Charm:        3000001110
* TR:           DS2K909439 - Workbench
* Developer:    CCUS_EXT
* Date:         2025-01-08
* Description:  DPO-11959 ( I_409b )
*----------------------------------------------------------------------*
* Charm:        3000001171
* TR:           DS2K909652
* Developer:    JABO_EXT
* Date:         2025-01-23
* Description:  DPO-12066 (F_031)
*----------------------------------------------------------------------*
* Charm:        3000001159
* TR:           DS2K909600
* Developer:    JABO_EXT
* Date:         2025-01-24
* Description:  DPO-12066 (F_031)
*----------------------------------------------------------------------*
* Charm:        3000001679
* TR:           DS2K912527 - Workbench
* Developer:    AMAT_EXT / CCUS_EXT ( DS2K913323 )
* Date:         2025-07-10
* Description:  I_409b - R6 - I_409b Ecommerce invoice creation
*----------------------------------------------------------------------*
* Charm:        3000001921
* TR:           DS2K913926 - Workbench
* Developer:    AMAT_EXT
* Date:         2025-09-17
* Description:  R6 Fix Means of payment method
*----------------------------------------------------------------------*
* Charm:        3000001921
* TR:           DS2K913994 - Workbench
* Developer:    AMAT_EXT
* Date:         2025-09-17
* Description:  R6 Fix Means of payment method
*----------------------------------------------------------------------*
* Charm:        3000001921
* TR:           DS2K914165 - Workbench
* Developer:    AMAT_EXT
* Date:         2025-09-30
* Description:  R6 Fix for DPO-17680
*----------------------------------------------------------------------*
* Charm:        3000001972
* TR:           DS2K914165 - Workbench
* Developer:    CCUS_EXT
* Date:         2025-10-01
* Description:  DPO-17680 PsP Reference
*----------------------------------------------------------------------*
* Charm:        3000001972
* TR:           DS2K914165 - Workbench
* Developer:    MCUE_EXT
* Date:         2025-10-02
* Description:  DPO-17680 PsP Reference
*----------------------------------------------------------------------*
* Charm:        3000001999
* TR:           DS2K914453 - Workbench; DS2K914461 - Customizing
* Developer:    CCUS_EXT
* Date:         2025-10-07
* Description: F_031 - Fix for Exchange
*----------------------------------------------------------------------*
* Charm:        3000002058
* TR:           DS2K914992 - Workbench
* Developer:    RSAG_EXT
* Date:         2025-11-06
* Description:  INC1457607 - I_409b payment method
*----------------------------------------------------------------------*
* Charm:        3000002266
* TR:           DS2K915319 - Workbench
* Developer:    CCUS_EXT
* Date:         2026-01-15
* Description:  Change ZZ fields after correction
*----------------------------------------------------------------------*
* Charm:        3000002415
* TR:           DS2K916386 - Workbench
* Developer:    RDEL_EXT
* Date:         2026-03-10
* Description:  Add VBRK-ZZ1_ZZFLDEPID_BDH for payment method
*----------------------------------------------------------------------*
* Charm:       3000002678
* TR:          DS2K917991
* Developer:   JJAM_EXT
* Date:        21.04.2026
* Description: PRB46589 - Remove Fiscal Year / DPO-21975 Payment method
*              not available in SD
*----------------------------------------------------------------------*
* Charm:        3000002712
* TR:           DS2K918241
* Developer:    RDEL_EXT
* Date:         30.04.2026
* Description:  Deposit ID for ZECO (Final Client Invoice (Pre-Sales))
*----------------------------------------------------------------------*
* Charm:        3000002816
* TR:           DS2K919108
* Developer:    JJAM_EXT
* Date:         25.05.2026
* Description:  [R7.2][ECO][WB] F_031 Presales form updates
*----------------------------------------------------------------------*
* Charm:        3000002877
* TR:           DS2K919458
* Developer:    JJAM_EXT
* Date:         2026-06-08
* Description:  F_031 Pre-Sales space fix
*----------------------------------------------------------------------*

  TYPES: BEGIN OF lty_payment,
*           belnr TYPE bseg-belnr, "+CCUS_EXT DS2K909318 DPO-11959 --   DS2K909439
           dmbtr TYPE dmbtr,
           sgtxt TYPE sgtxt,              "BEGIN OF: CHANGED BY: JABO_EXT DPO-11023 DS2K909401 3000001123
*-->-- BEGIN OF CHANGE BY CCUS_EXT DS2K909318 DPO-11959 -- DS2K909439
*           zuonr   TYPE dzuonr,
*           xref3   TYPE bseg-xref3,
*           h_budat TYPE budat,
*--<-- END OF CHANGE BY CCUS_EXT DS2K909318 DPO-11959
         END OF lty_payment.

  CONSTANTS: lc_dash(1)    TYPE c               VALUE '-',
             lc_s          TYPE koart           VALUE 'S',
*Start of DS2K914992 -INC1457607 by RSAG_EXT on 06.11.2025
             lc_c          TYPE c               VALUE 'C',
             lc_zex        TYPE augru           VALUE 'ZEX',
*End of DS2K914992 - INC1457607by RSAG_EXT on 06.11.2025
             lc_ec         TYPE blart           VALUE 'EC',
*- Begin of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 -*
*             lc_ed         TYPE blart           VALUE 'ED',  "-JJAM_EXT DS2K917991 2026-04-27
             lc_code_a     TYPE ztsd_price_slct-code VALUE 'A' ##NEEDED,
             lc_code_b     TYPE ztsd_price_slct-code VALUE 'B' ##NEEDED,
*- End of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 ---*
             lc_sign       TYPE sign            VALUE 'I',
             lc_opti       TYPE option          VALUE 'EQ',
             lc_vbrk       TYPE awtyp           VALUE 'VBRK',
             "BEGIN OF: CHANGED BY: JABO_EXT DPO-12066 23.01.2025 DS2K909652 3000001171
             lc_id         TYPE thead-tdid      VALUE 'ST',
             lc_lang       TYPE thead-tdspras   VALUE 'E',
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
             lc_m          TYPE char1           VALUE 'M',
             lc_a          TYPE char1           VALUE 'A',
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
*- Begin of Change AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
*             lc_name       TYPE thead-tdname    VALUE 'ZFI_ECO_OC04_PAYM',
*- End of Change AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
             lc_obj        TYPE thead-tdobject  VALUE 'TEXT',
             "END OF: CHANGED BY: JABO_EXT DPO-12066 23.01.2025 DS2K909652 3000001171
*             lc_zexr       TYPE fkart           VALUE 'ZEXR', "-JJAM_EXT DS2K917991 2026-04-27 "+JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
*             lc_zecc       TYPE fkart           VALUE 'ZECC', "-JJAM_EXT DS2K917991 2026-04-27
* Begin of insert RDEL_EXT DS2K916386 2026-03-10
*             lc_zped       TYPE fkart           VALUE 'ZPED', "-JJAM_EXT DS2K917991 2026-04-27
*             lc_zeco       TYPE fkart           VALUE 'ZECO', "-JJAM_EXT DS2K917991 2026-04-27
* End of insert RDEL_EXT DS2K916386 2026-03-10
             lc_bsart_crme TYPE e1edk01-bsart     VALUE 'CRME', "+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
             lc_yrp1       TYPE prcd_elements-kschl VALUE 'YRP1', "+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
             lc_f031_glacc TYPE rvari_vnam      VALUE 'ZFI_F031_GL_ACCS',
             lc_f031_glcoc TYPE rvari_vnam      VALUE 'ZFI_F031_GL_COCODE',
             lc_f031_glcoa TYPE rvari_vnam      VALUE 'ZFI_F031_GL_COA',
*--> Begin of Insert JJAM_EXT DS2K917991 2026-04-27
             lc_doc_type_b TYPE rvari_vnam      VALUE 'ZSD_I409B_DOC_TYPE_B',
             lc_deposit_id TYPE rvari_vnam      VALUE 'ZSD_I409B_FKART_DEP',
             lc_fkart_zeco TYPE rvari_vnam      VALUE 'ZSD_I409B_FKART_DEPID',
*<-- End of Insert JJAM_EXT DS2K917991 2026-04-27
             lc_fkart_exch TYPE rvari_vnam      VALUE 'ZSD_I409B_FKART_EXCH'. "+CCUS_EXT DS2K914453 2025-10-07

  DATA: lv_input       TYPE bktxt,
        lv_input1      TYPE string,
        lv_input_depid TYPE zz1_zzfldepid,  "+RDEL_EXT DS2K916386 2026-03-10
        lv_belnr       TYPE belnr_d, "+AMAT_EXT DS2K914165 2025-09-30 DPO-17680
        lv_bukrs       TYPE bukrs, "+AMAT_EXT DS2K914165 2025-09-30 DPO-17680
        lv_so10        TYPE thead-tdname VALUE 'ZFI_ECO_XXXX_CREDITNOTE', "+AMAT_EXT DS2K914165 2025-09-30 DPO-17680
        lv_so10_exch   TYPE thead-tdname VALUE 'ZFI_ECO_XXXX_PAYM',  "CCUS_EXT DS2K914453  - this is for F_031 Exchange
        lv_so10_depu   TYPE thead-tdname VALUE 'ZFI_ECO_XXXX_DEPOSITUSED',   "RDEL_EXT DS2K916386 2026-03-10
        ls_pymnt       TYPE lty_payment,
        lt_tab         TYPE STANDARD TABLE OF tline, "+JABO_EXT DPO-12066 23.01.2025 DS2K909652 3000001171
        lt_names       TYPE RANGE OF rvari_vnam,
        lt_hkont       TYPE RANGE OF hkont,
        lt_bukrs       TYPE RANGE OF bukrs,
        lt_ktopl       TYPE RANGE OF ktopl,
*--> Begin of Insert JJAM_EXT DS2K917991 2026-04-27
        lr_blart       TYPE RANGE OF blart,
        lr_fkart_depo  TYPE RANGE OF fkart,
        lr_fkart_zeco  TYPE RANGE OF fkart,
*<-- End of Insert JJAM_EXT DS2K917991 2026-04-27
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
        lr_fiscal      TYPE RANGE OF gjahr,
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
        lr_fkart_exch  TYPE RANGE OF fkart.  "+CCUS_EXT DS2K914453 2025-10-07

  lv_input  = input.
  lv_input1 = input1.
  lv_input_depid = input_depid.   "+RDEL_EXT DS2K916386 2026-03-10

  lt_names = VALUE #( sign = lc_sign option = lc_opti ( low = lc_f031_glacc )
                                                      ( low = lc_f031_glcoc )
                                                      ( low = lc_f031_glcoa )
                                                      ( low = lc_fkart_exch ) "+CCUS_EXT DS2K914453 2025-10-07
*--> Begin of Insert JJAM_EXT DS2K917991 2026-04-27
                                                      ( low = lc_doc_type_b )
                                                      ( low = lc_deposit_id )
                                                      ( low = lc_fkart_zeco )
*<-- End of Insert JJAM_EXT DS2K917991 2026-04-27
                                                      ).
  SELECT name,
         low,
         high
    FROM tvarvc
    INTO TABLE @DATA(lt_tvarvc)
   WHERE name IN @lt_names.

  IF sy-subrc EQ 0.
    "Range table for GL Accounts
    lt_hkont = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_f031_glacc )
                        ( sign   = lc_sign
                          option = lc_opti
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).
    lt_bukrs = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_f031_glcoc )
                        ( sign   = lc_sign
                          option = lc_opti
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).
    lt_ktopl = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_f031_glcoa )
                        ( sign   = lc_sign
                          option = lc_opti
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).

*    "--> BEGIN OF ADDITION BY CCUS_EXT DS2K914453 2025-10-07
    lr_fkart_exch = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_fkart_exch )
                        ( sign   = if_fsbp_const_range=>sign_include
                          option = if_fsbp_const_range=>option_equal
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).
*    "<-- END OF ADDITION BY CCUS_EXT DS2K914453 2025-10-07
*--> Begin of Insert JJAM_EXT DS2K917991 2026-04-27
    lr_blart = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_doc_type_b )
                        ( sign   = if_fsbp_const_range=>sign_include
                          option = if_fsbp_const_range=>option_equal
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).

    lr_fkart_depo = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_deposit_id )
                        ( sign   = if_fsbp_const_range=>sign_include
                          option = if_fsbp_const_range=>option_equal
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).
    lr_fkart_zeco = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_fkart_zeco )
                        ( sign   = if_fsbp_const_range=>sign_include
                          option = if_fsbp_const_range=>option_equal
                          low    = ls_tvarvc-low
                          high   = ls_tvarvc-high ) ).
*<-- End of Insert JJAM_EXT DS2K917991 2026-04-27

    "Invoice
    IF input IS NOT INITIAL.
*- Begin of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 -*
      IF price_code EQ lc_code_a.
*- End of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 ---*

        "Retrieve  BELNR
        SELECT belnr,
*- Begin of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 -*
          bukrs,                         "#EC CI_NOORDER "#EC CI_NOFIELD
*- End of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 ---*
          gjahr               "++JJAM_EXT 25/05/2026 DS2K919108 3000002816
          FROM bkpf
          INTO @DATA(ls_bkpf) "@DATA(lv_belnr) "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
            UP TO 1 ROWS
         WHERE bktxt EQ @lv_input
           AND blart EQ @lc_ec
*           AND gjahr EQ @sy-datum(4) "-- JJAM_EXT DS2K917991 21.04.2026 "BEGIN OF: CHANGED BY: JABO_EXT DPO-11946 DS2K909253 3000001093 06.01.2025
          "BEGIN OF: CHANGED BY JABO_EXT DPO-11023 01.08.2025 DS2K909307 3000001106
           AND xref1_hd EQ @space
           AND xref2_hd EQ @space
           AND awtyp    NE @lc_vbrk.
          "END OF: CHANGED BY JABO_EXT DPO-11023 01.08.2025 DS2K909307 3000001106
        ENDSELECT.
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
        IF sy-subrc = 0 AND ls_bkpf-gjahr IS NOT INITIAL.
          lr_fiscal = VALUE #( ( sign   = if_fsbp_const_range=>sign_include
                                 option = if_fsbp_const_range=>option_equal
                                 low    = ls_bkpf-gjahr ) ).
        ENDIF.
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
*- Begin of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 -*
      ELSEIF price_code EQ lc_code_b.
*Start of DS2K914992 -INC1457607 by RSAG_EXT on 06.11.2025
        SELECT vbak~augru
          INTO @DATA(lv_augru)
         FROM vbfa
        INNER JOIN vbak
           ON vbak~vbeln = vbfa~vbelv
         WHERE vbfa~vbtyp_v = @lc_c
          AND vbfa~vbeln = @im_vbdkr-vbeln.
        ENDSELECT.

        IF sy-subrc = 0
       AND lv_augru = lc_zex.
          SELECT SINGLE
                 concat( t2~bstkd ,concat( '-', t2~bstkd_e ) ) AS bstkd
            FROM vbak AS t1
           INNER JOIN vbkd AS t2
              ON t1~vbeln = t2~vbeln
           INNER JOIN vbkd AS t3
              ON t3~vbeln = t1~vbeln
            "-->BEGIN OF CHANGE BY CCUS_EXT DS2K915319 2026-01-15
*           WHERE t1~zzfluentid4exc = @im_vbdkr-bstkd
            WHERE t1~zz1_fluentid4exc_sdh = @im_vbdkr-bstkd
            "<--END OF CHANGE BY CCUS_EXT DS2K915319 2026-01-15
           INTO @lv_input.

          IF sy-subrc = 0.
            " Do nothing
          ENDIF.
        ENDIF.
*End of DS2K914992 - INC1457607by RSAG_EXT on 06.11.2025

        SELECT belnr,
*- Begin of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 -*
          bukrs,                         "#EC CI_NOORDER "#EC CI_NOFIELD
*- End of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 ---*
          gjahr         "+JJAM_EXT DS2K919458 06/08/2026
          FROM bkpf
          INTO @ls_bkpf "@(lv_belnr) "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
          UP TO 1 ROWS
       WHERE bktxt EQ @lv_input
         AND blart IN @lr_blart "@lc_ed "+JJAM_EXT DS2K917991 2026-04-27
*         AND gjahr EQ @sy-datum(4) "-- JJAM_EXT DS2K917991 21.04.2026 "BEGIN OF: CHANGED BY: JABO_EXT DPO-11946 DS2K909253 3000001093 06.01.2025
        "BEGIN OF: CHANGED BY JABO_EXT DPO-11023 01.08.2025 DS2K909307 3000001106
         AND xref1_hd EQ @space
         AND xref2_hd EQ @space
         AND awtyp    EQ @lc_vbrk.
        ENDSELECT.
*- Begin of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
        IF im_bsart EQ lc_bsart_crme."+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
          SELECT knumv, bukrs, belnr
            FROM vbrk
            INTO @DATA(ls_vbrk)
            UP TO 1 ROWS
            WHERE vbeln = @im_vbdkr-vbeln.
          ENDSELECT.
          IF ls_vbrk IS NOT INITIAL.
            SELECT SUM( kwert ) AS sum_kwert
            FROM prcd_elements
            INTO @DATA(lv_kwert)
            WHERE knumv = @ls_vbrk-knumv
              AND kschl = @lc_yrp1."+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
            IF sy-subrc EQ 0.
              ls_pymnt-dmbtr = lv_kwert.
            ENDIF.
          ENDIF.
        ENDIF.
*- End of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
      ENDIF.
*- End of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 ---*
      IF sy-subrc NE 0.
        CLEAR ls_bkpf. "lv_belnr. "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
*- Begin of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
        CLEAR ls_vbrk.
*- End of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
      ELSE.
        IF ls_bkpf-gjahr IS NOT INITIAL.
          CLEAR lr_fiscal[].
          lr_fiscal = VALUE #( ( sign   = if_fsbp_const_range=>sign_include
                                 option = if_fsbp_const_range=>option_equal
                                 low    = ls_bkpf-gjahr ) ).
        ENDIF.
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
      ENDIF.
      "BEGIN OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
*  "-->BEGIN OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
    ENDIF.
    IF input1 IS NOT INITIAL.
**    ELSEIF input1 IS NOT INITIAL.
*  "<--END OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
      "END OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
      "Credit Note
      "Separate values of XREF1 and XREF2
      SPLIT lv_input1 AT lc_dash INTO DATA(lv_xref1) DATA(lv_xref2).
*- Begin of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 -*
      IF price_code EQ lc_code_a.
*- End of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 ---*

        "Retrieve BELNR
        SELECT belnr,
*- Begin of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 -*
          bukrs,                         "#EC CI_NOORDER "#EC CI_NOFIELD
          gjahr         "+JJAM_EXT 25/05/2026 DS2K919108 3000002816
*- End of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 ---*
          FROM bkpf
          INTO @ls_bkpf "@(lv_belnr) "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511            UP TO 1 ROWS
         WHERE xref1_hd EQ @lv_xref1
           AND xref2_hd EQ @lv_xref2
           AND blart    EQ @lc_ec
*           AND gjahr    EQ @sy-datum(4) "-- JJAM_EXT DS2K917991 21.04.2026 "BEGIN OF: INSERT BY: JABO_EXT DPO-11946 DS2K909253 3000001093 06.01.2025
           AND awtyp    NE @lc_vbrk.
        ENDSELECT.
*- Begin of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 -*
      ELSEIF price_code EQ lc_code_b.
*  "-->BEGIN OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
**        SELECT belnr                    "#EC CI_NOORDER "#EC CI_NOFIELD
**           FROM bkpf
**           INTO @lv_belnr
**             UP TO 1 ROWS
**          WHERE xref1_hd EQ @lv_xref1
**            AND xref2_hd EQ @lv_xref2
**            AND blart    EQ @lc_ed
**            AND gjahr    EQ @sy-datum(4) "BEGIN OF: INSERT BY: JABO_EXT DPO-11946 DS2K909253 3000001093 06.01.2025
**            AND awtyp    EQ @lc_vbrk.
**        ENDSELECT.
        SELECT belnr,
*- Begin of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 -*
          bukrs,                         "#EC CI_NOORDER "#EC CI_NOFIELD
          gjahr          "+JJAM_EXT 25/05/2026 DS2K919108 3000002816
*- End of Insert AMAT_EXT DS2K913994 2025-09-19 DPO-17511 ---*
          FROM bkpf
          INTO @ls_bkpf "@(lv_belnr) Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
           UP TO 1 ROWS
        WHERE bktxt EQ @lv_input
          AND blart IN @lr_blart  "@lc_ed "+JJAM_EXT DS2K917991 2026-04-27
*          AND gjahr EQ @sy-datum(4)  "-- JJAM_EXT DS2K917991 21.04.2026
          AND xref1_hd EQ @space
          AND xref2_hd EQ @space
          AND awtyp    EQ @lc_vbrk.
        ENDSELECT.
*  "<--END OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
*- Begin of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
        IF im_bsart EQ lc_bsart_crme."+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
          SELECT knumv, bukrs, belnr
            FROM vbrk
            INTO @ls_vbrk
            UP TO 1 ROWS
            WHERE vbeln = @im_vbdkr-vbeln.
          ENDSELECT.
          IF ls_vbrk IS NOT INITIAL.
            SELECT SUM( kwert ) AS sum_kwert
            FROM prcd_elements
            INTO @lv_kwert
            WHERE knumv = @ls_vbrk-knumv
              AND kschl = @lc_yrp1."+MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
            IF sy-subrc EQ 0.
              ls_pymnt-dmbtr = lv_kwert.
            ENDIF.
          ENDIF.
        ENDIF.
*- End of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
      ENDIF.
*- End of Insert AMAT_EXT DS2K912527 2025-08-12 DPO-14900 ---*
      IF sy-subrc NE 0.
        CLEAR ls_bkpf. "lv_belnr. "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
*- Begin of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
        CLEAR ls_vbrk.
*- End of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
      ELSE.
        IF ls_bkpf-gjahr IS NOT INITIAL.
          CLEAR lr_fiscal[].
          lr_fiscal = VALUE #( ( sign   = if_fsbp_const_range=>sign_include
                                 option = if_fsbp_const_range=>option_equal
                                 low    = ls_bkpf-gjahr ) ).
        ENDIF.
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
      ENDIF.
    ENDIF.
* Begin of insert RDEL_EXT DS2K916386 2026-03-10
    "Deposit ID
    IF input_depid IS NOT INITIAL.
      SELECT bkpf~belnr
* BEGIN OF CHANGE JJAM_EXT DS2K919458 06/08/2026
             bkpf~bukrs
             bkpf~gjahr
* END OF CHANGE JJAM_EXT DS2K919458 06/08/2026
        UP TO 1 ROWS
        INTO ls_bkpf
        FROM vbrk
        INNER JOIN bkpf
        ON bkpf~awkey = vbrk~vbeln
        WHERE vbrk~fkart IN lr_fkart_depo "lc_zped "+JJAM_EXT DS2K917991 2026-04-27
          AND vbrk~zz1_zzfldepid_bdh = input_depid
        ORDER BY vbrk~vbeln bkpf~belnr bkpf~bukrs.
      ENDSELECT.
      IF sy-subrc = 0.
        CLEAR: ls_vbrk, ls_bkpf-bukrs.
* BEGIN OF CHANGE JJAM_EXT DS2K919458 06/08/2026
        IF ls_bkpf-gjahr IS NOT INITIAL.
          CLEAR lr_fiscal[].
          lr_fiscal = VALUE #( ( sign   = if_fsbp_const_range=>sign_include
                                 option = if_fsbp_const_range=>option_equal
                                 low    = ls_bkpf-gjahr ) ).
        ENDIF.
* END OF CHANGE JJAM_EXT DS2K919458 06/08/2026
      ENDIF.
    ENDIF.
* End of insert RDEL_EXT DS2K916386 2026-03-10
    "BEGIN OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
*- Begin of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 -*
    lv_bukrs = COND #(
                        WHEN ls_bkpf-bukrs IS NOT INITIAL THEN ls_bkpf-bukrs
                        WHEN ls_vbrk-bukrs IS NOT INITIAL THEN ls_vbrk-bukrs
                        ELSE ''
                      ).

    lv_belnr = COND #(
                        WHEN ls_bkpf-belnr IS NOT INITIAL THEN ls_bkpf-belnr
                        WHEN ls_vbrk-belnr IS NOT INITIAL THEN ls_vbrk-belnr
                        ELSE ''
                      ).

    IF lv_bukrs IS INITIAL.
      lv_bukrs =  im_vbdkr-bukrs.
    ENDIF.

    IF lv_bukrs IS NOT INITIAL.  "+CCUS_EXT DS2K914224 DPO-17680 01/10/2025
*    "--> BEGIN OF ADDITION BY CCUS_EXT DS2K914453 2025-10-07
      IF exch IS INITIAL.
        REPLACE 'XXXX' WITH lv_bukrs INTO lv_so10.
* Begin of insert RDEL_EXT DS2K916386 2026-03-10
        IF fkart IN lr_fkart_zeco AND               "EQ lc_zeco +JJAM_EXT DS2K917991 2026-04-27
           input_depid IS NOT INITIAL.
          REPLACE 'XXXX' WITH lv_bukrs INTO lv_so10_depu.
          lv_so10 = lv_so10_depu.
          CLEAR lv_belnr.
        ENDIF.
* End of insert RDEL_EXT DS2K916386 2026-03-10
      ELSE.
        IF fkart IN lr_fkart_exch.
          REPLACE 'XXXX' WITH lv_bukrs INTO lv_so10_exch.
          lv_so10 = lv_so10_exch.
        ENDIF.
      ENDIF.
*    "<-- END OF ADDITION BY CCUS_EXT DS2K914453 2025-10-07
*- End of Insert AMAT_EXT DS2K914165 2025-09-30 DPO-17680 ---*
      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          id                      = lc_id
          language                = lc_lang
          name                    = lv_so10 "lc_name "Change AMAT_EXT DS2K914165 2025-09-30 DPO-17680
          object                  = lc_obj
        TABLES
          lines                   = lt_tab
        EXCEPTIONS
          id                      = 1
          language                = 2
          name                    = 3
          not_found               = 4
          object                  = 5
          reference_check         = 6
          wrong_access_to_archive = 7
          OTHERS                  = 8.
      IF sy-subrc NE 0.
        FREE lt_tab.
      ENDIF.
    ENDIF.  "+CCUS_EXT DS2K914224 DPO-17680 01/10/2025
    "END OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
    IF lv_belnr IS NOT INITIAL.
      "Retrieve DMBTR - Total Amount by Payment Method
      SELECT belnr, "CCUS_EXT DS2K909318 DPO-11959
             dmbtr,                                     "#EC CI_NOORDER
             hkont,
             sgtxt,                 "BEGIN OF: INSERT BY: JABO_EXT DPO-11023 DS2K909401 3000001123 13.01.2025
*-->-- BEGIN OF CHANGE BY CCUS_EXT DS2K909318 DPO-11959
           zuonr,
           xref3,
           h_budat
*--<-- END OF CHANGE BY CCUS_EXT DS2K909318 DPO-11959
        FROM bseg
*  "-->BEGIN OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
        INTO TABLE @DATA(lt_bseg)
*        INTO @DATA(ls_bseg)
*          UP TO 1 ROWS
*  "<--END OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
       WHERE belnr EQ @lv_belnr
*         AND gjahr EQ @sy-datum(4) "-- JJAM_EXT DS2K917991 21.04.2026 "BEGIN OF: INSERT BY: JABO_EXT DPO-11946 DS2K909253 3000001093 06.01.2025
         AND gjahr IN @lr_fiscal    "++ JJAM_EXT 25/05/2026 DS2K919108 3000002816
         AND koart EQ @lc_s
         AND bukrs EQ @lv_bukrs. "IN @lt_bukrs. "Change AMAT_EXT DS2K913994 2025-09-19 DPO-17511
*      ENDSELECT.  "-CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
      IF sy-subrc EQ 0.
        " BEGIN OF: CHANGED BY: JABO_EXT DS2K909138 3000001077 12.20.2024
*  "-->BEGIN OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
        LOOP AT lt_bseg INTO DATA(ls_bseg).
          DATA(ls_hkont_tvarv) = VALUE #( lt_hkont[ low = ls_bseg-hkont ] OPTIONAL ).
          IF ls_hkont_tvarv IS NOT INITIAL.
            EXIT.
          ENDIF.
        ENDLOOP.
*        IF ls_bseg-hkont IN lt_hkont.
        IF ls_bseg IS NOT INITIAL.
*  "<--END OF CHANGED BY CCUS_EXT DS2K912527S 3000001679 R6 - I_409b 14.08.2025
*          ls_pymnt =  CORRESPONDING #( ls_bseg ). "CCUS_EXT DS2K909318 DPO-11959 -- DS2K909439
          "BGN OF: CHANGED BY: MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
*          ls_pymnt-dmbtr = ls_bseg-dmbtr.
          "INVO
          IF im_bsart NE lc_bsart_crme " price_code EQ lc_code_a. "+CCUS_EXT 10/04/2025
            "HK Regular Return ZECR/ HK - Lost Parcel Return
            OR ( im_bsart EQ lc_bsart_crme AND price_code EQ lc_code_a ). "+CCUS_EXT 10/06/2025
            ls_pymnt-dmbtr = ls_bseg-dmbtr.
          ENDIF.
          "END OF: CHANGED BY: MCUE_EXT DPO-17680 02.10.2025 DS2K914165 3000001972
          " END OF: CHANGED BY: JABO_EXT DS2K909138 3000001077 12.20.2024
          " BEGIN OF: CHANGED BY: JABO_EXT DPO-11023 DS2K909401 3000001123 13.01.2025
          ls_pymnt-sgtxt = ls_bseg-sgtxt.
          output = ls_pymnt.
          " END OF: CHANGED BY: JABO_EXT DPO-11023 DS2K909401 3000001123 13.01.2025
        ELSE.
          "BEGIN OF: CHANGED BY: JABO_EXT DPO-12066 23.01.2025 DS2K909652 3000001171
          "Check if the billing document is an exchange
          IF exch EQ abap_true
          OR ( fkart IS NOT INITIAL
         AND fkart IN lr_fkart_exch ) ."EQ lc_zexr ). "+CCUS_EXT DS2K914453 2025-10-07
            ls_pymnt-sgtxt = VALUE #( lt_tab[ 1 ]-tdline OPTIONAL ).
            ls_pymnt-dmbtr = CONV dmbtr( netwr ).
            output = ls_pymnt.
          ELSE.
            output = ls_pymnt.
          ENDIF.
          "END OF: CHANGED BY: JABO_EXT DPO-12066 23.01.2025 DS2K909652 3000001171
        ENDIF.
      ELSE.
        output = ls_pymnt.
      ENDIF.
      "BEGIN OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
    ELSEIF exch EQ abap_true
        OR ( fkart IS NOT INITIAL
       AND fkart IN lr_fkart_exch ) ."EQ lc_zexr ). "+CCUS_EXT DS2K914453 2025-10-07
      "END OF: CHANGED BY: JABO_EXT DPO-12066 24.01.2025 DS2K909600 3000001159
      ls_pymnt-sgtxt = VALUE #( lt_tab[ 1 ]-tdline OPTIONAL ).
      ls_pymnt-dmbtr = CONV dmbtr( netwr ).
      output = ls_pymnt.
    ELSE.
      output = ls_pymnt.
    ENDIF.
  ELSE.
    output = ls_pymnt.
  ENDIF.
* Begin of insert RDEL_EXT 30/04/26 DS2K918241 3000002712
  IF fkart IN lr_fkart_zeco AND input_depid IS NOT INITIAL.
* Begin of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
* Print the subsequent document number instead of the Deposit ID
*    ls_pymnt-sgtxt = |{ VALUE #( lt_tab[ 1 ]-tdline OPTIONAL ) } { input_depid }|.
    SELECT vbelv                      "#EC CI_NOFIELD
      FROM vbfa
      INTO @DATA(lv_prec_doc)
      UP TO 1 ROWS
      WHERE vbeln   = @im_vbdkr-vbeln
        AND vbtyp_v = @lc_c.          "Order Type
    ENDSELECT.
    IF sy-subrc = 0 AND lv_prec_doc IS NOT INITIAL.
      SELECT vbeln
        FROM vbfa
        INTO @DATA(lv_subq_doc)
        UP TO 1 ROWS
        WHERE vbelv   = @lv_prec_doc
          AND vbtyp_n = @lc_m         "Invoice Doc Cat.
          AND fktyp   = @lc_a.        "Order-Related Billing Document
      ENDSELECT.
      IF sy-subrc = 0 AND lv_subq_doc IS NOT INITIAL.
        ls_pymnt-sgtxt = |{ VALUE #( lt_tab[ 1 ]-tdline OPTIONAL ) } { lv_subq_doc ALPHA = OUT }|.
      ENDIF.
    ENDIF.
* End of Insert JJAM_EXT 25/05/2026 DS2K919108 3000002816
    output = ls_pymnt.
  ENDIF.
* End of insert RDEL_EXT 30/04/26 DS2K918241 3000002712
  "-->BEGIN OF ADDITION BY CCUS_EXT DS2K914224 DPO-17680 01/10/2025
  IF ls_pymnt-sgtxt IS INITIAL.
    ls_pymnt-sgtxt = VALUE #( lt_tab[ 1 ]-tdline OPTIONAL ).
    output = ls_pymnt.
  ENDIF.
  "<--END OF ADDITION BY CCUS_EXT DS2K914224 DPO-17680 01/10/2025
  ch_bseg = CORRESPONDING #( ls_bseg ). "+CCUS_EXT DS2K909318 DPO-11959
  CLEAR: lv_xref1, lv_xref2, ls_pymnt, lv_belnr.
  FREE: lt_tvarvc, lt_hkont, lt_bukrs.
ENDFUNCTION.
