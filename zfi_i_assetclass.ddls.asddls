//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ASSETCLASS
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Basic CS view for "Asset Class" list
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
@EndUserText.label: 'ACC_R_1030 CDS View for Asset Class'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_ASSETCLASS
  as select from    anka as _AssetClass
    left outer join ankt as _AssetClassTxt on  _AssetClassTxt.spras = $session.system_language
                                           and _AssetClass.anlkl    = _AssetClassTxt.anlkl
{
  key _AssetClass.anlkl    as AssetClass,
      _AssetClassTxt.txk20 as AssetClassDescription

}
