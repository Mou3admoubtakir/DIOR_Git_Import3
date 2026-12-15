FUNCTION zfi_posting_key_bal .
*"--------------------------------------------------------------------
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
*"--------------------------------------------------------------------

  DATA : lv_index    TYPE i,
         lst_convert TYPE zcorfi004t_convt.

  FIELD-SYMBOLS: <fs> TYPE ANY.

  DATA: lv_zinput3 TYPE zallca015e_input3,
        lv_zinput4 TYPE zallca015e_output1.

  CONSTANTS : lc_devid(6)    TYPE c               VALUE 'COR004',
              lc_domain(2)   TYPE c               VALUE 'FI',
              lc_convrt(7)   TYPE c               VALUE 'CONVERT',
              lc_pos(8)      TYPE c               VALUE 'POSITIVE',
              lc_neg(8)      TYPE c               VALUE 'NEGATIVE'.
move line to lv_zinput4.
  lv_index = sfield.
  ASSIGN COMPONENT lv_index OF STRUCTURE s_line TO <fs>.
  IF <fs> IS ASSIGNED.
    IF <fs> > 0.
      lv_zinput3 = lc_pos.
    ELSE.
      lv_zinput3 = lc_neg.
    ENDIF.
     SELECT SINGLE * FROM
      zcorfi004t_convt
      INTO lst_convert
      WHERE zcode    EQ lc_devid
      AND   zdomain  EQ lc_domain
      AND   zdata    EQ lc_convrt
      AND   zinput1  EQ source_id
      AND   zinput2  EQ target
      AND   zinput3  EQ lv_zinput3
      AND   zoutput1 EQ lv_zinput4.
      IF sy-subrc EQ 0.
        value = lst_convert-zoutput2.
      ENDIF.
  ENDIF.






ENDFUNCTION.
