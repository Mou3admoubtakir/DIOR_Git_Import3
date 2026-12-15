FUNCTION CONVERSION_EXIT_ZGLAC_OUTPUT.
*"--------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(INPUT)
*"  EXPORTING
*"     VALUE(OUTPUT)
*"--------------------------------------------------------------------
*----------------------------------------------------------------------*
* Program Description: Conversion Routine for GL Account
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

  CONSTANTS: lc_name          TYPE tvarvc-name VALUE 'Z_142B_GL_ACCOUNT',
             lc_position1(10) TYPE c VALUE '0000000001',
             lc_position2(10) TYPE c VALUE '0000000002'.


  SELECT name,
          low,
          high
     FROM tvarvc
     INTO TABLE @DATA(lt_tvarvc)
     WHERE name = @lc_name.

  IF sy-subrc EQ 0.

    DATA(lv_low)  = VALUE #( lt_tvarvc[ name = lc_name ]-low OPTIONAL ).  "#EC CI_STDSEQ
    DATA(lv_high) = VALUE #( lt_tvarvc[ name = lc_name ]-high OPTIONAL ). "#EC CI_STDSEQ

    IF input EQ lc_position1.                               "0000000001
      output = lv_high.                                     "0000470304
    ELSEIF input EQ lc_position2.                           "0000000002
      output = lv_low.                                      "0000411216
    ENDIF.

  ENDIF.

ENDFUNCTION.
