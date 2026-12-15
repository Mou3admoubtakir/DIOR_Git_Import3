//*&---------------------------------------------------------------------*
//*&  Object Name:   (Search Help) ZFI_I_DEPRECIATIONAREA_VH
//*&---------------------------------------------------------------------*
//*&  Project       : ACCT Asset
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Search Help for Depreciation Area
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
@EndUserText.label: 'ACC_R_1030 CDS View 4 Asset Decrec.Area'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

@Search.searchable:true
define view entity ZFI_I_DEPRECIATIONAREA_VH as select from ZFI_I_DEPRECIATIONAREA
{

   @Search: { defaultSearchElement: true, ranking: #HIGH }
   key DeprecArea ,
   @Search: { defaultSearchElement: true}
   key CompanyCode,   
   @Semantics.text: true
   @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
   DeprecAreaTxt 
}
