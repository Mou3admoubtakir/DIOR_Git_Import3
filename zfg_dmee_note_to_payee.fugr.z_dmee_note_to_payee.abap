FUNCTION Z_DMEE_NOTE_TO_PAYEE.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_TREE_TYPE) TYPE  DMEE_TREETYPE_ABA
*"     VALUE(I_TREE_ID) TYPE  DMEE_TREEID_ABA
*"     VALUE(I_ITEM)
*"     VALUE(I_PARAM)
*"     VALUE(I_UPARAM)
*"  EXPORTING
*"     REFERENCE(O_VALUE)
*"     REFERENCE(C_VALUE)
*"     REFERENCE(N_VALUE)
*"     REFERENCE(P_VALUE)
*"  TABLES
*"      I_TAB
*"----------------------------------------------------------------------
***************************************************************************
*      PROGRAM      : Z_DMEE_NOTE_TO_PAYEE                                *
*      TITLE        : GAP 231 Note to Payee - Belgium                     *
*      ID NUMBER    : GAP 231                                             *
*      TR NUMBER    : D1EK924115                                          *
*      OWNER        : JAND_EXT (Andalis,John K E.)                        *
*      DATE         : 09.05.2019                                          *
*-------------------------------------------------------------------------*
*      Description: This exit module for DMEE-tree is needed to retrieve  *
*                   note to payee details from DFPAYHT table and link it  *
*                   DMEE-tree. From technical perspective this FM is      *
*                   concatenating all lines from table DFPAYHT into one   *
*                   line.                                                 *
*                                                                         *
*-------------------------------------------------------------------------*

  DATA:
    lv_result         TYPE string,
    lt_linetab        TYPE STANDARD TABLE OF text_fpm WITH HEADER LINE,
    lv_belnr          TYPE bkpf-belnr,
    lv_bktxt          TYPE bkpf-bktxt,
    ls_item           TYPE dmee_paym_if_type.

  FIELD-SYMBOLS:
    <fs_dmee_tab> TYPE dmee_tab_type_aba.

  CLEAR: ls_item.
  ls_item = i_item.

*& Get the values stored in DFPAYHT table.
  LOOP AT i_tab ASSIGNING <fs_dmee_tab>.
    lt_linetab = <fs_dmee_tab>-text.
    APPEND lt_linetab.
  ENDLOOP.

*& Concatenate all lines fetched from DFPAYHT table.
  CONCATENATE LINES OF lt_linetab into lv_result SEPARATED BY ' '.
  c_value = lv_result.


ENDFUNCTION.
