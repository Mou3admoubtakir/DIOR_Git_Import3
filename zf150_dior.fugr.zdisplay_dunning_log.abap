FUNCTION ZDISPLAY_DUNNING_LOG.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"--------------------------------------------------------------------

* declaration
  DATA: H_LINES LIKE SY-TFILL.

* refresh the display table
  REFRESH TI_FIMSG.

* determine number of entrys
  DESCRIBE TABLE T_FIMSG LINES H_LINES.

* add dummy message if table is empty
  IF H_LINES = 0.
    IF 1 = 0. MESSAGE S404. ENDIF.
    CLEAR TI_FIMSG.
    TI_FIMSG-MSGID = 'FM'.
    TI_FIMSG-MSGTY = 'S'.
    TI_FIMSG-MSGNO = '404'.
  ENDIF.


* set the global parameter
  TI_FIMSG[] = T_FIMSG[].

* display the log
  CALL SCREEN 2001 STARTING AT  3 06
                   ENDING   AT 85 20.

ENDFUNCTION.
