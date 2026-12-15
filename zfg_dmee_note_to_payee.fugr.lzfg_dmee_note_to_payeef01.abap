*----------------------------------------------------------------------*
***INCLUDE LDMEES_ABAF01 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  get_f4_treetype_data
*&---------------------------------------------------------------------*
FORM get_f4_treetype_data .

  DATA: it_text_values TYPE TABLE OF it_type_text_values,
        wa_text_values TYPE it_type_text_values,

        it_type_appl   TYPE TABLE OF it_type_f4_values, "APPL data
        l_appl         TYPE xfeld,
        tabname        TYPE tabname16.

* ----read data into internal table (ABA and APPL if applicable)-------*

* read data from ABA layer into it_type_all
  REFRESH it_text_values.
  REFRESH it_type_all.
  SELECT tree_type FROM dmee_type_aba
    INTO TABLE it_type_all                 "get all existing tree types
    WHERE tree_type <> space.
  IF sy-subrc EQ 0.
    SELECT * FROM dmee_type_t_aba    "get langu, type, text
      INTO TABLE it_text_values
      WHERE tree_type <> space.
    IF sy-subrc EQ 0.
*check if text in logon language exists and update it_type_all if
*something
*is found
*it_type_all contains finally all tree types in ABA layer and
*description in
*logon language
      LOOP AT it_text_values INTO wa_text_values.
        IF wa_text_values-langu EQ sy-langu
            AND NOT wa_text_values-text IS INITIAL.
          MOVE-CORRESPONDING wa_text_values TO wa_type_all.
          MODIFY it_type_all FROM wa_type_all TRANSPORTING text
            WHERE treetype EQ wa_type_all-treetype.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.

*   Check for APPL layer
  CLEAR l_appl.
  CALL FUNCTION 'DMEE_CHECK_APPL'
    IMPORTING
      e_appl = l_appl.
  IF l_appl = 'X'.
*  read data from APPL table
    tabname = 'DMEE_TREE_TYPE'.            "get all existing tree types
    SELECT tree_type FROM (tabname)
      INTO TABLE it_type_appl
      WHERE tree_type <> space.
    IF sy-subrc EQ 0.
      REFRESH it_text_values.
      CLEAR tabname.
      tabname = 'DMEE_TREE_TYPE_T'.
      SELECT * FROM (tabname)              "get langu, type and text
        INTO TABLE it_text_values
        WHERE tree_type <> space.
      IF sy-subrc = 0.
* check if text in logon language exists and update it_type_appl
        LOOP AT it_text_values INTO wa_text_values.
          IF wa_text_values-langu EQ sy-langu
            AND NOT wa_text_values-text IS INITIAL.
            MOVE-CORRESPONDING wa_text_values TO wa_type_all.
            MODIFY it_type_appl FROM wa_type_all TRANSPORTING text
               WHERE treetype EQ wa_type_all-treetype.
          ENDIF.
        ENDLOOP.
*it_type_appl now contains all tree types in APPL and the description in
*logon language
* append it_type_all that might already contain data from ABA
        LOOP AT it_type_appl INTO wa_type_all.
          APPEND wa_type_all TO it_type_all.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDIF.

* if nothing is found in APPL and ABA return a message
  READ TABLE it_type_all INDEX 1 TRANSPORTING NO FIELDS.
  IF sy-subrc <> 0.
    MESSAGE ID 'DH' TYPE 'S' NUMBER '801'.
  ENDIF.

ENDFORM.                    " get_f4_treetype_data
