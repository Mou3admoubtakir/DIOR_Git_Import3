*&---------------------------------------------------------------------*
*& Include          ZFI_EFI302_BUDGET_HOLDER
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&  Object Name:   Incl.ZFI_EFI302_BUDGET_HOLDER
*&---------------------------------------------------------------------*
*&  Project       : COUPA IBD flow                                     *
*&  Dev.Ref.      : EFI302                                             *
*&  Title         : Integration budget holder from Coupa in SAP        *
*&  Description   : Map Budget Holder(EKKN-WEMPF) to BSEG-XREF1        *
*& End Point:
*&  - BADI Def.:  AC_DOCUMENT                                          *
*&  - BADI Impl.: ZMM_IMP_AC_DOCUMENT                                  *
*&  - Method:     IF_EX_AC_DOCUMENT~CHANGE_INITIAL                     *
*&                                                                     *
*&                                                                     *
*&  Author        : HCOL_EXT / Harry COLMAR                            *
*&  Creation Date : 24.03.2025                                         *
*&  Transport Request : DS1K905832 (wk)                                *
*&                      DS1Kxxxxxx (cus)                               *
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 24.03.2025| DS1K905832 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*
CONSTANTS: lc_gt_drseg TYPE string VALUE '(SAPLZMRMH)gt_drseg[]'.

TYPES: BEGIN OF ty_ekkn,
         ebeln TYPE ebeln,
         ebelp TYPE ebelp,
         wempf TYPE wempf,
       END OF ty_ekkn .

DATA : lt_im_document TYPE acc_document,
       lt_ekkn        TYPE STANDARD TABLE OF ty_ekkn.

DATA : ls_exitem        TYPE accit_sub.

FIELD-SYMBOLS: <fs_drseg>    TYPE mmcr_tfrseg.

"Paste Input Parameter to internal table
lt_im_document-item[] = im_document-item[].

*COUPA Goods Receipt Flow:
"Fetch the Budget Holder from Account Assignment in Purchasing Document
SORT lt_im_document-item BY ebeln ebelp.
DELETE ADJACENT DUPLICATES FROM lt_im_document-item COMPARING ebeln ebelp.
IF lt_im_document-item IS NOT INITIAL.

  SELECT ebeln
         ebelp
         wempf
    FROM ekkn
    INTO TABLE lt_ekkn
    FOR ALL ENTRIES IN lt_im_document-item
    WHERE ebeln EQ lt_im_document-item-ebeln
      AND ebelp EQ lt_im_document-item-ebelp.
  IF sy-subrc EQ 0.
    SORT lt_ekkn BY ebeln ebelp.
  ENDIF.
ENDIF.

"COUPA Invoice with PO Flow:
"Get Invoice Item from memory - Idoc Message Type ZINVOIC02
ASSIGN (lc_gt_drseg) TO <fs_drseg>.


IF im_document-item[] IS NOT INITIAL.
  "For each line of Accounting Document Segment w/o Balance Sheet Account indicator
  "(meaning with P&L Statement Accounting Type indicator)
  LOOP AT im_document-item ASSIGNING FIELD-SYMBOL(<lfs_item>) WHERE xbilk IS INITIAL.

    CASE im_document-header-awtyp.

      WHEN 'MKPF'.  "Goods Receipt

        READ TABLE lt_ekkn INTO DATA(ls_ekkn) WITH KEY ebeln = <lfs_item>-ebeln
                                                       ebelp = <lfs_item>-ebelp
                                                       BINARY SEARCH.
        IF sy-subrc = 0 AND ls_ekkn-wempf IS NOT INITIAL.

          DATA(lv_budget_holder) = ls_ekkn-wempf.
        ENDIF.

      WHEN 'RMRP'.  "Invoice Receipt with PO

        IF <fs_drseg> IS ASSIGNED.
          READ TABLE <fs_drseg> INTO DATA(ls_drseg) WITH KEY ebeln = <lfs_item>-ebeln
                                                             ebelp = <lfs_item>-ebelp.
          IF sy-subrc = 0.
            READ TABLE ls_drseg-cobl_mrm INTO DATA(ls_cobl) INDEX 1.
            IF sy-subrc = 0.
              lv_budget_holder = ls_cobl-vptnr.
            ENDIF.
          ENDIF.
        ENDIF.

      WHEN OTHERS.
        "BKPFF  Without PO: No action
    ENDCASE.

    IF lv_budget_holder IS NOT INITIAL.

      "Paste the Budget Holder value to XREF1 field of Output Parameter
      READ TABLE ex_document-item ASSIGNING FIELD-SYMBOL(<lfs_exitem>)
                              WITH KEY awtyp = <lfs_item>-awtyp
                                       awref = <lfs_item>-awref
                                       aworg = <lfs_item>-aworg
                                       posnr = <lfs_item>-posnr.
      IF sy-subrc = 0.
        "Update existing item
        <lfs_exitem>-xref1 = lv_budget_holder.
      ELSE.
        "Insert new item
        MOVE-CORRESPONDING <lfs_item> TO ls_exitem.
        ls_exitem-xref1 = lv_budget_holder.
        APPEND ls_exitem TO ex_document-item.
      ENDIF.
    ENDIF.

    CLEAR: ls_exitem,ls_ekkn, lv_budget_holder.
  ENDLOOP.

  UNASSIGN: <fs_drseg>.

ENDIF.
