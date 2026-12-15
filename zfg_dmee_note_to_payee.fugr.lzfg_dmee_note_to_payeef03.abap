*----------------------------------------------------------------------*
***INCLUDE LDMEES_ABAF03 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  get_dynpro_data
*&---------------------------------------------------------------------*
FORM get_dynpro_data  USING p_program  TYPE sy-repid
                            p_screen   TYPE sy-dynnr
                            p_type_fld type help_info-dynprofld.

  DATA: l_dynp0200 LIKE dynpread OCCURS 1 WITH HEADER LINE.

  CLEAR: x_type_filled, type_value.
  REFRESH l_dynp0200.

* transfer screen fields to l_dynp0200
  MOVE p_type_fld TO l_dynp0200-fieldname.
  APPEND l_dynp0200.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      dyname     = p_program
      dynumb     = p_screen
    TABLES
      dynpfields = l_dynp0200
    EXCEPTIONS
      OTHERS     = 1.
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

* check if screen field tree-type contains any value
  IF NOT l_dynp0200-fieldvalue IS INITIAL.
    x_type_filled = 'X'.
    type_value = l_dynp0200-fieldvalue.
  ENDIF.

ENDFORM.                    " get_dynpro_data
