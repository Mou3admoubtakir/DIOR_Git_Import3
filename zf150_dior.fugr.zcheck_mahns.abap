FUNCTION ZCHECK_MAHNS.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_IACCTAB) LIKE  IACCTAB STRUCTURE  IACCTAB
*"     VALUE(I_TEST) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_MABER) LIKE  F150V-MABER DEFAULT SPACE
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(C_DUNN_IT) LIKE  BOOLE-BOOLE
*"--------------------------------------------------------------------

* declaration
  DATA: H_MAHNS  LIKE MAHNS,
        H_FIMSGL LIKE FIMSG,
        H_FIMSG  LIKE FIMSG,
        H_FIMSG1 LIKE FIMSG,
        H_FIMSG2 LIKE FIMSG.


* test previous checks
  CHECK C_DUNN_IT = 'X'.

* fill the account info for customers
  IF I_IACCTAB-KUNNR <> SPACE.
    CLEAR H_MAHNS.                                              "2402603
    H_MAHNS-KOART = 'D'.
    H_MAHNS-KONKO = I_IACCTAB-KUNNR.
    H_MAHNS-BUKRS = I_IACCTAB-BUKRS.
    H_MAHNS-MABER = i_maber.
    H_MAHNS-LAUFD = I_LAUFD.
    H_MAHNS-LAUFI = I_LAUFI.
    PERFORM INSERT_MAHNS USING    H_MAHNS  I_TEST
                         CHANGING H_FIMSG1 C_DUNN_IT.
  ENDIF.

* fill the account info for vendors
  IF I_IACCTAB-LIFNR <> SPACE AND C_DUNN_IT = 'X'.
    CLEAR H_MAHNS.                                              "2402603
    H_MAHNS-KOART = 'K'.
    H_MAHNS-KONKO = I_IACCTAB-LIFNR.
    H_MAHNS-BUKRS = I_IACCTAB-BUKRS.
    H_MAHNS-MABER = i_maber.
    H_MAHNS-LAUFD = I_LAUFD.
    H_MAHNS-LAUFI = I_LAUFI.
    PERFORM INSERT_MAHNS USING    H_MAHNS  I_TEST
                         CHANGING H_FIMSG1 C_DUNN_IT.
  ENDIF.

* account is locked
  IF C_DUNN_IT = SPACE.
    IF 1 = 0. MESSAGE S796. ENDIF.
    H_FIMSGL-MSGID = 'FM'.
    H_FIMSGL-MSGTY = 'S'.
    H_FIMSGL-MSGNO = '796'.
    APPEND H_FIMSGL TO T_FIMSG.

    IF 1 = 0. MESSAGE S801. ENDIF.                              "2402603
    H_FIMSGL-MSGID = 'FM'.                                      "2402603
    H_FIMSGL-MSGTY = 'S'.                                       "2402603
    H_FIMSGL-MSGNO = '801'.                                     "2402603
    H_FIMSGL-MSGV1 = H_MAHNS-KOART.                             "2402603
    H_FIMSGL-MSGV2 = H_MAHNS-KONKO.                             "2402603
    H_FIMSGL-MSGV3 = H_MAHNS-BUKRS.                             "2402603
    APPEND H_FIMSGL TO T_FIMSG.                                 "2402603

    CLEAR H_MAHNS.                                              "2402603

    IF I_IACCTAB-KUNNR <> SPACE AND I_IACCTAB-LIFNR = SPACE.
      APPEND H_FIMSG1 TO T_FIMSG.
    ELSEIF I_IACCTAB-KUNNR = SPACE AND I_IACCTAB-LIFNR <> SPACE.
      APPEND H_FIMSG1 TO T_FIMSG.
    ELSEIF I_IACCTAB-KUNNR <> SPACE AND I_IACCTAB-LIFNR <> SPACE.
      H_FIMSG-MSGID = 'FM'.
      H_FIMSG-MSGTY = 'S'.
      H_FIMSG-MSGNO = '802'.
      H_FIMSG-MSGV1 = 'D'.
      H_FIMSG-MSGV2 = I_IACCTAB-KUNNR.
      H_FIMSG-MSGV3 = 'K'.
      H_FIMSG-MSGV4 = I_IACCTAB-LIFNR.
      APPEND H_FIMSG  TO T_FIMSG.
      APPEND H_FIMSG1 TO T_FIMSG.
    ENDIF.
  ENDIF.

ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  INSERT_MAHNS
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_FIMSG  text                                              *
*      -->P_H_MAHNS1  text                                             *
*      <--P_C_DUNN_IT  text                                            *
*----------------------------------------------------------------------*
FORM INSERT_MAHNS USING    H_MAHNS LIKE MAHNS
                           H_TEST  LIKE BOOLE-BOOLE
                  CHANGING H_FIMSG LIKE FIMSG
                           C_DUNN_IT LIKE BOOLE-BOOLE.

* insert the information in the lock table
  IF H_TEST = SPACE.
    INSERT MAHNS FROM H_MAHNS.
  ENDIF.

* read information and check dunning id's
  SELECT SINGLE * FROM  MAHNS WHERE KOART = H_MAHNS-KOART
                              AND   BUKRS = H_MAHNS-BUKRS
                              AND   KONKO = H_MAHNS-KONKO
                              AND   MABER = H_MAHNS-MABER.
  IF SY-SUBRC <> 0.
    IF H_TEST = SPACE.
*     check the lock table
      IF 1 = 0. MESSAGE S124. ENDIF.
      CLEAR H_FIMSG.
      H_FIMSG-MSGID = 'FM'.
      H_FIMSG-MSGTY = 'S'.
      H_FIMSG-MSGNO = 124.
      H_FIMSG-MSGV1 = H_MAHNS-KOART.
      H_FIMSG-MSGV2 = H_MAHNS-BUKRS.
      H_FIMSG-MSGV3 = H_MAHNS-KONKO.
      H_FIMSG-MSGV4 = SPACE.
      C_DUNN_IT = SPACE.
    ENDIF.
  ELSE.
    IF MAHNS-LAUFD <> H_MAHNS-LAUFD OR MAHNS-LAUFI <> H_MAHNS-LAUFI.
*     account is already in use
*     message s120 with mahns-koart mahns-konko mahns-laufd mahns-laufi.
      IF 1 = 0. MESSAGE S861. ENDIF.
      CLEAR H_FIMSG.
      H_FIMSG-MSGID = 'FM'.
      H_FIMSG-MSGTY = 'S'.
      H_FIMSG-MSGNO = '861'.
      H_FIMSG-MSGV1 = MAHNS-KOART.
      H_FIMSG-MSGV2 = MAHNS-KONKO.
      H_FIMSG-MSGV3 = MAHNS-LAUFD.
      H_FIMSG-MSGV4 = MAHNS-LAUFI.
      C_DUNN_IT = SPACE.
    ENDIF.
  ENDIF.

ENDFORM.                    " INSERT_MAHNS
