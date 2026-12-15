*&---------------------------------------------------------------------*
*& Report ZFI_INTRACO_CREATE_FI_DOC_IDOC
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*

*----------------------------------------------------------------------*
* Program Description: Intracompany Transfer – additional P&L postings
* Developer: Jhastler Aero C Abong
* Creation Date: 24.04.2024
* RICEFW/Ref: E_227
* Charm: 3000000186
* TR: DS2K901345
*----------------------------------------------------------------------*

* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date:
* Description:
*----------------------------------------------------------------------*

REPORT zfi_intraco_create_fi_doc_idoc.

INCLUDE zfi_intraco_create_fi_idoc_TOP.
INCLUDE zfi_intraco_create_fi_idoc_C01.

FORM f_entry USING p_rcode p_screen.
  CLEAR g_retcode.

  DATA(ls_nast) = nast.
  g_xscreen = p_screen.

  DATA(l_intraco) = NEW lcl_intraco( ).

  l_intraco->idoc_create(
  EXPORTING
    i_nast = ls_nast
  ).

* Return codes to set the status of execution.
  CASE g_retcode.
    WHEN 0.
      p_rcode = 0.  "Success
    WHEN 3.
      p_rcode = 3.  "Not processed
    WHEN OTHERS.
      p_rcode = 1.  "Error
  ENDCASE.

ENDFORM.                    "entry
