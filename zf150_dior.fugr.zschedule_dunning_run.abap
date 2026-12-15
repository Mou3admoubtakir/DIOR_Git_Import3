FUNCTION ZSCHEDULE_DUNNING_RUN.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_STRDT) LIKE  F150V-STRDT OPTIONAL
*"     VALUE(I_STRZT) LIKE  F150V-STRZT OPTIONAL
*"     VALUE(I_XSTRF) LIKE  F150V-XSTRF OPTIONAL
*"     VALUE(I_XDRAN) LIKE  F150V-XDRAN OPTIONAL
*"     VALUE(I_BHOST) LIKE  F150V-BHOST OPTIONAL
*"     VALUE(I_PDEST) LIKE  F150V-PDEST OPTIONAL
*"     VALUE(I_INKEY) LIKE  IBIPPARMS-INDXKEY OPTIONAL
*"     VALUE(I_OLDDU) TYPE  C DEFAULT SPACE
*"  EXCEPTIONS
*"      PARAMETERS_MISSED
*"      STARTDATE_WRONG
*"      PRINTER_WRONG
*"      LOCK_FAILED
*"      NO_AUTHORITY
*"      JOB_OPEN_FAILED
*"      JOB_CLOSE_FAILED
*"--------------------------------------------------------------------
 ranges:
      t_rng_bukrs for mhnk-bukrs,
      t_rng_cust for mhnk-kunnr,
      t_rng_vend for mhnk-lifnr,
      t_rng_cust_log for mhnk-kunnr,
      t_rng_vend_log for mhnk-lifnr.

  F150V-LAUFD = I_LAUFD.
  F150V-LAUFI = I_LAUFI.
  F150V-STRDT = I_STRDT.
  F150V-STRZT = I_STRZT.
  F150V-XSTRF = I_XSTRF.
  F150V-XDRAN = I_XDRAN.
  F150V-BHOST = I_BHOST.
  F150V-PDEST = I_PDEST.

*--- CHECK INPUT PARAMETERS --------------------------------------------
  PERFORM  CHECK_INPUT_DUNNINGRUN.

*--- ENQUEUE -----------------------------------------------------------
  PERFORM ENQUEUE.

*--- IMPORT ADMINISTRATION DATA ----------------------------------------
  SELECT SINGLE * FROM MAHNV
    WHERE LAUFD = F150V-LAUFD
    AND   LAUFI = F150V-LAUFI.
  IF SY-SUBRC NE 0.
    CLEAR MAHNV.
    IF F150V-LAUFI = SPACE.            "Identifikation NE Space
      PERFORM DEQUEUE.
      MESSAGE E165(F0) RAISING PARAMETERS_MISSED.
*     Bitte eine Identifikation für den Mahnlauf eingeben
    ENDIF.
    PERFORM DEQUEUE.
    MESSAGE S136(F0) WITH F150V-LAUFD F150V-LAUFI
                        RAISING PARAMETERS_MISSED.
*   Parameter zum Mahnlauf & ID & existiert noch nicht
  ENDIF.

  IF NOT MAHNV-XMSEL IS INITIAL OR
     NOT MAHNV-XMPRI IS INITIAL OR
     NOT MAHNV-XMUPD IS INITIAL.
    PERFORM DEQUEUE.
    MESSAGE E148(F0) WITH MAHNV-LAUFD MAHNV-LAUFI
                     RAISING LOCK_FAILED.
*    Mahnlauf & & ist von anderem Benutzer gesperrt
  ENDIF.

*--- IMPORT DUNNING PARAMETERS -----------------------------------------
  IF I_INKEY IS INITIAL.               " Read from RFDT
    F150ID-LAUFD = F150V-LAUFD.
    F150ID-LAUFI = F150V-LAUFI.
    F150ID-OBJKT = 'PARM'.
    F150VERSIONPAR = SPACE.
    IMPORT F150V-AUSDT F150V-GRDAT
           BUKTAB BKLTAB SLDTAB SLKTAB TRDTAB TRKTAB F150VERSIONPAR
           t_rng_bukrs t_rng_cust t_rng_vend
           t_rng_cust_log t_rng_vend_log
           FROM DATABASE RFDT(FB) ID F150ID.

*------- FLDTAB alte/neue Version --------------------------------------
    IF F150VERSIONPAR GE '03'.                                  "2219910
      IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.           "2219910
    ELSEIF F150VERSIONPAR GE '01'.                              "2219910
      REFRESH: FLDTABOLD2, FLDTAB.                              "2219910
      CLEAR:   FLDTABOLD2, FLDTAB.                              "2219910
      try.                                                      "2350098
        IMPORT FLDTAB TO FLDTABOLD2 FROM DATABASE RFDT(FB) ID F150ID.
      LOOP AT FLDTABOLD2.                                       "2219910
        MOVE-CORRESPONDING FLDTABOLD2 TO FLDTAB.                "2219910
        APPEND FLDTAB.                                          "2219910
      ENDLOOP.                                                  "2219910
        CATCH  CX_SY_IMPORT_MISMATCH_ERROR.                     "2350098
*         try import for F150VERSIONPAR = '03'                  "2350098
          IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.       "2350098
      endtry.                                                   "2350098
    ELSE.
      REFRESH: FLDTABOLD, FLDTAB.
      IMPORT FLDTAB TO FLDTABOLD FROM DATABASE RFDT(FB) ID F150ID.
      LOOP AT FLDTABOLD.
        MOVE-CORRESPONDING FLDTABOLD TO FLDTAB.
        APPEND FLDTAB.
      ENDLOOP.
    ENDIF.
  ELSE.                                " Read from memory.
    F150VERSIONPAR = SPACE.
    IMPORT F150V-AUSDT F150V-GRDAT
           BUKTAB BKLTAB JOBTAB SLDTAB SLKTAB TRDTAB TRKTAB
           F150VERSIONPAR
           t_rng_bukrs t_rng_cust t_rng_vend
           t_rng_cust_log t_rng_vend_log
           FROM MEMORY ID I_INKEY.

*------- FLDTAB alte/neue Version --------------------------------------
    IF F150VERSIONPAR GE '03'.                                  "2219910
      IMPORT FLDTAB FROM MEMORY ID i_inkey.                     "2219910
    ELSEIF F150VERSIONPAR GE '01'.                              "2219910
      REFRESH: FLDTABOLD2, FLDTAB.                              "2219910
      CLEAR:   FLDTABOLD2, FLDTAB.                              "2219910
      try.                                                      "2350098
        IMPORT FLDTAB TO FLDTABOLD2 FROM MEMORY ID i_inkey.     "2219910
      LOOP AT FLDTABOLD2.                                       "2219910
        MOVE-CORRESPONDING FLDTABOLD2 TO FLDTAB.                "2219910
        APPEND FLDTAB.                                          "2219910
      ENDLOOP.                                                  "2219910
        CATCH  CX_SY_IMPORT_MISMATCH_ERROR.                     "2350098
*         try import for F150VERSIONPAR = '03'                  "2350098
          IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.       "2350098
      endtry.                                                   "2350098
    ELSE.
      REFRESH: FLDTABOLD, FLDTAB.
      IMPORT FLDTAB TO FLDTABOLD FROM MEMORY ID I_INKEY.
      LOOP AT FLDTABOLD.
        MOVE-CORRESPONDING FLDTABOLD TO FLDTAB.
        APPEND FLDTAB.
      ENDLOOP.
    ENDIF.
  ENDIF.
  IF SY-SUBRC NE 0.
    PERFORM DEQUEUE.
    MESSAGE E103(F0) RAISING PARAMETERS_MISSED.
*   Parameter für den Mahnlauf sind noch nicht erfasst
  ENDIF.

*--- AUTHORITY ---------------------------------------------------------
  PERFORM CHECK_AUTHORITY USING '11'.

*--- DUNNING RUN START -------------------------------------------------

  PERFORM JOBNAME_PREPARE.
  PERFORM JOB_PREPARATION USING I_OLDDU.
* PERFORM JOB_FINISH.

  IF F150V-XSTRF = 'X'.
    CLEAR: F150V-STRDT, F150V-STRZT.
  ENDIF.

  IF F150V-XSTRF = 'X'.
    CALL FUNCTION 'JOB_CLOSE'
         EXPORTING
              JOBNAME              = TBTCO-JOBNAME
              JOBCOUNT             = JOBCOUNT
              STRTIMMED            = F150V-XSTRF
              TARGETSYSTEM         = F150V-BHOST
         EXCEPTIONS
              CANT_START_IMMEDIATE = 01
              INVALID_STARTDATE    = 02
              JOBNAME_MISSING      = 03
              JOB_CLOSE_FAILED     = 04
              JOB_NOSTEPS          = 05
              JOB_NOTEX            = 06
              LOCK_FAILED          = 07.

    IF SY-SUBRC <> 0.
      CALL FUNCTION 'BP_JOB_DELETE'
           EXPORTING
                JOBNAME    = TBTCO-JOBNAME
                JOBCOUNT   = JOBCOUNT
                FORCEDMODE = 'X'
           EXCEPTIONS
                OTHERS     = 04.
      PERFORM DEQUEUE.
      MESSAGE E339(F0) WITH TBTCO-JOBNAME RAISING JOB_CLOSE_FAILED.
*     Fehler innerhalb des FB 'JOB_CLOSE' aufgetreten (Job &)
    ENDIF.
  ELSE.
    CALL FUNCTION 'JOB_CLOSE'
         EXPORTING
              JOBNAME              = TBTCO-JOBNAME
              JOBCOUNT             = JOBCOUNT
              SDLSTRTDT            = F150V-STRDT
              SDLSTRTTM            = F150V-STRZT
              TARGETSYSTEM         = F150V-BHOST
         EXCEPTIONS
              CANT_START_IMMEDIATE = 01
              INVALID_STARTDATE    = 02
              JOBNAME_MISSING      = 03
              JOB_CLOSE_FAILED     = 04
              JOB_NOSTEPS          = 05
              JOB_NOTEX            = 06
              LOCK_FAILED          = 07.
    IF SY-SUBRC <> 0.
      CALL FUNCTION 'BP_JOB_DELETE'
           EXPORTING
                JOBNAME    = TBTCO-JOBNAME
                JOBCOUNT   = JOBCOUNT
                FORCEDMODE = 'X'
           EXCEPTIONS
                OTHERS     = 04.
      PERFORM DEQUEUE.
      MESSAGE E339(F0) WITH TBTCO-JOBNAME RAISING JOB_CLOSE_FAILED.
*     Fehler innerhalb des FB 'JOB_CLOSE' aufgetreten (Job &)
    ENDIF.
  ENDIF.

*------- Status in MAHNV setzen ----------------------------------------
  MAHNV-XMUPD = SPACE.
  IF F150V-XDRAN = 'X'.                " Selektion und Druck
    MAHNV-XMSEL = '1'.
    MAHNV-XMPRI = 'P'.
    MESSAGE S156(F0).
*   Mahnselektion und Druck sind eingeplant
  ELSE.                                " Nur Selektion
    MAHNV-XMSEL = 'P'.
    MAHNV-XMPRI = SPACE.
    MESSAGE S150(F0).
*   Mahnselektion ist eingeplant
  ENDIF.
  UPDATE MAHNV.

*------- JOBTAB ergänzen -----------------------------------------------
  CLEAR JOBTAB.
  JOBTAB-JOBCOUNT = JOBCOUNT.
  JOBTAB-JOBNAME  = TBTCO-JOBNAME.
  JOBTAB-JTYPE    = 'S'.
  APPEND JOBTAB.
* PERFORM PARAMETERS_SAVE.
  f150id-objkt = parm.
* f150versionpar = f150versionnew.
  export
    f150v-ausdt f150v-grdat
    buktab bkltab fldtab sldtab slktab trdtab trktab
    f150versionpar
    jobtab
    t_rng_bukrs t_rng_cust t_rng_vend
    t_rng_cust_log t_rng_vend_log
   to database rfdt(fb) id f150id.
*--- DEQUEUE -----------------------------------------------------------
  PERFORM DEQUEUE.

ENDFUNCTION.
