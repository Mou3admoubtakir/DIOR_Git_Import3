FUNCTION zfi_150_process_00001040.
*"----------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_KNA1) LIKE  KNA1 STRUCTURE  KNA1
*"     VALUE(I_KNB1) LIKE  KNB1 STRUCTURE  KNB1
*"     VALUE(I_LFA1) LIKE  LFA1 STRUCTURE  LFA1
*"     VALUE(I_LFB1) LIKE  LFB1 STRUCTURE  LFB1
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"     VALUE(I_F150D2) LIKE  F150D2 STRUCTURE  F150D2
*"     VALUE(I_T047E) LIKE  T047E STRUCTURE  T047E
*"     VALUE(I_UPDATE) LIKE  BOOLE-BOOLE
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FINAA) LIKE  FINAA STRUCTURE  FINAA
*"     VALUE(C_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     VALUE(C_ARCHIVE_INDEX) LIKE  TOA_DARA STRUCTURE  TOA_DARA
*"       DEFAULT SPACE
*"     VALUE(C_ARCHIVE_PARAMS) LIKE  ARC_PARAMS STRUCTURE  ARC_PARAMS
*"       DEFAULT SPACE
*"----------------------------------------------------------------------

*&----------------------------------------------------------------------
*&  FM            : ZFI_150_PROCESS_00001040
*&  Title         : Relance client FI
*&  Author        : Yves Savang (YSAV_EXT)
*&  Creation Date : 17.03.2020
*&----------------------------------------------------------------------
*& Purpose of this function module
*& -----------------------
*&
*&
*&
*&**********************************************************************
************************************************************************
* Revision History
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date Changed | Reference / Description
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 17.03.2020   | DCR3196: creation
*&               |
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 15.10.2021   | DCR5662: +filled INTAD_CC address
*&               |              | (carbon copy)
*&               |              | with sender email address.
*&               |              | Ref.: YSAV_DCR5662
*&---------------------------------------------------------------------*

  DATA: lv_spras TYPE kna1-spras,
        lv_adrnr TYPE kna1-adrnr,
        lv_smtp_addr TYPE adr6-smtp_addr,
        lv_title TYPE string,
        lv_title_spool TYPE string,

        lt_zallca015t_01 TYPE TABLE OF zallca015t_01,
        ls_zallca015t_01 TYPE zallca015t_01,

        lv_mail_body_text TYPE string,
        lv_sender_email TYPE string.

* Récupération
  SELECT SINGLE smtp_addr INTO lv_smtp_addr
    FROM adr6
    WHERE addrnumber = i_kna1-adrnr.
  IF sy-subrc EQ 0.
    TRANSLATE lv_smtp_addr TO LOWER CASE. "YSAV_DCR5662 ++
  ENDIF.

* TDTITLE : titre de l'email
* TDCOVTITLE : titre nom du spool

*  IF i_mhnk-gmvdt IS INITIAL.
  IF i_mhnk-mahns < 4 .
* Cas relance
    IF i_kna1-spras EQ 'F'.
      CONCATENATE i_kna1-kunnr
                  i_kna1-name1(28)
                  'Relance'
                  i_mhnk-mahns INTO lv_title SEPARATED BY space.
    ELSE.
      CONCATENATE i_kna1-kunnr
                  i_kna1-name1(28)
                  'Reminder'
                  i_mhnk-mahns INTO lv_title SEPARATED BY space.
    ENDIF.

** Cas relance et envoi d'email
    IF i_update EQ 'X' AND lv_smtp_addr IS NOT INITIAL.

      SELECT * FROM zallca015t_01
        INTO TABLE lt_zallca015t_01
        WHERE zcode = 'COR008'
             AND zdomain = 'FI'
             AND zinput1 = i_mhnk-bukrs.
      IF sy-subrc EQ 0.
        READ TABLE lt_zallca015t_01 INTO ls_zallca015t_01
          WITH KEY zdata = 'DUNN_MAIL'.
        IF sy-subrc EQ 0.
          lv_mail_body_text = ls_zallca015t_01-zoutput1.
        ENDIF.

        CLEAR ls_zallca015t_01.
        READ TABLE lt_zallca015t_01 INTO ls_zallca015t_01
          WITH KEY zdata = 'DUNN_SEND'.
        IF sy-subrc EQ 0.
          lv_sender_email = ls_zallca015t_01-zoutput1.
          TRANSLATE lv_sender_email TO LOWER CASE. "YSAV_DCR5662 ++
        ENDIF.

      ENDIF.

      c_finaa-nacha           = 'I'.              "Transmission Medium for Correspondence
      c_finaa-intad           = lv_smtp_addr.     "Recipient email address
      c_finaa-mail_send_addr  = lv_sender_email.  "Sender email address
      c_finaa-intad_cc        = lv_sender_email.  "Carbon Copy email address "YSAV_DCR5662 ++
      c_finaa-mail_body_text  = lv_mail_body_text."Email body text
      c_finaa-mail_importance = '1'.              "Email importance
      c_finaa-intuser         = sy-uname.

      c_itcpo-tdtitle = lv_title.

    ELSE.
** Cas spool hors mise en demeure
      c_finaa-nacha = '1'.
*      c_finaa-intad = lc_email_adress.
*      c_finaa-mail_body_text = lc_mail_body_text.
*      c_finaa-mail_importance = '1'.
*      c_finaa-intuser = sy-uname.
*      c_finaa-mail_send_addr = lc_sender_email.

      c_itcpo-tdtitle = lv_title.
      IF sy-langu EQ 'F'.
        CONCATENATE i_mhnk-bukrs
                    '-'
                    'Relance'
                    '-'
                    i_kna1-kunnr INTO c_itcpo-tdcovtitle SEPARATED BY space.
*        c_itcpo-tdcovtitle = 'Relance'.
      ELSE.
        CONCATENATE i_mhnk-bukrs
                    '-'
                    'Dunning'
                    '-'
                    i_kna1-kunnr INTO c_itcpo-tdcovtitle SEPARATED BY space.
*        c_itcpo-tdcovtitle = 'Dunning'.
      ENDIF.
      c_itcpo-tddest = 'PDF'.
      c_itcpo-tdnewid = 'X'.
*      c_itcpo-tddataset = 'SCRIPT'.
*      c_itcpo-tdsuffix1 = 'IMPR'.
*      c_itcpo-tdsuffix2 = sy-uname.
*      c_itcpo-tdimmed = 'X'.
      c_itcpo-tdarmod = '1'.

    ENDIF.
  ELSE.
* Cas spool de mise en demeure
    IF i_kna1-spras EQ 'F'.
      CONCATENATE i_kna1-kunnr
                  i_kna1-name1
                  'Mise en demeure' INTO lv_title SEPARATED BY space.
      lv_title = 'Mise en demeure'.
    ELSE.
      CONCATENATE i_kna1-kunnr
                  i_kna1-name1
                  'Formal notice' INTO lv_title SEPARATED BY space.
      lv_title = 'Formal notice'.
    ENDIF.

    c_finaa-nacha = '1'.
    c_itcpo-tdtitle = lv_title.

    IF sy-langu EQ 'F'.
      CONCATENATE i_mhnk-bukrs
                  '-'
                  'Mise en demeure'
                  '-'
                  i_kna1-kunnr INTO c_itcpo-tdcovtitle SEPARATED BY space.
*      c_itcpo-tdcovtitle = 'Mise en demeure'.
    ELSE.
      CONCATENATE i_mhnk-bukrs
                  '-'
                  'Formal notice'
                  '-'
                  i_kna1-kunnr INTO c_itcpo-tdcovtitle SEPARATED BY space.
*      c_itcpo-tdcovtitle = 'Formal notice'.
    ENDIF.
    c_itcpo-tddest = 'PDF'.
    c_itcpo-tdnewid = 'X'.
*    c_itcpo-tddataset = 'SCRIPT'.
*    c_itcpo-tdsuffix1 = 'IMPR'.
*    c_itcpo-tdsuffix2 = sy-uname.
*    c_itcpo-tdimmed = 'X'.
    c_itcpo-tdarmod = '1'.
  ENDIF.

ENDFUNCTION.
