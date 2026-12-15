*&---------------------------------------------------------------------*
*&  Include           ZFI_ADYEN_FILE_INTEGRATION_SEL
*&---------------------------------------------------------------------*


SELECTION-SCREEN BEGIN OF BLOCK input WITH FRAME TITLE text-s01.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS: p_rb1 RADIOBUTTON GROUP g1 USER-COMMAND choice DEFAULT 'X'. "Server radio button
SELECTION-SCREEN COMMENT (20) text-s02 FOR FIELD p_rb1.
PARAMETERS: p_rb2 RADIOBUTTON GROUP g1.                              "Local radio button
SELECTION-SCREEN COMMENT (20) text-s03 FOR FIELD p_rb2.
SELECTION-SCREEN END OF LINE.

*   Directory path from server
SELECTION-SCREEN BEGIN OF BLOCK server WITH FRAME TITLE text-s04.
PARAMETERS: p_in    TYPE char200 LOWER CASE. " OBLIGATORY.
PARAMETERS: p_arch  TYPE char200 LOWER CASE. " OBLIGATORY.
PARAMETERS: p_error TYPE char200 LOWER CASE. " OBLIGATORY.
SELECTION-SCREEN END OF BLOCK server.

*   File path from local computer
PARAMETERS: p_local TYPE char200 LOWER CASE. " OBLIGATORY.
SELECTION-SCREEN END OF BLOCK input.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_in.
  PERFORM f_get_sap_dir CHANGING p_in.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_arch.
  PERFORM f_get_sap_dir CHANGING p_arch.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_error.
  PERFORM f_get_sap_dir CHANGING p_error.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_local.
  PERFORM f_get_local_filepath CHANGING p_local.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    CASE screen-name.
      WHEN 'P_IN' OR 'P_ARCH' OR 'P_ERROR'.
        IF p_rb1 IS NOT INITIAL. "Server file choice
          screen-input = '1'.
          MODIFY SCREEN.
        ELSE.
          screen-input = '0'.
          MODIFY SCREEN.
        ENDIF.
      WHEN 'P_LOCAL'.
        IF p_rb1 IS INITIAL. "Server file choice
          screen-input = '1'.
          MODIFY SCREEN.
        ELSE.
          screen-input = '0'.
          MODIFY SCREEN.

        ENDIF.
      WHEN OTHERS.
    ENDCASE.
  ENDLOOP.
