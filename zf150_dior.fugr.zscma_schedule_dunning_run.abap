FUNCTION ZSCMA_SCHEDULE_DUNNING_RUN.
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
*"     VALUE(I_PIMMED) LIKE  F150V-PIMMED OPTIONAL
*"  EXCEPTIONS
*"      PARAMETERS_MISSED
*"      STARTDATE_WRONG
*"      PRINTER_WRONG
*"      LOCK_FAILED
*"      NO_AUTHORITY
*"      JOB_OPEN_FAILED
*"      JOB_CLOSE_FAILED
*"--------------------------------------------------------------------
  RANGES:
       t_rng_bukrs FOR mhnk-bukrs,
       t_rng_cust FOR mhnk-kunnr,
       t_rng_vend FOR mhnk-lifnr,
       t_rng_cust_log FOR mhnk-kunnr,
       t_rng_vend_log FOR mhnk-lifnr.

  f150v-laufd = i_laufd.
  f150v-laufi = i_laufi.
  f150v-strdt = i_strdt.
  f150v-strzt = i_strzt.
  f150v-xstrf = i_xstrf.
  f150v-xdran = i_xdran.
  f150v-bhost = i_bhost.
  f150v-pdest = i_pdest.
  f150v-pimmed = i_pimmed.

*--- CHECK INPUT PARAMETERS --------------------------------------------
*  PERFORM  check_input_dunningrun.
  IF f150v-xdran = 'X'.
    PERFORM pdest_pruefen.
  ENDIF.

*--- ENQUEUE -----------------------------------------------------------
  PERFORM enqueue.

*--- IMPORT ADMINISTRATION DATA ----------------------------------------
  SELECT SINGLE * FROM mahnv
    WHERE laufd = f150v-laufd
    AND   laufi = f150v-laufi.
  IF sy-subrc NE 0.
    CLEAR mahnv.
    IF f150v-laufi = space.            "Identifikation NE Space
      PERFORM dequeue.
      MESSAGE e165(f0) RAISING parameters_missed.
*     Bitte eine Identifikation für den Mahnlauf eingeben
    ENDIF.
    PERFORM dequeue.
    MESSAGE s136(f0) WITH f150v-laufd f150v-laufi
                        RAISING parameters_missed.
*   Parameter zum Mahnlauf & ID & existiert noch nicht
  ENDIF.

  IF NOT mahnv-xmsel IS INITIAL OR
     NOT mahnv-xmpri IS INITIAL OR
     NOT mahnv-xmupd IS INITIAL.
    PERFORM dequeue.
    MESSAGE e148(f0) WITH mahnv-laufd mahnv-laufi
                     RAISING lock_failed.
*    Mahnlauf & & ist von anderem Benutzer gesperrt
  ENDIF.

*--- IMPORT DUNNING PARAMETERS -----------------------------------------
  IF i_inkey IS INITIAL.               " Read from RFDT
    f150id-laufd = f150v-laufd.
    f150id-laufi = f150v-laufi.
    f150id-objkt = 'PARM'.
    f150versionpar = space.
    IMPORT f150v-ausdt f150v-grdat
           buktab bkltab sldtab slktab trdtab trktab f150versionpar
           t_rng_bukrs t_rng_cust t_rng_vend
           t_rng_cust_log t_rng_vend_log
           FROM DATABASE rfdt(fb) ID f150id.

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
      REFRESH: fldtabold, fldtab.
      IMPORT fldtab TO fldtabold FROM DATABASE rfdt(fb) ID f150id.
      LOOP AT fldtabold.
        MOVE-CORRESPONDING fldtabold TO fldtab.
        APPEND fldtab.
      ENDLOOP.
    ENDIF.
  ELSE.                                " Read from memory.
    f150versionpar = space.
    IMPORT f150v-ausdt f150v-grdat
           buktab bkltab jobtab sldtab slktab trdtab trktab
           f150versionpar
           t_rng_bukrs t_rng_cust t_rng_vend
           t_rng_cust_log t_rng_vend_log
           FROM MEMORY ID i_inkey.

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
    endtry.                                                     "2350098
    ELSE.
      REFRESH: fldtabold, fldtab.
      IMPORT fldtab TO fldtabold FROM MEMORY ID i_inkey.
      LOOP AT fldtabold.
        MOVE-CORRESPONDING fldtabold TO fldtab.
        APPEND fldtab.
      ENDLOOP.
    ENDIF.
  ENDIF.
  IF sy-subrc NE 0.
    PERFORM dequeue.
    MESSAGE e103(f0) RAISING parameters_missed.
*   Parameter für den Mahnlauf sind noch nicht erfasst
  ENDIF.

*--- AUTHORITY ---------------------------------------------------------
  PERFORM check_authority USING '11'.

*--- DUNNING RUN START -------------------------------------------------

  PERFORM jobname_prepare.
  PERFORM job_preparation USING i_olddu.
*  PERFORM JOB_FINISH.
  IF 1 = 0.
    SUBMIT sapf150s2   AND RETURN
                           USER sy-uname
                           VIA  JOB jobname NUMBER jobcount
                           WITH laufd = f150v-laufd
                           WITH laufi = f150v-laufi
                           WITH ofi   = 'X'.

    IF f150v-xdran = 'X'.
      SUBMIT sapf150d2     AND RETURN
                           USER sy-uname
                           VIA  JOB jobname NUMBER jobcount
                           WITH p_laufd   = f150v-laufd
                           WITH p_laufi   = f150v-laufi
                           WITH p_update  = 'X'
                           WITH p_disp    = space
                           WITH p_dest    = f150v-pdest
                           WITH p_immed   = f150v-pimmed
                           WITH p_ofi     = 'X'.
    ENDIF.
  ENDIF.


  f150v-xstrf = 'X'.
  CALL FUNCTION 'JOB_CLOSE'
       EXPORTING
            jobname              = tbtco-jobname
            jobcount             = jobcount
            strtimmed            = f150v-xstrf
*              TARGETSYSTEM         = F150V-BHOST
       EXCEPTIONS
            cant_start_immediate = 01
            invalid_startdate    = 02
            jobname_missing      = 03
            job_close_failed     = 04
            job_nosteps          = 05
            job_notex            = 06
            lock_failed          = 07.

  IF sy-subrc <> 0.
    CALL FUNCTION 'BP_JOB_DELETE'
         EXPORTING
              jobname    = tbtco-jobname
              jobcount   = jobcount
              forcedmode = 'X'
         EXCEPTIONS
              OTHERS     = 04.
    PERFORM dequeue.
    MESSAGE e339(f0) WITH tbtco-jobname RAISING job_close_failed.
*     Fehler innerhalb des FB 'JOB_CLOSE' aufgetreten (Job &)
  ENDIF.
*------- Status in MAHNV setzen ----------------------------------------
  mahnv-xmupd = space.
  IF f150v-xdran = 'X'.                " Selektion und Druck
    mahnv-xmsel = '1'.
    mahnv-xmpri = 'P'.
    MESSAGE s156(f0).
*   Mahnselektion und Druck sind eingeplant
  ELSE.                                " Nur Selektion
    mahnv-xmsel = 'P'.
    mahnv-xmpri = space.
    MESSAGE s150(f0).
*   Mahnselektion ist eingeplant
  ENDIF.
  UPDATE mahnv.

*--- DEQUEUE -----------------------------------------------------------
  PERFORM dequeue.

ENDFUNCTION.
