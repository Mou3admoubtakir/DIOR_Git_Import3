FUNCTION z_fi_gl_account_cust.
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
  TYPES : BEGIN OF gxs_knb1,
            kunnr TYPE kunnr,
          END OF  gxs_knb1.


  DATA : lv_index     TYPE i,
         lv_bukrs     TYPE bukrs,
         lv_altkn(10) TYPE c, " Add  - ASD20131001
         lv_kunnr     TYPE kunnr,
         lt_knb1      TYPE STANDARD TABLE OF gxs_knb1.


  FIELD-SYMBOLS: <fs> TYPE ANY.

  lv_index = sfield.
  ASSIGN COMPONENT lv_index OF STRUCTURE s_line TO <fs>.
  IF <fs> IS ASSIGNED.
    lv_bukrs = source_id.

    MOVE <fs> TO lv_altkn. " Add - ASD20131001
    SHIFT lv_altkn LEFT DELETING LEADING '0'. " Add - ASD20131001

    SELECT  kunnr
    FROM    knb1
    INTO TABLE lt_knb1
    WHERE bukrs    EQ lv_bukrs
*    AND   altkn EQ <fs>.   " Del - ASD20131001
    AND   altkn EQ lv_altkn." Add - ASD20131001
      IF sy-subrc EQ 0.
        READ TABLE lt_knb1 INTO lv_kunnr INDEX 1.
        IF sy-subrc EQ 0.
          value = lv_kunnr.
        ENDIF.

      ENDIF.

    ENDIF.

  ENDFUNCTION.
