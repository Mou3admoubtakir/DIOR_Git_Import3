/////////////////////////////////////////////////////////////////////////
//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-10-02
// RICEFW/Ref:      R_096 Report for Stock Equation
// Charm:           3000000680
// TR:              DS2K906638
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000874
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 10/28/2024
// Description: Add Signs to amounts and quantities
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000952
// TR: DS2K908338
// Developer: AEUS_EXT
// Date: 11/21/2024
// Description: Add cancellation check and movement type 647
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_MATDOCA'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R096 MATDOC Calculation View'
define view ZFI_I_MATDOCA
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Acdoca
    left outer join  matdoc                                                                      as _Matdoc on  _Matdoc.matnr = _Acdoca.Material
                                                                                                            and _Matdoc.bukrs = _Acdoca.CompanyCode
                                                                                                            and _Matdoc.prctr = _Acdoca.ProfitCenter
                                                                                                            and _Matdoc.werks = _Acdoca.Plant
                                                                                                            and _Matdoc.lifnr = _Acdoca.Supplier

    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_INTRANSIT_MOV' )                        as _TVARVC on _TVARVC.low = _Matdoc.bwart
{
  key _Acdoca.Ledger                                                                                       as ACLedger,
  key _Acdoca.CompanyCode                                                                                  as ACCompanyCode,
  key _Acdoca.Material                                                                                     as ACMaterial,
  key _Acdoca.Plant                                                                                        as ACPlant,
  key _Acdoca.GLAccount                                                                                    as ACGLAccount,
  key _Acdoca.ProfitCenter                                                                                 as ACProfitCenter,
  key _Acdoca.Supplier                                                                                     as ACSupplier,
      _Matdoc.bukrs                                                                                        as MaterialCompanyCode,
      _Matdoc.prctr                                                                                        as MaterialProfitCenter,
      _Matdoc.matnr                                                                                        as Material,
      _Matdoc.bwart                                                                                        as MovementType,
      _Matdoc.budat                                                                                        as MaterialPostingDate,
      _Matdoc.mblnr                                                                                        as MaterialDocument,
      _Matdoc.zeile                                                                                        as MaterialDocLineItem,
      _Matdoc.lifnr                                                                                        as MaterialSupplier,
      _Matdoc.werks                                                                                        as MaterialPlant,
      _Matdoc.meins                                                                                        as MaterialBaseUnit,
      _Matdoc.waers                                                                                        as MaterialCurrency,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                                        as DCIndicator,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'

      //_Matdoc.menge        as ReceiptInTransitQty, AEUS_EXT(-)
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
                 else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end       as ReceiptInTransitQty,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      //      _Matdoc.dmbtr                                                                                  as ReceiptInTransitAmt
      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                       else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as ReceiptInTransitAmt
      // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
  //Start of AEUS_EXT 3000000952
  and _Matdoc.cancelled <> 'X'
  //End of AEUS_EXT 3000000952
