*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:       3000002563
* TR:          DS2K916959
* Developer:   JJAM_EXT
* Date:        23.03.2026
* Description: DPO-19774 - R7 - I_1020 - France eInvoicing
*              This FM is used for Message Type INVOIC - IDOC Type
*              INVOIC02 with extension ZEINVOIC02 and process code
*              ZEINVOIC
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:       3000003026
* TR:          DS2K920470
* Developer:   JJAM_EXT
* Date:        20.07.2026
* Description: R7 - I_1020 - UAE eInvoicing
*----------------------------------------------------------------------*
* Charm:       3000003026
* TR:          DS2K920470
* Developer:   CCUS_EXT
* Date:        21.08.2026
* Description: R7 - I_1020 - UAE eInvoicing
*----------------------------------------------------------------------*
* Charm:       3000003026
* TR:          DS2K920470
* Developer:   CCUS_EXT
* Date:        03.09.2026
* Description: R7 - I_1020 - FR eInvoicing - BRM-434
*----------------------------------------------------------------------*
* Charm:       3000003170:
* TR:          DS2K921386 WB; DS2K921388 - CU
* Developer:   CCUS_EXT
* Date:        18.09.2026
* Description: [R7.2][FIN[I_1020] E-invoicing UAE V2
*             Update ZE1ED_ADDTLGR,ZE1ED_PARTIES_S and ZE1ED_HEADER
*----------------------------------------------------------------------*
* Charm:       3000003215
* TR:          DS2K921414 WB; DS2K921416 - CU
* Developer:   CCUS_EXT
* Date:        18.09.2026
* Description: [R7.2][FIN[I_1020]  E-invoicing UAE New Fields FTZ
*             Update ZE1ED_ADDTLGR,ZE1ED_PARTIES_S and ZE1ED_HEADER
*----------------------------------------------------------------------*
* Charm:       3000003231
* TR:           DS2K921548
* Developer:   CCUS_EXT
* Date:        23.09.2026
* Description: [R7.2][FIN[I_1020] :  E-invoicing UAE
*----------------------------------------------------------------------*
* Charm:       3000003236
* TR:           DS2K921601
* Developer:   CCUS_EXT
* Date:        25.09.2026
* Description: [R7.2][FIN[I_1020] :E-invoicing UAE - VAT rate update
*----------------------------------------------------------------------*
* Charm:       3000003299
* TR:          DS2K922090
* Developer:   CCUS_EXT
* Date:        19.10.2026
* Description: [R7.2][FIN[I_1020] :E-invoicing FR - NRT VAT 0%
*----------------------------------------------------------------------*
* Charm:       3000003364
* TR:          DS2K922653 WB; DS2K922655 CU
* Developer:   CCUS_EXT
* Date:        03.11.2026
* Description: R7.2][FIN][I_1020] Address for EDICOM for UAE ( BY and DP )
*----------------------------------------------------------------------*
* Charm:       3000003384
* TR:          DS2K922841 WB
* Developer:   XBRA_EXT
* Date:        12.11.2026
* Description: [R7.2][FIN][I_1020] Changes to Ship-to Party for UAE
*----------------------------------------------------------------------*
FUNCTION z_fi_i1020_einvoic.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(OBJECT) LIKE  NAST STRUCTURE  NAST
*"     VALUE(CONTROL_RECORD_IN) LIKE  EDIDC STRUCTURE  EDIDC
*"  EXPORTING
*"     VALUE(CONTROL_RECORD_OUT) LIKE  EDIDC STRUCTURE  EDIDC
*"     VALUE(OBJECT_TYPE) LIKE  WFAS1-ASGTP
*"  TABLES
*"      INT_EDIDD STRUCTURE  EDIDD
*"----------------------------------------------------------------------

  DATA:
    lt_edidd   TYPE STANDARD TABLE OF edidd,
    lt_const   TYPE zfi_i1020_rules_t,
    ls_e1edk01 TYPE e1edk01,
    ls_e1edka1 TYPE e1edka1,
    ls_e1edk04 TYPE e1edk04,
    ls_e1edp01 TYPE e1edp01,
    ls_e1edp04 TYPE e1edp04,
    ls_e1edp05 TYPE e1edp05,
    ls_e1edp26 TYPE e1edp26,
    ls_e1edp02 TYPE e1edp02,
    lv_vbeln   TYPE vbrp-vbeln,
    lv_posex   TYPE e1edp01-posex,
    lv_netpr   TYPE  ekpo-netpr,
    lv_waers   TYPE tcurc-waers,
    lv_amount  TYPE wmto_s-amount.

  CONSTANTS:
    lc_e1edk01  TYPE edidd-segnam  VALUE 'E1EDK01',
    lc_e1edka1  TYPE edidd-segnam  VALUE 'E1EDKA1',
    lc_e1edk04  TYPE edidd-segnam  VALUE 'E1EDK04',
    lc_e1edp01  TYPE edidd-segnam  VALUE 'E1EDP01',
    lc_e1edp04  TYPE edidd-segnam  VALUE 'E1EDP04',
    lc_e1edp05  TYPE edidd-segnam  VALUE 'E1EDP05',
    lc_e1edp26  TYPE edidd-segnam  VALUE 'E1EDP26',
    lc_e1edp02  TYPE edidd-segnam  VALUE 'E1EDP02',
    lc_001      TYPE e1edp26-qualf VALUE '001',
    lc_002      TYPE e1edp26-qualf VALUE '002',
    lc_parvw_rs TYPE parvw VALUE 'RS'. "PI

  "Call standard FM to process Outbound IDOC for Invoice
  CALL FUNCTION 'IDOC_OUTPUT_INVOIC'
    EXPORTING
      object                        = object
      control_record_in             = control_record_in
    IMPORTING
      control_record_out            = control_record_out
      object_type                   = object_type
    TABLES
      int_edidd                     = int_edidd
    EXCEPTIONS
      error_message_received        = 1
      data_not_relevant_for_sending = 2
      OTHERS                        = 3.
  IF sy-subrc EQ 0.

    DATA(lo_obj) = NEW zcl_fi_i1020_einvoice_util( ).
    IF lo_obj IS NOT BOUND.
      RETURN.
    ENDIF.

    "We will now append the custom segments/extension for this IDOC
    DATA(lv_pos) = 0.
    LOOP AT int_edidd ASSIGNING FIELD-SYMBOL(<lfs_edidd>).
      CASE <lfs_edidd>-segnam.
        WHEN lc_e1edk01.
          "Get SDATA to be used for later segment
          ls_e1edk01 = <lfs_edidd>-sdata.
          "Billing Doc No.
          DATA(lv_docnum)  = CONV vbeln_vf( ls_e1edk01-belnr ).

          "Get billing document header and item details
          lo_obj->get_billing_data(
            EXPORTING
              i_vbeln        = lv_docnum
            IMPORTING
              es_billing_hdr = DATA(ls_billing)
              et_billing_itm = DATA(lt_billing_itm) ).

          lo_obj->get_criteria_table(
            EXPORTING
              i_salesorg = ls_billing-vkorg
              i_vtweg    = ls_billing-vtweg
              i_spart    = ls_billing-spart
            IMPORTING
              et_rules   = lt_const[] ).

* --> BEGIN OF INSERT CCUS_EXT DS2K921414 18.09.2026
          IF ls_billing-waerk NE lo_obj->gv_curr_key
            AND lo_obj->g_country EQ lo_obj->c_uae.
            ls_e1edk01-wkurs = ls_billing-kurrf.
            CONDENSE ls_e1edk01-wkurs.
          ELSE.
            CLEAR ls_e1edk01-wkurs.
          ENDIF.
* <-- END OF INSERT CCUS_EXT DS2K921414 18.09.2026

          "Append E1EDK01 segment to internal table
          APPEND VALUE #( segnam = lc_e1edk01
                          sdata  = ls_e1edk01 ) TO lt_edidd.

          lo_obj->add_header_info(
            EXPORTING
              is_vbrk  = ls_billing
              it_vbrp  = lt_billing_itm
            CHANGING
              mt_edidd = lt_edidd ).

        WHEN lc_e1edka1.
          "Get SDATA to be used for later segment
          ls_e1edka1 = <lfs_edidd>-sdata.

* "--> BEGIN OF ADDITION BY CCUS_EXT DS2K922653  03.11.2026
        DATA(ls_billto) = VALUE #( lo_obj->gt_tvarvc[ name = lo_obj->c_address
                                                      high  = ls_billing-bukrs ] OPTIONAL ).
        IF ls_billto IS NOT INITIAL AND
           ls_e1edka1-parvw = 'AG'.
          "Get the BY address from Bill-to(Legal) address
          ls_e1edka1 = VALUE #( int_edidd[ segnam = lc_e1edka1
                                           sdata(2) = ls_billto-low ]-sdata OPTIONAL ). "RE
          ls_e1edka1-parvw = 'AG'.
        ENDIF.
* "<-- END OF ADDITION BY CCUS_EXT DS2K922653  03.11.2026

          DATA(lv_parvw_old) = ls_e1edka1-parvw.
          DATA(lv_parvw_new) = VALUE #( lt_const[ name     = lo_obj->c_parties_qualifier "#EC CI_SORTSEQ
                                                  salesorg = ls_billing-vkorg
                                                  districh = ls_billing-vtweg
                                                  division = ls_billing-spart
                                                  criteria = ls_e1edka1-parvw ]-value OPTIONAL ).
          IF lv_parvw_new IS NOT INITIAL.
            ls_e1edka1-parvw = lv_parvw_new.
          ENDIF.

* --> BEGIN OF INSERT CCUS_EXT DS2K921414 18.09.2026
          "Update 'RG' to 'DP' Partner function
          DATA(ls_parvw_rg) = VALUE #( lo_obj->gt_tvarvc[ name = lo_obj->c_parvw
                                                          low(4) = ls_billing-bukrs ] OPTIONAL ).
          IF ls_parvw_rg-high IS NOT INITIAL
            AND ls_parvw_rg-low+5(2) EQ ls_e1edka1-parvw
              AND ls_billing-land1 NE lo_obj->c_land1_uae
               AND lo_obj->g_country EQ lo_obj->c_uae.
* "--> BEGIN OF ADDITION BY CCUS_EXT DS2K922653  05.11.2026
*              "For Export UAE, get the DP address from Ship-to
              ls_e1edka1 = VALUE #( int_edidd[ segnam = lc_e1edka1
                                               sdata(2) = 'WE' ]-sdata OPTIONAL ). "WE
* "--> BEGIN OF ADDITION BY XBRA_EXT DS2K922841 12.11.2026
              IF ls_e1edka1 IS INITIAL.
                ls_e1edka1 = VALUE #( int_edidd[ segnam = lc_e1edka1
                                                 sdata(2) = 'AG' ]-sdata OPTIONAL ). "AG
              ENDIF.
* "<-- END OF ADDITION BY XBRA_EXT DS2K922841  12.11.2026
* "<-- END OF ADDITION BY CCUS_EXT DS2K922653  05.11.2026
              ls_e1edka1-parvw = ls_parvw_rg-high.
          ENDIF.
* < END OF INSERT CCUS_EXT DS2K921414 18.09.2026

          APPEND VALUE #( segnam = lc_e1edka1
                          sdata  = ls_e1edka1 ) TO lt_edidd.

          lo_obj->add_parties_info(
            EXPORTING
              i_partner = lv_parvw_old
              is_vbrk   = ls_billing
            CHANGING
              mt_edidd  = lt_edidd ).

          CLEAR: lv_parvw_old,
                 lv_parvw_new.

        WHEN lc_e1edk04.
          "Get SDATA to be used for later segment
          ls_e1edk04 = <lfs_edidd>-sdata.

          DATA(lv_mwskz) = VALUE #( lt_const[ name     = lo_obj->c_tax_category "#EC CI_SORTSEQ
                                              salesorg = ls_billing-vkorg
                                              districh = ls_billing-vtweg
                                              division = ls_billing-spart
                                              criteria = ls_e1edk04-mwskz ]-value OPTIONAL ).
          IF lv_mwskz IS NOT INITIAL.
            ls_e1edk04-mwskz = lv_mwskz.
          ENDIF.
*          "--> BEGIN OF CHANGE BY CCUS_EXT DS2K922090 19.10.2026
          ls_e1edk04-msatz = COND #( WHEN " ls_e1edk04-msatz = '0' THEN space "+CCUS_EXT DS2K921414 21.09.2026
                                           lo_obj->g_country = lo_obj->c_uae
                                       AND ls_e1edk04-msatz = '0' THEN space
*          "<--END OF CHANGE BY CCUS_EXT DS2K922090 19.10.2026
*                                 "--> BEGIN OF ADDITION BY CCUS_EXT DS2K921601 25.09.2026
                                    "IF THE VALUE HAS DECIMAL POINT...
                                      "THEN GET ONLY THE WHOLE NUMBER
                                     ELSE |{ trunc( ls_e1edk04-msatz ) }|
*                                 "<-- END OF ADDITION BY CCUS_EXT DS2K921601 25.09.2026
                                       ).

          APPEND VALUE #( segnam = lc_e1edk04
                          sdata  = ls_e1edk04 ) TO lt_edidd.

          lo_obj->add_tax_info(
            EXPORTING
              is_vbrk  = ls_billing
            CHANGING
              mt_edidd = lt_edidd ).
          CLEAR lv_mwskz.

* BEGIN OF INSERT JJAM_EXT DS2K920470 20.07.2026
          lo_obj->add_foreign_curr(
            EXPORTING
              is_vbrk  = ls_billing
              it_vbrp  = lt_billing_itm
            CHANGING
              mt_edidd = lt_edidd ).
* END OF INSERT JJAM_EXT DS2K920470 20.07.2026
        WHEN lc_e1edp01.
          "Get SDATA to be used for later segment
          CLEAR lv_posex.
          ls_e1edp01 = <lfs_edidd>-sdata.
          lv_posex   = ls_e1edp01-posex.

          ls_e1edp01-posex = lv_pos = lv_pos + 1.
          CONDENSE ls_e1edp01-posex NO-GAPS.

          IF lo_obj->g_country = lo_obj->c_uae.
            DATA(lv_menee) = VALUE #( lt_const[ name    = lo_obj->c_line_quantity_unit_code "#EC CI_SORTSEQ
                                                salesorg = ls_billing-vkorg
                                                districh = ls_billing-vtweg
                                                division = ls_billing-spart
                                                criteria = ls_e1edp01-menee ]-value OPTIONAL ).
            ls_e1edp01-menee = condense( lv_menee ).
          ENDIF.
          APPEND VALUE #( segnam = lc_e1edp01
                          sdata  = ls_e1edp01 ) TO lt_edidd.

* BEGIN OF INSERT JJAM_EXT DS2K920470 20.07.2026
          lo_obj->add_item_addtl_lines(
            EXPORTING
              is_vbrk  = ls_billing
            CHANGING
              mt_edidd = lt_edidd ).
* END OF INSERT JJAM_EXT DS2K920470 20.07.2026
*--> BEGIN OF INSERT CCUS_EXT DS2K920470 19.08.2026
        WHEN lc_e1edp02.
          "Check if SO or STO - to be used in later
          ls_e1edp02 = <lfs_edidd>-sdata.

          IF ls_e1edp02-qualf = lc_002.
            DATA(ls_e1edp02_002) = ls_e1edp02.
          ENDIF.

          APPEND VALUE #( segnam = lc_e1edp02
                          sdata  = ls_e1edp02 ) TO lt_edidd.

        WHEN lc_e1edp26.

          ls_e1edp26 = <lfs_edidd>-sdata.

          CASE ls_e1edp26-qualf.

            WHEN lc_001 OR lc_002.

              IF ls_e1edp02_002 IS NOT INITIAL.
                  DATA(ls_vbrp) = VALUE #( lt_billing_itm[ vbeln = ls_billing-vbeln"#EC CI_SORTSEQ
                                                           aubel = ls_e1edp02_002-belnr
                                                           aupos = ls_e1edp02_002-zeile ] OPTIONAL ).

                IF ls_vbrp IS NOT INITIAL.
                  IF ls_e1edp26-qualf = lc_001.
                    IF abs( ls_vbrp-netwr ) > 0.
                      lv_netpr =  ls_vbrp-netwr / ls_vbrp-fkimg.
                    ENDIF.
                  ELSEIF ls_e1edp26-qualf = lc_002.
                    lv_netpr = ls_vbrp-netwr.
                  ENDIF.
*                 --> BEGIN OF ADDITION BY CCUS_EXT DS2K921548 23.09.2026
                  "COnvert amount based on currency
                  lv_amount = lv_netpr.
                  CLEAR lv_netpr.
                  lv_netpr = lo_obj->convert_currency_amount( im_currency = ls_billing-waerk
                                                              im_amount_internal = lv_amount ).
                  IF sy-subrc EQ 0.
                     "IF THE VALUE HAS 0 DECIMAL POINT...
                    IF frac( lv_netpr ) = 0.
                       "THEN GET ONLY THE WHOLE NUMBER
                      ls_e1edp26-betrg = |{ trunc( lv_netpr ) }|.
                    ELSE.
                      ls_e1edp26-betrg = lv_netpr.
                    ENDIF.
                  ENDIF.
*                 <-- END OF ADDITION BY CCUS_EXT DS2K921548 23.09.2026
                  CONDENSE ls_e1edp26-betrg.
                ENDIF.
              ENDIF.

            WHEN OTHERS.

          ENDCASE.

          APPEND VALUE #( segnam = lc_e1edp26
                          sdata  = ls_e1edp26 ) TO lt_edidd.
*<-- END OF INSERT CCUS_EXT DS2K920470 19.08.2026
        WHEN lc_e1edp05.
          ls_e1edp05 = <lfs_edidd>-sdata.

          lv_mwskz = VALUE #( lt_const[ name     = lo_obj->c_tax_category "#EC CI_SORTSEQ
                                        salesorg = ls_billing-vkorg
                                        districh = ls_billing-vtweg
                                        division = ls_billing-spart
                                        criteria = ls_e1edp05-mwskz ]-value OPTIONAL ).
          IF lv_mwskz IS NOT INITIAL.
            ls_e1edp05-mwskz = lv_mwskz.
          ENDIF.

          APPEND VALUE #( segnam = lc_e1edp05
                          sdata  = ls_e1edp05 ) TO lt_edidd.
          CLEAR lv_mwskz.

        WHEN lc_e1edp04.
          "Get SDATA to be used for later segment
          ls_e1edp04 = <lfs_edidd>-sdata.

          lv_mwskz = VALUE #( lt_const[ name     = lo_obj->c_tax_category "#EC CI_SORTSEQ
                                        salesorg = ls_billing-vkorg
                                        districh = ls_billing-vtweg
                                        division = ls_billing-spart
                                        criteria = ls_e1edp04-mwskz ]-value OPTIONAL ).
          IF lv_mwskz IS NOT INITIAL.
            ls_e1edp04-mwskz = lv_mwskz.
          ENDIF.

*          "--> BEGIN OF CHANGE BY CCUS_EXT DS2K922090 19.10.2026
          ls_e1edp04-msatz = COND #( WHEN "ls_e1edp04-msatz = '0' THEN space  "+CCUS_EXT DS2K921414 18.09.2026
                                           lo_obj->g_country = lo_obj->c_uae
                                       AND ls_e1edp04-msatz = '0' THEN space
*          "<--END OF CHANGE BY CCUS_EXT DS2K922090 19.10.2026
                                      "IF THE VALUE HAS DECIMAL POINT...
                                       "THEN GET ONLY THE WHOLE NUMBER
                                       ELSE |{ trunc( ls_e1edp04-msatz ) }|
                                       ).

          APPEND VALUE #( segnam = lc_e1edp04
                          sdata  = ls_e1edp04 ) TO lt_edidd.
*        -->BEGIN OF CHANGE BY CCUS_EXT BRM-434 03.09.2026
         IF lo_obj->g_country = lo_obj->c_fra
           AND lo_obj->gs_salesorder_hdr-vbeln = VALUE #( lt_billing_itm[ 1 ]-aubel OPTIONAL ).
          "this segment is applicable only for FR Sales Order
*       <--END OF CHANGE BY CCUS_EXT BRM-434 03.09.2026
          lo_obj->add_line_properties(
            EXPORTING
              i_posex   = lv_posex
              is_vbrk   = ls_billing
              it_vbrp   = lt_billing_itm
            CHANGING
              mt_edidd  = lt_edidd ).
          ENDIF. "+CCUS_EXT BRM-434 03.09.2026
          CLEAR lv_mwskz.

        WHEN OTHERS.
          "Append other segments to internal table
          APPEND <lfs_edidd> TO lt_edidd.
      ENDCASE.
    ENDLOOP.

    IF lt_edidd IS NOT INITIAL.
      "Pass value of rebuilt EDIDD to original table
      int_edidd[] = lt_edidd[].
      CLEAR lt_edidd[].
    ENDIF.
  ENDIF.
ENDFUNCTION.                                             "#EC CI_VALPAR
