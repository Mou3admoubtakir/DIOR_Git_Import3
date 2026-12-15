*----------------------------------------------------------------------*
***INCLUDE LDMEES_ABAF05 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  f4_treeid
*&---------------------------------------------------------------------*
FORM f4_treeid  USING p_program     TYPE sy-repid
                      p_screen      TYPE sy-dynnr
                      p_dynprofield TYPE help_info-dynprofld
                      p_type_fld    TYPE help_info-dynprofld.

  DATA: lt_dynpfields TYPE TABLE OF dselc,
        wa_dynpfields TYPE dselc.

* display 2-column table (it_treeid_short) if screen field tree_type is
* filled
  IF x_type_filled = 'X'.
* display only in F4-Dynpro if records were found
    READ TABLE it_treeid_short INDEX 1 TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
        EXPORTING
          retfield        = 'TREEID'
          dynpprog        = p_program
          dynpnr          = p_screen
          dynprofield     = p_dynprofield
          value_org       = 'S'
        TABLES
          value_tab       = it_treeid_short
        EXCEPTIONS
          parameter_error = 1
          no_values_found = 2
          OTHERS          = 3.
      IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
      ENDIF.
    ENDIF.

* display treetype, treeID and text (it_treeid_all)
* if tree_type is empty
  ELSE.
    READ TABLE it_treeid_all INDEX 1 TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
* first fill l_dynpfields with screen field tree_type
* to get the screen field tree_type filled with selected value
      MOVE p_type_fld TO wa_dynpfields-dyfldname.
      MOVE 'F0001' TO wa_dynpfields-fldname.
      APPEND wa_dynpfields TO lt_dynpfields.

      CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
        EXPORTING
          retfield         = 'TREEID'
          dynpprog         = p_program
          dynpnr           = p_screen
          dynprofield      = p_dynprofield
          value_org        = 'S'
          callback_program = 'SAPLDMEES_ABA'
          callback_form    = 'FILL_TREETYPE_FIELD'
        TABLES
          value_tab        = it_treeid_all
          dynpfld_mapping  = lt_dynpfields
        EXCEPTIONS
          parameter_error  = 1
          no_values_found  = 2
          OTHERS           = 3.
      IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
      ENDIF.
* if nothing is found in APPL and ABA return a message
    ELSE.
      MESSAGE ID 'DH' TYPE 'S' NUMBER '801'.
    ENDIF.
  ENDIF.

ENDFORM.                                                    " f4_treeid
*&---------------------------------------------------------------------*
*&      Form  fill_treetype_field
*&---------------------------------------------------------------------*
*       This form is used to deliver the values of two screen fields
*       back to screen by FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST
*----------------------------------------------------------------------*
FORM fill_treetype_field TABLES record_tab STRUCTURE seahlpres
            CHANGING shlp TYPE shlp_descr
                     callcontrol LIKE ddshf4ctrl.

  DATA: interface LIKE LINE OF shlp-interface.

  interface-valtabname = screen_main.
  interface-valfield   = type_field.

  MODIFY shlp-interface FROM interface
         TRANSPORTING valtabname valfield
         WHERE shlpfield = 'TREETYPE'.

ENDFORM.                    " fill_treetype_field
