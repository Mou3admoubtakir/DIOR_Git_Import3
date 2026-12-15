FUNCTION ZDELETE_DUNNING_PARAMETERS.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_INTER) TYPE  C DEFAULT 'X'
*"  EXCEPTIONS
*"      NO_AUTHORITY
*"      PARAMETERS_MISSED
*"      WRONG_STATUS
*"--------------------------------------------------------------------
  DATA: CHAR(1) TYPE  C.

  F150V-LAUFD = I_LAUFD.
  F150V-LAUFI = I_LAUFI.

*--- ENQUEUE -----------------------------------------------------------
  PERFORM ENQUEUE.

*--- IMPORT ADMINISTRATION DATA ----------------------------------------
  SELECT SINGLE * FROM MAHNV WHERE LAUFD = I_LAUFD
                               AND LAUFI = I_LAUFI.
  IF SY-SUBRC NE 0.
    PERFORM DEQUEUE.
    MESSAGE ID 'F0' TYPE 'E' NUMBER '103' RAISING PARAMETERS_MISSED.
*   Parameter für den Mahnlauf sind noch nicht erfasst
  ENDIF.

*--- IMPORT DUNNING PARAMETERS -----------------------------------------
  F150ID-LAUFD = F150V-LAUFD.
  F150ID-LAUFI = F150V-LAUFI.
  F150ID-OBJKT = PARM.
  F150VERSIONPAR = SPACE.
  IMPORT F150V-AUSDT F150V-GRDAT
         BUKTAB BKLTAB SLDTAB SLKTAB TRDTAB TRKTAB F150VERSIONPAR
         FROM DATABASE RFDT(FB) ID F150ID.
  IF SY-SUBRC NE 0.
    PERFORM DEQUEUE.
    MESSAGE ID 'F0' TYPE 'E' NUMBER '038' RAISING PARAMETERS_MISSED.
*   Parameter für den Zahlungslauf sind noch nicht erfasst
  ELSE.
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
  ENDIF.

  IF MAHNV-XMSEL NE SPACE.
    PERFORM DEQUEUE.
    MESSAGE ID 'F0' TYPE 'E' NUMBER '137' RAISING WRONG_STATUS.
*   Mahnselektion bereits erfolgt, Parameter nicht löschbar
  ENDIF.

*--- AUTHORITY ---------------------------------------------------------
  PERFORM CHECK_AUTHORITY USING '02'.

  IF I_INTER = 'X'.
    CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
         EXPORTING
              TITEL         = 'Parameter löschen'(010)
              TEXTLINE1     = 'Sollen die Parameter komplett'(011)
              TEXTLINE2     = 'gelöscht werden ?'(012)
              DEFAULTOPTION = 'N'
         IMPORTING
              ANSWER        = CHAR.
  ELSE.
    CHAR = 'J'.
  ENDIF.

  IF CHAR = 'J'.
*--- DELETE DUNNING PARAMETERS -----------------------------------------
    PERFORM PARAMETERS_DELETE.
  ENDIF.

*--- DEQUEUE -----------------------------------------------------------
  PERFORM DEQUEUE.

ENDFUNCTION.
