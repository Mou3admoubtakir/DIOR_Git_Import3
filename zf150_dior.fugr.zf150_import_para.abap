FUNCTION ZF150_IMPORT_PARA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"  EXPORTING
*"     VALUE(E_AUSDT) LIKE  F150V-AUSDT
*"     VALUE(E_GRDAT) LIKE  F150V-GRDAT
*"  TABLES
*"      T_RNG_BUKRS
*"      T_RNG_CUST
*"      T_RNG_VEND
*"      T_RNG_CUST_LOG OPTIONAL
*"      T_RNG_VEND_LOG OPTIONAL
*"      T_FLDTAB STRUCTURE  IFLDTAB OPTIONAL
*"  EXCEPTIONS
*"      NO_PARAMETERS
*"--------------------------------------------------------------------
* declaration
  RANGES: T_BUKRS FOR MHNK-BUKRS,
          T_KUNNR FOR MHNK-KUNNR,
          T_LIFNR FOR MHNK-LIFNR.

* fill import parameters
  F150ID-OBJKT = PARM.
  F150ID-LAUFD = I_LAUFD.
  F150ID-LAUFI = I_LAUFI.
  F150VERSIONPAR = SPACE.

* import dunning parameters
  IMPORT F150V-AUSDT F150V-GRDAT
         BUKTAB BKLTAB SLDTAB SLKTAB TRDTAB TRKTAB
         T_RNG_BUKRS T_RNG_CUST T_RNG_VEND
         T_RNG_CUST_LOG T_RNG_VEND_LOG F150VERSIONPAR
         FROM DATABASE RFDT(FB) ID F150ID.

* issue error message if necessary
  IF SY-SUBRC NE 0.
    MESSAGE E103(F0) RAISING NO_PARAMETERS.
    EXIT.
  ENDIF.

* check version for the fieldtable
  IF F150VERSIONPAR GE '03'.                                     "2219910
    IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.              "2219910
  ELSEIF F150VERSIONPAR GE '01'.                                 "2219910
    REFRESH: FLDTABOLD2, FLDTAB.                                 "2219910
    CLEAR:   FLDTABOLD2, FLDTAB.                                 "2219910
    try.                                                        "2350098
      IMPORT FLDTAB TO FLDTABOLD2 FROM DATABASE RFDT(FB) ID F150ID.
    LOOP AT FLDTABOLD2.                                          "2219910
      MOVE-CORRESPONDING FLDTABOLD2 TO FLDTAB.                   "2219910
      APPEND FLDTAB.                                             "2219910
    ENDLOOP.                                                     "2219910
      CATCH  CX_SY_IMPORT_MISMATCH_ERROR.                       "2350098
*       try import for F150VERSIONPAR = '03'                    "2350098
        IMPORT FLDTAB FROM DATABASE RFDT(FB) ID F150ID.         "2350098
    endtry.                                                     "2350098
  ELSE.
    REFRESH: FLDTABOLD, FLDTAB.
    IMPORT FLDTAB TO FLDTABOLD FROM DATABASE RFDT(FB) ID F150ID.
    LOOP AT FLDTABOLD.
      MOVE-CORRESPONDING FLDTABOLD TO FLDTAB.
      APPEND FLDTAB.
    ENDLOOP.
  ENDIF.

* check version for the old fieldtable
  IF F150VERSIONPAR LE '01'.
    LOOP AT BUKTAB.
      CLEAR T_BUKRS.
      T_BUKRS-LOW     = BUKTAB-BUKRS.
      T_BUKRS-SIGN    = 'I'.
      T_BUKRS-OPTION  = 'EQ'.
      APPEND T_BUKRS.
    ENDLOOP.
    T_RNG_BUKRS[] = T_BUKRS[].
    LOOP AT SLDTAB.
      T_KUNNR-LOW    = SLDTAB-VONKT.
      T_KUNNR-HIGH   = SLDTAB-BISKT.
      T_KUNNR-SIGN   = 'I'.
      T_KUNNR-OPTION = 'BT'.
      APPEND T_KUNNR.
    ENDLOOP.
    T_RNG_CUST[] = T_KUNNR[].
    REFRESH T_KUNNR.
    LOOP AT SLKTAB.
      T_LIFNR-LOW    = SLKTAB-VONKT.
      T_LIFNR-HIGH   = SLKTAB-BISKT.
      T_LIFNR-SIGN   = 'I'.
      T_LIFNR-OPTION = 'BT'.
      APPEND T_LIFNR.
    ENDLOOP.
    T_RNG_VEND[] = T_LIFNR[].
    REFRESH T_LIFNR.
    LOOP AT TRDTAB.
      T_KUNNR-LOW    = TRDTAB-VONKT.
      T_KUNNR-HIGH   = TRDTAB-BISKT.
      T_KUNNR-SIGN   = 'I'.
      T_KUNNR-OPTION = 'BT'.
      APPEND T_KUNNR.
    ENDLOOP.
    T_RNG_CUST_LOG[] = T_KUNNR[].
    LOOP AT TRKTAB.
      T_LIFNR-LOW    = TRKTAB-VONKT.
      T_LIFNR-HIGH   = TRKTAB-BISKT.
      T_LIFNR-SIGN   = 'I'.
      T_LIFNR-OPTION = 'BT'.
      APPEND T_LIFNR.
    ENDLOOP.
    T_RNG_VEND_LOG[] = T_LIFNR[].
  ENDIF.


* convert into export parameters
  E_AUSDT    = F150V-AUSDT.
  E_GRDAT    = F150V-GRDAT.

* fill additiaonal selections
  LOOP AT FLDTAB.
    CLEAR T_FLDTAB.
    MOVE-CORRESPONDING FLDTAB TO T_FLDTAB.
    APPEND T_FLDTAB.
  ENDLOOP.

ENDFUNCTION.
