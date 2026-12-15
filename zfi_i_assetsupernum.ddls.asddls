//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ASSETSUPERNUM
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Basic CDS view for "Asset Group" Search Help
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
@EndUserText.label: 'ACC_R_1030 Basic CDS View 4 Asset Grp'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_ASSETSUPERNUM
  as select from    t087u as _AssetGrp
    left outer join t087v as _AssetGrpTxt   on  _AssetGrpTxt.spras  = $session.system_language
                                            and _AssetGrp.anlue     = _AssetGrpTxt.anlue
{
  key  _AssetGrp.anlue        as AssetSuperNumber,
       _AssetGrpTxt.anlue_txt as AssetSuperNumberDescription

}
