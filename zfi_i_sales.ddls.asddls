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
@AbapCatalog.sqlViewName: 'ZVFI_I_SALES'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Sales'
define view ZFI_I_SALES
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Reverse
    left outer join  matdoc                                                                      as _Matdoc    on  _Matdoc.matnr = _Reverse.Material
                                                                                                               and _Matdoc.bukrs = _Reverse.CompanyCode
                                                                                                               and _Matdoc.prctr = _Reverse.ProfitCenter
                                                                                                               and _Matdoc.werks = _Reverse.Plant
                                                                                                               and _Matdoc.lifnr = _Reverse.Supplier
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_SALES_MOV' )                            as _SalesType on _SalesType.low = _Matdoc.bwart
{
  key  _Reverse.Ledger                                                                                                  as ACLedger,
  key  _Reverse.CompanyCode                                                                                             as ACCompanyCode,
  key  _Reverse.Material                                                                                                as ACMaterial,
  key  _Reverse.Plant                                                                                                   as ACPlant,
  key  _Reverse.ProfitCenter                                                                                            as ACProfitCenter,
  key  _Reverse.GLAccount                                                                                               as ACGLAccount,
  key  _Reverse.Supplier                                                                                                as ACSupplier,
  key  _Matdoc.waers                                                                                                    as MaterialCurrency,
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
       //       _Matdoc.menge          as SalesQuantity,
       case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
                  else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end                   as SalesQuantity,

       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       //       _Matdoc.dmbtr          as SalesAmount
       case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                                    else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as SalesAmount
       // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
  
union all

select from        ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start,
                                                 p_end: $parameters.p_end ) as _Reverse
  left outer join  matdoc                                                   as _Matdoc     on  _Matdoc.matnr = _Reverse.Material
                                                                                           and _Matdoc.bukrs = _Reverse.CompanyCode
                                                                                           and _Matdoc.prctr = _Reverse.ProfitCenter
                                                                                           and _Matdoc.werks = _Reverse.Plant
                                                                                           and _Matdoc.lifnr = _Reverse.Supplier
  right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_TRANSFEROUT_MOV' )   as _SalesType  on _SalesType.low = _Matdoc.bwart
  right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_HK_DC' )             as _SalesPlant on _SalesPlant.low = _Matdoc.werks
  right outer join ZFI_I_HK_DC                                              as _HKDC       on _HKDC.Site = _Matdoc.umwrk
{
  key  _Reverse.Ledger                                                                                                        as ACLedger,
  key  _Reverse.CompanyCode                                                                                                   as ACCompanyCode,
  key  _Reverse.Material                                                                                                      as ACMaterial,
  key  _Reverse.Plant                                                                                                         as ACPlant,
  key  _Reverse.ProfitCenter                                                                                                  as ACProfitCenter,
  key  _Reverse.GLAccount                                                                                                     as ACGLAccount,
  key  _Reverse.Supplier                                                                                                      as ACSupplier,
  key  _Matdoc.waers                                                                                                          as MaterialCurrency,
       _Matdoc.header_counter                                                                                                 as HeaderCounter,
       _Matdoc.bukrs                                                                                                          as MaterialCompanyCode,
       _Matdoc.prctr                                                                                                          as MaterialProfitCenter,
       _Matdoc.matnr                                                                                                          as Material,
       _Matdoc.bwart                                                                                                          as MovementType,
       _Matdoc.budat                                                                                                          as MaterialPostingDate,
       _Matdoc.lifnr                                                                                                          as MaterialSupplier,
       _Matdoc.mblnr                                                                                                          as MaterialDocument,
       _Matdoc.zeile                                                                                                          as MaterialDocumentLine,
       _Matdoc.werks                                                                                                          as MaterialPlant,
       _Matdoc.umwrk                                                                                                          as MaterialIssuePlant,
       _Matdoc.meins                                                                                                          as MaterialBaseUnit,
       // Start of AEUS_EXT 3000000874
       _Matdoc.shkzg                                                                                                          as DCIndicator,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       //       _Matdoc.menge          as SalesQuantity,
       case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
                         else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end                  as SalesQuantity,

       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       //       _Matdoc.dmbtr          as SalesAmount
       case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                                          else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as SalesAmount
       // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
  //Start of AEUS_EXT 3000000952
  and _Matdoc.cancelled <> 'X'
  //End of AEUS_EXT 3000000952
