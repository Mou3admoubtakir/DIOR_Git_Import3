*----------------------------------------------------------------------*
***INCLUDE LDMEES_ABAF02 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  f4_treetype
*&---------------------------------------------------------------------*
FORM f4_treetype USING  p_program     TYPE sy-repid
                        p_screen      TYPE sy-dynnr
                        p_dynprofield TYPE help_info-dynprofld.
* display only in F4-Dynpro if records were found
  READ TABLE it_type_all INDEX 1 TRANSPORTING NO FIELDS.
  IF sy-subrc = 0.
    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        retfield        = 'TREETYPE'
        dynpprog        = p_program
        dynpnr          = p_screen
        dynprofield     = p_dynprofield
        value_org       = 'S'
      TABLES
        value_tab       = it_type_all
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.
  ENDIF.

ENDFORM.                    " f4_treetype
