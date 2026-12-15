FUNCTION zfi_f110_process_00002040.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_REGUH) LIKE  REGUH STRUCTURE  REGUH
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_FINAA) LIKE  FINAA STRUCTURE  FINAA
*"----------------------------------------------------------------------
*&********************************************************************
*& Date: 12.02.2018    Modif. code : CGI-DCR1822     JROC            *
*& Modification: Echanger le nom de l'expéditeur par un              *
*&               expéditeur de substitution si existant              *
*&                                                                   *
*&********************************************************************
*& Date: 29.05.2019    Modif. code : CGI-DCR2951     RCAN            *
*& Modification: Modify the payment advice, when the paying company  *
*&   is OC04 or OC36 and when the vendor account group is ZPEF       *
*&                                                                   *
*&********************************************************************

* data declaration for address routines
  TYPE-POOLS szadr.
  DATA: l_addr1_complete TYPE szadr_addr1_complete,
        l_adsmtp_line    TYPE szadr_adsmtp_line.

  DATA: ls_zallca015t_01 TYPE zallca015t_01,
        l_zinput1        TYPE zallca015t_01-zinput1.
  CONSTANTS : lc_zcode   TYPE zallca015t_01-zcode   VALUE 'COR007',
              lc_zdomain TYPE zallca015t_01-zdomain VALUE 'FI',
              lc_zdata   TYPE zallca015t_01-zdata   VALUE 'PAYMT_MAIL'.

*Start of Insert RCAN29052019
  DATA:
   l_ktokk    TYPE lfa1-ktokk,
   l_zinput2  TYPE zallca015t_01-zinput1.

  CONSTANTS:
   lc_nocnf TYPE lfa1-ktokk  VALUE 'ZPEF',
   lc_cdfe  TYPE reguh-zbukr VALUE 'OC04',
   lc_cdmac TYPE reguh-zbukr VALUE 'OC36'.
*End of Insert RCAN29052019

* CGI-DCR1822 - Begin of Addition - 12.02.2018
  DATA: l_username  TYPE finaa-intuser,
        ls_address  TYPE bapiaddr3,
        ls_islocked TYPE bapislockd,
        ls_return   TYPE STANDARD TABLE OF bapiret2.
* CGI-DCR1822 - End of Addition - 12.02.2018

  l_zinput1 = i_reguh-zbukr.

*Start of Insert RCAN29052019
  SELECT SINGLE ktokk
           FROM lfa1
           INTO l_ktokk
          WHERE lifnr = i_reguh-lifnr.

  IF l_ktokk EQ lc_nocnf          "ZPEF - Employee Not CN/FR
 AND ( l_zinput1 EQ lc_cdfe OR    "OC04 - CD Far Eeast
       l_zinput1 EQ lc_cdmac ).   "OC36 - CD Macau

    l_zinput2 = l_ktokk.
    SELECT SINGLE *
      FROM zallca015t_01
      INTO ls_zallca015t_01
     WHERE zcode   = lc_zcode
       AND zdomain = lc_zdomain
       AND zdata   = lc_zdata
       AND zinput1 = l_zinput1
       AND zinput2 = l_zinput2.

  ELSE.
*End of Insert RCAN29052019

    "/SELECT : ZALLCA015T_01 : Table used to store parameters for DIOR
    SELECT SINGLE *
      FROM zallca015t_01
      INTO ls_zallca015t_01
     WHERE zcode   = lc_zcode
       AND zdomain = lc_zdomain
       AND zdata   = lc_zdata
       AND zinput1 = l_zinput1.

  ENDIF.        "(+)RCAN29052019

  IF sy-subrc = 0.

* default: print payment advice
    c_finaa-nacha = '1'.

* check that address number is available
    IF NOT i_reguh-zadnr IS INITIAL.

*   read complete address of vendor/customer
      CALL FUNCTION 'ADDR_GET_COMPLETE'
        EXPORTING
          addrnumber     = i_reguh-zadnr
        IMPORTING
          addr1_complete = l_addr1_complete
        EXCEPTIONS
          OTHERS         = 4.

      IF sy-subrc EQ 0.

*     check that internet address is available
        READ TABLE l_addr1_complete-adsmtp_tab INTO l_adsmtp_line INDEX 1.
        IF sy-subrc EQ 0
        AND NOT l_adsmtp_line-adsmtp-smtp_addr IS INITIAL.

*       choose message type 'I'nternet and fill email address
          c_finaa-nacha = 'I'.
          c_finaa-intad = l_adsmtp_line-adsmtp-smtp_addr.
          c_finaa-mail_body_text = ls_zallca015t_01-zoutput1.

* CGI-DCR1822 - Begin of Addition - 12.02.2018
          CLEAR:  l_username,
                  ls_address,
                  ls_islocked,
                  ls_return.

          "Recherche de l'expéditeur de substitution
          SELECT SINGLE valchar1
            INTO l_username
            FROM zbc_activation
            WHERE task = 'MAIL'
            AND   key1 = 'F110'
            AND   key2 = sy-uname.

          IF sy-subrc = 0.
            CALL FUNCTION 'BAPI_USER_GET_DETAIL'
              EXPORTING
                username = l_username
              IMPORTING
                address  = ls_address
                islocked = ls_islocked
              TABLES
                return   = ls_return.

            IF sy-subrc = 0
              AND ls_address-e_mail IS NOT INITIAL
              AND ls_islocked-local_lock = 'U'"Unlocked User
              AND ls_islocked-glob_lock = 'U'."Unlocked User
              "Remplacement de l'expéditeur par un substit
              c_finaa-intuser = l_username.
            ENDIF.
          ENDIF.
* CGI-DCR1822 - End of Addition - 12.02.2018
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.

ENDFUNCTION.
