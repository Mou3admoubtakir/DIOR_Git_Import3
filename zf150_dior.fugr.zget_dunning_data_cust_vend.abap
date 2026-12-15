FUNCTION ZGET_DUNNING_DATA_CUST_VEND.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_T001) LIKE  T001 STRUCTURE  T001
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"  EXPORTING
*"     VALUE(E_ADRS) LIKE  ADRS STRUCTURE  ADRS
*"     VALUE(E_UADRS) LIKE  ADRS STRUCTURE  ADRS
*"     VALUE(E_SADR) LIKE  SADR STRUCTURE  SADR
*"     VALUE(E_T001S) LIKE  T001S STRUCTURE  T001S
*"     VALUE(E_FSABE) LIKE  FSABE STRUCTURE  FSABE
*"     VALUE(E_LANGU) LIKE  SY-LANGU
*"     VALUE(E_KNA1) LIKE  KNA1 STRUCTURE  KNA1
*"     VALUE(E_LFA1) LIKE  LFA1 STRUCTURE  LFA1
*"     VALUE(E_KNB1) LIKE  KNB1 STRUCTURE  KNB1
*"     VALUE(E_LFB1) LIKE  LFB1 STRUCTURE  LFB1
*"     VALUE(E_KNB5) LIKE  KNB5 STRUCTURE  KNB5
*"     VALUE(E_LFB5) LIKE  LFB5 STRUCTURE  LFB5
*"  TABLES
*"      T_MHND STRUCTURE  MHND OPTIONAL
*"  CHANGING
*"     VALUE(C_F150D) LIKE  F150D STRUCTURE  F150D
*"--------------------------------------------------------------------
* declaration
  DATA: SELECTION LIKE ADDR1_SEL,
        ADDRESS_VALUE LIKE ADDR1_VAL.
  clear: adrnr, uadrnr.
* read all the necessary data for customers or vendors
  IF ( I_MHNK-CPDKY_CPD <> SPACE ).                             "1428940

*   try to find a mhnd from the table
    IF NOT T_MHND IS REQUESTED.
*     select only one item disregard warning
      SELECT * FROM  MHND INTO T_MHND
                     WHERE  LAUFD       = I_MHNK-LAUFD
                     AND    LAUFI       = I_MHNK-LAUFI
                     AND    KOART       = I_MHNK-KOART
                     AND    BUKRS       = I_MHNK-BUKRS
                     AND    KUNNR       = I_MHNK-KUNNR
                     AND    LIFNR       = I_MHNK-LIFNR
                     AND    CPDKY       = I_MHNK-CPDKY
                     AND    SKNRZE      = I_MHNK-SKNRZE
                     AND    SMABER      = I_MHNK-SMABER
                     AND    SMAHSK      = I_MHNK-SMAHSK.
        EXIT.
      ENDSELECT.
    ELSE.
*     read the first t_mhnd to determine the adress for cpd accounts
      READ TABLE T_MHND INDEX 1.
    ENDIF.

    IF T_MHND-BBUKRS = SPACE.
      T_MHND-BBUKRS = T_MHND-BUKRS.
    ENDIF.
    SELECT SINGLE * FROM BSEG WHERE BUKRS = T_MHND-BBUKRS
                              AND   GJAHR = T_MHND-GJAHR
                              AND   BELNR = T_MHND-BELNR
                              AND   BUZEI = T_MHND-BUZEI.
    IF BSEG-XCPDD NE SPACE.
      SELECT SINGLE * FROM BSEC WHERE BUKRS = T_MHND-BBUKRS
                                AND   GJAHR = T_MHND-GJAHR
                                AND   BELNR = T_MHND-BELNR
                                AND   BUZEI = T_MHND-BUZEI.
    ENDIF.

*   determine busab (Korrektur 17.09.1998)
    IF I_MHNK-KOART = 'D'.
      PERFORM READ_CUST_DUNNING USING    I_MHNK I_T001
                                CHANGING C_F150D E_KNA1 *KNA1
                                         E_KNB1 E_KNB5
                                         E_ADRS E_UADRS.
      if i_mhnk-busab = space.
        i_mhnk-busab = e_knb5-busab.
      endif.
      PERFORM READ_BUSAB USING    I_MHNK-BUKRS I_MHNK-BUSAB
                                  E_KNA1-SPRAS
                         CHANGING E_T001S E_FSABE.
      e_langu = e_kna1-spras.
    ELSE.
      PERFORM READ_VEND_DUNNING USING    I_MHNK I_T001
                                CHANGING C_F150D E_LFA1 *LFA1
                                         E_LFB1 E_LFB5
                                         E_ADRS E_UADRS.
      if i_mhnk-busab = space.
        i_mhnk-busab = e_lfb5-busab.
      endif.
      PERFORM READ_BUSAB USING    I_MHNK-BUKRS I_MHNK-BUSAB
                                  E_LFA1-SPRAS
                         CHANGING E_T001S E_FSABE.
      e_langu = e_lfa1-spras.
    ENDIF.

    IF BSEG-XCPDD NE SPACE.
      clear e_adrs.
      MOVE-CORRESPONDING BSEC TO E_ADRS.
      E_LANGU = BSEC-SPRAS.
      e_adrs-inlnd = i_t001-land1.
      adrnr = bsec-adrnr.
      clear uadrnr.
    ENDIF.
  ELSE.
    IF I_MHNK-KOART = 'D'.
      PERFORM READ_CUST_DUNNING USING    I_MHNK I_T001
                                CHANGING C_F150D E_KNA1 *KNA1
                                         E_KNB1 E_KNB5
                                         E_ADRS E_UADRS.
      adrnr = e_kna1-adrnr. uadrnr = *kna1-adrnr.
      if i_mhnk-busab = space.
        i_mhnk-busab = e_knb5-busab.
      endif.
      PERFORM READ_BUSAB USING    I_MHNK-BUKRS I_MHNK-BUSAB
                                  E_KNA1-SPRAS
                         CHANGING E_T001S E_FSABE.
      E_LANGU = E_KNA1-SPRAS.
    ELSE.
      PERFORM READ_VEND_DUNNING USING    I_MHNK I_T001
                                CHANGING C_F150D E_LFA1 *LFA1
                                         E_LFB1 E_LFB5
                                         E_ADRS E_UADRS.
      adrnr = e_lfa1-adrnr. uadrnr = *lfa1-adrnr.
      if i_mhnk-busab = space.
        i_mhnk-busab = e_lfb5-busab.
      endif.
      PERFORM READ_BUSAB USING    I_MHNK-BUKRS I_MHNK-BUSAB
                                  E_LFA1-SPRAS
                         CHANGING E_T001S E_FSABE.
      E_LANGU = E_LFA1-SPRAS.
    ENDIF.
  ENDIF.

  IF NOT I_T001-ADRNR IS INITIAL.
*     select single * from sadr into e_sadr
*       where adrnr = i_t001-adrnr
*       and   natio = ' '.
    SELECTION-ADDRNUMBER = I_T001-ADRNR.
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
  ENDIF.

ENDFUNCTION.
*&---------------------------------------------------------------------*
*&      Form  READ_CUST_DUNNING
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM READ_CUST_DUNNING USING    I_MHNK  LIKE MHNK
                                I_T001  LIKE T001
                       CHANGING E_F150D LIKE F150D
                                E_KNA1  LIKE KNA1  "Mahnempfänger
                                E_UKNA1 LIKE KNA1  "ursprünglicher ME
                                E_KNB1  LIKE KNB1
                                E_KNB5  LIKE KNB5
                                E_ADRS  LIKE ADRS
                                E_UADRS LIKE ADRS.
  SELECT SINGLE * FROM VF_DEBI
    WHERE KUNNR = I_MHNK-KUNNR
    AND   BUKRS = I_MHNK-BUKRS.
  MOVE-CORRESPONDING VF_DEBI TO E_KNA1.
  MOVE-CORRESPONDING VF_DEBI TO E_KNB1.
  SELECT SINGLE * FROM KNB5 INTO E_KNB5
    WHERE KUNNR = I_MHNK-KUNNR
    AND   BUKRS = I_MHNK-BUKRS
    AND   MABER = I_MHNK-SMABER.
  IF SY-SUBRC NE 0.
    SELECT SINGLE * FROM KNB5 INTO E_KNB5
      WHERE KUNNR = I_MHNK-KUNNR
      AND   BUKRS = I_MHNK-BUKRS
      AND   MABER = SPACE.
  ENDIF.
* determine the reciever and shift the recievers
  IF I_MHNK-KNRMA <> SPACE.                                    "1112139
     E_KNB5-KNRMA = I_MHNK-KNRMA.                              "1112139
  ENDIF.                                                       "1112139
  IF E_KNB5-KNRMA <> SPACE.
    E_UKNA1 = E_KNA1.
    E_F150D-URKTO = E_UKNA1-KUNNR.
    SELECT SINGLE * FROM KNA1 INTO E_KNA1 WHERE KUNNR = E_KNB5-KNRMA.
    IF SY-SUBRC NE 0.
      MESSAGE S204 WITH E_KNB5-KNRMA E_KNA1-KUNNR E_KNB5-BUKRS.
      E_KNB5-KNRMA = SPACE.
      E_KNA1 = E_UKNA1.
    ENDIF.
  else.
   clear e_ukna1.
  ENDIF.
* set additional customer information
  E_F150D-KTONR = E_KNA1-KUNNR.
  E_F150D-EIKTO = E_KNB1-EIKTO.
  E_F150D-ZSABE = E_KNB1-ZSABE.
  IF E_KNB5-BUSAB = SPACE.
    E_KNB5-BUSAB = E_KNB1-BUSAB.
  ENDIF.
* set adress information
  MOVE-CORRESPONDING E_KNA1 TO E_ADRS.
  MOVE-CORRESPONDING E_UKNA1 TO E_UADRS.
  IF E_ADRS-PFACH IS INITIAL AND                                "1673669
     E_ADRS-PSTL2 IS NOT INITIAL.                               "1673669
* company postal code is used                                   "1673669
     E_ADRS-PSTLZ = E_ADRS-PSTL2.                               "1673669
     clear E_ADRS-PSTL2.                                        "1673669
     clear E_ADRS-STRAS.                                        "1673669
  ENDIF.                                                        "1673669
  E_ADRS-INLND = I_T001-LAND1.
  E_ADRS-ANZZL = 10.
  SET COUNTRY E_ADRS-LAND1.       "länderspezifisches Datumsformat

ENDFORM.                    " READ_CUST_DUNNING

*&---------------------------------------------------------------------*
*&      Form  READ_VEND_DUNNING
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM READ_VEND_DUNNING USING    I_MHNK  LIKE MHNK
                                I_T001  LIKE T001
                       CHANGING E_F150D LIKE F150D
                                E_LFA1  LIKE LFA1
                                E_ULFA1 LIKE LFA1
                                E_LFB1  LIKE LFB1
                                E_LFB5  LIKE LFB5
                                E_ADRS  LIKE ADRS
                                E_UADRS LIKE ADRS.
  SELECT SINGLE * FROM VF_KRED
    WHERE LIFNR = I_MHNK-LIFNR
    AND   BUKRS = I_MHNK-BUKRS.
  MOVE-CORRESPONDING VF_KRED TO E_LFA1.
  MOVE-CORRESPONDING VF_KRED TO E_LFB1.
  SELECT SINGLE * FROM LFB5 INTO E_LFB5
    WHERE LIFNR = I_MHNK-LIFNR
    AND   BUKRS = I_MHNK-BUKRS
    AND   MABER = I_MHNK-SMABER.
  IF SY-SUBRC NE 0.
    SELECT SINGLE * FROM LFB5 INTO E_LFB5
      WHERE LIFNR = I_MHNK-LIFNR
      AND   BUKRS = I_MHNK-BUKRS
      AND   MABER = SPACE.
  ENDIF.
* determine the reciever and shift the recievers
  IF E_LFB5-LFRMA <> SPACE.
    E_ULFA1 = E_LFA1.
    E_F150D-URKTO = E_ULFA1-LIFNR.
    SELECT SINGLE * FROM LFA1 INTO E_LFA1 WHERE LIFNR = E_LFB5-LFRMA.
    IF SY-SUBRC NE 0.
      MESSAGE S204 WITH E_LFB5-LFRMA LFA1-LIFNR LFB5-BUKRS.
      E_LFB5-LFRMA = SPACE.
      E_LFA1 = E_ULFA1.
    ENDIF.
  else.
    clear e_ulfa1.
  ENDIF.
* set additional vendor information
  E_F150D-KTONR = E_LFA1-LIFNR.
  E_F150D-EIKTO = E_LFB1-EIKTO.
  E_F150D-ZSABE = E_LFB1-ZSABE.
  IF E_LFB5-BUSAB = SPACE.
    E_LFB5-BUSAB = E_LFB1-BUSAB.
  ENDIF.
* set adress information
  MOVE-CORRESPONDING E_LFA1 TO E_ADRS.
  MOVE-CORRESPONDING E_ULFA1 TO E_UADRS.
  IF E_ADRS-PFACH IS INITIAL AND                                "1673669
     E_ADRS-PSTL2 IS NOT INITIAL.                               "1673669
* company postal code is used                                   "1673669
     E_ADRS-PSTLZ = E_ADRS-PSTL2.                               "1673669
     clear E_ADRS-PSTL2.                                        "1673669
     clear E_ADRS-STRAS.                                        "1673669
  ENDIF.                                                        "1673669
  E_ADRS-INLND = I_T001-LAND1.
  E_ADRS-ANZZL = 10.
  SET COUNTRY E_ADRS-LAND1.       "länderspezifisches Datumsformat

ENDFORM.                    " READ_VEND_DUNNING
*&---------------------------------------------------------------------*
*&      Form  READ_BUSAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_KNB5-BUSAB  text                                           *
*      <--P_T001S  text                                                *
*      <--P_FSABE  text                                                *
*----------------------------------------------------------------------*
FORM READ_BUSAB USING    I_BUKRS LIKE MHNK-BUKRS
                         I_BUSAB LIKE KNB5-BUSAB
                         I_LANGU LIKE KNA1-SPRAS
                CHANGING E_T001S
                         E_FSABE.
  CLEAR E_T001S.
  CLEAR E_FSABE.
  IF NOT I_BUSAB IS INITIAL.
    CALL FUNCTION 'CORRESPONDENCE_DATA_BUSAB'
      EXPORTING
        I_BUKRS         = I_BUKRS
        I_BUSAB         = I_BUSAB
        I_LANGU         = I_LANGU
      IMPORTING
        E_T001S         = E_T001S
        E_FSABE         = E_FSABE
      EXCEPTIONS
        BUSAB_NOT_FOUND = 01
        OTHERS          = 02.
  ENDIF.
ENDFORM.                    " READ_BUSAB
