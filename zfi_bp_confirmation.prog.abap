*&---------------------------------------------------------------------*
*&  Object Name:  ZFI_BP_CONFIRMATION
*&---------------------------------------------------------------------*
*&  Project       : [VRM]
*&  RICEFW        : FIN_E_1108
*&  Dev.Ref.      :
*&  Title         : Supplier automatic confirmation at company code
*&  Description   : To Confirm (FK08) the new vendor(w/o company code)
*&  based on the following input parameters:
*&  - p_lifnr (vendor number)
*&  - p_bukrs (company code)
*&
*& NOTE: present program is called in Background mode by function module
*& ZVENDOR_CONFIRMATION. So a job is created with the following pattern:
*& -> API_BP_<vendor number>_<company code>
*&
*&  Author        : Harry COLMAR / HCOL_EXT
*&  Creation Date : 09.10.2026
*&  Transport Request : DS2K921771, DS2K921773
*&  CHARM         : 3000003262
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*& Charm:
*& TR:
*& Jira:
*& Developer:
*& Date:
*& Description:
*&---------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Report ZFI_BP_CONFIRMATION
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfi_bp_confirmation.

INCLUDE zfi_bp_confirmation_top.
INCLUDE zfi_bp_confirmation_scr.
INCLUDE zfi_bp_confirmation_frm.

INITIALIZATION.


START-OF-SELECTION.

  "Confirm the Supplier
  PERFORM f_confirm USING p_lifnr
                          p_bukrs.

END-OF-SELECTION.

  "Display message log
  PERFORM f_display_msg_log.

  CLEAR: gt_bdcdata[], gt_msg_log[].
