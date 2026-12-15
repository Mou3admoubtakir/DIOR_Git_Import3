*&---------------------------------------------------------------------*
*& Include          ZFI_IDOC_DEPOSIT_POST_C01
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
* Program Description: Deposit Redemption
* Developer:           JABO_EXT
* Creation Date:       2025-06-11
* RICEFW/Ref:          E_260
* Charm:               3000001528
* TR:                  DS2K911603
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:       3000001528
* TR:          DS2K913045
* Developer:   AMAT_EXT
* Date:        2025-08-06
* Description: Deposit redemption - Business place field required
*----------------------------------------------------------------------*
* Charm:       3000001528
* TR:          DS2K913330
* Developer:   CCUS_EXT
* Date:        2025-08-13
* Description: Fixed the syntax for BUsiness Place
*----------------------------------------------------------------------*
* Charm:       3000001528
* TR:           DS2K913800
* Developer:   CCUS_EXT
* Date:        2025-09-12
* Description: DPO-17526 / E_260_Deposit redemption FX
*----------------------------------------------------------------------*
* Charm:       3000002358
* TR:          DS2K915528
* Developer:   RDEL_EXT
* Date:        2026-02-04
* Description: DPO-19172 / E_260_Deposit redemption FX
*----------------------------------------------------------------------*
* Charm:       3000002672
* TR:          DS2K917955
* Developer:   RDEL_EXT
* Date:        2026-04-22
* Description: E_260 update E1BPACCR01 amount under E1BPACGL01
*----------------------------------------------------------------------*
* Charm:       3000002845
* TR:          DS2K919249
* Developer:   CCUS_EXT
* Date:        2026-05-29
* Description: [R7.2][FIN][WB][CRD][DPO-22454]E_260 ZDEP
*----------------------------------------------------------------------*
* Charm:       3000002973
* TR:          DS2K920091
* Developer:   CCUS_EXT
* Date:        2026-07-03
* Description: [R7.3][FIN][CU][E_260] Deposit Redemp - INC1629925
*----------------------------------------------------------------------*
CLASS lcl_deposit_post DEFINITION FINAL.
  PUBLIC SECTION.
    CONSTANTS: lc_e1bpache01 TYPE edidd-segnam         VALUE 'E1BPACHE01',
               lc_e1bpacpa00 TYPE edidd-segnam         VALUE 'E1BPACPA00',
               lc_e1bpacar01 TYPE edidd-segnam         VALUE 'E1BPACAR01',
               lc_e1bpacgl01 TYPE edidd-segnam         VALUE 'E1BPACGL01',
               lc_e1bpactx01 TYPE edidd-segnam         VALUE 'E1BPACTX01',
               lc_e1bpaccr01 TYPE edidd-segnam         VALUE 'E1BPACCR01',
               lc_fkart      TYPE rvari_vnam           VALUE 'ZFI_E260_FKART',
               lc_kappl      TYPE rvari_vnam           VALUE 'ZFI_E260_KAPPL',
               lc_kschl      TYPE rvari_vnam           VALUE 'ZFI_E260_KSCHL',
               lc_ktopl      TYPE rvari_vnam           VALUE 'ZFI_E260_KTOPL',
               lc_ktosl      TYPE rvari_vnam           VALUE 'ZFI_E260_KTOSL',
               lc_vkorg      TYPE rvari_vnam           VALUE 'ZFI_E260_VKORG',
               lc_proc       TYPE rvari_vnam           VALUE 'ZFI_E260_PROC',
               lc_prtnr      TYPE rvari_vnam           VALUE 'ZFI_E260_PARTNER',
               lc_port       TYPE rvari_vnam           VALUE 'ZFI_E260_PORT',
               lc_hkont      TYPE rvari_vnam           VALUE 'ZFI_E260_HKONT', "+DS2K919249       CCUS_EXT     3000002845 05/29/2026
*- Begin of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 -----------------------------*
               lc_busplace   TYPE rvari_vnam VALUE 'ZFI_E260_BUSPLACE',
*- End of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 -------------------------------*
* Begin of insert RDEL_EXT DS2K915528 2026-02-04
               lc_pstyv      TYPE rvari_vnam           VALUE 'ZFI_E260_PSTYV',
               lc_blart      TYPE rvari_vnam           VALUE 'ZFI_E260_BLART',
               lc_doctype    TYPE rvari_vnam           VALUE 'ZFI_E260_DOCTYPE',
* End of insert RDEL_EXT DS2K915528 2026-02-04
               lc_sign       TYPE sign                 VALUE 'I',
               lc_option     TYPE option               VALUE 'EQ',
               lc_parvw_zo   TYPE parvw                VALUE 'ZO',
               lc_shkzg_h    TYPE shkzg                VALUE 'H',   "+RDEL_EXT DS2K915528 2026-02-04
               lc_objtyp     TYPE e1bpache09-obj_type  VALUE 'BKPFF',
               lc_usnam      TYPE e1bpache01           VALUE 'SAP_JOB_DO',
               lc_idoctp     TYPE edidc-idoctp         VALUE 'ACC_BILLING02',
               lc_mestyp     TYPE edidc-mestyp         VALUE 'ACC_BILLING',
               lc_sndprt     TYPE edidc-sndprt         VALUE 'LS',
               lc_direct     TYPE edidc-direct         VALUE '2',
               lc_outmod     TYPE edidc-outmod         VALUE '2',
               lc_msgcls_zfi TYPE syst-msgid           VALUE 'ZFI',
               lc_msgno_000  TYPE syst-msgno           VALUE '000',
               lc_msgno_060  TYPE syst-msgno           VALUE '060',
               lc_msgno_062  TYPE syst-msgno           VALUE '062',
               lc_msgty_s    TYPE syst-msgty           VALUE 'S',
               lc_msgty_w    TYPE syst-msgty           VALUE 'W',
               lc_msgty_e    TYPE syst-msgty           VALUE 'E'.

    DATA: lt_varname    TYPE RANGE OF rvari_vnam,
          lt_vkorg      TYPE RANGE OF vkorg,
          lt_pstyv      TYPE RANGE OF pstyv,  "+RDEL_EXT DS2K915528 2026-02-04
          lt_blart      TYPE RANGE OF blart,  "+RDEL_EXT DS2K915528 2026-02-04
          lt_hkont      TYPE RANGE OF hkont,  "+RDEL_EXT DS2K915528 2026-02-04
          lt_edidd      TYPE TABLE OF edidd,
          lt_glaccs     TYPE TABLE OF edidd,
          lt_tax01      TYPE TABLE OF edidd,
          lt_curr       TYPE TABLE OF edidd,
          ls_edidd      TYPE edidd,
          ls_edidc      TYPE edidc,
          ls_e1bpache01 TYPE e1bpache01,
          ls_e1bpacpa00 TYPE e1bpacpa00,
          ls_e1bpacar01 TYPE e1bpacar01,
          ls_e1bpacgl01 TYPE e1bpacgl01,
          ls_e1bpactx01 TYPE e1bpactx01,
          ls_e1bpaccr01 TYPE e1bpaccr01,
          lv_itemno(10) TYPE n,
          l_idocnum     TYPE edidc-docnum.


    METHODS:
      deposit_redemption
        IMPORTING
          i_nast TYPE nast.

ENDCLASS.

CLASS lcl_deposit_post IMPLEMENTATION.
  METHOD deposit_redemption.
    TRY.
        "Consolidate values of TVARVC-NAME to range table
        lt_varname = VALUE #( sign = lc_sign option = lc_option ( low = lc_fkart  )
                                                                ( low = lc_kappl  )
                                                                ( low = lc_kschl  )
                                                                ( low = lc_ktopl  )
                                                                ( low = lc_ktosl  )
                                                                ( low = lc_vkorg  )
                                                                ( low = lc_proc   )
                                                                ( low = lc_prtnr  )
                                                                ( low = lc_port   )
*- Begin of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 -----------------------------*
                                                                ( low = lc_busplace )
*- End of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 -------------------------------*
* Begin of insert RDEL_EXT DS2K915528 2026-02-04
                                                                ( low = lc_pstyv )
                                                                ( low = lc_blart )
                                                                ( low = lc_doctype )
* End of insert RDEL_EXT DS2K915528 2026-02-04
                                                                ( low = lc_hkont )   "+DS2K919249       CCUS_EXT     3000002845 05/29/2026
                                                                ).
        "Retrieve TVARVC values
        SELECT name,
               low,
               high
          FROM tvarvc
          INTO TABLE @DATA(lt_depo)
         WHERE name IN @lt_varname.

        IF sy-subrc EQ 0.
          "Retrieve Sales Organization
          lt_vkorg = VALUE #( FOR ls_depo IN lt_depo WHERE ( name = lc_vkorg )
                            ( sign   = lc_sign
                              option = lc_option
                              low    = ls_depo-low ) ).

          "Retrieve Item Category
          lt_pstyv = VALUE #( FOR ls_depo IN lt_depo WHERE ( name = lc_pstyv )  "+RDEL_EXT DS2K915528 2026-02-04
                            ( sign   = lc_sign
                              option = lc_option
                              low    = ls_depo-low ) ).

          "Retrieve Document Type
          lt_blart = VALUE #( FOR ls_depo IN lt_depo WHERE ( name = lc_blart )  "+RDEL_EXT DS2K915528 2026-02-04
                            ( sign   = lc_sign
                              option = lc_option
                              low    = ls_depo-low ) ).

*         --> BEGIN OF ADDITION BY   CCUS_EXT DS2K919249 3000002845 05/29/2026
          lt_hkont = VALUE #( FOR ls_depo IN lt_depo WHERE ( name =  lc_hkont )
                                                           ( sign = if_fsbp_const_range=>sign_include
                                                            option = if_fsbp_const_range=>option_equal
                                                            low =  |{ ls_depo-low ALPHA = IN }| )
                                                           ).
*         <-- END OF ADDITION BY   CCUS_EXT DS2K919249 3000002845 05/29/2026
        ENDIF.

        DATA(lv_billdoc) = i_nast-objky(10).
*        DATA(lv_fkart)   = VALUE #( lt_depo[ name = lc_fkart ]-low OPTIONAL ). "-RDEL_EXT DS2K915528 2026-02-04

        "Retrieve VBRK relevant fields
        SELECT SINGLE vbeln,
                      vkorg,
                      kalsm,
                      fkdat,
                      belnr,
                      bukrs,
                      kunrg,
                      xblnr,
                      netwr,   "INSERT AMAT_EXT DS2K913800 2025-09-11 DPO-17526
                      mwsbk,   "+RDEL_EXT DS2K915528 2026-02-04
                      grwcu,   "+RDEL_EXT DS2K915528 2026-02-04
                      zterm,   "+RDEL_EXT DS2K915528 2026-02-04
                      zz1_zzfldepid_bdh,   "+RDEL_EXT DS2K915528 2026-02-04
                      landtx    "+RDEL_EXT DS2K917955 2026-04-22
                 FROM vbrk
                 INTO @DATA(ls_vbrk)
                WHERE vbeln EQ @lv_billdoc.
        IF sy-subrc EQ 0.
          SELECT aubel, prctr   "+RDEL_EXT DS2K915528 2026-02-04
            FROM vbrp
            INTO @DATA(ls_vbrp)
              UP TO 1 ROWS
            WHERE vbeln EQ @lv_billdoc
            ORDER BY PRIMARY KEY.
          ENDSELECT.
          IF sy-subrc EQ 0.

            SELECT bstkd_e
              FROM vbkd
              INTO @DATA(lv_bstkd_e)
                UP TO 1 ROWS
             WHERE vbeln EQ @ls_vbrp-aubel
              ORDER BY PRIMARY KEY.
            ENDSELECT.
            IF sy-subrc NE 0.
              CLEAR lv_bstkd_e.
            ENDIF.
          ENDIF.

*++RDEL_EXT DS2K915528 2026-02-04
          "Retrieve Billing Doc items for amounts
          SELECT vbeln, posnr, netwr, mwsbp   "(+)RDEL_EXT DS2K917955 2026-04-22
            FROM vbrp
            INTO TABLE @DATA(lt_vbrp)
            WHERE vbeln EQ @lv_billdoc
              AND netwr NE 0
            ORDER BY PRIMARY KEY.
*++RDEL_EXT DS2K915528 2026-02-04

*--RDEL_EXT DS2K915528 2026-02-04
*          "Retrieve Document Type
*          SELECT SINGLE blart
*                   FROM tvfk
*                   INTO @DATA(lv_blart)
*                  WHERE fkart EQ @lv_fkart.
*          IF sy-subrc NE 0.
*            CLEAR lv_blart.
*          ENDIF.
*--RDEL_EXT DS2K915528 2026-02-04

          "Retrieve customer name and city
          SELECT adrnr
            FROM vbpa
            INTO @DATA(lv_adrnr)
              UP TO 1 ROWS
           WHERE vbeln EQ @lv_billdoc
             AND parvw EQ @lc_parvw_zo
            ORDER BY PRIMARY KEY.
          ENDSELECT.
          IF sy-subrc EQ 0.
            SELECT name1,
                   city1
              FROM adrc
              INTO @DATA(ls_adrc)
                UP TO 1 ROWS
             WHERE addrnumber EQ @lv_adrnr
              ORDER BY PRIMARY KEY.
            ENDSELECT.
            IF sy-subrc NE 0.
              CLEAR ls_adrc.
            ENDIF.
          ENDIF.
        ENDIF.

* Begin of change RDEL_EXT DS2K915528 2026-02-04
        "Pricing Procedure Check - allow for multiple entries maintained
        IF line_exists( lt_depo[ name = lc_proc
                                 low = ls_vbrk-kalsm ] ).
          DATA(lv_bktxt) = |{ ls_vbrk-xblnr }-{ lv_bstkd_e }|.

          "Item Category Check
          SELECT @abap_true UP TO 1 ROWS
            FROM vbrp
            INTO @DATA(lv_exists)
            WHERE vbeln EQ @lv_billdoc
              AND pstyv IN @lt_pstyv
            ORDER BY PRIMARY KEY.
          ENDSELECT.

          IF lv_exists = abap_true. "Pre sales flow
            "Deposit Creation Check
            "Assignment Number - first 18 characters of VBRK-ZZ1_ZZFLDEPID_BDH
            DATA(lv_zuonr) = COND #( WHEN strlen( ls_vbrk-zz1_zzfldepid_bdh ) > 18 ##CONDITIONAL_CONSTR_OK
                                       THEN ls_vbrk-zz1_zzfldepid_bdh(18)
                                     ELSE ls_vbrk-zz1_zzfldepid_bdh ).
            "Reference - remaining characters of VBRK-ZZ1_ZZFLDEPID_BDH
            DATA(lv_xref3) = COND #( WHEN strlen( ls_vbrk-zz1_zzfldepid_bdh ) > 18
                                       THEN ls_vbrk-zz1_zzfldepid_bdh+18
                                     ELSE space ).

            "Get FI document that match Assignment Number and Reference
            SELECT bkpf~bukrs,
                   bkpf~belnr,
                   bkpf~gjahr,
                   budat,
                   bktxt,
                   waers,
                   xblnr,
                   bkpf~awkey      "+RDEL_EXT DS2K917955 2026-04-22
              FROM bkpf
              INNER JOIN bseg
                ON bkpf~bukrs = bseg~bukrs
               AND bkpf~belnr = bseg~belnr
               AND bkpf~gjahr = bseg~gjahr
              INTO @DATA(ls_bkpf)
                UP TO 1 ROWS
              WHERE zuonr EQ @lv_zuonr
                AND xref3 EQ @lv_xref3
                AND blart IN @lt_blart
                AND bkpf~bukrs EQ @ls_vbrk-bukrs
              ORDER BY bkpf~bukrs, bkpf~belnr, bkpf~gjahr.
            ENDSELECT.

          ELSE. "Pay on delivery + cross border flow (existing logic)
            "Deposit Creation Check
            SELECT bukrs
                   belnr
                   gjahr
                   budat
                   bktxt
                   waers
                   xblnr
                   bkpf~awkey      "+RDEL_EXT DS2K917955 2026-04-22
              FROM bkpf
              INTO ls_bkpf
                UP TO 1 ROWS
              WHERE bktxt EQ lv_bktxt
                AND blart IN lt_blart
                AND bukrs EQ ls_vbrk-bukrs
              ORDER BY PRIMARY KEY.
            ENDSELECT.
          ENDIF.

          IF  sy-subrc NE 0.
            "Set NAST_PROTOCOL_UPDATE if Original FI posting is not found
            syst-msgid = lc_msgcls_zfi. "Set value of Message Class
            syst-msgno = lc_msgno_060.  "Set value of Message Number
            syst-msgty = lc_msgty_w.    "Set value of Message Type
            CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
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
            g_retcode = 1.
            EXIT.
          ENDIF.
        ELSE.
          "Set NAST_PROTOCOL_UPDATE if Pricing Procedure does not match
          syst-msgid = lc_msgcls_zfi. "Set value of Message Class
          syst-msgno = lc_msgno_060.  "Set value of Message Number
          syst-msgty = lc_msgty_w.    "Set value of Message Type
          syst-msgv1 = REDUCE #( INIT lv_str1 TYPE rvari_val_255
                                 FOR lv_proc IN lt_depo
                                 WHERE ( name = lc_proc )
                                 NEXT lv_str1 = COND #( WHEN lv_str1 IS INITIAL
                                                          THEN lv_proc-low
                                                        ELSE |{ lv_str1 } { lv_proc-low }| ) ).
          "Set value of msg_v1
          CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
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
          g_retcode = 1.
          EXIT.
        ENDIF.
* End of change RDEL_EXT DS2K915528 2026-02-04

        "Read values from TVARVC
        DATA(lv_ktopl) = VALUE #( lt_depo[ name = lc_ktopl ]-low OPTIONAL ).
        DATA(lv_ktosl) = VALUE #( lt_depo[ name = lc_ktosl ]-low OPTIONAL ).
        DATA(lv_kappl) = VALUE #( lt_depo[ name = lc_kappl ]-low OPTIONAL ).
        DATA(lv_kschl) = VALUE #( lt_depo[ name = lc_kschl ]-low OPTIONAL ).
        DATA(lv_vkorg) = VALUE #( lt_depo[ name = lc_vkorg ]-low OPTIONAL ).

        "Retrieve BSEG values
        SELECT bukrs,                                   "#EC CI_NOORDER
               belnr,
               gjahr,
               buzid, "+CCUS_EXT DS2K920091 2026-07-03
               bschl,
               mwskz,
               wrbtr,
               hkont,
               prctr,
               pprct,
               shkzg,
               zuonr  "+DS2K919249       CCUS_EXT     3000002845 05/29/2026
          FROM bseg
          INTO TABLE @DATA(lt_bseg)
         WHERE bukrs EQ @ls_bkpf-bukrs
           AND belnr EQ @ls_bkpf-belnr
           AND gjahr EQ @ls_bkpf-gjahr.
        IF sy-subrc EQ 0.

          "Remove duplicates
*      --> BEGIN OF ADDITION BY CCUS_EXT DS2K920091 2026-07-03
          DATA(lt_tbseg) = lt_bseg.
          SORT lt_tbseg BY bukrs belnr gjahr.
          DELETE ADJACENT DUPLICATES FROM lt_tbseg COMPARING bukrs belnr gjahr.

          "Retrieve T030K values
          SELECT ktopl,                                 "#EC CI_NOORDER
                 ktosl,
                 mwskz,
                 konts
            FROM t030k
            INTO TABLE @DATA(lt_t030k)
             FOR ALL ENTRIES IN @lt_tbseg
           WHERE mwskz EQ @lt_tbseg-mwskz
             AND ktopl EQ @lv_ktopl
             AND ktosl EQ @lv_ktosl.
          IF sy-subrc NE 0.
            CLEAR lt_t030k.
          ENDIF.
        ENDIF.

        "Retrieve C005 values
        SELECT kappl,
               kschl,
               ktopl,
               vkorg,
               sakn1
          FROM c005
          INTO TABLE @DATA(lt_c005)
         WHERE kappl EQ @lv_kappl
           AND kschl EQ @lv_kschl
           AND ktopl EQ @lv_ktopl
           AND vkorg IN @lt_vkorg.
        IF sy-subrc NE 0.
          CLEAR lt_c005.
        ENDIF.

*Begin of insert RDEL_EXT DS2K917955 2026-04-22
        "Retrieve A937
        IF ls_bkpf-awkey IS NOT INITIAL.
          SELECT @abap_true UP TO 1 ROWS
            INTO @DATA(lv_a937_exists)
            FROM a937
            INNER JOIN vbrk   "#EC CI_BUFFJOIN
            ON a937~fkart = vbrk~fkart
            WHERE a937~aland = @ls_vbrk-landtx
              AND vbrk~vbeln = @ls_bkpf-awkey.
          ENDSELECT.
        ENDIF.
*ENd of insert RDEL_EXT DS2K917955 2026-04-22

        "-->-- E1BPACHE01 --<--
        ls_e1bpache01-obj_type    = lc_objtyp.
        ls_e1bpache01-username    = lc_usnam.
        ls_e1bpache01-header_txt  = lv_bktxt.       "+RDEL_EXT DS2K915528 2026-02-04
        ls_e1bpache01-comp_code   = ls_bkpf-bukrs.
        ls_e1bpache01-doc_date    = ls_vbrk-fkdat.
        ls_e1bpache01-pstng_date  = ls_vbrk-fkdat.
        ls_e1bpache01-doc_type    = COND #( WHEN line_exists( lt_depo[ name = lc_doctype  "+RDEL_EXT DS2K915528 2026-02-04
                                                                       low = ls_vbrk-zterm ] )
                                              THEN VALUE #( lt_depo[ name = lc_doctype
                                                                     low = ls_vbrk-zterm ]-high OPTIONAL )
                                            ELSE VALUE #( lt_depo[ name = lc_doctype
                                                                   low = space ]-high OPTIONAL ) ).
        ls_e1bpache01-ref_doc_no  = ls_vbrk-xblnr.  "+RDEL_EXT DS2K915528 2026-02-04

        "Append segment E1BPACHE01 to EDIDD table
        IF ls_e1bpache01 IS NOT INITIAL.
          ls_edidd-segnam = lc_e1bpache01.
          ls_edidd-sdata = ls_e1bpache01.
          APPEND ls_edidd TO lt_edidd.
          CLEAR: ls_edidd,
                 ls_e1bpache01.
        ENDIF.
        "-->-- E1BPACHE01 --<--

        "-->-- E1BPACPA00 --<--
        ls_e1bpacpa00-name = ls_adrc-name1.
        ls_e1bpacpa00-city = ls_adrc-city1.

        IF ls_e1bpacpa00 IS NOT INITIAL.
          ls_edidd-segnam = lc_e1bpacpa00.
          ls_edidd-sdata = ls_e1bpacpa00.
          APPEND ls_edidd TO lt_edidd.
          CLEAR: ls_edidd,
                 ls_e1bpacpa00.
        ENDIF.
        "-->-- E1BPACPA00 --<--

        "Set incrementing value of item_no
        lv_itemno = 0000000001.
        DATA(lv_index) = lv_itemno.

        "-->-- E1BPACAR01 --<--
        "Fill customer item segment E1BPACAR01
        ls_e1bpacar01-itemno_acc = lv_itemno.
        ls_e1bpacar01-customer   = ls_vbrk-kunrg.
*- Begin of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 ------------*
        "Add business place field
        DATA(lv_busplace) = VALUE #( lt_depo[  name = lc_busplace
                                      low = ls_vbrk-bukrs
                                   ]-high OPTIONAL ). "+CCUS_EXT DS2K913330 2025-08-14.               "#EC CI_STDSEQ
        IF lv_busplace IS NOT INITIAL.
          ls_e1bpacar01-businessplace = lv_busplace.
        ENDIF.
*- End of Insert AMAT_EXT DS2K913045 2025-08-06 DPO-16200 --------------*

        "Append segment E1BPACGL01 to temporary GLACCS table
        IF ls_e1bpacar01 IS NOT INITIAL.
          ls_edidd-segnam = lc_e1bpacar01.
          ls_edidd-sdata  = ls_e1bpacar01.
          APPEND ls_edidd TO lt_glaccs.
          CLEAR: ls_edidd,
                 ls_e1bpacar01.
        ENDIF.


        "Fill customer currency segment E1BPACCR01
        ls_e1bpaccr01-itemno_acc = lv_itemno.
        ls_e1bpaccr01-currency   = ls_vbrk-grwcu.
        ls_e1bpaccr01-amt_doccur = condense( CONV wrbtr( |-{ CONV string( ls_vbrk-mwsbk + ls_vbrk-netwr ) }| ) ).
*        ls_e1bpaccr01-amt_base_long = ls_e1bpaccr01-amt_doccur. "-CCUS_EXT DS2K913800  DPO-17526

        "Append segment E1BPACCR01 to temporary CURR table
        IF ls_e1bpaccr01 IS NOT INITIAL.
          ls_edidd-segnam = lc_e1bpaccr01.
          ls_edidd-sdata  = ls_e1bpaccr01.
          APPEND ls_edidd TO lt_curr.
          CLEAR: ls_edidd,
                 ls_e1bpaccr01.
        ENDIF.
        "-->-- E1BPACAR01 --<--

        LOOP AT lt_bseg ASSIGNING FIELD-SYMBOL(<lfs_bseg>).
          lv_itemno = lv_itemno + 1.

* Begin of change RDEL_EXT DS2K915528 2026-02-04
          IF <lfs_bseg>-prctr = ls_vbrp-prctr AND <lfs_bseg>-shkzg = lc_shkzg_h.
            ls_e1bpacgl01-itemno_acc = lv_itemno.
            ls_e1bpacgl01-gl_account = <lfs_bseg>-hkont.
            ls_e1bpacgl01-tax_code   = <lfs_bseg>-mwskz.
            ls_e1bpacgl01-profit_ctr = <lfs_bseg>-prctr.
            ls_e1bpacgl01-part_prctr = <lfs_bseg>-pprct.

*         --> BEGIN OF ADDITION BY   CCUS_EXT DS2K919249 3000002845 05/29/2026
          IF lt_hkont[] IS NOT INITIAL
            AND <lfs_bseg>-hkont IN lt_hkont[].

            ls_e1bpacgl01-alloc_nmbr = <lfs_bseg>-zuonr.  "+DS2K919249       CCUS_EXT     3000002845 05/29/2026

          ENDIF.
*         <-- END OF ADDITION BY   CCUS_EXT DS2K919249 3000002845 05/29/2026

            ls_e1bpaccr01-itemno_acc = lv_itemno.
            ls_e1bpaccr01-currency   = ls_vbrk-grwcu.
            IF lv_index <= lines( lt_vbrp ).
*Begin of change RDEL_EXT DS2K917955 2026-04-22
*              ls_e1bpaccr01-amt_doccur = condense( COND #( WHEN lt_vbrp[ lv_index ]-netwr < 0
*                                                           THEN condense( CONV string( lt_vbrp[ lv_index ]-netwr * -1 ) )
*                                                           ELSE lt_vbrp[ lv_index ]-netwr ) ).
              ls_e1bpaccr01-amt_doccur = condense( COND string( WHEN lv_a937_exists = abap_true
                                                                  THEN COND #( WHEN ( lt_vbrp[ lv_index ]-netwr + lt_vbrp[ lv_index ]-mwsbp ) < 0
                                                                                 THEN condense( CONV string( ( lt_vbrp[ lv_index ]-netwr + lt_vbrp[ lv_index ]-mwsbp ) * -1 ) )
                                                                               ELSE ( lt_vbrp[ lv_index ]-netwr + lt_vbrp[ lv_index ]-mwsbp ) )
                                                                ELSE COND #( WHEN lt_vbrp[ lv_index ]-netwr < 0
                                                                               THEN condense( CONV string( lt_vbrp[ lv_index ]-netwr * -1 ) )
                                                                             ELSE lt_vbrp[ lv_index ]-netwr ) ) ).
              lv_index = lv_index + 1.
            ELSE.
*              ls_e1bpaccr01-amt_doccur = condense( COND #( WHEN ls_vbrk-netwr < 0
*                                             THEN condense( CONV string( ls_vbrk-netwr * -1 ) )
*                                             ELSE ls_vbrk-netwr ) ).
              ls_e1bpaccr01-amt_doccur = condense( COND string( WHEN lv_a937_exists = abap_true
                                                                  THEN COND #( WHEN ( ls_vbrk-netwr + ls_vbrk-mwsbk ) < 0
                                                                                 THEN condense( CONV string( ( ls_vbrk-netwr + ls_vbrk-mwsbk ) * -1 ) )
                                                                               ELSE ( ls_vbrk-netwr + ls_vbrk-mwsbk ) )
                                                                ELSE COND #( WHEN ls_vbrk-netwr < 0
                                                                               THEN condense( CONV string( ls_vbrk-netwr * -1 ) )
                                                                             ELSE ls_vbrk-netwr ) ) ).
            ENDIF.
*End of change RDEL_EXT DS2K917955 2026-04-22
            ls_e1bpaccr01-amt_base_long = ls_e1bpaccr01-amt_doccur.
          ENDIF.

*          ASSIGN lt_c005[ kappl = lv_kappl kschl = lv_kschl ktopl = lv_ktopl vkorg = lv_vkorg sakn1 = <lfs_bseg>-hkont ] TO FIELD-SYMBOL(<lfs_c005>).
*          IF <lfs_c005> IS ASSIGNED
*         AND <lfs_bseg>-bschl NE 40.
*            ls_e1bpacgl01-itemno_acc = lv_itemno.
*            ls_e1bpacgl01-gl_account = <lfs_c005>-sakn1.
*            ls_e1bpacgl01-tax_code   = <lfs_bseg>-mwskz.
*            ls_e1bpacgl01-profit_ctr = <lfs_bseg>-prctr.
*            ls_e1bpacgl01-part_prctr = <lfs_bseg>-pprct.
*
*            ls_e1bpaccr01-itemno_acc = lv_itemno.
*            ls_e1bpaccr01-currency   = ls_bkpf-waers.
*            ls_e1bpaccr01-amt_doccur = condense( COND #( WHEN <lfs_bseg>-wrbtr < 0
*                                                         THEN condense( CONV string( <lfs_bseg>-wrbtr * -1 ) )
*                                                         ELSE <lfs_bseg>-wrbtr ) ).
*            ls_e1bpaccr01-amt_base_long = ls_e1bpaccr01-amt_doccur.
*            UNASSIGN <lfs_c005>.
*          ENDIF.

          ASSIGN lt_t030k[ ktopl = lv_ktopl ktosl = lv_ktosl mwskz = <lfs_bseg>-mwskz konts = <lfs_bseg>-hkont  ] TO FIELD-SYMBOL(<lfs_t030k>).
          IF <lfs_t030k> IS ASSIGNED .
           IF <lfs_bseg>-buzid = 'T' AND <lfs_bseg>-mwskz IS NOT INITIAL. "+ CCUS_EXT DS2K920091 2026-07-03
            ls_e1bpactx01-itemno_acc = lv_itemno.
            ls_e1bpactx01-gl_account = <lfs_t030k>-konts.
            ls_e1bpactx01-tax_code   = <lfs_bseg>-mwskz.
           ENDIF.  "+ CCUS_EXT DS2K920091 2026-07-03
            ls_e1bpaccr01-itemno_acc = lv_itemno.
            ls_e1bpaccr01-currency   = ls_vbrk-grwcu.
            ls_e1bpaccr01-amt_doccur = condense( COND #( WHEN ls_vbrk-mwsbk < 0
                                                         THEN condense( CONV string( ls_vbrk-mwsbk * -1 ) )
                                                         ELSE ls_vbrk-mwsbk ) ).
*            ls_e1bpaccr01-amt_base_long = ls_e1bpaccr01-amt_doccur. "-CCUS_EXT DS2K913800  DPO-17526
            ls_e1bpaccr01-amt_base_long = ls_vbrk-netwr. "+CCUS_EXT DS2K913800  DPO-17526
            UNASSIGN <lfs_t030k>.
          ENDIF.
* End of change RDEL_EXT DS2K915528 2026-02-04

          "Append segment E1BPACGL01 to temporary GLACCS table
          IF ls_e1bpacgl01 IS NOT INITIAL.
            ls_edidd-segnam = lc_e1bpacgl01.
            ls_edidd-sdata  = ls_e1bpacgl01.
            APPEND ls_edidd TO lt_glaccs.
            CLEAR: ls_edidd,
                   ls_e1bpacgl01.
          ENDIF.

          "Append segment E1BPACTX01 to temporary TAX table
          IF ls_e1bpactx01 IS NOT INITIAL.
            ls_edidd-segnam = lc_e1bpactx01.
            ls_edidd-sdata  = ls_e1bpactx01.
            APPEND ls_edidd TO lt_tax01.
            CLEAR: ls_edidd,
                   ls_e1bpactx01.
          ENDIF.

          "Append segment E1BPACCR01 to temporary CURR table
          IF ls_e1bpaccr01 IS NOT INITIAL.
            ls_edidd-segnam = lc_e1bpaccr01.
            ls_edidd-sdata  = ls_e1bpaccr01.
            APPEND ls_edidd TO lt_curr.
            CLEAR: ls_edidd,
                   ls_e1bpaccr01.
          ENDIF.
        ENDLOOP.
        UNASSIGN <lfs_bseg>.

        lt_edidd = VALUE #( BASE lt_edidd ( LINES OF lt_glaccs ) ).
        lt_edidd = VALUE #( BASE lt_edidd ( LINES OF lt_tax01 ) ).
        lt_edidd = VALUE #( BASE lt_edidd ( LINES OF lt_curr ) ).
        FREE: lt_glaccs, lt_curr.

        IF lt_edidd[] IS NOT INITIAL.
          DATA(lv_partner) = VALUE #( lt_depo[ name = lc_prtnr ]-low OPTIONAL ).
          DATA(lv_port)    = VALUE #( lt_depo[ name = lc_port ]-low OPTIONAL ).

          ls_edidc-direct  = lc_direct.      "Set value of Direction for IDOC
          ls_edidc-outmod  = lc_outmod.      "Set value of Output Mode
          ls_edidc-mestyp  = lc_mestyp.      "Set value of Message Type
          ls_edidc-idoctp  = lc_idoctp.      "Set value of Basic Type
          ls_edidc-rcvprt  = lc_sndprt.      "Set value of Partner Type of Receiver
          ls_edidc-rcvprn  = lv_partner.     "Set value of Partner Number of Receiver
          ls_edidc-sndprt  = lc_sndprt.      "Set value of Partner Type of Sender
          ls_edidc-sndprn  = lv_partner.     "Set value of Partner Number of Sender
          ls_edidc-sndpor  = replace( val = lv_port sub = lv_port+3(1) occ = 0 with = sy-sysid ).     "Set value of Sender Port
          ls_edidc-rcvpor  = replace( val = lv_port sub = lv_port+3(1) occ = 0 with = sy-sysid ).     "Set value of Receiver Port

          "FM to initiate IDoc Inbound
          CALL FUNCTION 'IDOC_WRITE_AND_START_INBOUND'
            EXPORTING
              i_edidc        = ls_edidc
              do_commit      = space
            IMPORTING
              docnum         = l_idocnum
            TABLES
              i_edidd        = lt_edidd
            EXCEPTIONS
              idoc_not_saved = 1
              OTHERS         = 2.
          IF sy-subrc <> 0.
            g_retcode = 2.
          ELSE.
            syst-msgid = lc_msgcls_zfi. "Set value of Message class
            syst-msgno = lc_msgno_062.  "Set value of Message number
            syst-msgty = lc_msgty_s.    "Set value of Message Type
            syst-msgv1 = l_idocnum.     "Set value of Idoc Number
            CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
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
            g_retcode = 0.
            CLEAR: lt_edidd[], ls_edidc.
          ENDIF.
        ENDIF.
      CATCH cx_root INTO DATA(lv_message).
        syst-msgid = lc_msgcls_zfi. "Set value of Message class
        syst-msgno = lc_msgno_000.  "Set value of Message number
        syst-msgty = lc_msgty_e.    "Set value of Message Type
        syst-msgv1 = lv_message->get_text( ).
        CALL FUNCTION 'NAST_PROTOCOL_UPDATE'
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
        g_retcode = 1.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
