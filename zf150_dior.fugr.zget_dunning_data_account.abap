FUNCTION ZGET_DUNNING_DATA_ACCOUNT.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_BUKRS) LIKE  KNB1-BUKRS
*"     VALUE(I_KUNNR) LIKE  KNB1-KUNNR DEFAULT SPACE
*"     VALUE(I_LIFNR) LIKE  LFB1-LIFNR DEFAULT SPACE
*"     VALUE(I_XGET_BRANCH) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_XDIALOG) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      T_KNB5 STRUCTURE  KNB5
*"      T_LFB5 STRUCTURE  LFB5
*"  EXCEPTIONS
*"      INVALID_PARAMS
*"      A1_READ_ERROR
*"      B1_READ_ERROR
*"--------------------------------------------------------------------
  DATA:
    i_knb1  LIKE knb1,
    i_lfb1  LIKE lfb1,
    h_kna1  LIKE kna1,
    h_lfa1  LIKE lfa1,
    h_lifnr LIKE lfa1-lifnr,
    h_kunnr LIKE lfa1-kunnr,
    t_knb1  LIKE knb1 OCCURS 0 WITH HEADER LINE,
    t_lfb1  LIKE lfb1 OCCURS 0 WITH HEADER LINE.

  REFRESH t_knb5.
  REFRESH t_lfb5.
  CLEAR   debi_has_branches.
  CLEAR   kred_has_branches.
  CLEAR   i_knb1.
  CLEAR   i_lfb1.

* Nachlesen von Debitor bzw. Kreditor
  IF i_kunnr <> space.
    SELECT SINGLE * FROM  knb1 INTO i_knb1
           WHERE  kunnr       = i_kunnr
           AND    bukrs       = i_bukrs.
  ENDIF.
  IF i_lifnr <> space.
    SELECT SINGLE * FROM lfb1 INTO i_lfb1
           WHERE  lifnr       = i_lifnr
           AND    bukrs       = i_bukrs.
  ENDIF.
  IF i_knb1 IS INITIAL AND i_lfb1 IS INITIAL.
    IF i_kunnr <> space.
      MESSAGE e401 WITH i_kunnr i_bukrs RAISING invalid_params.
    ELSEIF i_lifnr <> space.
      MESSAGE e402 WITH i_lifnr i_bukrs RAISING invalid_params.
    ELSE.
      MESSAGE e403 RAISING invalid_params.
    ENDIF.
  ENDIF.

* Verrechnung pruefen (Debitor zuerst)
  IF NOT i_knb1 IS INITIAL AND
     NOT i_knb1-xverr IS INITIAL.
    SELECT SINGLE lifnr FROM kna1 INTO h_lifnr
                        WHERE kunnr = i_knb1-kunnr.
    IF sy-subrc <> 0.
      RAISE a1_read_error.
    ENDIF.
    IF h_lifnr <> i_lfb1-lifnr.
      SELECT SINGLE * FROM lfb1 INTO i_lfb1
                      WHERE lifnr = h_lifnr AND
                            bukrs = i_knb1-bukrs.
      IF sy-subrc <> 0.
        RAISE b1_read_error.
      ENDIF.
    ENDIF.
  ENDIF.

* Verrechnung pruefen (Keditor)
  IF NOT i_lfb1 IS INITIAL AND
     NOT i_lfb1-xverr IS INITIAL.
    SELECT SINGLE kunnr FROM lfa1 INTO h_kunnr
                        WHERE lifnr = i_lfb1-lifnr.
    IF sy-subrc <> 0.
      RAISE a1_read_error.
    ENDIF.
    IF h_kunnr <> i_knb1-kunnr.
      SELECT SINGLE * FROM  knb1 INTO i_knb1
                      WHERE kunnr = h_kunnr AND
                            bukrs = i_lfb1-bukrs.
      IF sy-subrc <> 0.
        RAISE b1_read_error.
      ENDIF.
    ENDIF.
  ENDIF.

* Mahndaten für Debitoren selektieren
  IF NOT i_knb1 IS INITIAL.
    REFRESH t_knb1.
    IF i_knb1-xdezv = 'X' AND i_xget_branch = 'X'.
      SELECT kunnr FROM knb1 INTO CORRESPONDING FIELDS OF TABLE t_knb1
                   WHERE knrze = i_knb1-kunnr.
      IF sy-subrc = 0.
        debi_has_branches = 'X'.
      ENDIF.
    ENDIF.
    t_knb1 = i_knb1.
    APPEND t_knb1.
    SELECT * FROM  knb5 INTO TABLE t_knb5 FOR ALL ENTRIES IN t_knb1
             WHERE  kunnr = t_knb1-kunnr
             AND    bukrs = i_knb1-bukrs.

    LOOP AT t_knb5.
      IF debi_has_branches = 'X' AND
         i_knb1-kunnr <> t_knb5-kunnr AND
         i_knb1-xdezv = 'X'.
        SELECT MAX( manst ) FROM  bsid INTO t_knb5-mahns
               WHERE  bukrs = t_knb5-bukrs
               AND    kunnr = i_knb1-kunnr
               AND    filkd = t_knb5-kunnr
               AND    maber = t_knb5-maber.
      ELSE.
        IF i_knb1-knrze = space.
          SELECT MAX( manst ) FROM  bsid INTO t_knb5-mahns
                 WHERE  bukrs = t_knb5-bukrs
                 AND    kunnr = t_knb5-kunnr
                 AND    maber = t_knb5-maber
                 AND    filkd = space.
        ELSE.
          SELECT MAX( manst ) FROM  bsid INTO t_knb5-mahns
                 WHERE  bukrs = t_knb5-bukrs
                 AND    kunnr = i_knb1-knrze
                 AND    filkd = t_knb5-kunnr
                 AND    maber = t_knb5-maber.
        ENDIF.
      ENDIF.
      MODIFY t_knb5.
    ENDLOOP.
  ENDIF.

* Mahndaten für Kreditor selektieren
  IF NOT i_lfb1 IS INITIAL.
    REFRESH t_lfb1.
    IF i_lfb1-xdezv = 'X' AND i_xget_branch = 'X'.
      SELECT lifnr FROM lfb1 INTO CORRESPONDING FIELDS OF TABLE t_lfb1
                   WHERE lnrze = i_lfb1-lifnr.  "#EC CI_NOFIELD
      IF sy-subrc = 0.
        kred_has_branches = 'X'.
      ENDIF.
    ENDIF.
    t_lfb1-lifnr = i_lfb1-lifnr.
    APPEND t_lfb1.
    SELECT * FROM  lfb5 INTO TABLE t_lfb5 FOR ALL ENTRIES IN t_lfb1
*          WHERE  LIFNR = I_LFB1-LIFNR
*          AND    BUKRS = I_LFB1-BUKRS.
           WHERE  lifnr = t_lfb1-lifnr
           AND    bukrs = t_lfb1-bukrs.
    LOOP AT t_lfb5.
      IF kred_has_branches = 'X' AND
         i_lfb1-lifnr <> t_lfb5-lifnr AND
         i_lfb1-xdezv = 'X'.
        SELECT MAX( manst ) FROM  bsik INTO t_lfb5-mahns
               WHERE  bukrs = t_lfb5-bukrs
               AND    lifnr = i_lfb1-lifnr
               AND    filkd = t_lfb5-lifnr
               AND    maber = t_lfb5-maber.
      ELSE.
        IF i_lfb1-lnrze = space.
          SELECT MAX( manst ) FROM  bsik INTO t_lfb5-mahns
                 WHERE  bukrs = t_lfb5-bukrs
                 AND    lifnr = t_lfb5-lifnr
                 AND    maber = t_knb5-maber
                 AND    filkd = space.
        ELSE.
          SELECT MAX( manst ) FROM  bsik INTO t_lfb5-mahns
                 WHERE  bukrs = t_lfb5-bukrs
                 AND    lifnr = i_lfb1-lnrze
                 AND    filkd = t_lfb5-lifnr
                 AND    maber = t_lfb5-maber.
        ENDIF.
      ENDIF.
      MODIFY t_lfb5.
    ENDLOOP.
  ENDIF.

* Popup für Ergebnis anzeigen
  IF NOT i_xdialog IS INITIAL.
    hi_knb1   = i_knb1.
    hi_lfb1   = i_lfb1.
    ht_knb5[] = t_knb5[].
    ht_lfb5[] = t_lfb5[].
    CALL SCREEN 1001 STARTING AT  3 06
                     ENDING   AT 84 12.
  ENDIF.

ENDFUNCTION.
