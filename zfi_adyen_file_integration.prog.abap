************************************************************************
*&----------------------------------------------------------------------
*&  Program       : ZFI_ADYEN_FILE_INTEGRATION
*&  Title         : Adyen Settlement File Intregration
*&  Author        : Yves Savang (YSAV_EXT)
*&  Creation Date : 30.04.2021
*&----------------------------------------------------------------------
*& Purpose of this program
*& -----------------------
*& This interface integrates Talend-processed Adyen settlement files
*& and creates accounting documents via batch-input based on them.
*&
*&**********************************************************************
* MODIFICATIONS
*-----------------------------------------------------------------------
* Author : APET_EXT
* Date   : 22/11/2022
* Spec   : SAST modifications
*        : Add auth check on filepath
************************************************************************
* Revision history
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Rev. date    | Reference/description
*&---------------------------------------------------------------------*
*&               |              |
*&                              |
*&---------------------------------------------------------------------*


REPORT  zfi_adyen_file_integration.

INCLUDE zffrsouces.
INCLUDE zfi_adyen_file_integration_top.
INCLUDE zfi_adyen_file_integration_sel.
INCLUDE zfi_adyen_file_integration_f01.

START-OF-SELECTION.
*** BEGIN OF CHANGE APET_EXT 22/11/2022 DS1K900004
  PERFORM f_auth_path CHANGING p_in
                               p_arch
                               p_error.
*** END OF CHANGE APET_EXT 22/11/2022 DS1K900004
  PERFORM f_select_data.

END-OF-SELECTION.
  PERFORM f_main.
