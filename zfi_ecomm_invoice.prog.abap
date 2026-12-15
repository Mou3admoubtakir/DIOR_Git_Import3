*&---------------------------------------------------------------------*
*& Report ZFI_ECOMM_INVOICE
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*

*----------------------------------------------------------------------*
* Program Description: Printout Form of Ecommerce Customer Invoice & Credit note
* Developer: Jhastler Aero C Abong
* Creation Date: 2024-08-19
* RICEFW/Ref: F_031
* Charm: 3000000594
* TR: DS2K906168
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm: 	      3000001340
* TR:           DS2K910431
* Developer:    JABO_EXT
* Date:         16.04.2025
* Description:  R6 eCo F_031 - SG/TW Changes
*----------------------------------------------------------------------*
* Charm:        3000001755
* TR:           DS2K913446
* Developer:    AMAT_EXT
* Date:         25.08.2025
* Description:  DPO-17264 F_031 Invoice - Fix billing address
*----------------------------------------------------------------------*
* Charm:        3000002415
* TR:           DS2K916422
* Developer:    RDEL_EXT
* Date:         10.03.2026
* Description:  F031_DPO-19021 E-Commerce invoice Form
*----------------------------------------------------------------------*

REPORT zfi_ecomm_invoice.

INCLUDE zfi_ecomm_invoice_top.  "Global Data & Constants Declaration
INCLUDE zfi_ecomm_invoice_c01.  "Classes and Methods

FORM f_entry USING p_rcode p_screen.
  CLEAR g_retcode.

  DATA(ls_nast) = nast.
  g_xscreen = p_screen.

  IF g_retcode NE 0.
    p_rcode = 1.
  ELSE.
    p_rcode = 0.
  ENDIF.

  gt_names = VALUE #( sign = c_sign option = c_optn ( low = c_f031_fkart  )
                                                    ( low = c_f031_sysid  )
                                                    ( low = c_f031_vatcd  )
*- Begin of Insert AMAT_EXT DS2K913446 2025-08-25 DPO-17264
                                                    ( low = c_f031_title_rule )
*- End of Insert AMAT_EXT DS2K913446 2025-08-25 DPO-17264 -*
                                                    ( low = c_f031_estore ) ). "#EC CI_STDSEQ

  SELECT name,
         sign,
         opti,
         low,
         high
    FROM tvarvc
    INTO TABLE @gt_tvarvc
   WHERE name IN @gt_names.

  IF sy-subrc EQ 0.
    gt_fkart = VALUE #( FOR ls_tvarvc IN gt_tvarvc WHERE ( name EQ c_f031_fkart )
                      ( sign   = c_sign
                        option = c_optn
                        low    = ls_tvarvc-low
                        high   = ls_tvarvc-high ) ).     "#EC CI_STDSEQ

    gt_sysid = VALUE #( FOR ls_tvarvc IN gt_tvarvc WHERE ( name EQ c_f031_sysid )
                      ( sign   = c_sign
                        option = c_optn
                        low    = ls_tvarvc-low
                        high   = ls_tvarvc-high ) ).     "#EC CI_STDSEQ

    gt_estore = VALUE #( FOR ls_tvarvc IN gt_tvarvc WHERE ( name EQ c_f031_estore )
                      ( sign   = c_sign
                        option = c_optn
                        low    = ls_tvarvc-low
                        high   = ls_tvarvc-high ) ).     "#EC CI_STDSEQ
    "BEGIN OF: CHANGED BY: JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
    gt_vkorg  = VALUE #( FOR ls_tvarvc IN gt_tvarvc WHERE ( name EQ c_f031_vatcd )
                       ( sign   = c_sign
                         option = c_optn
                         low    = ls_tvarvc-low
                         high   = ls_tvarvc-high ) ).    "#EC CI_STDSEQ

    g_vkorg_sg = VALUE #( gt_vkorg[ low = c_vkorg_oc08 ]-low OPTIONAL ).
    g_vkorg_tw = VALUE #( gt_vkorg[ low = c_vkorg_oc11 ]-low OPTIONAL ).
    g_vkorg_ae = VALUE #( gt_vkorg[ low = c_vkorg_oc47 ]-low OPTIONAL ).  "+RDEL_EXT 10/03/26 DS2K916422 3000002415
    "END OF: CHANGED BY: JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
  ENDIF.

  DATA(l_ecomm) = NEW lcl_ecomm_invoice( ).

  "Call method to retrieve standard texts for Company
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_en
      i_name        = c_txt_country
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_country = gs_ecomm_stext-stext_country
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  "Call method to retrieve data
  l_ecomm->retrieve_data(
  EXPORTING
    i_nast = ls_nast
  ).

  g_stext_lang = COND #( WHEN g_vkorg EQ g_vkorg_tw
                         THEN c_txt_lang_zh
                         ELSE c_txt_lang_en ).
  g_company = replace( val = c_txt_company sub = c_vkorg occ = 0 with = g_vkorg ).
  "Call method to retrieve standard texts for Company
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = g_stext_lang
      i_name        = g_company
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_company = gs_ecomm_stext-stext_company
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  "Call method to retrieve standard texts for Reference to Sales Terms(EN)
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_en
      i_name        = c_txt_refsales_en
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_refsales_en = gs_ecomm_stext-stext_refsales_en
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  "Call method to retrieve standard texts for Reference to Sales Terms(CN)
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_zh
      i_name        = c_txt_refsales_cn
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_refsales_cn = gs_ecomm_stext-stext_refsales_cn
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

*Begin of +RDEL_EXT 10/03/26 DS2K916422 3000002415
  "Call method to retrieve standard texts for Reference to Sales Terms(AE) in EN/AR
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_en
      i_name        = c_txt_refsales_ae
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_refsales_ae_en = gs_ecomm_stext-stext_refsales_ae_en
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_ar
      i_name        = c_txt_refsales_ae
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_refsales_ae_ar = gs_ecomm_stext-stext_refsales_ae_ar
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  DATA(lv_txt_cs_relation) = COND #( WHEN g_vkorg EQ g_vkorg_ae
                                       THEN c_txt_cs_relation_ae
                                     ELSE c_txt_cs_relation ).

  "Call method to retrieve standard texts for Customer Relation Address & Contact
  l_ecomm->get_stexts(
    EXPORTING
      i_id          = c_txt_id_st
      i_lang        = c_txt_lang_en
      i_name        = lv_txt_cs_relation          "+RDEL_EXT 10/03/26 DS2K916422 3000002415
      i_obj         = c_txt_obj_text
    IMPORTING
      e_stext_cs_relations = gs_ecomm_stext-stext_cs_relations
    CHANGING
      mt_tab        = gt_stext
    EXCEPTIONS
      unable_to_read_text = 1
   ).

  "Call method to retrieve standard texts for Customer Relation Address & Contact
  IF g_vkorg EQ g_vkorg_ae.
    l_ecomm->get_stexts(
      EXPORTING
        i_id          = c_txt_id_st
        i_lang        = c_txt_lang_ar
        i_name        = lv_txt_cs_relation          "+RDEL_EXT 10/03/26 DS2K916422 3000002415
        i_obj         = c_txt_obj_text
      IMPORTING
        e_stext_cs_relations = gs_ecomm_stext-stext_cs_relations_ar
      CHANGING
        mt_tab        = gt_stext
      EXCEPTIONS
        unable_to_read_text = 1
     ).

    "Call method to retrieve standard texts for Company
    l_ecomm->get_stexts(
      EXPORTING
        i_id          = c_txt_id_st
        i_lang        = c_txt_lang_ar
        i_name        = g_company
        i_obj         = c_txt_obj_text
      IMPORTING
        e_stext_company = gs_ecomm_stext-stext_company_ar
      CHANGING
        mt_tab        = gt_stext
      EXCEPTIONS
        unable_to_read_text = 1
     ).
  ENDIF.
*End of +RDEL_EXT 10/03/26 DS2K916422 3000002415

  "Call method to open job for form display
  l_ecomm->form_output(
    EXPORTING
      i_xscreen = g_xscreen
      i_nast    = ls_nast
    CHANGING
      m_retcode = g_retcode
  ).

ENDFORM.
