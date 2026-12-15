*&---------------------------------------------------------------------*
*& Report ZFI_GL_MASSPOSTING
*&---------------------------------------------------------------------*
*& Project : ZFI_GL_MASSPOSTING
*& RICEFW  : R_716
*& Change :                                                            *
*& DCR :                                                               *
*& Title : Mass Posting                                                *
*& Author : Joao MENDES                                                *
*& Creation Date : 01.12.2023                                          *
*&                                                                     *
* Revision History                                                     *
************************************************************************
* Date / Author * Updates Descriptions                                 *
* *                                                                    *
* * Initial creation                                                   *
* *                                                                    *
*&---------------------------------------------------------------------*
*& Author        | Date Changed | Reference / Description              *
*&---------------------------------------------------------------------*
*&               | xx.xx.xxxx   |                                      *
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 21.03.2025   | ACCT-815 - Issue with text field on  *
*& DS1K905904    |              | Acc.Item (f_prepare_bapi)            *
*&               |              | - AVL Log msg review (f_post)        *
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 10.04.2025   | ACCT-847 - manage Asset in csv file.
*& DS1K906034    |              |'Account' column carry Asset nbr in csv
*&               |              |file in case Acc.Doc is an Asset type
*&               |              |doc. Following subroutines are develop
*&               |              |-ped:
*&               |              |-F_FETCH_ASSET_DATA to fetch Account
*&               |              |nbr of the Assets
*&               |              |-F_CHECK_N_UPDATE_ASSET_DATA to map all
*&               |              |relevant BAPI fields related to Asset
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 06.05.2025   | ACCT-951 STF-588 - Bugfix for negative
*& DS1K906192    |              | amount management in CSV File. Changes
*&               |              | are done in subroutine F_PREPARE_BAPI
*& DS1K906223    | 15.05.2025   | new subroutine F_CHECK_NEGATIVE_AMOUNT
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 20.05.2025   | STF-589 - manage Material in csv file.
*& DS1K906346    |              |
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 27.05.2025   | STF-589 - manage Material in csv file.
*& DS1K906388    |              | 1-Column "material" must be placed
*&               |              | at the end of the structure
*&               |              | 2-No Negative amount check in case of
*&               |              | "NPS AR mapping program" choice
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 26.01.2026   | STF-793 Add check account to the logic:
*& DS1K908911    |              | Posting must be done if account settings
*& 3000002321    |              | allow "Post automatically only"
*&               |              | (SKB1-XINTB = X)
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 06.02.2026   | STF-851 Bugfix for Mass Posting without
*& DS1K909096    |              | Payment Terms and wrong Baseline Date
*& 3000002321    |              |
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 17.03.2026   | STF-794: Handle an exception for dupli
*& DS1K909481    |              | -cated Customer lines in the input file:
*& DS1K909483    |              | The table TVARVC (var.name = ZFI_R_716_IDMC)
*&               |              | is used to maintained the exception
*&               |              | list of customers
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 19.03.2026   | STF-854 -Bug description:
*& DS1K909481    |              |the posting key (from the input file)
*& RICEFW: R_716 |              |is replaced by the standard logic
*&               |              |(BAPI_ACC_DOCUMENT_CHECK or
*&               |              |BAPI_ACC_DOCUMENT_POST) automatically
*&               |              |in some cases (i.e 21 -> 25)
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 13.11.2026   | STF-1164 - manage "Reference Date" in
*& DS2K923009    |              | csv file.
*& RICEFW: R_716 |              |1-Column "Reference Date"(or Asset Value
*&               |              | Date) must be placed at the end of the
*&               |              | structure
*&               |              |2-The new field BZDAT is mapped to
*&               |              |  BAPIACGL09-ASVAL_DATE
*&               |              |(New routine f_convert_date_ext_to_in)
*&---------------------------------------------------------------------*
REPORT zfi_gl_massposting LINE-SIZE 200.


INCLUDE:
  zfi_gl_massposting_top,
  zfi_gl_massposting_lcl,
  zfi_gl_massposting_scr,
  zfi_gl_massposting_f01.
