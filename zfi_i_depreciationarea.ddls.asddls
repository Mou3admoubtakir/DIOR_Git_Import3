//*&---------------------------------------------------------------------*
//*&  Object Name:   (basic cds view) ZFI_I_DEPRECIATIONAREA
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Basic CDS view for Depreciation Area list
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
@EndUserText.label: 'FCC_R_1006 CDS View 4 Asset Decrec.Area'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_DEPRECIATIONAREA
  as select from    t093c as _AssetCompanyCode
    inner join      t093  as _AreaDeprecRD  on _AssetCompanyCode.afapl = _AreaDeprecRD.afapl

    left outer join t093t as _DeprecAreaTxt on  _AssetCompanyCode.afapl = _DeprecAreaTxt.afapl
                                            and _AreaDeprecRD.afaber    = _DeprecAreaTxt.afaber

{
  key _AreaDeprecRD.afaber    as DeprecArea,
  key _AssetCompanyCode.bukrs as CompanyCode,  
      _AssetCompanyCode.afapl as DeprecChart,
      _DeprecAreaTxt.afbktx   as DeprecAreaTxt
}
where
  _DeprecAreaTxt.spras = $session.system_language
