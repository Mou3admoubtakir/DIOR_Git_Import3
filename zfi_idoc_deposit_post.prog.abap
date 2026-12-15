*&---------------------------------------------------------------------*
*& Report ZFI_IDOC_DEPOSIT_POST
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
* Program Description: Deposit Redemption
* Developer:           JABO_EXT
* Creation Date:       2025-06-11
* RICEFW/Ref:          E_260
* Charm:               3000001528
* TR:                  DS2K911603
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date:
* Description:
*----------------------------------------------------------------------*
REPORT zfi_idoc_deposit_post.

INCLUDE zfi_idoc_deposit_post_top.
INCLUDE zfi_idoc_deposit_post_c01.

FORM f_entry USING p_rcode p_screen.
  CLEAR g_retcode.

  DATA(ls_nast) = nast.
  g_xscreen = p_screen.

  DATA(l_deposit) = NEW lcl_deposit_post( ).

  l_deposit->deposit_redemption(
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

ENDFORM.
