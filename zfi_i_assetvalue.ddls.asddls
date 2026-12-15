//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ASSETVALUE
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Asset Value Fields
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
@EndUserText.label: 'ACC_R_1030 CDS View for ANLC'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_ASSETVALUE
//Asset Value Fields (last fiscal year)
  as select from    ZFI_I_ANLC_LASTFYEAR as _AssetValueRef
//Asset Value Fields  
    inner join      Faa_Anlc             as _AssetValue on  _AssetValueRef.CompanyCode    = _AssetValue.bukrs
                                                        and _AssetValueRef.AssetNumber    = _AssetValue.anln1
                                                        and _AssetValueRef.AssetSubNumber = _AssetValue.anln2
                                                        and _AssetValueRef.FiscalYear     = _AssetValue.gjahr
//Company code-related depreciation area specifications
    left outer join t093b                as _CompCurr   on  _AssetValueRef.CompanyCode = _CompCurr.bukrs
                                                        and _AssetValue.afabe          = _CompCurr.afabe

{
  key _AssetValueRef.CompanyCode,
  key _AssetValueRef.AssetNumber,
  key _AssetValueRef.AssetSubNumber,
  key _AssetValueRef.FiscalYear,
  key _AssetValue.afabe as DeprecArea,
      _CompCurr.waers   as Currency,

      @Semantics.amount.currencyCode: 'Currency'
      _AssetValue.kansw,
      @Semantics.amount.currencyCode: 'Currency'
      _AssetValue.answl

}
where
     _AssetValue.kansw <> 0.00
  or _AssetValue.answl <> 0.00
