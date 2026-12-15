FUNCTION ZF150_FIELD_SELECTION_HELP.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  EXPORTING
*"     VALUE(E_FELDN) LIKE  F110HELP-FELDN
*"     VALUE(E_FLDTX) LIKE  F110HELP-FLDTX
*"--------------------------------------------------------------------
  DATA: loc_datum LIKE sy-datum.

*------- T042FSL auswerten ---------------------------------------------
  loc_datum = sy-datum - 90.
* REFRESH FLSTAB.
* CLEAR FLSTAB.
  DESCRIBE TABLE lastsel_tab LINES sy-tfill.
  IF sy-tfill = 0.
    SELECT feldn FROM  t047fsl
               INTO  CORRESPONDING FIELDS OF TABLE lastsel_tab
               WHERE datum GE loc_datum.
    DESCRIBE TABLE lastsel_tab LINES sy-tfill.
    IF sy-tfill ge 1.
       lastsel_tab = text-325.
       lastsel_tab-feldn = '...'.
       APPEND lastsel_tab.
     endif.
  endif.
  DESCRIBE TABLE lastsel_tab LINES sy-tfill.
  IF sy-tfill ge 1.
    flstab[] = lastsel_tab[].
    PERFORM feldauswahl_letzte.
  ELSE.
    PERFORM feldauswahl_tabelle.
  ENDIF.

*------- Rückgabewerte versorgen ---------------------------------------
  e_feldn = feldname_h.
  LOOP AT flstab WHERE feldn = feldname_h.
    e_fldtx = flstab-fldtx.
    EXIT.
  ENDLOOP.
ENDFUNCTION.
