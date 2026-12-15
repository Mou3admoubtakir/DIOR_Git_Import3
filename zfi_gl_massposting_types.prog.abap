*&---------------------------------------------------------------------*
*& Include          ZFI_GL_MASSPOSTING_TYPES  RICEFW: R_716
*&---------------------------------------------------------------------*

  TYPES: BEGIN OF gy_asset_acc,
           bukrs TYPE bukrs,      "Company Code
           anln1 TYPE anln1,      "Asset Number
           saknr TYPE saknr,      "Account Number of Asset
         END OF gy_asset_acc.

  TYPES: gtty_asset_acc TYPE STANDARD TABLE OF gy_asset_acc.

* Global type for Asset Account Management
  TYPES: BEGIN OF gy_asset_data,
           posnr TYPE posnr_acc,  "Acc.Doc.Item Number
           bukrs TYPE bukrs,      "Company Code
           anln1 TYPE anln1,      "Asset Number
           saknr TYPE saknr,      "Account Number of Asset
           anbwa TYPE anbwa,      "Asset Transaction Type
         END OF gy_asset_data.

  TYPES: gtty_asset_data TYPE STANDARD TABLE OF gy_asset_data.

*Begin of insertion -HCOL_EXT STF-854 DS1K909481
* Global type for Asset Account Management
  TYPES: BEGIN OF gy_map,
           posnr TYPE posnr_acc,  "Acc.Doc.Item Number
           bschl TYPE bschl,      "Posting Key
         END OF gy_map.

  TYPES: gtty_map TYPE STANDARD TABLE OF gy_map.
