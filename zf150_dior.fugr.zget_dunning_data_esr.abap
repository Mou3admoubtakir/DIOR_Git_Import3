FUNCTION ZGET_DUNNING_DATA_ESR.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_F150D) LIKE  F150D STRUCTURE  F150D
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"  EXPORTING
*"     VALUE(E_BNKA) LIKE  BNKA STRUCTURE  BNKA
*"     VALUE(E_SADR) LIKE  SADR STRUCTURE  SADR
*"  TABLES
*"      T_MHND STRUCTURE  MHND
*"  CHANGING
*"     VALUE(C_F150D_ESR) LIKE  F150D_ESR STRUCTURE  F150D_ESR
*"  EXCEPTIONS
*"      NO_ESR_APPLICABLE
*"      NO_BUKRS
*"      NO_ADRS
*"      NO_BANK
*"      AMOUNT_TO_LARGE
*"--------------------------------------------------------------------
  PERFORM CHECK_ESR     USING    I_MHNK-BUKRS I_F150D I_MHNK-APPLK
                        CHANGING T049E E_SADR E_BNKA.
  PERFORM GET_ESR_REF   TABLES   T_MHND
                        USING    I_MHNK T049E
                        CHANGING C_F150D_ESR.
  PERFORM GET_ESR_LINE  USING    T049E I_F150D
                        CHANGING C_F150D_ESR.



ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  CHECK_ESR
*&---------------------------------------------------------------------*
*       Test if there are any entrys in t049e for this bukrs
*----------------------------------------------------------------------*
*      -->I_MHNK-bukrs                                                 *
*----------------------------------------------------------------------*
FORM CHECK_ESR USING    I_BUKRS LIKE MHNK-BUKRS
                        I_F150D LIKE F150D
                        I_APPLK LIKE MHNK-APPLK
               CHANGING E_T049E LIKE T049E
                        E_SADR  LIKE SADR
                        E_BNKA  LIKE BNKA.
* declaration
  DATA: SELECTION LIKE ADDR1_SEL,
        ADDRESS_VALUE LIKE ADDR1_VAL,
        H_T001 LIKE T001.
* check if 'esr' is applicable

 SELECT  * FROM T049E INTO  E_T049E
                WHERE BUKRS = I_BUKRS AND XMESR = 'X'
                                      AND APPLK = I_APPLK.
    IF E_T049E-NOTAKT = SPACE.
      EXIT.
    ENDIF.
  ENDSELECT.
  IF SY-SUBRC <> 0.
   SELECT * FROM T049E INTO  E_T049E
                      WHERE BUKRS = I_BUKRS AND XMESR = 'X'
                                            AND APPLK = space.
     IF E_T049E-NOTAKT = SPACE.
       EXIT.
     ENDIF.
    ENDSELECT.
    if sy-subrc <> 0.
      RAISE NO_ESR_APPLICABLE.
    ENDIF.
  ENDIF.
  IF E_T049E-NOTAKT = 'X'.
    MESSAGE E223 WITH BKPF-BUKRS RAISING NO_BUKRS.
  ENDIF.

* determine address id for sender
  SELECT SINGLE * FROM T001 INTO H_T001 WHERE BUKRS = I_BUKRS.
  IF SY-SUBRC = 0.
*   select single * from sadr where adrnr = t001-adrnr
*                             and   natio = ' '.

    SELECTION-ADDRNUMBER = H_T001-ADRNR.
    CALL FUNCTION 'ADDR_GET'
      EXPORTING
        ADDRESS_SELECTION = SELECTION
        ADDRESS_GROUP     = 'CA01'
      IMPORTING
        ADDRESS_VALUE     = ADDRESS_VALUE
        SADR              = E_SADR
      EXCEPTIONS
        ADDRESS_NOT_EXIST = 1
        OTHERS            = 2.
  ELSE.
    MESSAGE E224 WITH I_BUKRS RAISING NO_ADRS.
  ENDIF.

* determine bank address
  IF E_T049E-VERFA EQ '04'             "Nur für BESR
  OR E_T049E-VERFA EQ '08'.            "und BESR+
    SELECT SINGLE * FROM BNKA INTO E_BNKA
                              WHERE BANKS = H_T001-LAND1
                              AND   BANKL = E_T049E-BANKL.
    IF SY-SUBRC NE 0.
      MESSAGE E225 WITH E_T049E-BANKL RAISING NO_BANK.
    ENDIF.
  ENDIF.

* check amount for esr procedure
  IF E_T049E-VERFA EQ '01'.            "ESR 5-stellig
*    IF I_F150D-SUFPF GE '10000000'.    "Betrag mehr als 7 Stellen
    IF I_F150D-SUFPF GE '1000000000'.    "Betrag mehr als 7 Stellen
      MESSAGE E222 RAISING AMOUNT_TO_LARGE.
    ENDIF.
  ENDIF.
  IF E_T049E-VERFA GE '02'             "ESR 9-stellig
  AND E_T049E-VERFA LE '04'.
*    IF I_F150D-SUFPF GE '100000000'.   "Betrag mehr als 8 Stellen
    IF I_F150D-SUFPF GE '10000000000'.   "Betrag mehr als 8 Stellen
      MESSAGE E222 RAISING AMOUNT_TO_LARGE.
    ENDIF.
  ENDIF.
ENDFORM.                               " CHECK_ESR
*&---------------------------------------------------------------------*
*&      Form  GET_ESR_REF
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_MHND  text                                               *
*      -->P_T049E  text                                                *
*      <--P_C_F150D_ESR  text                                          *
*      <--P_ENDFUNCTION  text                                          *
*----------------------------------------------------------------------*
FORM GET_ESR_REF TABLES   T_MHND      STRUCTURE MHND
                 USING    I_MHNK      LIKE MHNK
                          I_T049E     LIKE T049E
                 CHANGING E_F150D_ESR LIKE F150D_ESR.
* initialization
  CLEAR E_F150D_ESR-MREFN.
  CLEAR E_F150D_ESR-MPOPR.

* determine number of items in MHND
  LOOP AT T_MHND WHERE XFAEL = 'X' and mansp = space.
    E_F150D_ESR-MPOPR = E_F150D_ESR-MPOPR + 1.
    IF E_F150D_ESR-MPOPR >= 2.
      EXIT.
    ENDIF.
  ENDLOOP.

* if kidno is filled, take this as ref-number
* only if kidno is filled with ESR (decided by length of kidno)
  data ld_kidno like bsid-kidno.
  data ld_bukrs like mhnd-bukrs.
  data ld_length type i.
  ld_bukrs = t_mhnd-bbukrs.
  if ld_bukrs = space.
    ld_bukrs = t_mhnd-bukrs.
  endif.
  select single kidno from bsid into ld_kidno where
      gjahr = t_mhnd-gjahr and
      bukrs = ld_bukrs  and
      belnr = t_mhnd-belnr and
      buzei = t_mhnd-buzei.
  ld_length = strlen( ld_kidno ).
  if sy-subrc = 0 and ld_kidno <> space
  and ( ld_length =  15 or ld_length = 16 or ld_length = 27 ).
    E_F150D_ESR-MREFN = ld_kidno.
  else.
* get Bank account number if applicable (BESR and BESR+)
    IF I_T049E-VERFA = '04' OR I_T049E-VERFA = '08'.
      E_F150D_ESR-MREFN = I_T049E-KUNID.
    ENDIF.

* get customer number
    IF I_MHNK-KOART = 'D'.
      IF I_T049E-VERFA = '02'.                          "esrmod
        E_F150D_ESR-MREFN+11(7) = I_MHNK-KUNNR+3(7).    "esrmod
      ELSE.                                             "esrmod
        E_F150D_ESR-MREFN+10(8) = I_MHNK-KUNNR+2(8).
      ENDIF.                                            "esrmod
    ELSE.
      IF I_T049E-VERFA = '02'.                          "esrmod
        E_F150D_ESR-MREFN+11(7) = I_MHNK-LIFNR+3(7).    "esrmod
      ELSE.                                             "esrmod
        E_F150D_ESR-MREFN+10(8) = I_MHNK-LIFNR+2(8).
      ENDIF.                                            "esrmod
    ENDIF.

* get item number
    IF E_F150D_ESR-MPOPR > 1.
      E_F150D_ESR-MREFN+18(8) = '0000000000'.
    ELSE.
      E_F150D_ESR-MREFN+18(8) = T_MHND-BELNR+2(8).
    ENDIF.

* get check number
    TRANSLATE E_F150D_ESR-MREFN USING ' 0'.
    E_F150D_ESR-MWANB = E_F150D_ESR-MREFN(26).
    IF I_T049E-VERFA EQ '01' OR I_T049E-VERFA EQ '05'.
      E_F150D_ESR-MREFN+26(1)  = '0'.
    ELSE.
      PERFORM GET_ESR_CHECKNUMBER CHANGING E_F150D_ESR.
      E_F150D_ESR-MREFN+26(1)  = E_F150D_ESR-MBEP6.   "Prüfziffer
    ENDIF.
  endif.
ENDFORM.                               " GET_ESR_REF
*&---------------------------------------------------------------------*
*&      Form  GET_ESR_CHECKNUMBER
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_E_F150D_ESR  text                                          *
*----------------------------------------------------------------------*
FORM GET_ESR_CHECKNUMBER CHANGING E_F150D_ESR LIKE F150D_ESR.
  E_F150D_ESR-MBEP3 = '00192436485267718395'.
  E_F150D_ESR-MBEP4 = '00192837465564738291'.

  MOVE E_F150D_ESR-MWANB TO E_F150D_ESR-MWORK.
  E_F150D_ESR-MBEP1 = 0.
  WHILE E_F150D_ESR-MWORK(1) NE SPACE.
    E_F150D_ESR-MBEP1 = E_F150D_ESR-MBEP1 + E_F150D_ESR-MWORK(1).
    IF E_F150D_ESR-MBEP1 > 9.
      E_F150D_ESR-MBEP1 = E_F150D_ESR-MBEP1 - 10.
    ENDIF.
    E_F150D_ESR-MBEP2 = E_F150D_ESR-MBEP1.
    TRANSLATE E_F150D_ESR-MBEP2 USING E_F150D_ESR-MBEP3.
    E_F150D_ESR-MBEP1 = E_F150D_ESR-MBEP2.
    SHIFT E_F150D_ESR-MWORK BY 1 PLACES.
  ENDWHILE.

  E_F150D_ESR-MBEP2 = E_F150D_ESR-MBEP1.
  TRANSLATE E_F150D_ESR-MBEP2 USING E_F150D_ESR-MBEP4.
  E_F150D_ESR-MBEP1 = E_F150D_ESR-MBEP2.
  E_F150D_ESR-MBEP6 = E_F150D_ESR-MBEP1.

ENDFORM.                               " GET_ESR_CHECKNUMBER
*&---------------------------------------------------------------------*
*&      Form  GET_ESR_CHECKNUMBER_2
*&---------------------------------------------------------------------*
*       PRÜFUNGSABLAUF.
*       JEDE ZAHL WIRD MIT DER ENTSPRECHENDEN ZAHL AUS DEM ARBEITSFELD
*       MULTIPLIZIERT. DAS RESULTAT WIRD AUFADDIERT.
*       DIESE SUMME WIRD MIT 11 DIVIDIERT.
*       DIE PRÜFZIFFER = REST - 11.
*       DIE PRÜFZIFFER = REST - 11.
*       WENN DER REST = 0. WIRD DIE PRÜFZIFFER = 00.
*----------------------------------------------------------------------*
*      <--P_E_F150D_ESR  text                                          *
*----------------------------------------------------------------------*
FORM GET_ESR_CHECKNUMBER_2 CHANGING E_F150D_ESR LIKE F150D_ESR.

  CLEAR E_F150D_ESR-MBEP7.             "esrmod
  CLEAR E_F150D_ESR-MBEP8.             "esrmod
  CLEAR E_F150D_ESR-MTE01.             "esrmod
  CLEAR E_F150D_ESR-MTE02.             "esrmod
  CLEAR E_F150D_ESR-MZWSU.             "esrmod
  CLEAR E_F150D_ESR-MPROD.             "esrmod

  E_F150D_ESR-MBEP2 = E_F150D_ESR-MWAKZ.
  E_F150D_ESR-MBEP5 = '432765432765432765432765432765432'.

  DO 33 TIMES.                         "Summenbildung
*   move: e_f150d_esr-merp2(1) to e_f150d_esr-mzahl,
    MOVE: E_F150D_ESR-MERP1(1) TO E_F150D_ESR-MZAHL,
          E_F150D_ESR-MBEP5(1) TO E_F150D_ESR-MFAKT.
    E_F150D_ESR-MPROD = E_F150D_ESR-MZAHL * E_F150D_ESR-MFAKT.
    E_F150D_ESR-MZWSU = E_F150D_ESR-MZWSU + E_F150D_ESR-MPROD.
*   shift e_f150d_esr-merp2.
    SHIFT E_F150D_ESR-MERP1.
    SHIFT E_F150D_ESR-MBEP5.
  ENDDO.

  E_F150D_ESR-MRESU = E_F150D_ESR-MZWSU / 11.               "Summe / 11
  E_F150D_ESR-MTE01 = E_F150D_ESR-MRESU * 11.          "Berechnen Rest
  E_F150D_ESR-MTE02 = E_F150D_ESR-MZWSU - E_F150D_ESR-MTE01.

* if e_f150d_esr-mte02 <= 0.             "Minuswert durch Rundung
  IF E_F150D_ESR-MTE01 > E_F150D_ESR-MZWSU."esrmod
    E_F150D_ESR-MRESU = E_F150D_ESR-MRESU - 1.
    E_F150D_ESR-MTE01 = E_F150D_ESR-MRESU * 11.    "Korrektur
    E_F150D_ESR-MTE02 = E_F150D_ESR-MZWSU - E_F150D_ESR-MTE01.
  ENDIF.

  IF E_F150D_ESR-MTE02  = '00'.        "Rest ist gleich null
    E_F150D_ESR-MBEP8 = '00'.          "Prüfziffer ist gleich null
  ELSE.                                "Rest grösser null
    E_F150D_ESR-MBEP8 = 11 - E_F150D_ESR-MTE02. "Prüfziffer = 11 - Rest
  ENDIF.

  IF E_F150D_ESR-MBEP8 <=  9.          "Ins richtige Format bringen.
    E_F150D_ESR-MBEP8+1(1) = E_F150D_ESR-MBEP8(1).
    E_F150D_ESR-MBEP8(1)   = 0.
    E_F150D_ESR-MBEP7      = E_F150D_ESR-MBEP8.
  ELSE.                                "esrmod
    E_F150D_ESR-MBEP7  = E_F150D_ESR-MBEP8."esrmod  10 auch
  ENDIF.

ENDFORM.                               " GET_ESR_CHECKNUMBER_2
*&---------------------------------------------------------------------*
*&      Form  GET_ESR_LINE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T049E  text                                                *
*      <--P_C_F150D_ESR  text                                          *
*----------------------------------------------------------------------*
FORM GET_ESR_LINE USING    I_T049E     LIKE T049E
                           I_F150D     LIKE F150D
                  CHANGING E_F150D_ESR LIKE F150D_ESR.
* Die Referenznummer und die Kodierzeilen sind mit 0 zu füllen.
  TRANSLATE E_F150D_ESR-MREFN USING ' 0'.
  TRANSLATE E_F150D_ESR-MKODZ USING ' 0'.

  CASE I_T049E-VERFA.
    WHEN '01'.                         "ESR 5 stellig
      E_F150D_ESR-MKODZ+15(2)  = '00'. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+17(2)  = '01'. "Belegartcode gem. PTT

      PERFORM PREPARE_ESR_AMOUNT   USING I_F150D
                                   CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+19(9)  = E_F150D_ESR-MBETR+2(9).

      PERFORM PREPARE_ESR_AMOUNT_2 USING    I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+12(1)  = '<'.    "esrmod

      E_F150D_ESR-MKODZ+28(2)  = '> '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+30(15) = E_F150D_ESR-MREFN+12(15).  "Ref.nr.
      E_F150D_ESR-MKODZ+45(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+47(5)  = I_T049E-TEILN+4(5). "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

*     UMSETZEN DER KODIERZEILE IN PRÜFFÄHIGES FORMAT.
      E_F150D_ESR-MERP1(13)     =  E_F150D_ESR-MKODZ+15(13).
      E_F150D_ESR-MERP1+13(15)  =  E_F150D_ESR-MKODZ+30(15).
      E_F150D_ESR-MERP1+28(5)   =  E_F150D_ESR-MKODZ+47(5).
      E_F150D_ESR-MWAKZ         =  E_F150D_ESR-MERP1.

*     ERMITTELN 2ER PRÜFZIFFER GEM. MODULO 11 FÜR DIE GANZE KODIERZEILE
      PERFORM GET_ESR_CHECKNUMBER_2 CHANGING F150D_ESR.
      E_F150D_ESR-MKODZ+13(2)  = E_F150D_ESR-MBEP7."Einsetzen Prüfziffer
      TRANSLATE E_F150D_ESR-MKODZ(13) USING '0 '.  "Führende 0 weg.

    WHEN '02'.                         "ESR 9stellig mit 16 Referenz
      E_F150D_ESR-MKODZ+11(2)  = '01'. "Belegartcode gem. PTT

      PERFORM PREPARE_ESR_AMOUNT   USING I_F150D
                                   CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+13(10) = E_F150D_ESR-MBETR+1(10).

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      CLEAR E_F150D_ESR-MWANB.
      E_F150D_ESR-MWANB = E_F150D_ESR-MKODZ+11(12).  "Ermittl. Prüfziff.

      PERFORM GET_ESR_CHECKNUMBER CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+23(1)  = E_F150D_ESR-MBEP6. "Ermittl. Prüfziff.
      E_F150D_ESR-MKODZ+24(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+25(16) = E_F150D_ESR-MREFN+11(16).   "Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = I_T049E-TEILN.   "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      TRANSLATE E_F150D_ESR-MKODZ(11) USING '0 '.  "Führende 0 weg.

    WHEN '03'.                         "ESR 9st. mit 27er Referenz
      E_F150D_ESR-MKODZ(2)     = '01'. "Belegartcode gem. PTT

      PERFORM PREPARE_ESR_AMOUNT   USING I_F150D
                                   CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+2(10)  = E_F150D_ESR-MBETR+1(10).

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      CLEAR E_F150D_ESR-MWANB.
      E_F150D_ESR-MWANB = E_F150D_ESR-MKODZ(12).   "Ermittl. Prüfziff.

      PERFORM GET_ESR_CHECKNUMBER CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+12(1)  = E_F150D_ESR-MBEP6. "Ermittl. Prüfziffer
      E_F150D_ESR-MKODZ+13(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+14(27) = E_F150D_ESR-MREFN. "Einsetzen Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = T049E-TEILN.  "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

    WHEN '04'.                         "ESR 9st. mit 27er Referenz
      E_F150D_ESR-MKODZ(2)     = '01'. "Belegartcode gem. PTT
      PERFORM PREPARE_ESR_AMOUNT   USING I_F150D
                                   CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+2(10)  = E_F150D_ESR-MBETR+1(10).

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      CLEAR E_F150D_ESR-MWANB.
      E_F150D_ESR-MWANB = E_F150D_ESR-MKODZ(12).   "Ermittl. Prüfziff.

      PERFORM GET_ESR_CHECKNUMBER CHANGING E_F150D_ESR.

      E_F150D_ESR-MKODZ+12(1)  = E_F150D_ESR-MBEP6. "Ermittl. Prüfziffer
      E_F150D_ESR-MKODZ+13(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+14(27) = E_F150D_ESR-MREFN. "Einsetzen Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = I_T049E-TEILN.  "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

    WHEN '05'.                         "ESR+ 5 stellig
      E_F150D_ESR-MKODZ+30(15) = E_F150D_ESR-MREFN+12(15).  "Ref.nr.
      E_F150D_ESR-MKODZ+45(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+47(5)  = I_T049E-TEILN+4(5). "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      TRANSLATE E_F150D_ESR-MKODZ(29) USING '0 '.  "Führende 0 weg.

    WHEN '06'.                         "ESR+ 9stellig mit 16er Referenz
      E_F150D_ESR-MKODZ+21(2)  = '04'. "Belegartcode gem. PTT
      E_F150D_ESR-MKODZ+23(1)  = '2'.  "Prüfziffer fix von Belegart
      E_F150D_ESR-MKODZ+24(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+25(16) = E_F150D_ESR-MREFN+11(16).  "Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = I_T049E-TEILN. "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      TRANSLATE E_F150D_ESR-MKODZ(21) USING '0 '.  "Führende 0 weg.

    WHEN '07'.                         "ESR+ 9st. mit 27er Referenz
      E_F150D_ESR-MKODZ+10(2)  = '04'. "Belegartcode gem. PTT
      E_F150D_ESR-MKODZ+12(1)  = '2'.  "Prüfziffer fix für Belegart
      E_F150D_ESR-MKODZ+13(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+14(27) = E_F150D_ESR-MREFN. "Einsetzen Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = I_T049E-TEILN.  "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      TRANSLATE E_F150D_ESR-MKODZ(10) USING '0 '.  "Führende 0 weg.

    WHEN '08'.                         "BESR+ 9st. mit 27er Referenz
      E_F150D_ESR-MKODZ+10(2)  = '04'. "Belegartcode gem. PTT
      E_F150D_ESR-MKODZ+12(1)  = '2'.  "Prüfziffer fix für Belegart
      E_F150D_ESR-MKODZ+13(1)  = '>'.  "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+14(27) = E_F150D_ESR-MREFN. "Einsetzen Ref.nr.
      E_F150D_ESR-MKODZ+41(2)  = '+ '. "Fixer Wert von PTT vorgegeben
      E_F150D_ESR-MKODZ+43(9)  = I_T049E-TEILN.  "Teilnehmernummer
      E_F150D_ESR-MKODZ+52(1)  = '>'.  "Fixer Wert von PTT vorgegeben

      PERFORM PREPARE_ESR_AMOUNT_2 USING I_T049E I_F150D
                                   CHANGING E_F150D_ESR.

      TRANSLATE E_F150D_ESR-MKODZ(10) USING '0 '.  "Führende 0 weg.

  ENDCASE.

* Uebergabe ans Formular
  IF I_T049E-VERFA EQ '01' OR I_T049E-VERFA EQ '05'. "5stellig 15er Ref.
    E_F150D_ESR-MREFN(12) = SPACE.
  ENDIF.
  IF I_T049E-VERFA EQ '02'             "9st. mit 16er Ref.
  OR I_T049E-VERFA EQ '06'.
    E_F150D_ESR-MREFN(11) = SPACE.
  ENDIF.

  IF I_T049E-VERFA NE '01'
  AND I_T049E-VERFA NE '05'.           "9stellige Teilnehmernumme
    E_F150D_ESR-MTEIN(2) = I_T049E-TEILN(2).  "Aufbereitung nach der
    E_F150D_ESR-MTEIN+2(1) = '-'.      "Schablone xx-xxxxxx-x
    IF I_T049E-TEILN+2(5) = '00000'.
      E_F150D_ESR-MTEIN+3(1) = I_T049E-TEILN+7(1).
      E_F150D_ESR-MTEIN+4(1) = '-'.
      E_F150D_ESR-MTEIN+5(1) = I_T049E-TEILN+8(1).
      EXIT.
    ELSEIF I_T049E-TEILN+2(4) = '0000'.
      E_F150D_ESR-MTEIN+3(2) = I_T049E-TEILN+6(2).
      E_F150D_ESR-MTEIN+5(1) = '-'.
      E_F150D_ESR-MTEIN+6(1) = I_T049E-TEILN+8(1).
      EXIT.
    ELSEIF I_T049E-TEILN+2(3) = '000'.
      E_F150D_ESR-MTEIN+3(3) = I_T049E-TEILN+5(3).
      E_F150D_ESR-MTEIN+6(1) = '-'.
      E_F150D_ESR-MTEIN+7(1) = I_T049E-TEILN+8(1).
      EXIT.
    ELSEIF I_T049E-TEILN+2(2) = '00'.
      E_F150D_ESR-MTEIN+3(4) = I_T049E-TEILN+4(4).
      E_F150D_ESR-MTEIN+7(1) = '-'.
      E_F150D_ESR-MTEIN+8(1) = I_T049E-TEILN+8(1).
      EXIT.
    ELSEIF I_T049E-TEILN+2(1) = '0'.
      E_F150D_ESR-MTEIN+3(5) = I_T049E-TEILN+3(5).
      E_F150D_ESR-MTEIN+8(1) = '-'.
      E_F150D_ESR-MTEIN+9(1) = I_T049E-TEILN+8(1).
      EXIT.
    ELSEIF I_T049E-TEILN+2(1) NE '0'.
      E_F150D_ESR-MTEIN+3(6) = I_T049E-TEILN+2(6).
      E_F150D_ESR-MTEIN+9(1) = '-'.
      E_F150D_ESR-MTEIN+10(1) = I_T049E-TEILN+8(1).
      EXIT.
    ENDIF.
  ELSE.                                "5stellige Teilnnehmernummer
    E_F150D_ESR-MTEIN = I_T049E-TEILN.
    TRANSLATE E_F150D_ESR-MTEIN USING '0 '.     "Ersetze 0 mit SPACE
  ENDIF.

ENDFORM.                               " GET_ESR_LINE

*&---------------------------------------------------------------------*
*&      Form  PREPARE_ESR_AMOUNT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_I_F150D  text                                              *
*      <--P_E_F150D_ESR  text                                          *
*----------------------------------------------------------------------*
FORM PREPARE_ESR_AMOUNT USING    I_F150D LIKE F150D
                        CHANGING E_F150D_ESR LIKE F150D_ESR.
  E_F150D_ESR-MBETR      = I_F150D-SUFPF.  "Inhalt: xxxxxxxxx.xx
  E_F150D_ESR-MBETR+9(2) = E_F150D_ESR-MBETR+10(2)."Inhalt: xxxxxxxxxxx?
  TRANSLATE E_F150D_ESR-MBETR USING ' 0'.
ENDFORM.                               " PREPARE_ESR_AMOUNT

*&---------------------------------------------------------------------*
*&      Form  PREPARE_ESR_AMOUNT_2
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_I_T049E  text                                              *
*      -->P_I_F150D  text                                              *
*      <--P_E_F150D_ESR  text                                          *
*----------------------------------------------------------------------*
FORM PREPARE_ESR_AMOUNT_2 USING    I_T049E LIKE T049E
                                   I_F150D LIKE F150D
                          CHANGING E_F150D_ESR LIKE F150D_ESR.
  IF I_T049E-VERFA LE '04'.            "Nur für ESR
    E_F150D_ESR-MBETR = I_F150D-SUFPF. "Endbetrag
    E_F150D_ESR-MBETR+11(2) = E_F150D_ESR-MBETR+10(2).
    E_F150D_ESR-MBETR+09(2) = ' '.
  ELSE.
    E_F150D_ESR-MBETR = SPACE.
  ENDIF.

ENDFORM.                               " PREPARE_ESR_AMOUNT_2
