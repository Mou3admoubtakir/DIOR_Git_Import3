*&---------------------------------------------------------------------*
*&  Include           ZFI_CEGID_COMMISSION_POST_SEL
*&---------------------------------------------------------------------*

************************************************************************
* Revision history                                                     *
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date changed | Reference/description
*&---------------------------------------------------------------------*
*&               |              |
*&---------------------------------------------------------------------*

SELECTION-SCREEN BEGIN OF BLOCK b1.
SELECTION-SCREEN BEGIN OF BLOCK s1 WITH FRAME TITLE text-003.
PARAMETERS p_bukrs TYPE bkpf-bukrs OBLIGATORY.     " Company code
SELECT-OPTIONS: s_kunnr FOR bseg-kunnr OBLIGATORY. " AR Transit acc
PARAMETERS p_budat TYPE bkpf-budat OBLIGATORY.     " Posting date
SELECTION-SCREEN END OF BLOCK s1.


SELECTION-SCREEN: SKIP.
SELECTION-SCREEN: BEGIN OF LINE.
SELECTION-SCREEN: PUSHBUTTON 25(25) text-002 USER-COMMAND run." run program
SELECTION-SCREEN: END OF LINE.
SELECTION-SCREEN END OF BLOCK b1.
