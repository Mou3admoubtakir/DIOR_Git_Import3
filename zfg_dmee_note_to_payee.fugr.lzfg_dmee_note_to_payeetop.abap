FUNCTION-POOL ZFG_DMEE_NOTE_TO_PAYEE MESSAGE-ID DMEE_ABA.

DATA: wa_dmee_type  TYPE dmee_type_aba,
      wa_ddgotstate TYPE ddgotstate,
      tabname       TYPE tabname16,
      help_treetype TYPE dmee_treetype_aba,
      x_appl        TYPE xfeld.

*-------Types for f4 help on screen--------
*  for screen field tree_type:
TYPES: BEGIN OF it_type_text_values,
         langu     LIKE dmee_type_t_aba-langu,
         treetype  LIKE dmee_type_t_aba-tree_type,
         text      LIKE dmee_type_t_aba-text,
       END OF it_type_text_values.

TYPES: BEGIN OF it_type_f4_values,
         treetype  LIKE dmee_type_t_aba-tree_type,
         text      LIKE dmee_type_t_aba-text,
       END OF it_type_f4_values.

*   for screen field tree_id:
TYPES: BEGIN OF it_treeid_text_values,
         langu     LIKE dmee_t_aba-langu,
         treetype  LIKE dmee_t_aba-tree_type,
         treeid    LIKE dmee_t_aba-tree_id,
         text      LIKE dmee_t_aba-text,
       END OF it_treeid_text_values.

TYPES: BEGIN OF it_treeid_f4_values,
         treetype  LIKE dmee_aba-tree_type,
         treeid    LIKE dmee_aba-tree_id,
         text      LIKE dmee_t_aba-text,
       END OF it_treeid_f4_values.

TYPES: BEGIN OF it_treeid_short_f4,
        treeid    LIKE dmee_aba-tree_id,
        text      LIKE dmee_t_aba-text,
       END OF it_treeid_short_f4.

* Internal table, containing F4 values in screen field tree_type
DATA:  it_type_all TYPE TABLE OF it_type_f4_values,  "ABA and APPL
       wa_type_all TYPE it_type_f4_values.

* Internal table, containing F4 values in screen field tree_id
DATA: it_treeid_all   TYPE TABLE OF it_treeid_f4_values, "ABA and APPL
      wa_treeid_all   TYPE it_treeid_f4_values,
      it_treeid_short TYPE TABLE OF it_treeid_short_f4, "ABA and APPL
      wa_treeid_short TYPE it_treeid_short_f4.

DATA: x_type_filled TYPE xfeld,
      type_value    LIKE dynpread-fieldvalue,
      screen_main   TYPE sy-dynnr,
      type_field    TYPE help_info-dynprofld.
