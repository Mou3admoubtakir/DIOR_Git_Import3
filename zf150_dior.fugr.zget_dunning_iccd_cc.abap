FUNCTION ZGET_DUNNING_ICCD_CC.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_BUKRS) LIKE  MHND-BUKRS
*"  TABLES
*"      T_ICCDBUKRS STRUCTURE  IBKRTAB
*"--------------------------------------------------------------------
* declaration
  DATA: H_LINES LIKE SY-TFILL.

* initialization
  REFRESH T_ICCDBUKRS.

* determine t047 from customizing
  DESCRIBE TABLE _T047 LINES H_LINES.
  IF H_LINES = 0.
    SELECT * FROM T047 INTO TABLE _T047.
  ENDIF.

* determine the depending cc
  LOOP AT _T047 WHERE MBUKRS = I_BUKRS.
    T_ICCDBUKRS-BUKRS = _T047-BUKRS.
    APPEND T_ICCDBUKRS.
  ENDLOOP.

* test if there are depended cc
  DESCRIBE TABLE T_ICCDBUKRS LINES H_LINES.
  IF H_LINES = 1.
*   only 1 dependent item no iccd dunning if cc and iccd-cc is the same
    READ TABLE T_ICCDBUKRS INDEX 1.
    IF T_ICCDBUKRS-BUKRS = I_BUKRS.
      REFRESH T_ICCDBUKRS.
    ENDIF.
  ENDIF.

ENDFUNCTION.
