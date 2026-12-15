FUNCTION ZF150_READ_MAHNV.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_XREAD_DEFAULT) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  EXPORTING
*"     VALUE(E_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(E_LAUFI) LIKE  F150V-LAUFI
*"  CHANGING
*"     VALUE(C_MAHNV) LIKE  MAHNV STRUCTURE  MAHNV
*"     VALUE(C_XNEW) LIKE  BOOLE-BOOLE
*"  EXCEPTIONS
*"      NO_IDENT
*"      NO_PARAM
*"--------------------------------------------------------------------
* declaration
  DATA:  BEGIN OF PARAM,
           LAUFD   LIKE F150V-LAUFD,
           LAUFI   LIKE F150V-LAUFI,
         END OF PARAM.

* init the export parameter
  E_LAUFD = I_LAUFD.
  E_LAUFI = I_LAUFI.

* check if f150v values are valid and determine default
  IF I_LAUFD IS INITIAL OR I_LAUFI IS INITIAL.
    CLEAR C_MAHNV.
    GET PARAMETER ID 'FMD' FIELD PARAM.
    E_LAUFD = PARAM-LAUFD.
    E_LAUFI = PARAM-LAUFI.
    IF E_LAUFD IS INITIAL OR E_LAUFI IS INITIAL.
      MESSAGE E165(F0) RAISING NO_IDENT.
    ENDIF.
  ENDIF.

* check if table has to be reread
  IF E_LAUFD NE H_SAVE_MAHNV-LAUFD OR E_LAUFI NE H_SAVE_MAHNV-LAUFI.

*   reread control record
    SELECT SINGLE * FROM MAHNV INTO  C_MAHNV
                               WHERE LAUFD = E_LAUFD
                               AND   LAUFI = E_LAUFI.
    H_SAVE_MAHNV = C_MAHNV.


*   issue error message if applicable
    IF SY-SUBRC NE 0.
      CLEAR C_MAHNV.
      CLEAR H_SAVE_MAHNV.
      MESSAGE E136(F0) WITH E_LAUFD E_LAUFI RAISING NO_PARAM.
    ENDIF.

    C_XNEW   = 'X'.

*   determine and reset parameter id
    PARAM-LAUFD = E_LAUFD.
    PARAM-LAUFI = E_LAUFI.
    SET PARAMETER ID 'FMD' FIELD PARAM.


  ENDIF.





ENDFUNCTION.
