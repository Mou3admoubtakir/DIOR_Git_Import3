//----------------------------------------------------------------------
// Program Description: 
// Developer:       AEUS_EXT
// Creation Date:   2024-04-15
// RICEFW/Ref:      E_234 PVG2 Material Valuation
// Charm:           3000000157
// TR:              DS2K901839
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
@EndUserText.label: 'E_234 Basic CDS view for TVARVC Table'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_TVARVC_BASIC 
  with parameters
    p_varname : rvari_vnam
  as select from tvarvc
{
  key name,
  key type,
  key numb,
      sign,
      opti,
      low,
      high,
      clie_indep
}
where
  name = $parameters.p_varname
