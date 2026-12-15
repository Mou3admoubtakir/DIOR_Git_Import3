//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ASSETCLASS_VH
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   : Search Help for Asset Class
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
@EndUserText.label: 'ACC_R_1030 Search Help 4 Asset Class'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #M,
    dataClass: #MIXED
}

@Search.searchable:true

define view entity ZFI_ASSETCLASS_VH
  as select from ZFI_I_ASSETCLASS
{
      
      @Search: { defaultSearchElement:true, ranking: #HIGH }
  key AssetClass,
      @Semantics.text: true
      @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }
      AssetClassDescription

}
