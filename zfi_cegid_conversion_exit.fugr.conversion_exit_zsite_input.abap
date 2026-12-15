FUNCTION CONVERSION_EXIT_ZSITE_INPUT.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(INPUT)
*"  EXPORTING
*"     VALUE(OUTPUT)
*"----------------------------------------------------------------------
*----------------------------------------------------------------------*
* Program Description: Conversion Routine for Plant/ Site
* Developer: JVIR_EXT
* Creation Date:   2024-06-15
* RICEFW/Ref: I_142b_Interface from CEGID to S4
* Charm:  3000000342
* TR:     DS2K904687
*----------------------------------------------------------------------*
* Revision History
* Charm:
* TR:
* Developer:
* Date:  YYYY-MM-DD
* Description:
*----------------------------------------------------------------------*
CONSTANTS: lc_cegid  TYPE but0id-type VALUE 'CEGID'.

DATA: lv_partnernum TYPE but0id-idnumber,
      lv_string(20) TYPE c. "REF_KEY_3 (20-character)

*' Get the first 5 characters
  lv_string = input.
  lv_partnernum = lv_string+0(5).

  "' passing retailstoreid to idnumber and type.
  SELECT partner  "#EC CI_NOORDER
      UP TO 1 ROWS
      FROM but0id
      INTO @DATA(lv_partner)
      WHERE type = @lc_cegid
        AND idnumber = @lv_partnernum.
  ENDSELECT.

  IF sy-subrc EQ 0.
      output = lv_partner.
  ENDIF.

ENDFUNCTION.
