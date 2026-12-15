//*&---------------------------------------------------------------------
//*&  Object Name:   (Extension CDS View) ZFI_I_GLACCLINEITM_SYRUS_CUB
//*&---------------------------------------------------------------------
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1029
//*&  Charm         : 3000002859
//*&  Dev.Ref.      : STF-1085
//*&  Title         :
//*&  Description   : Syrus Nature by GL Account
//*&  extension
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 29.10.2026
//*&  Transport Request : DS2K922366 (wk)
//*&---------------------------------------------------------------------
//*& Revision History
//*&---------------------------------------------------------------------
//*&    Date   | Transport  |  Author  | Updates Descriptions
//*& ----------|------------|----------|---------------------------------
//*& JJ.MM.YYYY|            |          |
//*&---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1029 Syrus Nature by GLAccount'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #M,
    dataClass: #MASTER
}

define view entity ZFI_ACCOUNT_NATURE_SYRUS
  as select from setleaf as _SyrusNature
  association[0..1] to Z_FI_NATURE_CODES as _NatureDescription on $projection.Nature = _NatureDescription.NatureCode
{
  key    _SyrusNature.valfrom as Account,
         @ObjectModel.text.element: [ 'NatureDescription' ]        
         _SyrusNature.setname as Nature,
         @Semantics.text: true        
         _NatureDescription.description as NatureDescription
}
where _SyrusNature.subclass =    'CDPC' //Chart of Accounts
  and _SyrusNature.setname  like 'ZFI_SYRUS.%'
