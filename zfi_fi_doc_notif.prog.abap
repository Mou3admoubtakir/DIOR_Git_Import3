*&---------------------------------------------------------------------*
*& Include          ZFI_FI_DOC_NOTIF
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
* Program Description: ZFI_FI_DOC_NOTIF
* Developer: MBAL_EXT
* Creation Date: 29.04.2024
* RICEFW/Ref: I_602_FSD_Interface-Credit Note confirmation including url reference
*             I_605_FSD_Interface-Ecommerce Invoice issued SAP=>Fluent
* Charm: 3000000173
* TR: DS2K902398
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000000173
* TR: DS2K907080
* Developer: JABO_EXT
* Date: 23.09.2024
* Description: DPO-9442 [SIT] [SAP APAC] [R3 ECO] - Process order - Wrong field sent in the InvoiceReferenceUpdate event
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000000986
* TR: DS2K908567
* Developer: JABO_EXT
* Date: 28.11.2024
* Description: DPO-11152 Change for I_605 to properly extract the Fluent Fullfilment ID
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000000994
* TR: DS2K908611
* Developer: JABO_EXT
* Date: 04.12.2024
* Description: DPO-11265 I_605 / I_602 - Change to remove logic to populate VBRK-VTREF
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 3000001650
* TR: DS2K912313
* Developer: JABO_EXT
* Date: 07.03.2025
* Description: Bug for e-store
*----------------------------------------------------------------------*

  CONSTANTS:
    lc_invoic02         TYPE tvarvc-name  VALUE 'Z_I602_1605_IDOCTP',
    lc_invoic           TYPE tvarvc-name  VALUE 'Z_I602_1605_MESTYP',
    lc_fluent           TYPE tvarvc-name  VALUE 'Z_I602_1605_RCVPRN',
    lc_estore           TYPE tvarvc-name  VALUE 'ZFI_F031_ESTORE',
    lc_zinvoicepdfpath1 TYPE tvarvc-name  VALUE 'ZINVOICEPDFPATH1', "BEGIN OF: CHANGED BY JABO_EXT - DPO-9442
    lc_zinvoicepdfpath2 TYPE tvarvc-name  VALUE 'ZINVOICEPDFPATH2', "BEGIN OF: CHANGED BY JABO_EXT - DPO-9442
    lc_type_p           TYPE tvarvc-type  VALUE 'P',
    lc_type_s           TYPE tvarvc-type  VALUE 'S',
    lc_pdf              TYPE char4        VALUE '.pdf',
    lc_parvw_sh         TYPE parvw        VALUE 'WE',
    lc_e1edk01          TYPE edidd-segnam VALUE 'E1EDK01',
    lc_e1edk02          TYPE edidd-segnam VALUE 'E1EDK02',
    lc_e1edkt1          TYPE edidd-segnam VALUE 'E1EDKT1',
    lc_e1edkt2          TYPE edidd-segnam VALUE 'E1EDKT2',
    lc_e1edk14          TYPE edidd-segnam VALUE 'E1EDK14',
    lc_e1edp01          TYPE edidd-segnam VALUE 'E1EDP01',
    lc_e1eds01          TYPE edidd-segnam VALUE 'E1EDS01',
    lc_qualf_044        TYPE char3 VALUE `044`,
    lc_qualf_012        TYPE char3 VALUE `012`,
    lc_qualf_002        TYPE char3 VALUE `002`,
    lc_zeco             TYPE char4 VALUE `ZECO`.

  DATA: ls_e1edk02            TYPE e1edk02,
        ls_e1edk01            TYPE e1edk01,
        ls_e1edkt1            TYPE e1edkt1,
        ls_e1edkt2            TYPE e1edkt2,
        lv_invoice_number     TYPE edi_belnr,
        lv_fulfilment_id      TYPE edi_belnr,
        lv_temp_tdline        TYPE string,
        lv_concatenated_value TYPE string,
        lv_estore             TYPE string. "+JABO_EXT 07.03.2025 DS2K912313 3000001650

  "BEGIN OF: CHANGED BY JABO_EXT - DPO-9442
  "Retrieve estore
  ls_e1edk01 = VALUE #( int_edidd[ segnam = lc_e1edk01 ]-sdata OPTIONAL ). "#EC CI_STDSEQ
  SELECT adrnr
    FROM vbpa
    INTO @DATA(lv_adrnr)
      UP TO 1 ROWS
   WHERE vbeln EQ @ls_e1edk01-belnr
     AND parvw EQ @lc_parvw_sh.
  ENDSELECT.

  IF sy-subrc EQ 0.
    SELECT name3
      FROM adrc
      INTO @DATA(lv_name3)
        UP TO 1 ROWS
     WHERE addrnumber EQ @lv_adrnr.
    ENDSELECT.

    IF sy-subrc NE 0.
      CLEAR lv_name3.
    ENDIF.
  ENDIF.

*** Start of processing
  "Get TVARVC Values
  SELECT name,
         low,                                           "#EC CI_NOORDER
         high
    FROM tvarvc                                    "#EC CI_EMPTY_SELECT
    INTO TABLE @DATA(lt_tvarvc)
   WHERE name IN (@lc_zinvoicepdfpath1, @lc_zinvoicepdfpath2, @lc_invoic02, @lc_invoic, @lc_fluent, @lc_estore)
     AND ( type EQ @lc_type_p
      OR type EQ @lc_type_s ).

  LOOP AT lt_tvarvc ASSIGNING FIELD-SYMBOL(<lfs_tvarvc>).
    CASE <lfs_tvarvc>-name.
        "BEGIN OF: CHANGED BY JABO_EXT - DPO-9442
      WHEN lc_zinvoicepdfpath1.
        DATA(lv_tvarvc)   = <lfs_tvarvc>-low.
      WHEN lc_zinvoicepdfpath2.
        DATA(lv_tvarvc1)  = <lfs_tvarvc>-low.
        "END OFL CHANGED BY JABO_EXT - DPO-9442
      WHEN lc_invoic02.
        DATA(lv_invoic02) = <lfs_tvarvc>-low.
      WHEN lc_invoic.
        DATA(lv_invoic)   = <lfs_tvarvc>-low.
      WHEN lc_fluent.
        DATA(lv_fluent)   = <lfs_tvarvc>-low.
      WHEN lc_estore.
        lv_estore         = COND #( WHEN <lfs_tvarvc>-low EQ lv_name3 "+JABO_EXT 07.03.2025 DS2K912313 3000001650
                                    THEN <lfs_tvarvc>-high
                                    ELSE lv_estore ).                 "+JABO_EXT 07.03.2025 DS2K912313 3000001650
      WHEN OTHERS.
    ENDCASE.
  ENDLOOP.

  "Only allow processing according to IDOC Basic Type, Message Type, and Receiving Partner
  IF control_record_in-idoctp EQ lv_invoic02
      AND  control_record_in-mestyp EQ lv_invoic
      AND control_record_in-rcvprn CP lv_fluent.

    LOOP AT int_edidd ASSIGNING FIELD-SYMBOL(<lfs_edidd>)
       WHERE segnam = lc_e1edk01 OR segnam = lc_e1edk02. "#EC CI_STDSEQ
      CASE <lfs_edidd>-segnam.
        WHEN lc_e1edk01.
          ls_e1edk01 = <lfs_edidd>-sdata.
          "get billing document number
          DATA(lv_inv_num) = ls_e1edk01-belnr.
          "Concatenate the document number
          lv_concatenated_value = |{ lv_tvarvc }{ lv_estore }/{ sy-datum(4) }/{ sy-datum+4(2) }{ lv_tvarvc1 }{ ls_e1edk01-belnr }{ lv_concatenated_value }|. "BEGIN OF: CHANGED BY JABO_EXT - DPO-9442
        WHEN lc_e1edk02.
          ls_e1edk02 = <lfs_edidd>-sdata.
          "Only document number in IDOC segment with QUALF value of 044 is needed
          IF ls_e1edk02-qualf = lc_qualf_044.
            lv_concatenated_value = lv_concatenated_value && ls_e1edk02-belnr.
          ELSEIF ls_e1edk02-qualf = lc_qualf_012.
            "get Delivery number from IDOC segment E1EDK02 with QUALF value of 012
            DATA(lv_del_num) = ls_e1edk02-belnr.
          ELSEIF ls_e1edk02-qualf = lc_qualf_002.
            DATA(lv_memo) = ls_e1edk02-belnr.
          ENDIF.
        WHEN OTHERS.
      ENDCASE.
    ENDLOOP.

    "Get the Reference document from Delivery Number
    IF lv_del_num IS NOT INITIAL.
      SELECT SINGLE xblnr
        FROM likp
        INTO @DATA(lv_xblnr)
        WHERE vbeln = @lv_del_num.
      IF sy-subrc EQ 0
      AND lv_xblnr IS NOT INITIAL.
        lv_concatenated_value = lv_concatenated_value && '-' && lv_xblnr. "BEGIN OF: CHANGED BY: JABO_EXT DPO-11152 DS2K908567 3000000986
      ENDIF.
* BEGIN OF: CHANGED BY: JABO_EXT DPO-11152 DS2K908567 3000000986
    ELSEIF lv_memo IS NOT INITIAL.
      SELECT bstkd_e
          FROM vbkd
          INTO @DATA(lv_bstkd_e)
            UP TO 1 ROWS
         WHERE vbeln EQ @lv_memo.
      ENDSELECT.
      IF sy-subrc EQ 0.
        lv_concatenated_value = lv_concatenated_value && '-' && lv_bstkd_e.
      ENDIF.
* END OF: CHANGED BY: JABO_EXT DPO-11152 DS2K908567 3000000986
    ENDIF.

*BEGIN OF: CHANGED BY: JABO_EXT DPO-11265 DS2K908611 3000000994
    "Update VTREF as the Reference document from Delivery Number
*    IF lv_inv_num IS NOT INITIAL.
*      SELECT SINGLE vbeln, vtref
*        FROM vbrk
*        INTO @DATA(ls_vbrk)
*        WHERE vbeln = @lv_inv_num.
*      IF sy-subrc EQ 0.
*        "Only if Reference number is found and VTREF is missing from VBRK,
*        "the processing continues. UPDATE VBRK if not yet happened.
*        IF lv_xblnr IS NOT INITIAL AND ls_vbrk-vtref IS INITIAL
*         OR lv_bstkd_e IS NOT INITIAL AND ls_vbrk-vtref IS INITIAL. "BEGIN OF: CHANGED BY: JABO_EXT DPO-11152 DS2K908567 3000000986
*          lv_xblnr = COND #( WHEN lv_bstkd_e IS NOT INITIAL
*                              THEN lv_bstkd_e
*                             ELSE lv_xblnr ).
*          "END OF: CHANGED BY: JABO_EXT DPO-11152 DS2K908567 3000000986
*          CALL FUNCTION 'ENQUEUE_EVVBRKE'
*            EXPORTING
*              vbeln          = ls_vbrk-vbeln
*            EXCEPTIONS
*              foreign_lock   = 1
*              system_failure = 2
*              OTHERS         = 3.
*          IF sy-subrc EQ 0.
*            UPDATE vbrk                "#EC CI_DB_OPERATION_OK[2768887]
*              SET vtref = lv_xblnr
*              WHERE vbeln = ls_vbrk-vbeln.
*            IF sy-subrc EQ 0.
*              CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
*                EXPORTING
*                  wait = abap_true.
*
*            ENDIF.
*          ENDIF.
*
*          CALL FUNCTION 'DEQUEUE_EVVBRKE'
*            EXPORTING
*              vbeln = ls_vbrk-vbeln.
*        ENDIF.
*      ENDIF.
*    ENDIF.
*END OF: CHANGED BY: JABO_EXT DPO-11265 DS2K908611 3000000994

    "Update the document number of IDOC Segment E1EDK02 with QUALF value 044
    CLEAR ls_e1edk02.
    LOOP AT int_edidd ASSIGNING <lfs_edidd> WHERE segnam = lc_e1edk02. "#EC CI_STDSEQ
      DATA(lv_044_index) = sy-tabix.
      ls_e1edk02 = <lfs_edidd>-sdata.
      IF ls_e1edk02-qualf = lc_qualf_044.
        DATA(lv_found) = abap_true.
        ls_e1edk02-belnr = COND #( WHEN lv_xblnr IS INITIAL
                                    THEN lv_bstkd_e
                                   ELSE lv_xblnr ).
        <lfs_edidd>-sdata = ls_e1edk02.
      ENDIF.
    ENDLOOP.

    IF lv_found IS INITIAL.
      ADD 1 TO lv_044_index.
      CLEAR ls_e1edk02.
      ls_e1edk02-qualf = lc_qualf_044.
      ls_e1edk02-belnr = COND #( WHEN lv_xblnr IS INITIAL
                                    THEN lv_bstkd_e
                                   ELSE lv_xblnr ).

      INSERT VALUE #( segnam = lc_e1edk02
                      sdata = ls_e1edk02 ) INTO int_edidd INDEX lv_044_index.
    ENDIF.

    IF <lfs_edidd> IS ASSIGNED.
      UNASSIGN <lfs_edidd>.
    ENDIF.

    IF lv_concatenated_value IS NOT INITIAL.

      ASSIGN int_edidd[ segnam = lc_e1edkt1 ] TO <lfs_edidd>. "#EC CI_STDSEQ
      IF <lfs_edidd> IS ASSIGNED.
        CLEAR: ls_e1edkt1.
        ls_e1edkt1 = CONV #( <lfs_edidd>-sdata ).
        ls_e1edkt1-tdid = lc_zeco.
        <lfs_edidd>-sdata = ls_e1edkt1.
        UNASSIGN <lfs_edidd>.
      ELSE.
        CLEAR: ls_e1edkt1.
        ls_e1edkt1-tdid = lc_zeco.
        DO 3 TIMES.
          DATA(lv_index_temp) = sy-index.
          DATA(lv_index) = line_index( int_edidd[ segnam = SWITCH #( lv_index_temp WHEN 1 THEN lc_e1edk14
                                                                                   WHEN 2 THEN lc_e1edp01
                                                                                   WHEN 3 THEN lc_e1eds01 ) ] ). "#EC CI_STDSEQ
          IF lv_index NE 0.
            EXIT.
          ENDIF.
        ENDDO.
        lv_index = COND #( WHEN lv_index = 0 THEN lines( int_edidd[] ) ELSE lv_index ).
        INSERT VALUE #( segnam = lc_e1edkt1
                        sdata = ls_e1edkt1 ) INTO int_edidd INDEX lv_index.
      ENDIF.

      " Concatenating SAP Invoice number, FulfilmentId and '.pdf'
      lv_concatenated_value = lv_concatenated_value && lc_pdf.

      lv_index = line_index( int_edidd[ segnam = lc_e1edkt1 ] ). "#EC CI_STDSEQ

      WHILE strlen( lv_concatenated_value ) > 70.
        " Splitting the value into multiple lines
        lv_temp_tdline = lv_concatenated_value+0(70).
        SHIFT lv_temp_tdline LEFT DELETING LEADING space.
        lv_concatenated_value = lv_concatenated_value+70.

        ls_e1edkt2-tdline = lv_temp_tdline.

        ADD 1 TO lv_index.

        INSERT VALUE #( segnam = lc_e1edkt2
                        sdata  = ls_e1edkt2 )  INTO int_edidd INDEX lv_index.
      ENDWHILE.

      IF lv_concatenated_value IS NOT INITIAL.
        ls_e1edkt2-tdline = lv_concatenated_value.

        ADD 1 TO lv_index.
        INSERT VALUE #( segnam = lc_e1edkt2
                        sdata  = ls_e1edkt2 ) INTO int_edidd INDEX lv_index.
      ENDIF.
    ENDIF.
  ENDIF.
