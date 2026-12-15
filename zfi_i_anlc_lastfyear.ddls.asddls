//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ANLC_LASTFYEAR
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Get the key values in 'Asset Value' table including the last fiscal year
//*&  IMPORTANT: Table "ANLC" is deprecated so it needs to use replacement
//*&  object  "Faa_Anlc"
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 11.06.2026
//*&  Transport Request : DS2K919696 (wk)
//*&  CHARM         : 3000002906
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:
// TR:
// Jira:
// Developer:
// Date:
// Description:
//---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACC_R_1030 Asset Values Last Fiscal Year'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #XL,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_I_ANLC_LASTFYEAR
  as select from Faa_Anlc as _AssetValue
{
  key _AssetValue.bukrs      as CompanyCode,
  key _AssetValue.anln1      as AssetNumber,
  key _AssetValue.anln2      as AssetSubNumber,

      max(_AssetValue.gjahr) as FiscalYear
}where
     _AssetValue.kansw <> 0.00
  or _AssetValue.answl <> 0.00

group by
  _AssetValue.bukrs,
  _AssetValue.anln1,
  _AssetValue.anln2;

