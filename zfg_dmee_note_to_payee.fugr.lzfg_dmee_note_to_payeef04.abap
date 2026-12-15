*----------------------------------------------------------------------*
***INCLUDE LDMEES_ABAF04 .
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  get_f4_treeid_data
*&---------------------------------------------------------------------*
FORM get_f4_treeid_data .
  DATA: it_treeid_text  TYPE TABLE OF it_treeid_text_values,
        wa_treeid_text  TYPE it_treeid_text_values,

         it_treeid_appl TYPE TABLE OF it_treeid_f4_values, "APPL data
         i_appl         TYPE xfeld,
         tab_name       TYPE tabname16.


* ----read data into internal table (ABA and APPL if applicable)-------*
* read data from ABA layer into it_treeid_all
  REFRESH it_treeid_text.
  REFRESH it_treeid_all.
  SELECT tree_type tree_id FROM dmee_aba
    INTO TABLE it_treeid_all              "get all existing trees
    WHERE tree_type <> space AND tree_id <> space.
  IF sy-subrc EQ 0.
    SELECT * FROM dmee_t_aba          "get langu, type, treeID, text
      INTO TABLE it_treeid_text
      WHERE tree_type <> space AND tree_id <> space.
    IF sy-subrc EQ 0.
* check if text in logon language exists and update it_treeid_all if
* something is found
* it_treeid_all finally contains all defined trees in ABA layer and the
* description in logon language
      LOOP AT it_treeid_text INTO wa_treeid_text.
        IF wa_treeid_text-langu EQ sy-langu
            AND NOT wa_treeid_text-text IS INITIAL.
          MOVE-CORRESPONDING wa_treeid_text TO wa_treeid_all.
          MODIFY it_treeid_all FROM wa_treeid_all TRANSPORTING text
            WHERE treetype EQ wa_treeid_all-treetype
            AND   treeid EQ wa_treeid_all-treeid.
        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDIF.

*   Check for APPL layer and read data if applicable
  CLEAR i_appl.
  CALL FUNCTION 'DMEE_CHECK_APPL'
    IMPORTING
      e_appl = i_appl.
  IF i_appl = 'X'.
*  read data from APPL table
    tab_name = 'DMEE_TREE'.           "get all existing DMEE trees
    SELECT tree_type tree_id FROM (tab_name)
      INTO TABLE it_treeid_appl
      WHERE tree_type <> space AND tree_id <> space.
    IF sy-subrc EQ 0.
      REFRESH it_treeid_text.
      CLEAR tab_name.
      tab_name = 'DMEE_TREE_T'.
      SELECT * FROM (tab_name)         "get langu, type, treeID and text
        INTO TABLE it_treeid_text
        WHERE tree_type <> space AND tree_id <> space.
      IF sy-subrc = 0.
* check if text in logon language exists and update it_treeid_appl
        LOOP AT it_treeid_text INTO wa_treeid_text.
          IF wa_treeid_text-langu EQ sy-langu
            AND NOT wa_treeid_text-text IS INITIAL.
            MOVE-CORRESPONDING wa_treeid_text TO wa_treeid_all.
            MODIFY it_treeid_appl FROM wa_treeid_all TRANSPORTING text
               WHERE treetype EQ wa_treeid_all-treetype AND
                     treeid EQ wa_treeid_all-treeid.
          ENDIF.
        ENDLOOP.
* it_treeid_appl contains now all tree types in APPL and the description
* in logon language
* append it_treeid_all that might already contain data from ABA
        LOOP AT it_treeid_appl INTO wa_treeid_all.
          APPEND wa_treeid_all TO it_treeid_all.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDIF.

* now check if the tree_type on screen is already filled and select only
* trees for this tree_type.
* Output in 2-column table it_treeid_short (with tree_id, text)
  IF NOT x_type_filled IS INITIAL.
    REFRESH it_treeid_short.
    LOOP AT it_treeid_all INTO wa_treeid_all.
* select only values of pre-selected tree_type
      IF wa_treeid_all-treetype EQ type_value.
        MOVE-CORRESPONDING wa_treeid_all TO wa_treeid_short.
        APPEND wa_treeid_short TO it_treeid_short.
      ENDIF.
    ENDLOOP.
  ENDIF.

ENDFORM.                    " get_f4_treeid_data
