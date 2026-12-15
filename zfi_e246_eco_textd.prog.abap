*&---------------------------------------------------------------------*
*& Include ZFI_E246_ECO_TEXTD
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
* Program Description: E_246 eCo SD-FI Text Determination
* Developer: Jhastler Aero C Abong
* Creation Date: 2024-11-27
* RICEFW/Ref: E_246
* Charm: 3000000977
* TR: DS2K908515
*----------------------------------------------------------------------*
* Revision History
*----------------------------------------------------------------------*
* Charm:  3000001599
* TR: DS2K912059 - Workbench ; DS2K912061 - Customizing
* Developer: CCUS_EXT
* Date: 2025-06-24
* Description:  DPO-13683/E_246 eCo SD-FI Text  Determ V3
*----------------------------------------------------------------------*
* Charm:    3000001715
* TR:   DS2K912693 Workbench;
*"  DS2K912690 Customizing; S 3000001714: I_163:Shipping Authorization code cl.
* Developer: CCUS_EXT
* Date:       2025-07-29
* Description:  Replace the custom enhancement to standard objects
*----------------------------------------------------------------------*
* Charm:    3000001798
* TR:       DS2K913229
* Developer:  CCUS_EXT
* Date:       08/11/2025
* Description: E_246 DPO-16284 - Assignment Field Fix
*----------------------------------------------------------------------*
* Charm:     3000001996
* TR:        DS2K914420
* Developer: MCUE_EXT
* Date:      10/06/2025
* Description: DPO-17746-Missing i_409b CEGID PSP
*----------------------------------------------------------------------*
* Charm:      NA
* TR:         BS2K900064
* Developer:  MCUE_EXT
* Date:       19-11-2025
* Description:  E_246 eCo SD-FI Text Determination
*----------------------------------------------------------------------*
* Charm:      3000002347
* TR:         WB - DS2K915484; CU - DS2K915486
* Developer:  CCUS_EXT
* Date:       02-02-2026
* Description: R7.2/FI/CU/DPO-19162:E_246 eCo  SD-FIText
*----------------------------------------------------------------------*
* Charm:        S 3000002891
* TR:           DS2K919545
* Developer:    CCUS_EXT
* Date:         09-06-2026
* Description:  [R7.2][FIN][WB][BRM-398] E_246  FluentCRM
*               XREF1 and XREF2 updates
*----------------------------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date:
* Description:
*----------------------------------------------------------------------*
"-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
TYPES: BEGIN OF lty_accounts,
        matnr TYPE matnr,
        hkont TYPE hkont,
      END OF lty_accounts.
DATA: lt_accounts TYPE STANDARD TABLE OF lty_accounts.
"<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3

CONSTANTS: lc_fkart    TYPE rvari_vnam VALUE 'ZFI_E246_FKART',
           lc_hkont    TYPE rvari_vnam VALUE 'ZFI_E246_HKONT',
           "-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
           lc_fkart_text  TYPE rvari_vnam VALUE 'ZFI_E246_TEXT',
           lc_accounts    TYPE rvari_vnam VALUE 'ZE246_ACCOUNT_MATERIAL',
           lc_fkart_txt(5)    TYPE c VALUE 'FKART',
           lc_tdid(4)     TYPE c VALUE 'TDID',
           lc_tdobject    TYPE stxl-tdobject VALUE 'VBBP',
           "<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
           lc_xref(4)  TYPE c VALUE 'XREF',
           lc_zuonr(5) TYPE c VALUE 'ZUONR',
           lc_dash(1)  TYPE c VALUE '-',
           lc_option   TYPE option VALUE 'EQ',
           lc_fkart_pre TYPE tvarvc-low VALUE 'PRE_FKART', "+CCUS_EXT 02-02-2026 DS2K915484 DPO-19162
           lc_hkont_pre TYPE tvarvc-low VALUE 'PRE_HKONT'. "+CCUS_EXT 02-02-2026 DS2K915484 DPO-19162

DATA: lt_fkart_zuonr TYPE RANGE OF rvari_vnam,
      lt_fkart_xref  TYPE RANGE OF rvari_vnam,
      lt_hkont       TYPE RANGE OF hkont,
      "-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
      lr_fkart_txt   TYPE RANGE OF fkart,
      lv_tdname      TYPE stxl-tdname,
      lv_tdid        TYPE stxl-tdid,
      lt_lines       TYPE tline_t,
      lr_account     TYPE RANGE OF hkont,
      lr_article     TYPE RANGE OF matnr,
      "<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
      lr_fkart_pre  TYPE RANGE OF fkart. "+CCUS_EXT 02-02-2026 DS2K915484 DPO-19162
*  --> BEGIN OF CHANGE BY CCUS_EXT DS2K919545 BRM-398
DATA: lv_crdmemoref TYPE vbrk-zz1_flcrdmemoref_bdh,
      lv_ref1       TYPE bkpf-xref2_hd,
      lv_ref2       TYPE bkpf-xref2_hd,
      lv_zuonr      TYPE string.
*  <-- END OF CHANGE BY CCUS_EXT DS2K919545 BRM-398

SELECT name,
       low,
       high
  FROM tvarvc
  INTO TABLE @DATA(lt_tvarvc_temp)
 WHERE name IN ( @lc_fkart, @lc_hkont,
                 @lc_fkart_text, "+CCUS_EXT DS2K912059 2025-06-24
                 @lc_accounts ). "+CCUS_EXT DS2K912059 2025-06-24

IF sy-subrc EQ 0.
  "Range table for Billing Type Values for XREF enhancement
  lt_fkart_xref = VALUE #( FOR ls_tvarvc_temp IN lt_tvarvc_temp WHERE ( name EQ lc_fkart AND low EQ lc_xref )
                          ( sign   = lc_sign
                            option = lc_option
                            low    = ls_tvarvc_temp-high
                            high   = ls_tvarvc_temp-low ) ).

  "Range table for Billing Type Values for ZUONR enhancement
  lt_fkart_zuonr = VALUE #( FOR ls_tvarvc_temp IN lt_tvarvc_temp WHERE ( name EQ lc_fkart AND low EQ lc_zuonr )
                        ( sign   = lc_sign
                          option = lc_option
                          low    = ls_tvarvc_temp-high
                          high   = ls_tvarvc_temp-low ) ).

  "Range table for GL Account Values for ZUONR enhancement
  lt_hkont = VALUE #( FOR ls_tvarvc_temp IN lt_tvarvc_temp WHERE ( name EQ lc_hkont )
                      ( sign   = lc_sign
                        option = lc_option
                        low    = ls_tvarvc_temp-low
                        high   = ls_tvarvc_temp-high ) ).

      "-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
   lr_fkart_txt = VALUE #( FOR ls_tvarvc_temp IN lt_tvarvc_temp
                                    WHERE ( name EQ lc_fkart_text AND low EQ lc_fkart_txt )
                                          (  sign   = lc_sign
                                            option = lc_option
                                            low    = ls_tvarvc_temp-high ) ).
   lv_tdid = VALUE #( lt_tvarvc_temp[ name = lc_fkart_text
                                      low = lc_tdid ]-high OPTIONAL ).
   "create master table of combination
     lt_accounts = VALUE #( FOR ls_acc IN lt_tvarvc_temp         "#EC CI_STDSEQ
                              WHERE ( name = lc_accounts )
                                    (  matnr    = ls_acc-low
                                       hkont = |{ ls_acc-high ALPHA = IN }| ) ).

      "<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3

*      "--> START OF CCUS_EXT 02-02-2026 DS2K915484 DPO-19162
    lr_fkart_pre = VALUE #( FOR ls_tvarvc_temp IN lt_tvarvc_temp
                                    WHERE ( name EQ lc_fkart_text AND low EQ lc_fkart_pre )
                                          (  sign   = if_fsbp_const_range=>sign_include
                                            option = if_fsbp_const_range=>option_equal
                                            low    = ls_tvarvc_temp-high ) ).
    IF cvbrk-fkart IN lr_fkart_pre[].
      DELETE lt_hkont WHERE low NE lc_hkont_pre.
    ENDIF.
*      "<-- END OF CCUS_EXT 02-02-2026 DS2K915484 DPO-19162
*  --> BEGIN OF CHANGE BY CCUS_EXT DS2K919545 BRM-398
  "Split Credit Memo Reference at Dash(-)
*  SPLIT cvbrk-zzflcrdmemoref AT lc_dash INTO DATA(lv_ref1) DATA(lv_ref2).  "-MCUE_EXT BS2K900064 19-11-2025 "-CCUS_EXT DS2K912693 2025-08-25
*  SPLIT cvbrk-zz1_flcrdmemoref_bdh AT lc_dash INTO DATA(lv_ref1) DATA(lv_ref2)."+MCUE_EXT BS2K900064 19-11-2025 "+CCUS_EXT DS2K912693 2025-08-25
    ""Exact match of substring (first occurrence); Note: the 1st variable should be longer than the other
  IF cvbrk-zuonr IS NOT INITIAL.
    lv_zuonr = |{ cvbrk-zuonr }*|.
  ENDIF.

  IF cvbrk-zz1_flcrdmemoref_bdh CP lv_zuonr.
    lv_crdmemoref = cvbrk-zz1_flcrdmemoref_bdh.
    lv_ref1 = cvbrk-zuonr.
    DATA(lv_pos) = strlen( cvbrk-zuonr ).
    lv_ref2 = lv_crdmemoref+lv_pos. "remove the zuonr then pass the remaining characters
    "Remove the 1st special character if there's any
    FIND FIRST OCCURRENCE OF '-' IN lv_ref2 IGNORING CASE.
    IF sy-subrc NE 0.
      FIND FIRST OCCURRENCE OF '_' IN lv_ref2 IGNORING CASE.
    ENDIF.
    IF sy-subrc EQ 0.
      lv_pos = lv_pos + 1.
      lv_ref2 = lv_crdmemoref+lv_pos.
    ENDIF.

  ENDIF.
*  <-- END OF CHANGE BY CCUS_EXT DS2K919545 BRM-398

     "-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
     IF cvbrk-fkart IN lr_fkart_txt.
       lv_tdname  = |{ cvbrp-vgbel }{ cvbrp-vgpos }|.
      SELECT tdspras
         FROM stxl
        WHERE tdobject = @lc_tdobject
        AND   tdname  = @lv_tdname
        AND   tdid = @lv_tdid
        INTO @DATA(lv_tdspras)
        UP TO 1 ROWS.
        ENDSELECT.
       IF lv_tdspras IS INITIAL.
         lv_tdspras = sy-langu.
       ENDIF.
      ENDIF.
     "<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3

  DATA(li_cvbrp) = cvbrp[]. "-->BEGIN OF INSERT BY MCUE_EXT DS2K914420 2025-10-06

  SORT li_cvbrp
    ASCENDING BY vbeln.

  DELETE li_cvbrp
    WHERE vbeln NE doc_number."-->END OF INSERT BY MCUE_EXT DS2K914420 2025-10-06

  LOOP AT xaccit[] ASSIGNING FIELD-SYMBOL(<lfs_xaccit>).
    "Pass values to XREF1_HD and XREF2_HD
    IF cvbrk-fkart IN lt_fkart_xref.
      <lfs_xaccit>-xref1_hd = lv_ref1.
      <lfs_xaccit>-xref2_hd = lv_ref2.
    ENDIF.

    "Pass values to ZUONR
    IF cvbrk-fkart IN lt_fkart_zuonr
    AND <lfs_xaccit>-hkont IN lt_hkont.
*      <lfs_xaccit>-zuonr = cvbrk-zzfluentid4exc. "zz1_fluentid4exc_bdh. "-MCUE_EXT BS2K900064 ""+CCUS_EXT DS2K912693 29-07-2025
      <lfs_xaccit>-zuonr = cvbrk-zz1_fluentid4exc_bdh. "zz1_fluentid4exc_bdh. "+MCUE_EXT BS2K900064 19-11-2025
    ENDIF.

*      "--> START OF CCUS_EXT 02-02-2026 DS2K915484 DPO-19162
      IF lr_fkart_pre[] IS NOT INITIAL
         AND cvbrk-fkart IN lr_fkart_pre[]
         AND cvbrk-zz1_zzfldepid_bdh IS NOT INITIAL.

        DATA(lv_zped_acct) = VALUE #( lt_hkont[ high = <lfs_xaccit>-hkont ] OPTIONAL ).

         IF lv_zped_acct IS NOT INITIAL.
          DATA(lv_len_pre) = strlen( cvbrk-zz1_zzfldepid_bdh ).

          IF lv_len_pre LE 18.
            <lfs_xaccit>-zuonr = cvbrk-zz1_zzfldepid_bdh.
          ELSE.
            <lfs_xaccit>-zuonr = cvbrk-zz1_zzfldepid_bdh(18).
            <lfs_xaccit>-xref3 = cvbrk-zz1_zzfldepid_bdh+18.
          ENDIF.
         ENDIF.

        CLEAR lv_len_pre.
      ENDIF.
*      "<-- END OF CCUS_EXT 02-02-2026 DS2K915484 DPO-19162

    "-->BEGIN OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
    IF cvbrk-fkart IN lr_fkart_txt.

      DATA(ls_accounts) = VALUE #( lt_accounts[ "matnr = <lfs_xaccit>-matnr "+CCUS_EXT DS2K913229 DPO-16284 08/11/2025
                                                hkont = <lfs_xaccit>-hkont ] OPTIONAL ).
**"-->BEGIN OF INSERT BY CCUS_EXT DS2K913229 DPO-16284 08/11/2025
**        "Read corresponding billing document line
**        ASSIGN lt_cvbrp[ posnr = <lfs_xaccit>-vgpos
**                         matnr = ls_accounts-matnr ] TO <lfs_cvbrp>. "#EC CI_STDSEQ "+DS2K913229 DPO-16284 08/11/2025
**        IF <lfs_cvbrp> IS ASSIGNED.
**          lv_tdname =  |{ <lfs_cvbrp>-vbeln }{ <lfs_cvbrp>-posnr }|.
**"<--END OF CCUS_EXT DS2K913229 DPO-16284 08/11/2025
         IF lv_tdspras IS NOT INITIAL AND
          ls_accounts IS NOT INITIAL.


           LOOP AT li_cvbrp      "#EC CI_NESTED             "++INSERT BY MCUE_EXT DS2K914420 2025-10-06
             INTO DATA(ls_cvbrp_temp).                      "++INSERT BY MCUE_EXT DS2K914420 2025-10-06

             CLEAR: lv_tdname, lt_lines[].                  "++INSERT BY MCUE_EXT DS2K914420 2025-10-06

             lv_tdname  = |{ ls_cvbrp_temp-vgbel }{ ls_cvbrp_temp-vgpos }|."++INSERT BY MCUE_EXT DS2K914420 2025-10-06

             CALL FUNCTION 'READ_TEXT'
               EXPORTING
                CLIENT                        = SY-MANDT
                 id                            = lv_tdid
                 language                      = lv_tdspras
                 NAME                          = lv_tdname
                 OBJECT                        = lc_tdobject
               TABLES
                 lines                         = lt_lines
              EXCEPTIONS
                ID                            = 1
                LANGUAGE                      = 2
                NAME                          = 3
                NOT_FOUND                     = 4
                OBJECT                        = 5
                REFERENCE_CHECK               = 6
                WRONG_ACCESS_TO_ARCHIVE       = 7
                OTHERS                        = 8
                       .
             IF sy-subrc EQ 0 AND lt_lines[] IS NOT INITIAL.
               DATA(lv_tdline) = VALUE #( lt_lines[ 1 ]-tdline OPTIONAL ).
              IF lv_tdline IS NOT INITIAL.
               DATA(lv_len) = strlen( lv_tdline ).
               IF lv_len LE 18.
                 <lfs_xaccit>-zuonr = lv_tdline.
               ELSE.
                 DATA(lv_len1) = lv_len - 18.
                 <lfs_xaccit>-zuonr = lv_tdline(18).
                 <lfs_xaccit>-xref3 = lv_tdline+18(lv_len1).
               ENDIF.
              ENDIF.
             ENDIF.
          ENDLOOP.                                          "++INSERT BY MCUE_EXT DS2K914420 2025-10-06
        ENDIF.
**       ENDIF. "++CCUS_EXT DS2K913229 DPO-16284 08/11/2025
    ENDIF.
    "<--END OF INSERT BY CCUS_EXT DS2K912059 2025-06-24 v3
  ENDLOOP.
  UNASSIGN <lfs_xaccit>.

  "Retrieve BSTKD_E using Sales Order Number
  SELECT bstkd,
         bstkd_e
    FROM vbkd
    INTO @DATA(ls_vbkd)
      UP TO 1 ROWS
   WHERE vbeln EQ @xaccit-aubel.
  ENDSELECT.

  IF sy-subrc EQ 0.
    "Pass values of References to global class
    zcl_fi_e246_text=>gs_vbkd = ls_vbkd.
  ENDIF.

  "Pass values of VBRK structure to global class
  zcl_fi_e246_text=>gs_vbrk = cvbrk.
ENDIF.
CLEAR: lv_ref1, lv_ref2.
FREE: lt_fkart_xref, lt_fkart_zuonr, lt_hkont, lt_tvarvc_temp.
