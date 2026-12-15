FUNCTION ZCHECK_REPRINT.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"  EXPORTING
*"     VALUE(E_UPD_INCMPL) LIKE  BOOLE-BOOLE
*"     VALUE(E_NO_UPD) LIKE  BOOLE-BOOLE
*"--------------------------------------------------------------------

* declaration
  DATA: H_MAHNV LIKE MAHNV.

* initialize export parameters
  E_UPD_INCMPL = SPACE.
  E_NO_UPD     = 'X'.

* determine mahnv entry
  SELECT SINGLE * FROM MAHNV  INTO   H_MAHNV
                              WHERE  LAUFD = I_LAUFD
                              AND    LAUFI = I_LAUFI.

* check if entry is was found and print was aborted
  CHECK SY-SUBRC = 0 AND H_MAHNV-XMPRI = 'A'.

* check if mhnktable for that run contains unprinted entrys
  SELECT * FROM  MHNK WHERE  LAUFD       = I_LAUFD
                      AND    LAUFI       = I_LAUFI
                      AND  ( PRNDT       = '00000000' OR
                             PRNDT IS NULL ) .
    E_UPD_INCMPL = 'X'.
    EXIT.
  ENDSELECT.


* check if mhnktable for that run contains printed entrys
  SELECT * FROM  MHNK WHERE  LAUFD       = I_LAUFD
                      AND    LAUFI       = I_LAUFI
                      AND  ( PRNDT       <> '00000000' AND
                              NOT PRNDT IS NULL ) .
    E_NO_UPD = SPACE.
    EXIT.
  ENDSELECT.

ENDFUNCTION.
