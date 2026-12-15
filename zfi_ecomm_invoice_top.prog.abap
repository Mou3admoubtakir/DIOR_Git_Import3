*&---------------------------------------------------------------------*
*& Include          ZFI_ECOMM_INVOICE_TOP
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

  TABLES: nast.

  TYPES: BEGIN OF t_tvarvc,
           name TYPE rvari_vnam,
           sign TYPE tvarv_sign,
           opti TYPE tvarv_opti,
           low  TYPE rvari_val_255,
           high TYPE rvari_val_255,
         END OF t_tvarvc.

  CONSTANTS: c_f031_fkart         TYPE rvari_vnam          VALUE 'ZFI_F031_FKART',
             c_f031_sysid         TYPE rvari_vnam          VALUE 'ZFI_F031_SYSID',
             c_f031_vatcd         TYPE rvari_vnam          VALUE 'ZFI_F031_VATCOND',
             c_f031_estore        TYPE rvari_vnam          VALUE 'ZFI_F031_ESTORE',
             c_fkart_zeco         TYPE vbrk-fkart          VALUE 'ZECO',
             c_fkart_zecl         TYPE vbrk-fkart          VALUE 'ZECL',
             c_fkart_zecr         TYPE vbrk-fkart          VALUE 'ZECR',
             c_fkart_zexr         TYPE vbrk-fkart          VALUE 'ZEXR',
             c_fkart_zger         TYPE vbrk-fkart          VALUE 'ZGER',
*- Begin of Insert AMAT_EXT DS2K913446 2025-08-25 DPO-17264
             c_f031_title_rule    TYPE rvari_vnam          VALUE 'ZFI_F031_TITLE_RULE',
*- End of Insert AMAT_EXT DS2K913446 2025-08-25 DPO-17264 -*
             "BEGIN OF: CHANGED BY: JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
             c_vkorg_oc08         TYPE vkorg               VALUE 'OC08',
             c_vkorg_oc11         TYPE vkorg               VALUE 'OC11',
             c_vkorg(5)           TYPE c                   VALUE 'VKORG',                      "+JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
             c_txt_id_st          TYPE thead-tdid          VALUE 'ST',
             c_txt_id_zcus        TYPE thead-tdid          VALUE 'ZCUS',
             c_txt_lang_en        TYPE thead-tdspras       VALUE 'E',
             c_txt_lang_zh        TYPE thead-tdspras       VALUE '1',
             c_txt_obj_text       TYPE thead-tdobject      VALUE 'TEXT',
             c_txt_obj_vbbk       TYPE thead-tdobject      VALUE 'VBBK',
             c_txt_country        TYPE thead-tdname        VALUE 'ZFI_ECO_OC04_COUNTRY',
             c_txt_company        TYPE thead-tdname        VALUE 'ZFI_ECO_VKORG_COMPANY',      "+JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
             c_txt_refsales_en    TYPE thead-tdname        VALUE 'ZFI_ECO_OC04_REFSALES_EN',
             c_txt_refsales_cn    TYPE thead-tdname        VALUE 'ZFI_ECO_OC04_REFSALES_CN',
             c_txt_cs_relation    TYPE thead-tdname        VALUE 'ZFI_ECO_OC04_CSRELATIONS',
             c_sign               TYPE sign                VALUE 'I',
             c_optn               TYPE option              VALUE 'EQ',
*Begin of insert +RDEL_EXT 10/03/26 DS2K916422 3000002415
             c_fm_isola(32)       TYPE c                   VALUE 'CONVERSION_EXIT_ISOLA_OUTPUT',
             c_vkorg_oc47         TYPE vkorg               VALUE 'OC47',
             c_txt_cs_relation_ae TYPE thead-tdname        VALUE 'ZFI_ECO_OC47_CSRELATIONS',
             c_txt_refsales_ae    TYPE thead-tdname        VALUE 'ZFI_ECO_OC47_REFSALES_AE',
             c_txt_ae_qr          TYPE thead-tdname        VALUE 'ZFI_ECO_OC47_QR',
             c_txt_lang_ar        TYPE thead-tdspras       VALUE 'A'.
*End of insert +RDEL_EXT 10/03/26 DS2K916422 3000002415

  DATA: g_retcode      TYPE sysubrc,
        g_xscreen      TYPE char1,
        g_stext_lang   TYPE thead-tdspras,
        g_company      TYPE thead-tdname,
        "BEGIN OF: CHANGED BY: JABO_EXT 16.04.2025 DS2K910431 3000001340 R6 eCo F_031 - SG/TW Changes
        g_vkorg        TYPE vkorg,
        g_vkorg_sg     TYPE vkorg,
        g_vkorg_tw     TYPE vkorg,
        g_vkorg_ae     TYPE vkorg,      "+RDEL_EXT 10/03/26 DS2K916422 3000002415
        g_langu(2)     TYPE c,          "+RDEL_EXT 10/03/26 DS2K916422 3000002415
        gs_ecomm_stext TYPE zfi_ecomm_stext,
        gt_names       TYPE RANGE OF rvari_vnam,
        gt_fkart       TYPE RANGE OF rvari_vnam,
        gt_sysid       TYPE RANGE OF sysid,
        gt_estore      TYPE RANGE OF edi3036_c,
        gt_vkorg       TYPE RANGE OF vbrk-vkorg,
        gt_tvarvc      TYPE STANDARD TABLE OF t_tvarvc,
        gt_stext       TYPE STANDARD TABLE OF tline.
