//----------------------------------------------------------------------
// Program Description: Basic CDS View ZFI_I_ANAPLAN_PBI_SYRUS_NAT
// Developer:       HCOL_EXT
// Creation Date:   2026-11-02
// RICEFW/Ref:      I_706 Anaplan/PowerBI GL Items Extraction
//
// Get Syrus Nature by Account Number
//
// Charm:           3000003355
// TR:              DS2K922573
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_706 ANAPLAN/PBI GL Items: Syrus Nature'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #M,
    dataClass: #CUSTOMIZING
}
define view entity ZFI_I_ANAPLAN_PBI_SYRUS_NAT
  with parameters
    p_spras : spras

  as select from    setleaf                                               as _SetL

    inner join      ZSD_I_TVARVC_BASIC( p_varname : 'ZFI_SYRUS_SETCLASS') as _SetClass on _SetL.setclass = _SetClass.low

    inner join      ZSD_I_TVARVC_BASIC( p_varname : 'ZFI_SYRUS_COA')      as _SubClass on _SetL.subclass = _SubClass.low

    left outer join setheadert                                            as _SetlH    on  _SetlH.setclass = _SetL.setclass
                                                                                       and _SetlH.subclass = _SetL.subclass
                                                                                       and _SetlH.setname  = _SetL.setname
                                                                                       and _SetlH.langu    = $parameters.p_spras
{
  key _SetL.valfrom    as Account,
      _SetL.setname    as Nature,
      _SetlH.descript  as NatureDescription

}where _SetL.setname like 'ZFI_SYRUS.%'
