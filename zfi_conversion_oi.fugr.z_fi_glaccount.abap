FUNCTION z_fi_glaccount.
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
* Begin of deletion - ASD20131001
*  TYPES : BEGIN OF gxs_knb1,
*            kunnr TYPE kunnr,
*          END OF  gxs_knb1.
* End of deletion - ASD20131001

* Begin of Addition - ASD20131001
  TYPES: BEGIN OF gxs_lfb1,
          lifnr TYPE lifnr,
         END OF gxs_lfb1.
* End of Addition - ASD20131001

  DATA : lv_index    TYPE i,
         lv_bukrs    TYPE bukrs,
*         lv_kunnr    TYPE kunnr,"Deletion - ASD20131001
*         lt_knb1     TYPE STANDARD TABLE OF gxs_knb1. " Deletion - ASD20131001
         lv_lifnr    TYPE lifnr, "Addition - ASD20131001
         lt_lfb1     TYPE STANDARD TABLE OF gxs_lfb1. "Addition - ASD20131001


  FIELD-SYMBOLS: <fs> TYPE ANY.

* Begin of Addition - ASD20131001
  CLEAR: lv_index, lv_bukrs, lv_lifnr.
  REFRESH lt_lfb1.
* End of Addition - ASD20131001

  lv_index = sfield.
  ASSIGN COMPONENT lv_index OF STRUCTURE s_line TO <fs>.
  IF <fs> IS ASSIGNED.
    lv_bukrs = source_id.

* Begin of Deletion - ASD20131001
*    SELECT  kunnr
*    FROM    knb1
*    INTO TABLE lt_knb1
* End of Deletion - ASD20131001
    SELECT lifnr
      FROM lfb1
      INTO TABLE lt_lfb1
      WHERE bukrs    EQ lv_bukrs
      AND   altkn EQ <fs>.
    IF sy-subrc EQ 0.
      READ TABLE lt_lfb1 INTO lv_lifnr INDEX 1.
      IF sy-subrc EQ 0.
        value = lv_lifnr.
      ENDIF.
    ENDIF.

  ENDIF.

ENDFUNCTION.
