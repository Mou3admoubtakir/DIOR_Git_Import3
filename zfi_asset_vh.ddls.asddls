//*&---------------------------------------------------------------------*
//*&  Object Name:   (Search Help) ZFI_I_ASSET_VH
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Search Help for Asset Number by company code & creation date
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 06.07.2026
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
@EndUserText.label: 'ACC_R_1030 Search Help for Asset'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}

@Search.searchable:true

define view entity ZFI_ASSET_VH as select from ZFI_I_ASSET
{   

    @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.8 } 
    key AssetNumber as Asset,

    @Search.defaultSearchElement: true
    key CompanyCode as CompCode,

    @Search.defaultSearchElement: true
    CreationDate as CreaDate
    
}
