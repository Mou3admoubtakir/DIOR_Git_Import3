*&---------------------------------------------------------------------*
*&  Include           ZFI_CEGID_COMMISSION_POST_F01
*&---------------------------------------------------------------------*

************************************************************************
* Revision history                                                     *
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date changed | Reference/description
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 30.07.2021   | DCR5524:
*&               |              | Corrected:
*&               |              | – duplicates created because global
*&               |              |   tables
*&               |              |   not cleared within program session.
*&               |              | – COM_RATE: error when user uses
*&               |              |   a decimal format
*&               |              |   different from the one thought
*&               |              |   initially.
*&               |              | Ref.: YSAV_EXT_DCR5524
*&---------------------------------------------------------------------*
*& CCUS_EXT      | 05.01.2024   | E_237 Core v1.5 – APAC: update for   *
*&               |              | cost center determination to reflect *
*&               |              |new Controlling organisation          *
*&               |              |(CC/PC codification changes   &       *
*&               |              |relationship updates                  *
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  F000_MAIN
*&---------------------------------------------------------------------*
*       Main subroutine.
*----------------------------------------------------------------------*
*
*----------------------------------------------------------------------*
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : vsin_ext
* Date   : 05/10/2022
* Spec   : S/4HANA Code Remediation
*          - Added Order By in Select statement
*          - replace SELECT BSEG
*-----------------------------------------------------------------------
* Author : ABAN_EXT
* Date   : 28/12/2022
* Spec   : S/4HANA Code Remediation
*          - added para p_afle to fix issue on SUBMIT RFBIBL00
*-----------------------------------------------------------------------

FORM f000_main.
* Checks user authority for company code
  PERFORM f_authority_check.

*** BEGIN OF YSAV_EXT_DCR5524 ++
* Refreshes global variables tables to avoid duplicates
  PERFORM f_refresh_all.
*** END OF YSAV_EXT_DCR5524 ++

* Retrieves data from database
  PERFORM f100_get_data
              CHANGING
                gt_log
                gt_cegid_sales
                gt_zallca015t_01.

* Consolidates data after retrieval from database
  PERFORM f200_consolidate
              USING
                 gt_log
                 gt_zallca015t_01
              CHANGING
                 gt_cegid_sales.

* Builds data for batch input session
  PERFORM f300_build_fi_documents
              USING
                 gt_log
                 gt_cegid_sales
                 gt_zallca015t_01
              CHANGING
                 gt_fi_doc_header
                 gt_fi_doc_item.

* Launches creation of batch input and execution
  PERFORM f400_batch_input_process.

* Updates log table
  PERFORM f_update_log_table
              USING
                 gt_fi_doc_header
                 gt_fi_doc_item
              CHANGING
                 gt_log.

ENDFORM.                    " F000_MAIN

*** BEGIN OF YSAV_EXT_DCR5524 ++
*&---------------------------------------------------------------------*
*&      Form  f_refresh_all
*&---------------------------------------------------------------------*
*       Clears global tables and variables.
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
FORM f_refresh_all .
  REFRESH:
    gt_bkpf,
    gt_cegid_sales,
    gt_fi_doc_header,
    gt_fi_doc_item,
    gt_log,
    gt_zallca015t_01.

  CLEAR:
    gv_dcpfm,
    gv_group,
    gv_logical_file,
    gv_message,
    gv_physout,
    gv_waers.

ENDFORM.                    " f_refresh_all
*** END OF YSAV_EXT_DCR5524 ++

*&---------------------------------------------------------------------*
*&      Form  F100_GET_DATA
*&---------------------------------------------------------------------*
*       Gets data from SAP database
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f100_get_data CHANGING pct_log         LIKE gt_log
                            pct_cegid       LIKE gt_cegid_sales
                            pct_customizing LIKE gt_zallca015t_01.
  DATA:
    lt_bkpf  TYPE STANDARD TABLE OF ty_bkpf,
    ls_bkpf  LIKE LINE OF lt_bkpf,
    ls_cegid LIKE LINE OF pct_cegid.

*<<<START OF <INSERT> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
  DATA: lv_rldnr     TYPE rldnr,
        lt_bseg_t    TYPE fagl_t_bseg,
        ls_pct_cegid LIKE LINE OF gt_cegid_sales.
*<<<END OF <INSERT> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>

* --> BEGIN OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237 Core V1.5
  CONSTANTS: lc_sign    TYPE char01 VALUE 'I',
             lc_opti_eq TYPE char02 VALUE 'EQ',
             lc_opti_bt TYPE char02 VALUE 'BT'.
* <--END OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237 Core V1.5

  FIELD-SYMBOLS: <lfs_cegid> LIKE LINE OF pct_cegid.

* Retrieves CEGID sales
  SELECT
    bukrs " Company code22 errors for Include ZFI_CEGID_COMMISSION_POST_F01
    belnr " Document number
    gjahr " Fiscal year
    blart " Document type
    bldat " Document date
    budat " Posting date
    cpudt " Entered on
    cputm " Entered at
    xblnr " Reference number
    bktxt " Document header text
    waers " Currency
    monat " Fiscal period
    FROM bkpf
    INTO TABLE lt_bkpf
      WHERE bukrs EQ p_bukrs
*      AND   blart EQ 'ZR' "TEST
      AND   blart EQ gc_doc_type "DY
      AND   budat EQ p_budat.
  IF sy-subrc EQ 0.
    SORT lt_bkpf BY bukrs belnr gjahr.
*<<<START OF <MODIFY> <VSIN_EXT> <07/10/2022> <DS1K900007>>>>
*    SELECT
*      bukrs
*      belnr
*      gjahr
*      buzei
*      bschl "Posting key
*      shkzg "Debit/credit
*      kunnr
*      dmbtr
*      mwskz
*      sgtxt
*      kostl
*      prctr
*      zfbdt
*      FROM bseg
*      INTO CORRESPONDING FIELDS OF TABLE pct_cegid
*      FOR ALL ENTRIES IN lt_bkpf
*        WHERE bukrs EQ lt_bkpf-bukrs
*        AND   belnr EQ lt_bkpf-belnr
*        AND   gjahr EQ lt_bkpf-gjahr.
*    IF sy-subrc EQ 0.
    LOOP AT lt_bkpf ASSIGNING FIELD-SYMBOL(<fs_bkpf>).
      CALL FUNCTION 'FAGL_GET_LEADING_LEDGER'
        IMPORTING
          e_rldnr       = lv_rldnr
        EXCEPTIONS
          not_found     = 1
          more_than_one = 2
          OTHERS        = 3.
      IF sy-subrc = 0.
        CALL FUNCTION 'FAGL_GET_GL_DOCUMENT'
          EXPORTING
            i_rldnr   = lv_rldnr
            i_bukrs   = <fs_bkpf>-bukrs
            i_belnr   = <fs_bkpf>-belnr
            i_gjahr   = <fs_bkpf>-gjahr
          IMPORTING
            et_bseg   = lt_bseg_t
          EXCEPTIONS
            not_found = 1
            OTHERS    = 2.
        IF sy-subrc = 0.
          LOOP AT lt_bseg_t ASSIGNING FIELD-SYMBOL(<fs_bseg_t>).
            ls_pct_cegid-bukrs = <fs_bseg_t>-bukrs.
            ls_pct_cegid-belnr = <fs_bseg_t>-belnr.
            ls_pct_cegid-gjahr = <fs_bseg_t>-gjahr.
            ls_pct_cegid-buzei = <fs_bseg_t>-buzei.
            ls_pct_cegid-bschl = <fs_bseg_t>-bschl.
            ls_pct_cegid-shkzg = <fs_bseg_t>-shkzg.
            ls_pct_cegid-kunnr = <fs_bseg_t>-kunnr.
            ls_pct_cegid-dmbtr = <fs_bseg_t>-dmbtr.
            ls_pct_cegid-mwskz = <fs_bseg_t>-mwskz.
            ls_pct_cegid-sgtxt = <fs_bseg_t>-sgtxt.
            ls_pct_cegid-kostl = <fs_bseg_t>-kostl.
            ls_pct_cegid-prctr = <fs_bseg_t>-prctr.
            ls_pct_cegid-zfbdt = <fs_bseg_t>-zfbdt.
            APPEND ls_pct_cegid TO pct_cegid.
*<<<START OF <INSERT> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
            CLEAR ls_pct_cegid.
*<<<END OF <INSERT> <VSIN_EXT> <06/10/2022> <DS1K900007>>>>
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDLOOP.

    IF pct_cegid IS NOT INITIAL.

* --> BEGIN OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237 Core V1.5
  CLEAR: g_r_bukrs[],
         g_r_kokrs[].
  SELECT * FROM setleaf
    WHERE setname = @gc_setname_237 "ZFI_SYRUS_CM
    AND  valfrom IS NOT INITIAL
    INTO TABLE @DATA(lt_setleaf).
   IF sy-subrc EQ 0.
     g_r_bukrs = VALUE #( FOR ls_val IN lt_setleaf ( sign = lc_sign
                                                     option = COND #( WHEN ls_val-valto IS NOT INITIAL
                                                        AND  ls_val-valto NE ls_val-valfrom
                                                        THEN lc_opti_bt
                                                        ELSE lc_opti_eq )
                                                     low = ls_val-valfrom
                                                     high = ls_val-valto ) ).
   ENDIF.
   SELECT * FROM tvarvc
     INTO TABLE @DATA(lt_tvarvc_237)
     WHERE name = @gc_tvarvc_237. "ZE237_DIOR_KOKRS
     IF sy-subrc EQ 0.
       g_r_kokrs = VALUE #( FOR ls_tvarv IN lt_tvarvc_237 ( sign = lc_sign
                                                     option = COND #( WHEN ls_tvarv-high IS NOT INITIAL
                                                        AND  ls_tvarv-high NE ls_tvarv-low
                                                        THEN lc_opti_bt
                                                        ELSE lc_opti_eq )
                                                     low = ls_tvarv-low
                                                     high = ls_tvarv-high ) ).
     ENDIF.
* <-- END OF INSERT BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237

*<<<END OF <MODIFY> <VSIN_EXT> <07/10/2022> <DS1K900007>>>>
      SORT lt_bkpf BY belnr.

      LOOP AT pct_cegid ASSIGNING <lfs_cegid>.
        READ TABLE lt_bkpf INTO ls_bkpf
          WITH KEY belnr = <lfs_cegid>-belnr BINARY SEARCH.
        IF sy-subrc EQ 0.
          <lfs_cegid>-blart = ls_bkpf-blart.
          <lfs_cegid>-bldat = ls_bkpf-bldat.
          <lfs_cegid>-budat = ls_bkpf-budat.
          <lfs_cegid>-cpudt = ls_bkpf-cpudt.
          <lfs_cegid>-cputm = ls_bkpf-cputm.
          <lfs_cegid>-xblnr = ls_bkpf-xblnr.
          <lfs_cegid>-bktxt = ls_bkpf-bktxt.
          <lfs_cegid>-waers = ls_bkpf-waers.
          <lfs_cegid>-monat = ls_bkpf-monat.
        ENDIF.
      ENDLOOP.

* Retrieves log data
      SELECT * FROM zcorfi035t_plog
        INTO CORRESPONDING FIELDS OF TABLE pct_log
        WHERE bukrs EQ p_bukrs
        AND   kunnr IN s_kunnr
        AND   budat EQ p_budat.
      IF sy-subrc EQ 0.
        SORT pct_log.
      ENDIF.

* Customizing table data
      SELECT * FROM zallca015t_01
        INTO TABLE pct_customizing
        WHERE zcode EQ 'COR035'
          AND zdomain EQ 'FI'.
      IF sy-subrc EQ 0.
        SORT pct_customizing.
      ELSE.
        "Message: No data retrieved from zallca015t_01.
      ENDIF.

* Currency of company
      SELECT SINGLE waers FROM t001 INTO gv_waers
        WHERE bukrs = p_bukrs.

      IF sy-subrc NE 0.
        "Message: No currency found for company code p_bukrs
      ENDIF.

* Gets user's decimal point format
      SELECT SINGLE dcpfm
      INTO gv_dcpfm
      FROM usr01
      WHERE bname = sy-uname.

* Retrieves logical file path from parameter 'Z_COR035_LOGICAL_FILE' in TVARV
*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*      SELECT SINGLE low FROM tvarvc INTO gv_logical_file
*        WHERE name EQ gc_tvarvc_lf.
      SELECT low UP TO 1 ROWS
        FROM tvarvc INTO gv_logical_file
        WHERE name EQ gc_tvarvc_lf
        ORDER BY PRIMARY KEY.
      ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
      IF sy-subrc NE 0.
        "Message
        MESSAGE e000 WITH TEXT-017.
      ENDIF.

    ELSE.
      MESSAGE e000 WITH TEXT-000.

    ENDIF.
  ELSE.
    MESSAGE e000 WITH TEXT-000.

  ENDIF.

ENDFORM.                    " F100_GET_DATA

*&---------------------------------------------------------------------*
*&      Form  F200_CONSOLIDATE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f200_consolidate  USING    put_log         LIKE gt_log
                                put_customizing LIKE gt_zallca015t_01
                      CHANGING  pct_cegid       LIKE gt_cegid_sales.
*                                pct_payments    LIKE gt_payments.

"--> BEGIN OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
  TYPES: BEGIN OF lty_csks,
          kostl TYPE csks-kostl,
          bukrs TYPE csks-bukrs,
         END OF lty_csks.
  DATA: lt_csks TYPE SORTED TABLE OF lty_csks WITH UNIQUE KEY kostl bukrs.
"<-- END OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
  DATA:
    ls_log         LIKE LINE OF put_log,
    ls_cegid       LIKE LINE OF pct_cegid,
    lt_cegid_prctr LIKE pct_cegid,
    lv_error       TYPE boolean,
    lv_message     TYPE string,
    lv_message1    TYPE string. "+CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237      -- Core V1.5 settings

  DATA:
    ls_customizing        LIKE LINE OF put_customizing,
    lv_delta_posting      TYPE boolean,
    lv_commission_posting TYPE boolean.

  FIELD-SYMBOLS: <lfs_cegid>   LIKE LINE OF pct_cegid .

* Table for cost center determination and profit center retrieval
  lt_cegid_prctr[] = pct_cegid[].
  DELETE lt_cegid_prctr WHERE prctr IS INITIAL.
  SORT lt_cegid_prctr BY belnr.

  SORT pct_cegid BY kunnr.

  LOOP AT pct_cegid ASSIGNING <lfs_cegid> WHERE kunnr IN s_kunnr.

* Détermination du delta/commission déjà traitée
    READ TABLE put_log INTO ls_log
      WITH KEY kunnr = <lfs_cegid>-kunnr
*               cpudt = <lfs_cegid>-cpudt
                BINARY SEARCH.
    IF sy-subrc EQ 0.
      "If entry date of cegid sale > entry date of log
      IF <lfs_cegid>-cpudt > ls_log-cpudt.
        "Delta posting
      ELSEIF <lfs_cegid>-cpudt = ls_log-cpudt.
        "If entry time of cegid sale > entry time in log
        IF <lfs_cegid>-cputm > ls_log-cputm.
          "Delta posting
          <lfs_cegid>-delta = abap_true.
        ELSE.
          "Time in the past
          "Already processed, marking for suppression
          <lfs_cegid>-flag = gc_x.
        ENDIF.
      ELSE.
        "Date in the past
        "Already processed, marking for suppression
        <lfs_cegid>-flag = gc_x.
      ENDIF.
    ENDIF.

* Enrichissement des commissions non marquées pour suppression
    IF <lfs_cegid>-flag NE gc_x.
      " Récurération de centre de profit
      READ TABLE lt_cegid_prctr INTO ls_cegid
        WITH KEY belnr = <lfs_cegid>-belnr BINARY SEARCH.
      IF sy-subrc EQ 0.
        <lfs_cegid>-prctr = ls_cegid-prctr.
      ELSE.
        " no profit center found in document
        " marking for deletion
        <lfs_cegid>-flag = gc_x.
        "Message: No profit center found for document belnr
        PERFORM f_message_zfi000
                    USING
                       gc_w
                       <lfs_cegid>-belnr
                       ''
                       TEXT-009.
      ENDIF.

"--> BEGIN OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237      -- Core V1.5 settings
   IF <lfs_cegid>-bukrs IN g_r_bukrs.
     CLEAR ls_customizing.
     ls_customizing = VALUE #( put_customizing[ zdata = gc_kostlv15 "#EC CI_STDSEQ
                                                zinput1 = <lfs_cegid>-bukrs "#EC CI_STDSEQ
                                                zinput2 = <lfs_cegid>-kunnr ] OPTIONAL ). "#EC CI_STDSEQ
      IF ls_customizing-zoutput1 IS NOT INITIAL
        AND <lfs_cegid>-prctr IS NOT INITIAL .
         DATA(lv_prctr_len) = strlen( <lfs_cegid>-prctr ).
         IF lv_prctr_len GE 9.
          <lfs_cegid>-kostl = |{ <lfs_cegid>-prctr+4(5) }{ ls_customizing-zoutput1 }|.
         ENDIF.
         CLEAR lv_prctr_len.
        "Construction réf. pour création des documents
        <lfs_cegid>-document = |{ <lfs_cegid>-bukrs }{ <lfs_cegid>-kunnr }{ <lfs_cegid>-kostl }|.
      ELSE.
        "Message: Cost center not found for BUKRS / AR ACCOUNT
        PERFORM f_message_zfi000
                    USING
                       gc_e
                       <lfs_cegid>-bukrs
                       <lfs_cegid>-kunnr
                       TEXT-008.
      ENDIF.
    ELSE.
" <-- END OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
* Récupération du centre de coûts (rule 8)
      READ TABLE put_customizing INTO ls_customizing
        WITH KEY  zdata = 'KOSTL'
                  zinput1 = <lfs_cegid>-bukrs "Company code
                  zinput2 = <lfs_cegid>-kunnr "AR account
                  BINARY SEARCH.
        IF sy-subrc EQ 0.
           CONCATENATE <lfs_cegid>-prctr(7)
                     ls_customizing-zoutput1
                     INTO <lfs_cegid>-kostl.

        "Construction réf. pour création des documents
        CONCATENATE <lfs_cegid>-bukrs
                    <lfs_cegid>-kunnr
                    <lfs_cegid>-kostl INTO <lfs_cegid>-document.
      ELSE.
        "Message: Cost center not found for BUKRS / AR ACCOUNT
        PERFORM f_message_zfi000
                    USING
                       gc_e
                       <lfs_cegid>-bukrs
                       <lfs_cegid>-kunnr
                       TEXT-008.
      ENDIF.

    ENDIF. "+CCUS_EXT 05/13/2024  DS2K902856 3000000191: E_237


    ENDIF.
  ENDLOOP.

  "Suppression des postes ne concernant pas les commissions
  DELETE pct_cegid WHERE kunnr NOT IN s_kunnr.
  "Suppression des postes déjà traités
  DELETE pct_cegid WHERE flag EQ gc_x.

"--> BEGIN OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237
 IF pct_cegid[] IS NOT INITIAL.
  SELECT a~kostl,
         a~bukrs
     FROM csks AS a "#EC CI_BUFFJOIN
     INNER JOIN tka02 AS b ON a~kokrs = b~kokrs "#EC CI_BUFFJOIN
     FOR ALL ENTRIES IN @pct_cegid
     WHERE b~kokrs IN @g_r_kokrs
     AND ( b~bukrs IN @g_r_bukrs
     AND b~bukrs EQ @pct_cegid-bukrs )
     AND a~kostl EQ @pct_cegid-kostl
     AND a~datbi GE @pct_cegid-budat
     INTO TABLE @lt_csks.
    IF sy-subrc NE 0.
      CLEAR lt_csks[].
    ENDIF.

   "Validate COmpany code in TKA02 and new Cost Center in table CSKS.
    LOOP AT pct_cegid ASSIGNING <lfs_cegid> WHERE bukrs IN g_r_bukrs.
      DATA(ls_kostlv15) = VALUE #( put_customizing[ zdata = gc_kostlv15 "#EC CI_STDSEQ
                                                    zinput1 = <lfs_cegid>-bukrs "#EC CI_STDSEQ
                                                    zinput2 = <lfs_cegid>-kunnr ] OPTIONAL ). "#EC CI_STDSEQ
     IF ls_kostlv15 IS NOT INITIAL.
      "#EC CI_STDSEQ
      DATA(ls_csks) = VALUE #( lt_csks[ kostl = <lfs_cegid>-kostl bukrs = <lfs_cegid>-bukrs  ] OPTIONAL ). "#EC CI_STDSEQ
      IF ls_csks IS INITIAL.
       "Update Logs if no combination found
       lv_message = |{ text-001 } { <lfs_cegid>-kostl } { text-020 }|.
       MESSAGE e000 WITH lv_message
                         INTO lv_message1.
        CALL FUNCTION 'POPUP_TO_INFORM'
         EXPORTING
           titel = 'Error'
           txt1  = lv_message1
           txt2  = text-021.

       CLEAR: lv_message1,
              lv_message.
      ENDIF.
     ENDIF.
    ENDLOOP.
   ENDIF.
" <-- END OF CHANGED BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237

* Displays already adjusted AR account for given Posting date
  LOOP AT put_log INTO ls_log.
    "Loops through each entry

    "Reads table pct_cegid
    READ TABLE pct_cegid
      WITH KEY kunnr = ls_log-kunnr TRANSPORTING NO FIELDS BINARY SEARCH.
    IF sy-subrc NE 0.
      "If no entry is found, it means no delta posting found therefore:
      "already adjusted
      MESSAGE e021 WITH ls_log-kunnr
                        ls_log-budat
                        ls_log-bukrs INTO lv_message.
      PERFORM f_pop_up USING lv_message.
    ENDIF.
  ENDLOOP.

* If cegid table empty
  IF pct_cegid IS INITIAL.
    "Message: no batch input created
    "Exit
    MESSAGE e000 WITH TEXT-011.
  ENDIF.
ENDFORM.                    " F200_CONSOLIDATE

*&---------------------------------------------------------------------*
*&      Form  f300_build_fi_documents
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f300_build_fi_documents   USING  put_log       LIKE gt_log
                                      put_cegid     LIKE gt_cegid_sales
                                      put_custo     LIKE gt_zallca015t_01

                           CHANGING   pct_fi_doc_h  LIKE gt_fi_doc_header
                                      pct_fi_doc_i  LIKE gt_fi_doc_item.

  DATA:
    ls_cegid     LIKE LINE OF put_cegid,
    ls_cegid_bis LIKE LINE OF put_cegid,
    ls_log       LIKE LINE OF put_log,
    ls_custo     LIKE LINE OF put_custo,
    lv_item      TYPE i.

  DATA:
    ls_header LIKE LINE OF pct_fi_doc_h,
    ls_item   LIKE LINE OF pct_fi_doc_i.

  DATA:
    lv_doc_id       TYPE i VALUE 1,
    lv_total_amount TYPE dmbtr,
    lv_com_rate     TYPE p LENGTH 4 DECIMALS 3,
    lv_tax_code     TYPE mwskz.

  SORT put_cegid BY document.

  LOOP AT put_cegid INTO ls_cegid.
    AT NEW document.
      CLEAR lv_total_amount.
      "Keeps first line data in memory
      READ TABLE put_cegid INTO ls_cegid_bis INDEX sy-tabix.
      IF sy-subrc NE 0.
        CLEAR ls_cegid_bis.
      ENDIF.
**********************************************************************
* Fills header
**********************************************************************
      CLEAR ls_header.
      ls_header-doc_id = lv_doc_id.
      " Company code
      ls_header-bukrs = p_bukrs.
      " Document type
      ls_header-blart = 'CC'.
      "Document date (Format for batch input: DDMMYYYY)
      CONCATENATE p_budat+6(2) p_budat+4(2) p_budat(4) INTO ls_header-bldat.
      "Posting date (Format for batch input: DDMMYYYY)
      ls_header-budat = ls_header-bldat.
      "Reference
      READ TABLE put_custo INTO ls_custo
        WITH KEY  zdata = 'PAYM'
                  zinput1 = ls_cegid_bis-bukrs
                  zinput2 = ls_cegid_bis-kunnr BINARY SEARCH.
      IF sy-subrc EQ 0.
        CONCATENATE ls_cegid_bis-budat
                    gc_slash
                    ls_custo-zoutput1
                    INTO ls_header-xblnr."RULE 1
      ELSE.
        "MESSAGE: Payment not activated for BUKRS/KUNNR
        PERFORM f_message_zfi000
            USING
               gc_e
               ls_cegid_bis-bukrs
               ls_cegid_bis-kunnr
               TEXT-010.
      ENDIF.
      "Fiscal period (month of posting date)
      ls_header-monat = p_budat+4(2).
      "Doc. header text
*      ls_header-bktxt = ls_cegid_bis-sgtxt.
      IF ls_cegid_bis-delta NE abap_true."Non-delta posting
        CONCATENATE ls_cegid_bis-sgtxt(10)
                    gc_text_nondelta
                    INTO ls_header-bktxt.
      ELSE."Delta posting
        CONCATENATE ls_cegid_bis-sgtxt(9)
                    gc_text_delta
                    INTO ls_header-bktxt.
      ENDIF.
      "Currency
      ls_header-waers = gv_waers.
      "Calculate tax
      ls_header-xmwst = gc_x.


    ENDAT.

* Commission calculation
    CASE ls_cegid-shkzg.
      WHEN 'H'."Credit
        lv_total_amount = lv_total_amount + ( ls_cegid-dmbtr * -1 ).
      WHEN 'S'."Debit
        lv_total_amount = lv_total_amount + ls_cegid-dmbtr.
      WHEN OTHERS.
    ENDCASE.


    AT END OF document.
      "Only creates documents if total amount ≠ 0
      IF lv_total_amount EQ 0.
        CONTINUE.
      ELSE.
        APPEND ls_header TO pct_fi_doc_h.
      ENDIF.

      CLEAR ls_item.
* Preliminary data
      "Gets COM_RATE
      READ TABLE put_custo INTO ls_custo
          WITH KEY  zdata = 'COM_RATE'
                    zinput1 = ls_cegid_bis-bukrs
                    zinput2 = ls_cegid_bis-kunnr BINARY SEARCH.
      IF sy-subrc EQ 0.


*** BEGIN OF YSAV_EXT_DCR5524 ++
        "Transforms comma decimal separator into point
        "1,24 -> 1.24
        TRANSLATE ls_custo-zoutput1 USING ',.'.
        lv_com_rate = ls_custo-zoutput1.

* ---
*        CALL FUNCTION 'RSDS_CONVERT_NUMBER'
*          EXPORTING
*            input   = ls_custo-zoutput1
**             MYDEZI        =
*          IMPORTING
*            output  = lv_com_rate.
* ---

*** END OF YSAV_EXT_DCR5524 ++
        lv_total_amount = lv_total_amount * lv_com_rate / 100. "#EC CI_FLDEXT_OK[2610650]
      ELSE.
        "Message: no Com_rate for company code / ar account
        PERFORM f_message_zfi000
            USING
               gc_e
               ls_cegid_bis-bukrs
               ls_cegid_bis-kunnr
               TEXT-005.
      ENDIF.

      "Gets tax code
      READ TABLE put_custo INTO ls_custo
        WITH KEY  zdata = 'TAX_CODE'
                  zinput1 = ls_cegid_bis-bukrs
                  zinput2 = ls_cegid_bis-kunnr BINARY SEARCH.
      IF sy-subrc EQ 0.
        lv_tax_code = ls_custo-zoutput1.
      ELSE.
        CLEAR lv_tax_code.
        "Message no tax code for company code / ar account
*        PERFORM f_message_zfi000
*            USING
*               gc_e
*               ls_cegid_bis-bukrs
*               ls_cegid_bis-kunnr
*               text-006.
      ENDIF.
**********************************************************************
* Filling customer item (item 1)
**********************************************************************
      "Doc id
      ls_item-doc_id = lv_doc_id.
      "Item
      ls_item-item = 1.
      "Posting key
      IF lv_total_amount < 0.
        ls_item-bschl = '01'.
      ELSE.
        ls_item-bschl = '11'.
      ENDIF.
      "Customer
      ls_item-kunnr = ls_cegid_bis-kunnr.
      "Amount in LC
      ls_item-dmbtr = abs( lv_total_amount ).
      PERFORM f_convert_amount_format CHANGING ls_item-dmbtr.
      "Tax code
      ls_item-mwskz = lv_tax_code.
      "Baseline date
      "Document date (Format for batch input: DDMMYYYY)
*      CONCATENATE ls_cegid_bis-zfbdt+6(2)
*                  ls_cegid_bis-zfbdt+4(2)
*                  ls_cegid_bis-zfbdt(4)
*                  INTO ls_item-zfbdt.
      CONCATENATE p_budat+6(2)
                  p_budat+4(2)
                  p_budat(4)
                  INTO ls_item-zfbdt.

      "Text (rule 6)
      IF ls_cegid_bis-delta NE abap_true."Non-delta posting
        CONCATENATE ls_cegid_bis-sgtxt(10)
                    gc_text_nondelta
                    INTO ls_item-sgtxt.
      ELSE."Delta posting
        CONCATENATE ls_cegid_bis-sgtxt(9)
                    gc_text_delta
                    INTO ls_item-sgtxt.
      ENDIF.
      APPEND ls_item TO pct_fi_doc_i.

**********************************************************************
* Filling P&L item (item 2)
**********************************************************************
      CLEAR: ls_item-kunnr, ls_item-bschl, ls_item-zfbdt.
      "Doc id (already set)
      "Item
      ls_item-item = 2.
      "Posting key
      IF lv_total_amount < 0.
        ls_item-bschl = '50'.
      ELSE.
        ls_item-bschl = '40'.
      ENDIF.
      "G/L account
      READ TABLE put_custo INTO ls_custo
        WITH KEY  zdata = 'GLACCOUNT'
                  zinput1 = ls_cegid_bis-bukrs
                  zinput2 = ls_cegid_bis-kunnr BINARY SEARCH.
      IF sy-subrc EQ 0.
        ls_item-hkont = ls_custo-zoutput1.
      ELSE.
        "Message: No G/L account for company code / ar account
        PERFORM f_message_zfi000
          USING
             gc_e
             ls_cegid_bis-bukrs
             ls_cegid_bis-kunnr
             TEXT-007.
      ENDIF.
      "Amount in LC (already set)
      "Tax code (already set)
      "Text (already set)
      "Cost center
* --> BEGIN OF CHANGE BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237 Core V1.5
   IF ls_cegid_bis-bukrs IN g_r_bukrs.

     ls_custo = VALUE #( put_custo[ zdata = gc_kostlv15 "#EC CI_STDSEQ
                                    zinput1 = ls_cegid_bis-bukrs "#EC CI_STDSEQ
                                    zinput2 = ls_cegid_bis-kunnr ] OPTIONAL ). "#EC CI_STDSEQ
     IF ls_custo-zoutput1 IS NOT INITIAL
       AND ls_cegid_bis-kostl IS NOT INITIAL.
      ls_item-kostl = ls_cegid_bis-kostl. " |{ ls_cegid_bis-kostl }{ ls_custo-zoutput1 }|.
     ELSE.
      PERFORM f_message_zfi000
          USING
             gc_e
             ls_cegid_bis-bukrs
             ls_cegid_bis-kunnr
             TEXT-008.

     ENDIF.

   ELSE.
* <-- END OF CHANGE BY CCUS_EXT 05/01/2024  DS2K902856 3000000191: E_237 Core V1.5
      READ TABLE put_custo INTO ls_custo
        WITH KEY  zdata = 'KOSTL'
            zinput1 = ls_cegid_bis-bukrs
            zinput2 = ls_cegid_bis-kunnr BINARY SEARCH.
      IF sy-subrc EQ 0.
        CONCATENATE ls_cegid_bis-kostl
                    ls_custo-zoutput1
                    INTO ls_item-kostl.
      ELSE.
        "Message: No cost center ending found for company code / ar account
        PERFORM f_message_zfi000
          USING
             gc_e
             ls_cegid_bis-bukrs
             ls_cegid_bis-kunnr
             TEXT-008.
      ENDIF.
    ENDIF. "+CCUS_EXT 05/30/2024  DS2K902856 3000000191: E_237 Core V1.5
      APPEND ls_item TO pct_fi_doc_i.

* Doc id incrementation
      lv_doc_id = lv_doc_id + 1.
    ENDAT.
  ENDLOOP.

  SORT pct_fi_doc_h.
  SORT pct_fi_doc_i.

ENDFORM.                    "f300_build_fi_documents

*&---------------------------------------------------------------------*
*&      Form  f400_batch_input_process
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f400_batch_input_process.
* Opens file ready for batch input
  PERFORM f_open_fileout.

* Populates structures BGR00 BBKPF BBSEG
  PERFORM f_populate_structures USING gt_fi_doc_header
                                      gt_fi_doc_item.

* Executes rfbibl00 for creation of batch session
  PERFORM f_execute_rfbibl00.

* Processes created batch session
  PERFORM f_execute_rsbdcsub USING gv_group.

ENDFORM.                    "f400_create_documents

*&---------------------------------------------------------------------*
*&      Form  f_open_fileout
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_open_fileout.

  DATA: lv_file          TYPE filename-fileintern,
        lv_param         TYPE filename-fileextern,
        lv_grouplike     TYPE apqi-groupid,
        lv_counter       TYPE numc3,
        lt_groupid       TYPE TABLE OF apqi-groupid,
        lv_groupid_exist LIKE LINE OF lt_groupid,
*        ls_val            LIKE LINE OF gt_val,
        lv_subrc         LIKE sy-subrc,
        lv_physout(200)  TYPE c.

  lv_file = gv_logical_file.

  CONCATENATE gc_dev_code '%' INTO lv_grouplike.

* Checks if there is already same session in a day
  SELECT groupid
    FROM apqi INTO TABLE lt_groupid
    WHERE datatyp EQ 'BDC'
    AND   mandant EQ sy-mandt
    AND   groupid LIKE lv_grouplike
    AND   progid  EQ 'RFBIBL01'
    AND   userid  EQ sy-uname
    AND   credate EQ sy-datum.
  IF sy-subrc EQ 0.
    SORT lt_groupid DESCENDING.
    READ TABLE lt_groupid INTO lv_groupid_exist INDEX 1.
    lv_counter = lv_groupid_exist+6(3).
  ENDIF.
  ADD 1 TO lv_counter.

  CONCATENATE gc_dev_code lv_counter INTO gv_group.
  CONDENSE gv_group NO-GAPS.

* Opens file
  CONCATENATE gv_group '_' sy-datum '_' sy-uzeit
    INTO lv_param.

  PERFORM recup_fic_phis USING  lv_file
                                space
                                space
                                space
                                'X'
                         CHANGING gv_physout.
  CONCATENATE gv_physout lv_param INTO gv_physout.

  CONDENSE gv_physout NO-GAPS.
  CLEAR lv_subrc.
* Prepares the file for the data to be passed for batch input
  PERFORM open_dataset USING  space
                              gv_physout
                              _output
                              _text
                        CHANGING lv_subrc.

  IF lv_subrc NE 0.
    MESSAGE e001(00) WITH TEXT-018 gv_physout.
  ENDIF.

ENDFORM.                    "f_open_fileout


*&---------------------------------------------------------------------*
*&      Form  f_populate_structures
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUT_HEADERS  text
*      -->PUT_ITEMS    text
*----------------------------------------------------------------------*
FORM f_populate_structures USING put_headers LIKE gt_fi_doc_header
                                 put_items   LIKE gt_fi_doc_item.

  DATA: ls_header LIKE LINE OF put_headers.


* Populates T_BGR00 for the batch input creation
  DATA: ls_bgr0 TYPE bgr00.

*Prepares data for the batch input creation
  ls_bgr0-stype  = '0'.
  ls_bgr0-group  = gv_group.
  ls_bgr0-mandt  = sy-mandt.
  ls_bgr0-usnam  = sy-uname.
  ls_bgr0-xkeep  = 'X'.
  ls_bgr0-nodata = gc_nodata.

  TRANSFER ls_bgr0 TO gv_physout.

* Populates data
  LOOP AT put_headers INTO ls_header.
    PERFORM f_populate_data USING ls_header
                                  put_items.
  ENDLOOP.

  CLOSE DATASET gv_physout.

ENDFORM.                    "f_populate_structures

*&---------------------------------------------------------------------*
*&      Form  f_populate_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUS_HEADER text
*      -->PUT_ITEMS  text
*----------------------------------------------------------------------*
FORM f_populate_data USING  pus_header LIKE LINE OF gt_fi_doc_header
                            put_items  LIKE gt_fi_doc_item.

  DATA: ls_item LIKE LINE OF put_items.

* Header
  PERFORM f_init_struct USING 'BBKPF' gc_nodata.

  gs_bbkpf-stype = '1'.
  gs_bbkpf-tcode = 'FB01'.
  gs_bbkpf-bukrs = pus_header-bukrs.
  gs_bbkpf-blart = pus_header-blart.
  gs_bbkpf-bldat = pus_header-bldat.
  gs_bbkpf-budat = pus_header-budat.
  gs_bbkpf-xblnr = pus_header-xblnr.
  gs_bbkpf-waers = pus_header-waers.
  gs_bbkpf-monat = pus_header-monat.
  gs_bbkpf-bktxt = pus_header-bktxt.
  gs_bbkpf-xmwst = pus_header-xmwst.

  TRANSFER gs_bbkpf TO gv_physout.

* Items
  LOOP AT put_items INTO ls_item WHERE doc_id = pus_header-doc_id.
    PERFORM f_populate_item_data USING ls_item.
  ENDLOOP.

ENDFORM.                    "f_populate_data

*&---------------------------------------------------------------------*
*&      Form  f_populate_item_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUS_ITEM   text
*----------------------------------------------------------------------*
FORM f_populate_item_data USING pus_item LIKE LINE OF gt_fi_doc_item.

  DATA: lv_waers  TYPE bkpf-waers,
        lv_faus1  TYPE t004f-faus1,
        lv_amount TYPE char16.

  CLEAR gs_bbseg.

  PERFORM f_init_struct USING 'BBSEG' gc_nodata.

  gs_bbseg-stype = '2'.

* Posting Key
  gs_bbseg-newbs = pus_item-bschl.

* GL/Account or Customer Account
  CASE pus_item-item.
    WHEN 1.
      "Customer item
      gs_bbseg-newko = pus_item-kunnr.
    WHEN 2."P&L item
      gs_bbseg-newko = pus_item-hkont.
    WHEN OTHERS.
  ENDCASE.

* Amount
  WRITE pus_item-dmbtr TO lv_amount CURRENCY gv_waers.
  gs_bbseg-wrbtr = lv_amount.

* Tax code
  IF pus_item-mwskz IS NOT INITIAL.
    gs_bbseg-mwskz = pus_item-mwskz.
  ENDIF.

* Text
  IF pus_item-sgtxt IS NOT INITIAL.
    gs_bbseg-sgtxt = pus_item-sgtxt.
  ENDIF.

* Baseline date
  IF pus_item-zfbdt IS NOT INITIAL.
    gs_bbseg-zfbdt = pus_item-zfbdt.
  ENDIF.

* Cost center
  IF pus_item-kostl IS NOT INITIAL.
    gs_bbseg-kostl = pus_item-kostl.
  ENDIF.

* Table name (don't touch)
  gs_bbseg-tbnam = 'BBSEG'.

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  TRANSFER gs_bbseg TO gv_physout.
  TRANSFER gs_bbseg                          "#EC CI_FLDEXT_OK[2215424]
   TO gv_physout.                            "#EC CI_FLDEXT_OK[2610650]
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

ENDFORM.                    "f_populate_item_data


*&---------------------------------------------------------------------*
*&      Form  f_init_struct
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUV_TABNAME  text
*      -->PUV_NODATA   text
*----------------------------------------------------------------------*
FORM f_init_struct USING  puv_tabname TYPE tabname
                          puv_nodata  TYPE c.

  DATA: lv_char(61) TYPE c.
  DATA: BEGIN OF lt_nametab OCCURS 120.
          INCLUDE STRUCTURE ddfield.
  DATA: END OF lt_nametab.

  FIELD-SYMBOLS: <fs_1> TYPE any.

  REFRESH lt_nametab.
* Gets field details
  CALL FUNCTION 'DD_NAMETAB_TO_DDFIELDS'
    EXPORTING
      tabname  = puv_tabname
    TABLES
      ddfields = lt_nametab.

  LOOP AT lt_nametab.
    CONCATENATE 'gs_'
                puv_tabname
                '-'
                lt_nametab-fieldname INTO lv_char.
    ASSIGN (lv_char) TO <fs_1>.
    IF <fs_1> IS ASSIGNED.
      <fs_1> = puv_nodata.
    ENDIF.

  ENDLOOP.
ENDFORM.                    " INIT_STRUCT


*&---------------------------------------------------------------------*
*&      Form  F_EXECUTE_RFBIBL00
*&---------------------------------------------------------------------*
*       Creates batch input session.
*----------------------------------------------------------------------*
*----------------------------------------------------------------------*
FORM f_execute_rfbibl00.
  SUBMIT rfbibl00
      WITH ds_name  =  gv_physout
      WITH callmode = 'B'
      WITH xlog     = 'X'
      WITH p_afle   = 'X' " (+) ABAN_EXT DEFECT1271 DS1K900508 28.12.2022
      AND RETURN.

* Ensure that data are already in DB
  COMMIT WORK AND WAIT.

* Display success message
  MESSAGE s000 WITH TEXT-012.

ENDFORM.                    " F_EXECUTE_RFBIBL00


*&---------------------------------------------------------------------*
*&      Form  F_EXECUTE_RSBDCSUB
*&---------------------------------------------------------------------*
*       Executes newly created batch input.
*       NOT USED IN THIS INTERFACE PROGRAM
*----------------------------------------------------------------------*
*      -->P_W_GROUP  Batch input folder name
*----------------------------------------------------------------------*
FORM f_execute_rsbdcsub  USING  puv_bi.

* Populates screen parameters for RSBDCSUB
  DATA: lt_selparam TYPE STANDARD TABLE OF rsparams,
        ls_selparam LIKE LINE OF lt_selparam.

  CONSTANTS: lc_mappe    TYPE rsparams-selname VALUE 'MAPPE',
             lc_von      TYPE rsparams-selname VALUE 'VON',
             lc_bis      TYPE rsparams-selname VALUE 'BIS',
             lc_z_verarb TYPE rsparams-selname VALUE 'Z_VERARB',
             lc_fehler   TYPE rsparams-selname VALUE 'FEHLER',
             lc_logall   TYPE rsparams-selname VALUE 'LOGALL',
             lc_p        TYPE rsparams-kind    VALUE 'P'.


  MOVE: lc_mappe  TO ls_selparam-selname,  "Name of directory to be launched
        lc_p      TO ls_selparam-kind,
        puv_bi    TO ls_selparam-low.
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_von    TO ls_selparam-selname,
        lc_p      TO ls_selparam-kind,
        sy-datum  TO ls_selparam-low.
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_bis    TO ls_selparam-selname,
        lc_p      TO ls_selparam-kind,
        sy-datum  TO ls_selparam-low.
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_z_verarb TO ls_selparam-selname,  "Exécuter dossier neuf
        lc_p        TO ls_selparam-kind,
        'X'         TO ls_selparam-low.
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_fehler TO ls_selparam-selname,    "Pas Exéc dossier erreur
        lc_p      TO ls_selparam-kind,
        space     TO ls_selparam-low.            "False
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  MOVE: lc_logall   TO ls_selparam-selname,  "Protocole étendu ?
        lc_p        TO ls_selparam-kind,
        'X' TO ls_selparam-low.
  APPEND ls_selparam TO lt_selparam.
  CLEAR ls_selparam.

  SUBMIT rsbdcsub
         WITH  SELECTION-TABLE lt_selparam
         AND RETURN.

* Ensures that data are already in DB
  COMMIT WORK AND WAIT.
  WAIT UP TO 2 SECONDS.

ENDFORM.                    " EXECUTE_RSBDCSUB

*&---------------------------------------------------------------------*
*&      Form  f_update_log_table
*&---------------------------------------------------------------------*
*       Updates zcorfi035t_plog according to newly created commission
*       postings after batch input.
*----------------------------------------------------------------------*
*      -->PUT_HEADER FI doc header table
*      -->PUT_ITEM   FI doc items table
*      <--PCT_LOG    Data from zcorfi035t_plog
*----------------------------------------------------------------------*
FORM f_update_log_table USING put_header  LIKE gt_fi_doc_header
                              put_item    LIKE gt_fi_doc_item
                        CHANGING pct_log LIKE gt_log.

  FIELD-SYMBOLS: <lfs_log> LIKE LINE OF pct_log.
  DATA:
    ls_header LIKE LINE OF put_header,
    ls_item   LIKE LINE OF put_item,
    ls_log    LIKE LINE OF pct_log.

  SORT put_item BY doc_id item.

  LOOP AT put_header INTO ls_header.
    READ TABLE put_item INTO ls_item
      WITH KEY  doc_id = ls_header-doc_id
                item   = 1
                BINARY SEARCH.
    IF sy-subrc EQ 0.
      READ TABLE pct_log ASSIGNING <lfs_log>
        WITH KEY kunnr = ls_item-kunnr.
      IF sy-subrc EQ 0.
        "Modify line for either delta posting
        "or previously new commission posting
        <lfs_log>-cpudt = sy-datum.
        <lfs_log>-cputm = sy-uzeit.
      ELSE.
        "add new
        CLEAR ls_log.
        ls_log-bukrs = p_bukrs.
        ls_log-kunnr = ls_item-kunnr.
        ls_log-budat = p_budat.
        ls_log-cpudt = sy-datum.
        ls_log-cputm = sy-uzeit.
        APPEND ls_log TO pct_log.
      ENDIF.
    ENDIF.
  ENDLOOP.

  MODIFY zcorfi035t_plog FROM TABLE pct_log.
  COMMIT WORK AND WAIT.
  WAIT UP TO 2 SECONDS.
ENDFORM.                    "f_update_log_table


*&---------------------------------------------------------------------*
*&      Form  f_message_zfi000
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PUV_TYPE   Type of message
*      -->PUV_P1     Parameter No. 1
*      -->PUV_P2     Parameter No. 2
*      -->PUV_TEXT   Text element used
*----------------------------------------------------------------------*
FORM f_message_zfi000 USING puv_type TYPE char1
                            puv_p1
                            puv_p2
                            puv_text.
  DATA: lv_text TYPE bapi_msg.
  lv_text = puv_text.

  REPLACE '&1' WITH puv_p1 INTO lv_text.
  REPLACE '&2' WITH puv_p2 INTO lv_text.
  CASE puv_type.
    WHEN gc_e."Leave list processing
      MESSAGE e000 WITH lv_text.
    WHEN gc_s.
      MESSAGE s000 WITH lv_text.
    WHEN gc_w."Show warning in status bar
      MESSAGE w000 WITH lv_text DISPLAY LIKE 'W'.
    WHEN OTHERS.
  ENDCASE.

ENDFORM.                    "f_message_zfi000

*&---------------------------------------------------------------------*
*&      Form  f_pop_up
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->PV_STRING  text
*----------------------------------------------------------------------*
FORM f_pop_up USING pv_string.

  CALL FUNCTION 'POPUP_TO_INFORM'
    EXPORTING
      titel = 'Error'
      txt1  = pv_string
      txt2  = ''.
ENDFORM.                    "f_pop_up

*&---------------------------------------------------------------------*
*&      Form  F_convert_amount_format
*&---------------------------------------------------------------------*
*         input format 0000000.00
*           1.234.567,89
*         X	1,234,567.89
*         Y	1 234 567,89
*----------------------------------------------------------------------*
FORM f_convert_amount_format CHANGING pcv_amount.
  CASE gv_dcpfm.
    WHEN ''.
      TRANSLATE pcv_amount USING '.,'.
    WHEN 'X'.
      "Do nothing
    WHEN 'Y'.
      TRANSLATE pcv_amount USING '.,'.

  ENDCASE.
ENDFORM.                    "F_convert_amount_format


*&---------------------------------------------------------------------*
*&      Form  f_log
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--pct_log     text
*----------------------------------------------------------------------*
FORM f_log CHANGING pct_log LIKE gt_log.

  DATA: lst_fieldcat TYPE slis_fieldcat_alv,
        lt_fieldcat  TYPE slis_t_fieldcat_alv,
        lv_start     TYPE sy-datum,
        lv_end       TYPE sy-datum.

  DATA: lv_short_description TYPE ddtext,
        lv_scrtext_m         TYPE scrtext_l.

  RANGES : r_date FOR bkpf-budat.

  CALL FUNCTION 'OIL_MONTH_GET_FIRST_LAST'
    EXPORTING
      i_date      = p_budat
    IMPORTING
      e_first_day = lv_start
      e_last_day  = lv_end
    EXCEPTIONS
      wrong_date  = 1
      OTHERS      = 2.
  IF sy-subrc EQ 0.
    r_date-sign = 'I'.
    r_date-option = 'BT'.
    r_date-low = lv_start.
    r_date-high = lv_end.
    APPEND r_date.
  ENDIF.

* Retrieves data from the log table
  SELECT *
    FROM zcorfi035t_plog
    INTO TABLE pct_log
    WHERE bukrs EQ p_bukrs
    AND   kunnr IN s_kunnr
    AND   budat IN r_date.
  IF sy-subrc EQ 0.
    SORT pct_log BY bukrs kunnr budat.
  ENDIF.

* Builds fieldcatalogue
** Comp. code

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  SELECT SINGLE ddtext
*    INTO lv_short_description
*    FROM dd04t
*    WHERE rollname = gc_bukrs
*      AND ddlanguage = sy-langu
*      AND as4local = 'A'.
  SELECT ddtext UP TO 1 ROWS
    INTO lv_short_description
    FROM dd04t
    WHERE rollname = gc_bukrs
      AND ddlanguage = sy-langu
      AND as4local = 'A'
    ORDER BY PRIMARY KEY.
  ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>


  lst_fieldcat-col_pos = 1.
  lst_fieldcat-fieldname = gc_bukrs.
  lst_fieldcat-key = gc_x.
  lst_fieldcat-outputlen = 12.
  lst_fieldcat-seltext_l = lv_short_description.
  APPEND lst_fieldcat TO lt_fieldcat.
  CLEAR lst_fieldcat.

** AR transit account

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  SELECT SINGLE ddtext
*    INTO lv_short_description
*    FROM dd04t
*    WHERE rollname = gc_kunnr
*      AND ddlanguage = sy-langu
*      AND as4local = 'A'.
  SELECT ddtext UP TO 1 ROWS
    INTO lv_short_description
    FROM dd04t
    WHERE rollname = gc_kunnr
      AND ddlanguage = sy-langu
      AND as4local = 'A'
    ORDER BY PRIMARY KEY.
  ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>


  lst_fieldcat-col_pos = 2.
  lst_fieldcat-fieldname = gc_kunnr.
  lst_fieldcat-key = gc_x.
  lst_fieldcat-outputlen = 15.
  lst_fieldcat-seltext_l = lv_short_description.
  APPEND lst_fieldcat TO lt_fieldcat.
  CLEAR lst_fieldcat.

** Posting date

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  SELECT SINGLE ddtext
*      INTO lv_short_description
*      FROM dd04t
*      WHERE rollname = gc_budat
*        AND ddlanguage = sy-langu
*        AND as4local = 'A'.
  SELECT ddtext UP TO 1 ROWS
      INTO lv_short_description
      FROM dd04t
      WHERE rollname = gc_budat
        AND ddlanguage = sy-langu
        AND as4local = 'A'
      ORDER BY PRIMARY KEY.
  ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>



  lst_fieldcat-col_pos = 3.
  lst_fieldcat-fieldname = gc_budat.
  lst_fieldcat-key = gc_x.
  lst_fieldcat-outputlen = 10.
  lst_fieldcat-seltext_l = lv_short_description.
  APPEND lst_fieldcat TO lt_fieldcat.
  CLEAR lst_fieldcat.

**
** Entry date
*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  SELECT SINGLE scrtext_m
*      INTO lv_scrtext_m
*      FROM dd04t
*      WHERE rollname = gc_cpudt
*        AND ddlanguage = sy-langu
*        AND as4local = 'A'.
  SELECT  scrtext_m UP TO 1 ROWS
      INTO lv_scrtext_m
      FROM dd04t
      WHERE rollname = gc_cpudt
        AND ddlanguage = sy-langu
        AND as4local = 'A'
      ORDER BY PRIMARY KEY.
  ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

  lst_fieldcat-col_pos = 4.
  lst_fieldcat-fieldname = gc_cpudt.
  lst_fieldcat-key = gc_x.
  lst_fieldcat-outputlen = 10.
  lst_fieldcat-seltext_l = lv_scrtext_m.
  APPEND lst_fieldcat TO lt_fieldcat.
  CLEAR lst_fieldcat.

** Entry time

*<<<START OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>
*  SELECT SINGLE scrtext_m
*      INTO lv_scrtext_m
*      FROM dd04t
*      WHERE rollname = gc_cputm
*        AND ddlanguage = sy-langu
*        AND as4local = 'A'.
  SELECT scrtext_m UP TO 1 ROWS
      INTO lv_scrtext_m
      FROM dd04t
      WHERE rollname = gc_cputm
        AND ddlanguage = sy-langu
        AND as4local = 'A'
      ORDER BY PRIMARY KEY.
  ENDSELECT.
*<<<END OF <MODIFY> <vsin_ext> <05/10/2022> <DS1K900007>>>>

  lst_fieldcat-col_pos = 5.
  lst_fieldcat-fieldname = gc_cputm.
  lst_fieldcat-key = gc_x.
  lst_fieldcat-outputlen = 10.
  lst_fieldcat-seltext_l = lv_scrtext_m.
  APPEND lst_fieldcat TO lt_fieldcat.
  CLEAR lst_fieldcat.

* Displays ALV
  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program     = sy-repid
      i_callback_top_of_page = gc_top
      it_fieldcat            = lt_fieldcat
    TABLES
      t_outtab               = pct_log
    EXCEPTIONS
      program_error          = 1
      OTHERS                 = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

ENDFORM.                    "f_log

*&---------------------------------------------------------------------*
*&      Form  f_authority_check
*&---------------------------------------------------------------------*
*       Checks authority for current user for company code
*----------------------------------------------------------------------*
FORM f_authority_check.
  AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
  ID 'ACTVT'  FIELD '01'
  ID 'BUKRS'  FIELD p_bukrs.
  IF sy-subrc NE 0.
    "Message: no authorization for company code
    PERFORM f_message_zfi000
                USING
                   gc_e
                   p_bukrs
                   ''
                   TEXT-019.
  ENDIF.
ENDFORM.                    "f_authority_check

*&---------------------------------------------------------------------*
*&      Form  f_top_of_page
*&---------------------------------------------------------------------*
*       Create header for report
*----------------------------------------------------------------------*
FORM f_top_of_page.

  DATA: lt_header  TYPE slis_t_listheader,
        lst_header TYPE slis_listheader.


  lst_header-typ = 'H'.
  lst_header-info = TEXT-013.
  APPEND lst_header TO lt_header.
  CLEAR lst_header.

* Company code
  lst_header-typ = 'S'.
  lst_header-key = TEXT-014.
  lst_header-info = p_bukrs.
  APPEND lst_header TO lt_header.
  CLEAR lst_header.

* AR Transit acc
  lst_header-typ = 'S'.
  lst_header-key = TEXT-015.
  IF s_kunnr-high IS INITIAL.
    lst_header-info = s_kunnr-low.
  ELSE.
    CONCATENATE s_kunnr-low 'TO' s_kunnr-high INTO lst_header-info SEPARATED BY space.
  ENDIF.
  APPEND lst_header TO lt_header.
  CLEAR lst_header.

* Posting date
  lst_header-typ = 'S'.
  lst_header-key = TEXT-016.
  CONCATENATE p_budat+6(2)
              p_budat+4(2)
              p_budat(4)
              INTO lst_header-info
              SEPARATED BY gc_dot.
  APPEND lst_header TO lt_header.
  CLEAR lst_header.

  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_header.
ENDFORM.                    "f_top_of_page
