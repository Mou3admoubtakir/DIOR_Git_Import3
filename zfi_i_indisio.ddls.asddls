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
@AbapCatalog.sqlViewName: 'ZVFI_INDISIO'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Inv Discrep IO'
define view ZFI_I_INDISIO
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Transfer
    left outer join  matdoc                                                                      as _Matdoc      on  _Matdoc.matnr = _Transfer.Material
                                                                                                                 and _Matdoc.bukrs = _Transfer.CompanyCode
                                                                                                                 and _Matdoc.prctr = _Transfer.ProfitCenter
                                                                                                                 and _Matdoc.werks = _Transfer.Plant
                                                                                                                 and _Matdoc.lifnr = _Transfer.Supplier
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCKCOUNT_MOV' )                       as _IndisioType on _IndisioType.low = _Matdoc.bwart
{
  key _Transfer.Ledger                                                                                                 as ACLedger,
  key _Transfer.CompanyCode                                                                                            as ACCompanyCode,
  key _Transfer.Material                                                                                               as ACMaterial,
  key _Transfer.Plant                                                                                                  as ACPlant,
  key _Transfer.ProfitCenter                                                                                           as ACProfitCenter,
  key _Transfer.GLAccount                                                                                              as ACGLAccount,
  key _Transfer.Supplier                                                                                               as ACSupplier,
      _Matdoc.waers                                                                                                    as MaterialCurrency,
      _Matdoc.header_counter                                                                                           as HeaderCounter,
      _Matdoc.bukrs                                                                                                    as MaterialCompanyCode,
      _Matdoc.prctr                                                                                                    as MaterialProfitCenter,
      _Matdoc.matnr                                                                                                    as Material,
      _Matdoc.bwart                                                                                                    as MovementType,
      _Matdoc.budat                                                                                                    as MaterialPostingDate,
      _Matdoc.lifnr                                                                                                    as MaterialSupplier,
      _Matdoc.mblnr                                                                                                    as MaterialDocument,
      _Matdoc.zeile                                                                                                    as MaterialDocumentLine,
      _Matdoc.werks                                                                                                    as MaterialPlant,
      _Matdoc.umwrk                                                                                                    as MaterialIssuePlant,
      _Matdoc.meins                                                                                                    as MaterialBaseUnit,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                                                    as DCIndicator,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      _Matdoc.menge          as IndisioQuantity,
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
           else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end                         as IndisioQuantity,

      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      //      _Matdoc.dmbtr                                                                                  as IndisioAmount
      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                                   else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as IndisioAmount
      // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
