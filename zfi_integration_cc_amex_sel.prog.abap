*&---------------------------------------------------------------------*
*&  Include           ZFI_INTEGRATION_CC_AMEX_SEL
*&---------------------------------------------------------------------*

*General selections
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-s01.
PARAMETERS:
  p_path TYPE rlgrap-filename OBLIGATORY.
*  p_bukrs TYPE t001-bukrs OBLIGATORY.

SELECTION-SCREEN END OF BLOCK b1.
