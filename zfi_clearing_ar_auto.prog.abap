*&---------------------------------------------------------------------*
*& Report ZFI_CLEARING_AR_AUTO
*&---------------------------------------------------------------------*
*&--------------------------------------------------------------------&*
*&  Project       : General Accounting & Treasury                     &*
*&  Dev.Ref.      : Automatic clearing AR: Dev ABAP ACCT-336          &*
*&  Title         : Automatic clearing AR                            &*
*&  Author        : Joao MENDES                                       &*
*&  Creation Date :  26.06.2024                                       &*
*&--------------------------------------------------------------------&*
*& Purpose of this program                                            &*
*& -----------------------                                            &*
*& automate inter-company payments provided that both entities use SAP&*
*& accounting.                                                        &*
*&--------------------------------------------------------------------&*
************************************************************************
* Revision History                                                     *
************************************************************************
* Date / Author * Updates Descriptions                                 *
* ------------- * ---------------------------------------------------- *
*  26.06.2024   | Initial Creation                                     *
* ------------- * ---------------------------------------------------- *
*& 04.02.2025   | Jira ACCT-753 (DS1K905450):                          *
*& HCOL_EXT     | -Add CEGID flow.(DV)                                 *
*&              | -Change currency from MOP to HKD for OC08            *
*&              | -Fix for empty cells (BKPF, BSEG) on right side of ALV
* ------------- * ---------------------------------------------------- *
*& 30.09.2026   | Jira STF-1095 (DS1K910175):                          *
*& HCOL_EXT     | - Handle the currency substitution depending on the  *
*&              | company code (check customizing table ZALLCA015T_01  *
*&              | with DEV040 / FI / ARCLEARCUR parameters)            *
* ------------- * ---------------------------------------------------- *
REPORT zfi_clearing_ar_auto.

INCLUDE:
  zfi_clearing_ar_auto_top,
  zfi_clearing_ar_auto_lcl,
  zfi_clearing_ar_auto_scr,
  zfi_clearing_ar_auto_f01.
