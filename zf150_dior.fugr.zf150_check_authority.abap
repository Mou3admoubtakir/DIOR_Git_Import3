FUNCTION ZF150_CHECK_AUTHORITY.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD DEFAULT '00000000'
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI DEFAULT SPACE
*"     VALUE(I_ACTVT) TYPE  C
*"     VALUE(I_ACTVT_ALT) TYPE  C DEFAULT SPACE
*"     VALUE(I_BUKRS) LIKE  MHNK-BUKRS DEFAULT SPACE
*"     VALUE(I_KUNNR) LIKE  MHNK-KUNNR DEFAULT SPACE
*"     VALUE(I_LIFNR) LIKE  MHNK-LIFNR DEFAULT SPACE
*"  EXPORTING
*"     VALUE(E_XALT) LIKE  BOOLE-BOOLE
*"  EXCEPTIONS
*"      NO_AUTHORITY
*"      NO_PARAMETERS
*"      NO_AUTHORITY_BUKRS
*"      NO_AUTHORITY_KOART
*"--------------------------------------------------------------------
* declaration
  DATA:   H_LINES    LIKE SY-TABIX,
          H_ETXT(35) TYPE C.

  RANGES: T_BUKRS FOR MHNK-BUKRS,
          T_KUNNR FOR MHNK-KUNNR,
          T_LIFNR FOR MHNK-LIFNR,
          T_KUNNR_LOG FOR MHNK-KUNNR,
          T_LIFNR_LOG FOR MHNK-LIFNR.


* init the exit parameter. xalt will be set to 'X' if the user has
* the authority for the alternate activity but not for the first actvt
* the alternate activity should allow less that the first activity
  E_XALT = SPACE.

* get the activity text
  PERFORM GET_ACTVT_TXT USING I_ACTVT CHANGING H_ETXT.

* import the parameters
  IF NOT I_LAUFI IS INITIAL.
    CALL FUNCTION 'F150_IMPORT_PARA'
         EXPORTING
              I_LAUFD        = I_LAUFD
              I_LAUFI        = I_LAUFI
         TABLES
              T_RNG_BUKRS    = T_BUKRS
              T_RNG_CUST     = T_KUNNR
              T_RNG_VEND     = T_LIFNR
              T_RNG_CUST_LOG = T_KUNNR_LOG
              T_RNG_VEND_LOG = T_LIFNR_LOG
         EXCEPTIONS
              NO_PARAMETERS  = 1
              OTHERS         = 2.
    IF SY-SUBRC <> 0.
      MESSAGE E441 WITH I_LAUFD I_LAUFI RAISING NO_PARAMETERS.
    ENDIF.
  ENDIF.

  if i_bukrs = space.
     SELECT BUKRS FROM T001 INTO TABLE T_IBKRTAB where bukrs in T_BUKRS.
  else.
    refresh t_ibkrtab.
    t_ibkrtab-bukrs = i_bukrs.
    append t_ibkrtab.
  endif.
* check the authority for cc
  LOOP AT T_IBKRTAB.
    AUTHORITY-CHECK OBJECT 'F_MAHN_BUK'
      ID 'FBTCH' FIELD I_ACTVT
      ID 'BUKRS' FIELD T_IBKRTAB-BUKRS.
    IF SY-SUBRC <> 0.
*     check the alternate authority if applicable
      IF I_ACTVT_ALT <> SPACE.
        AUTHORITY-CHECK OBJECT 'F_MAHN_BUK'
          ID 'FBTCH' FIELD I_ACTVT_ALT
          ID 'BUKRS' FIELD T_IBKRTAB-BUKRS.
      ENDIF.
      IF SY-SUBRC <> 0.
        MESSAGE E442 WITH H_ETXT T_IBKRTAB-BUKRS RAISING NO_AUTHORITY_BUKRS. "1138571
      ELSE.
        MESSAGE S442 WITH H_ETXT T_IBKRTAB-BUKRS.
        E_XALT = 'X'.
      ENDIF.
    ENDIF.
  ENDLOOP.

* check authority for customers
  READ TABLE T_KUNNR INDEX 1.
  IF SY-SUBRC = 0 OR NOT I_KUNNR IS INITIAL.
    AUTHORITY-CHECK OBJECT 'F_MAHN_KOA'
      ID 'FBTCH' FIELD I_ACTVT
      ID 'KOART' FIELD 'D'.
    IF SY-SUBRC NE 0.
*     check the alternate authority if applicable
      IF I_ACTVT_ALT <> SPACE.
        AUTHORITY-CHECK OBJECT 'F_MAHN_KOA'
          ID 'FBTCH' FIELD I_ACTVT_ALT
          ID 'KOART' FIELD 'D'.
      ENDIF.
      IF SY-SUBRC <> 0.
        MESSAGE E443 WITH H_ETXT 'D' RAISING NO_AUTHORITY_KOART.             "1138571
      ELSE.
        MESSAGE S443 WITH H_ETXT 'D'.
        E_XALT = 'X'.
      ENDIF.
    ENDIF.
  ENDIF.

* check authority for vendors
  READ TABLE T_LIFNR INDEX 1.
  IF SY-SUBRC = 0 OR NOT I_LIFNR IS INITIAL.
    AUTHORITY-CHECK OBJECT 'F_MAHN_KOA'
      ID 'FBTCH' FIELD I_ACTVT
      ID 'KOART' FIELD 'K'.
    IF SY-SUBRC NE 0.
*     check the alternate authority if applicable
      IF I_ACTVT_ALT <> SPACE.
        AUTHORITY-CHECK OBJECT 'F_MAHN_KOA'
          ID 'FBTCH' FIELD I_ACTVT_ALT
          ID 'KOART' FIELD 'K'.
      ENDIF.
      IF SY-SUBRC <> 0.
        MESSAGE E443 WITH H_ETXT 'K' RAISING NO_AUTHORITY_KOART.             "1138571
      ELSE.
        MESSAGE S443 WITH H_ETXT 'K'.
        E_XALT = 'X'.
      ENDIF.
    ENDIF.
  ENDIF.


ENDFUNCTION.

*&---------------------------------------------------------------------*
*&      Form  GET_ACTVT_TXT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_I_ACTVT  text                                              *
*      <--P_H_ETXT  text                                               *
*----------------------------------------------------------------------*
FORM GET_ACTVT_TXT USING    I_ACTVT TYPE C
                   CHANGING E_ETXT  TYPE C.

  CASE I_ACTVT.
*   Edit parameters
    WHEN '02'.   E_ETXT = TEXT-302.

*   display parametesr
    WHEN '03'.   E_ETXT = TEXT-303.

*   start dunning selection
    WHEN '11'.   E_ETXT = TEXT-311.

*   edit dunning selection
    WHEN '12'.   E_ETXT = TEXT-312.

*   display dunning selection
    WHEN '13'.   E_ETXT = TEXT-313.

*   delete dunning selection
    WHEN '14'.   E_ETXT = TEXT-314.

*   start dunning print run
    WHEN '21'.   E_ETXT = TEXT-321.

*   start dunning test print
    WHEN '22'.   E_ETXT = TEXT-322.

*   delete dunning print run
    WHEN '24'.   E_ETXT = TEXT-324.

*   undefined activity
    WHEN OTHERS. E_ETXT = I_ACTVT.
  ENDCASE.



ENDFORM.                    " GET_ACTVT_TXT
