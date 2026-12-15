FUNCTION Z_FI_POSTING_KEY .
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(SOURCE_ID) TYPE  CHAR30
*"     REFERENCE(OUTPUT_ID) TYPE  CHAR30
*"     REFERENCE(TARGET) TYPE  CHAR30
*"     REFERENCE(S_LINE) TYPE  ANY
*"     REFERENCE(LINE) TYPE  C
*"     REFERENCE(SFIELD) TYPE  ANY
*"  EXPORTING
*"     REFERENCE(ERROR) TYPE  BAPIRET2
*"  CHANGING
*"     REFERENCE(VALUE)
*"  EXCEPTIONS
*"      CONTROL_FAILED
*"      NOT_DEFINED
*"      ERROR
*"      OTHERS
*"----------------------------------------------------------------------

   DATA : lv_index    TYPE i,
          lst_convert TYPE ZCORFI004T_CONVT.

  FIELD-SYMBOLS: <fs> TYPE ANY.

 CONSTANTS : lc_devid(6)    TYPE c               VALUE 'COR004',
             lc_domain(2)   TYPE c               VALUE 'FI',
             lc_convrt(7)   TYPE c               VALUE 'CONVERT'.

  lv_index = sfield.
  ASSIGN COMPONENT lv_index OF STRUCTURE s_line TO <fs>.
  IF <fs> IS ASSIGNED.

    SELECT SINGLE * FROM
    ZCORFI004T_CONVT
    INTO lst_convert
    WHERE zcode    EQ lc_devid
    AND   zdomain  EQ lc_domain
    AND   zdata    EQ lc_convrt
    AND   zinput1  EQ SOURCE_ID
    AND   zinput2  EQ TARGET
    AND   zinput3  eq <fs>
    AND   zoutput1 eq line.
    IF sy-subrc EQ 0.
      value = lst_convert-zoutput2.
    ENDIF.

    endif.






ENDFUNCTION.
