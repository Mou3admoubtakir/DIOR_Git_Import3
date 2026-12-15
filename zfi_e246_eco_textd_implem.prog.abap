*&---------------------------------------------------------------------*
*& Include ZFI_E246_ECO_TEXTD_IMPLEM
*&---------------------------------------------------------------------*
*----------------------------------------------------------------------*
* Program Description: E_246 eCo SD-FI Text Determination
* Developer: Jhastler Aero C Abong
* Creation Date: 2024-11-27
* RICEFW/Ref: E_246
* Charm: 3000000977
* TR: DS2K908515
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date:
* Description:
*----------------------------------------------------------------------*

 CONSTANTS: lc_fkart    TYPE rvari_vnam VALUE 'ZFI_E246_FKART',
            lc_bktxt(5) TYPE c          VALUE 'BKTXT',
            lc_dash(1)  TYPE c          VALUE '-',
            lc_sign     TYPE sign       VALUE 'I',
            lc_option   TYPE option     VALUE 'EQ'.

 DATA: lt_fkart_bktxt TYPE RANGE OF rvari_vnam.

 "Retrieve Billing Type Values from TVARVC
 SELECT name,
        low,
        high
   FROM tvarvc
   INTO TABLE @DATA(lt_tvarvc)
  WHERE name EQ @lc_fkart.

 IF sy-subrc EQ 0.
   "Range table for the billing type values from TVARVC
   lt_fkart_bktxt = VALUE #( FOR ls_tvarvc IN lt_tvarvc WHERE ( name EQ lc_fkart AND low EQ lc_bktxt )
                       ( sign   = lc_sign
                         option = lc_option
                         low    = ls_tvarvc-high ) ).

   "Pass VBRK structure values and BSKTD_E from Global Class
   DATA(ls_vbrk) = zcl_fi_e246_text=>gs_vbrk.
   DATA(ls_vbkd) = zcl_fi_e246_text=>gs_vbkd.

   "Check if Billing Document Number and Billing Type matches
   IF ls_vbrk-vbeln EQ im_document-header-awref
  AND ls_vbrk-fkart IN lt_fkart_bktxt.
     "Pass values of BSTKD and BSTKD_E to BKTXT
     ex_document-header-bktxt = |{ ls_vbkd-bstkd }-{ ls_vbkd-bstkd_e }|.
   ENDIF.
 ENDIF.
 CLEAR: ls_vbrk, ls_vbkd.
 FREE: lt_fkart_bktxt, lt_tvarvc.
