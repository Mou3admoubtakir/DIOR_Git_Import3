FUNCTION Z_FI_VENDOR_ACCT_GRP .
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(SOURCE_ID) TYPE  CHAR30
*"     REFERENCE(OUTPUT_ID) TYPE  CHAR30
*"     REFERENCE(TARGET) TYPE  CHAR30
*"     REFERENCE(S_LINE) TYPE  ANY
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
  DATA : lv_index  TYPE i,
         lv_lifnr  TYPE lifnr,
         lv_lfb1  TYPE lifnr,
         lv_lfa1  TYPE ktokk.
  FIELD-SYMBOLS: <fs> TYPE ANY.
  lv_index = sfield.
  ASSIGN COMPONENT lv_index OF STRUCTURE s_line TO <fs>.
  IF <fs> IS ASSIGNED.

    CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
      EXPORTING
        input  = <fs>
      IMPORTING
        output = lv_lifnr.

    SELECT SINGLE lifnr
    FROM lfb1
    INTO lv_lfb1
    WHERE lifnr EQ lv_lifnr
    AND   bukrs   EQ source_id.
    IF sy-subrc EQ 0 .
      SELECT SINGLE  ktokk
      FROM lfa1
      INTO lv_lfa1
      WHERE lifnr EQ lv_lfb1.
      IF sy-subrc EQ 0.
        value =  lv_lfa1.
      ELSE.
        MESSAGE e019(zfi) WITH lv_lfb1 INTO error-message.
      ENDIF.
    ELSE.
      MESSAGE e018(zfi) WITH <fs> source_id INTO error-message.
    ENDIF.

  ENDIF.
ENDFUNCTION.
