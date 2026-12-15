*&---------------------------------------------------------------------*
*& Include          ZFI_BP_CONFIRMATION_FRM
*&---------------------------------------------------------------------*

*--------------------------------------------------------------------*
* F_CONFIRM
*--------------------------------------------------------------------*
* Routine to confirm the vendor at general or company level
*--------------------------------------------------------------------*
FORM f_confirm USING iv_vendornumber TYPE lifnr
                     iv_companycode TYPE bukrs.
  DATA lv_company TYPE char5 VALUE '-'.

  CHECK iv_vendornumber IS NOT INITIAL.

  "Paste paramaters to local variables
  DATA(lv_lifnr) = iv_vendornumber.
  DATA(lv_bukrs) = iv_companycode.

  IF lv_bukrs IS NOT INITIAL.
    lv_company = lv_company && lv_bukrs.
  ELSE.
    CLEAR lv_company.
  ENDIF.

  MESSAGE i001(00) WITH 'Transaction FK08 is called with: ' lv_lifnr lv_company INTO DATA(lv_tmp).
  PERFORM f_add_msg_log USING lv_tmp.

  "Fill Vendor
  PERFORM bdc_dynpro      USING 'SAPMF02K' '0505'.
  PERFORM bdc_field       USING 'BDC_CURSOR'
                                'RF02K-BUKRS'.
  PERFORM bdc_field       USING 'BDC_OKCODE'
                                '/00'.
  PERFORM bdc_field       USING 'RF02K-LIFNR'
                                lv_lifnr.

  IF lv_bukrs IS INITIAL.
    "Confirm Vendor centrally
    PERFORM bdc_dynpro      USING 'SAPMF02K' '0530'.
    PERFORM bdc_field       USING 'BDC_CURSOR'
                                  'RF02K-LIFNR'.
    PERFORM bdc_field       USING 'BDC_OKCODE'
                                  '=CONA'.
  ELSE.
    "Fill Company Code
    PERFORM bdc_field       USING 'RF02K-BUKRS'
                                  lv_bukrs.
    "Confirm Vendor at Company level
    PERFORM bdc_dynpro      USING 'SAPMF02K' '0530'.
    PERFORM bdc_field       USING 'BDC_CURSOR'
                                  'RF02K-LIFNR'.
    PERFORM bdc_field       USING 'BDC_OKCODE'
                                  '=CONB'.
  ENDIF.

  "Save transaction
  PERFORM bdc_dynpro      USING 'SAPMF02K' '0530'.
  PERFORM bdc_field       USING 'BDC_CURSOR'
                                'RF02K-LIFNR'.
  PERFORM bdc_field       USING 'BDC_OKCODE'
                                '=UPDA'.

  "Call transaction FK08
  PERFORM bdc_transaction USING 'FK08'.

ENDFORM.
*----------------------------------------------------------------------*
*        Start new screen                                              *
*----------------------------------------------------------------------*
FORM bdc_dynpro USING program dynpro.
  DATA ls_bdcdata TYPE bdcdata.

  ls_bdcdata-program  = program.
  ls_bdcdata-dynpro   = dynpro.
  ls_bdcdata-dynbegin = 'X'.
  APPEND ls_bdcdata TO gt_bdcdata.
ENDFORM.
*----------------------------------------------------------------------*
*        Insert field                                                  *
*----------------------------------------------------------------------*
FORM bdc_field USING fnam fval.
  DATA ls_bdcdata TYPE bdcdata.
  IF fval <> space.
    CLEAR ls_bdcdata.
    ls_bdcdata-fnam = fnam.
    ls_bdcdata-fval = fval.
    APPEND ls_bdcdata TO gt_bdcdata.
  ENDIF.
ENDFORM.
*----------------------------------------------------------------------*
* Call a new transaction according to input parameter IV_TCODE
* (FK08 - Vendor Confirmation)
*----------------------------------------------------------------------*
FORM bdc_transaction USING    iv_tcode    TYPE tcode.

  CONSTANTS: lc_ctumode_n    TYPE ctu_mode   VALUE 'N',    "Background Mode
             lc_ctu_update_l TYPE ctu_update VALUE 'L'.    "Local

* messages of call transaction
  DATA: lt_messtab TYPE wdkmsg_tty.

  DATA: lv_subrc           TYPE sy-subrc,
        lv_auth_check_text TYPE string,
        lv_ctu_mode        TYPE ctu_mode,
        lv_ctu_update      TYPE ctu_update.

  DATA: lx_auth_check TYPE REF TO cx_root.

  CHECK iv_tcode IS NOT INITIAL.
  CHECK gt_bdcdata[] IS NOT INITIAL.

*Paste Input/Output Parameters to local variables
  DATA(lv_tcode)   = iv_tcode.

* call transaction using
  TRY.
      "Init
      lv_ctu_mode   = lc_ctumode_n.
      lv_ctu_update = lc_ctu_update_l.

      CALL TRANSACTION lv_tcode WITH AUTHORITY-CHECK
                       USING gt_bdcdata[]
                       MODE   lv_ctu_mode
                       UPDATE lv_ctu_update
                       MESSAGES INTO lt_messtab[].
    CATCH cx_sy_authorization_error INTO lx_auth_check.
*     Authorization missing for user when executing transaction
      lv_auth_check_text = lx_auth_check->get_text( ).

      MESSAGE e001(00) WITH lv_tcode ' Authorization error: ' lv_auth_check_text  INTO DATA(ls_msg).
      PERFORM f_add_msg_log USING ls_msg.
  ENDTRY.

*Add call transaction messages to log table
  LOOP AT lt_messtab INTO DATA(ls_messtab).
    MESSAGE ID ls_messtab-msgid TYPE ls_messtab-msgtyp NUMBER ls_messtab-msgnr
      WITH ls_messtab-msgv1 ls_messtab-msgv2 ls_messtab-msgv3 ls_messtab-msgv4
      INTO ls_msg.
    PERFORM f_add_msg_log USING ls_msg.
  ENDLOOP.

ENDFORM.

*--------------------------------------------------------------------*
* F_ADD_MSG_LOG
*--------------------------------------------------------------------*
* Add message to the global table "GT_MSG_LOG" for later
*--------------------------------------------------------------------*
FORM f_add_msg_log USING iv_msgtxt TYPE string.

  DATA: ls_msg        TYPE bal_s_msg.

  " Message
  ls_msg = CORRESPONDING #( sy ).

  APPEND INITIAL LINE TO gt_msg_log ASSIGNING FIELD-SYMBOL(<lfs_msglog>).
  <lfs_msglog> = CORRESPONDING #( sy ).
  <lfs_msglog>-msgtext = iv_msgtxt.


ENDFORM.
*--------------------------------------------------------------------*
* F_DSIPLAY_MSG_LOG
*--------------------------------------------------------------------*
* Display runtime logs of the program (table GT_MSG_LOG)
*--------------------------------------------------------------------*
FORM f_display_msg_log.
  DATA lv_icon TYPE icon_l4.

  LOOP AT gt_msg_log INTO DATA(ls_msg_log).

    IF ls_msg_log-msgty = 'A' OR ls_msg_log-msgty = 'E'.
      lv_icon = '@0A@'. "Red icon
    ELSE.
      lv_icon = '@08@'. "Green icon
    ENDIF.

    CONDENSE ls_msg_log-msgtext.

    WRITE: / lv_icon AS ICON, space,
             ls_msg_log-msgty, space,
             ls_msg_log-msgid(5), space,
             ls_msg_log-msgno(3), space,
             ls_msg_log-msgtext.
  ENDLOOP.

ENDFORM.
