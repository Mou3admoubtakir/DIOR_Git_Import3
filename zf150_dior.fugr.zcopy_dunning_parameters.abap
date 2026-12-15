FUNCTION ZCOPY_DUNNING_PARAMETERS.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_COPYD) LIKE  F150V-LAUFD
*"     VALUE(I_COPYI) LIKE  F150V-LAUFI
*"     VALUE(I_XDANP) LIKE  F150V-XDANP OPTIONAL
*"     REFERENCE(I_OVERWRITE_DESTIN) LIKE  BOOLE-BOOLE OPTIONAL
*"  EXCEPTIONS
*"      PARAMETERS_MISSED
*"      PARAMETERS_EXISTS
*"--------------------------------------------------------------------
  ranges:
       t_rng_bukrs for mhnk-bukrs,
       t_rng_cust for mhnk-kunnr,
       t_rng_vend for mhnk-lifnr,
       t_rng_cust_log for mhnk-kunnr,
       t_rng_vend_log for mhnk-lifnr.

  IF I_COPYD GT '00000000' OR I_COPYI NE SPACE.
    F150V-LAUFD = I_LAUFD.
    F150V-LAUFI = I_LAUFI.
    F150V-COPYD = I_COPYD.
    F150V-COPYI = I_COPYI.
    F150V-XDANP = I_XDANP.

*--- CHECK INPUT PARAMETERS --------------------------------------------
    IF F150V-COPYD = SPACE.
      F150V-COPYD = F150V-LAUFD.
    ENDIF.
    IF F150V-COPYI = SPACE.
      F150V-COPYI = F150V-LAUFI.
    ENDIF.

**** TARGET ************************************************************
*--- ENQUEUE -----------------------------------------------------------
    PERFORM ENQUEUE.

   if i_overwrite_destin = space.
*--- CHECK ADMINISTRATION DATA TARGET ----------------------------------
    SELECT SINGLE * FROM MAHNV WHERE LAUFD = F150V-LAUFD
                                 AND LAUFI = F150V-LAUFI.
    IF SY-SUBRC = 0.
      PERFORM DEQUEUE.
      MESSAGE E305(F0) RAISING PARAMETERS_EXISTS.
*     Mahndaten bereitsvorhanden, kopieren nicht möglich
    ENDIF.
*--- CHECK DUNNING PARAMETERS TARGET -----------------------------------
    F150ID-LAUFD = F150V-LAUFD.
    F150ID-LAUFI = F150V-LAUFI.
    F150ID-OBJKT = PARM.


      IMPORT F150V-AUSDT F150V-GRDAT
*          BUKTAB BKLTAB FLDTAB JOBTAB SLDTAB SLKTAB TRDTAB TRKTAB
*          F150VERSIONPAR
           FROM DATABASE RFDT(FB) ID F150ID.
      IF SY-SUBRC = 0.
        PERFORM DEQUEUE.
        MESSAGE E305(F0) RAISING PARAMETERS_EXISTS.
*     Mahndaten bereitsvorhanden, kopieren nicht möglich
      ENDIF.
   endif.
**** SOURCE ************************************************************
*--- IMPORT ADMINISTRATION DATA SOURCE ---------------------------------
    SELECT SINGLE * FROM MAHNV WHERE LAUFD = F150V-COPYD
                                 AND LAUFI = F150V-COPYI.
    IF SY-SUBRC NE 0.
      PERFORM DEQUEUE.
      MESSAGE E110(F0) RAISING PARAMETERS_MISSED.
*     Referenzdaten sind nicht vorhanden
    ENDIF.

*--- IMPORT DUNNING PARAMETERS SOURCE-----------------------------------
    F150ID-LAUFD = F150V-COPYD.
    F150ID-LAUFI = F150V-COPYI.
    F150ID-OBJKT = PARM.

    F150VERSIONPAR = SPACE.
    IMPORT F150V-AUSDT F150V-GRDAT
           BUKTAB BKLTAB SLDTAB SLKTAB TRDTAB TRKTAB F150VERSIONPAR
           t_rng_bukrs t_rng_cust t_rng_vend
           t_rng_cust_log t_rng_vend_log
           FROM DATABASE RFDT(FB) ID F150ID.
    IF SY-SUBRC NE 0.
      PERFORM DEQUEUE.
      MESSAGE E110(F0) RAISING PARAMETERS_MISSED.
*     Referenzdaten sind nicht vorhanden
    ELSE.
*------- FLDTAB alte/neue Version --------------------------------------
      IF F150VERSIONPAR GE '03'.                                "2219910
        IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.         "2219910
      ELSEIF F150VERSIONPAR GE '01'.                            "2219910
        REFRESH: FLDTABOLD2, FLDTAB.                            "2219910
        CLEAR:   FLDTABOLD2, FLDTAB.                            "2219910
        try.                                                    "2350098
          IMPORT FLDTAB TO FLDTABOLD2 FROM DATABASE RFDT(FB) ID F150ID.
        LOOP AT FLDTABOLD2.                                     "2219910
          MOVE-CORRESPONDING FLDTABOLD2 TO FLDTAB.              "2219910
          APPEND FLDTAB.                                        "2219910
        ENDLOOP.                                                "2219910
        CATCH  CX_SY_IMPORT_MISMATCH_ERROR.                     "2350098
*         try import for F150VERSIONPAR = '03'                  "2350098
          IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.       "2350098
        endtry.                                                 "2350098
      ELSE.
        REFRESH: FLDTABOLD, FLDTAB.
        IMPORT FLDTAB TO FLDTABOLD FROM DATABASE RFDT(FB) ID F150ID.
        LOOP AT FLDTABOLD.
          MOVE-CORRESPONDING FLDTABOLD TO FLDTAB.
          APPEND FLDTAB.
        ENDLOOP.
      ENDIF.
    ENDIF.

*--- AUTHORITY ---------------------------------------------------------
    PERFORM CHECK_AUTHORITY USING '02'.

*--- DATE ADJUST -------------------------------------------------------
    IF I_XDANP = 'X'.
      REFE = F150V-LAUFD - F150V-COPYD.
      F150V-AUSDT =  F150V-AUSDT + REFE.
      F150V-GRDAT =  F150V-GRDAT + REFE.
    ENDIF.

*--- SAVE PARAMETERS TARGET --------------------------------------------
    F150ID-LAUFD = F150V-LAUFD.
    F150ID-LAUFI = F150V-LAUFI.
    F150V-COPYD = SPACE.
    F150V-COPYI = SPACE.
    REFRESH JOBTAB.
*   PERFORM PARAMETERS_SAVE.
    F150ID-OBJKT = PARM.
    F150VERSIONPAR = F150VERSIONNEW3.                          "2315077
    EXPORT F150V-AUSDT F150V-GRDAT
      BUKTAB BKLTAB FLDTAB JOBTAB SLDTAB SLKTAB TRDTAB TRKTAB
      F150VERSIONPAR
      t_rng_bukrs t_rng_cust t_rng_vend
      t_rng_cust_log t_rng_vend_log
    TO DATABASE RFDT(FB) ID F150ID.
*--- SAVE ADMINISTRATION DATA TARGET -----------------------------------
    select single * from mahnv where laufd = F150V-LAUFD
                                 and laufi = F150V-LaufI.
    if sy-subrc = 0.
      CLEAR MAHNV.
      MAHNV-LAUFD = F150V-LAUFD. MAHNV-LAUFI = F150V-LAUFI.
      update mahnv.
    elseif sy-subrc = 4.
      CLEAR MAHNV.
      MAHNV-LAUFD = F150V-LAUFD.  MAHNV-LAUFI = F150V-LAUFI.
      INSERT MAHNV.
    endif.
*--- DEQUEUE -----------------------------------------------------------
    PERFORM DEQUEUE.
  ENDIF.
ENDFUNCTION.
