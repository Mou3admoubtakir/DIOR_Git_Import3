FUNCTION ZGET_DUNNING_ICCD_LEADING_CC.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_BUKRS) LIKE  MHND-BUKRS
*"  EXPORTING
*"     VALUE(E_BUKRS) LIKE  MHND-BUKRS
*"--------------------------------------------------------------------
* declaration
  DATA: H_LINES LIKE SY-TFILL.

* initialization
  E_BUKRS = I_BUKRS.

* determine t047 from customizing
  DESCRIBE TABLE _T047 LINES H_LINES.
  IF H_LINES = 0.
    SELECT * FROM T047 INTO TABLE _T047.
  ENDIF.

* determine leading cc
  READ TABLE _T047 WITH KEY BUKRS = I_BUKRS.
  IF SY-SUBRC = 0 AND _T047-MBUKRS <> SPACE.
    E_BUKRS = _T047-MBUKRS.
  ENDIF.
ENDFUNCTION.
