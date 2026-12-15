*&---------------------------------------------------------------------*
*&  Include           ZFICOCOR001_SCR
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-t01."block for mapping settings
PARAMETERS:      p_cocd       TYPE bukrs OBLIGATORY."Parameter for company code
PARAMETERS:      p_file       TYPE rlgrap-filename OBLIGATORY."parameter for input file
PARAMETERS:      p_target(30) TYPE c OBLIGATORY. " target type (Vendor or asset)
PARAMETERS:      cb_locl      AS CHECKBOX USER-COMMAND opt DEFAULT gc_x. "check for saving output file( local or on system)
PARAMETERS:      p_outfi      TYPE rlgrap-filename MODIF ID opt. "output file
PARAMETERS:      cb_head      AS CHECKBOX.
SELECTION-SCREEN: SKIP.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-t02."block for buttons
SELECTION-SCREEN: SKIP.
SELECTION-SCREEN: BEGIN OF LINE.
SELECTION-SCREEN: PUSHBUTTON (41) text-002 USER-COMMAND mapping."perform mapping button
SELECTION-SCREEN: END OF LINE.
SELECTION-SCREEN: SKIP.
SELECTION-SCREEN: BEGIN OF LINE.
SELECTION-SCREEN: PUSHBUTTON (41) text-003 USER-COMMAND runlsmw."perform run lsmw button
SELECTION-SCREEN: END OF LINE.
SELECTION-SCREEN: SKIP.
SELECTION-SCREEN END OF BLOCK b2.
