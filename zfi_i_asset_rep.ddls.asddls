//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ASSET_REP
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 11.06.2026
//*&  Transport Request : DS2K919696 (wk)
//*&                      DS2K920401 (wk)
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
@EndUserText.label: 'ACC_R_1030 Basic CDS View 4 Asset Rep IT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zfi_i_asset_rep
//Asset Master Record Segment
  as select from    anla             as _Asset
  
//Time-Dependent Asset Allocations  
    left outer join anlz             as _AssetAlloc    on  _Asset.bukrs = _AssetAlloc.bukrs
                                                       and _Asset.anln1 = _AssetAlloc.anln1
                                                       and _Asset.anln2 = _AssetAlloc.anln2
                                                       and _AssetAlloc.bdatu = '99991231'  
//Asset Value Fields
    left outer join ZFI_I_ASSETVALUE as _AssetValueF   on  _Asset.bukrs = _AssetValueF.CompanyCode
                                                       and _Asset.anln1 = _AssetValueF.AssetNumber
                                                       and _Asset.anln2 = _AssetValueF.AssetSubNumber
//Asset classes: Description
    left outer join ankt             as _AssetClassTxt on  _AssetClassTxt.spras = $session.system_language
                                                       and _Asset.anlkl         = _AssetClassTxt.anlkl
//Location Description
    left outer join t499s            as _LocationText  on  _AssetAlloc.werks = _LocationText.werks
                                                       and _AssetAlloc.stort = _LocationText.stand

{
  key _Asset.bukrs                     as CompanyCode,
  key _Asset.anln1                     as AssetNumber,
  key _Asset.anln2                     as AssetSubNumber,
  key case when _AssetValueF.DeprecArea is not null then cast(_AssetValueF.DeprecArea as char02) else '' end     as DeprecArea,
      _Asset.erdat                     as CreationDate,
      _Asset.anlue                     as AssetSuperNumber,
      _Asset.txt50                     as AssetDescription,
      _Asset.txa50                     as AssetDescription2,
      _Asset.sernr                     as SerialNumber,
      _Asset.aktiv                     as CapitalizedOn,

      _Asset.anlkl                     as Class,
      _AssetClassTxt.txk20             as AssetClassDescriptionL,
      _AssetClassTxt.txk50             as AssetClassDescriptionM,

      _AssetAlloc.stort                as Location,
      _LocationText.ktext              as LocationDescription,
      
      _AssetValueF.Currency,
      
      @Semantics.amount.currencyCode: 'Currency'
      case when _AssetValueF.kansw <> 0 then _AssetValueF.kansw
           else _AssetValueF.answl end as CumulAcquisitionProdCosts

}
