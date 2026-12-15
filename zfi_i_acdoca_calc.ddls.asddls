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
// Charm: 3000000992
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 11/29/2024
// Description: DPO-11124 - Add movement types, replace Transaction with global
//              currency.
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_ACDOCA_CALC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R096 ACDOCA Calculation View'
define view ZFI_I_ACDOCA_CALC
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     P_ACDOCA                                           as _Acdoca
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCK_BS_GL' ) as _StockGL on _StockGL.low = _Acdoca.racct
  association [1..1] to I_Material as _Material on _Material.Material = _Acdoca.matnr
{
  key _Acdoca.rldnr                                                                                                as Ledger,
  key _Acdoca.rbukrs                                                                                               as CompanyCode,
  key _Acdoca.racct                                                                                                as GLAccount,
  key cast( _Acdoca.prctr as prctr preserving type )                                                               as ProfitCenter,
  key _Acdoca.matnr                                                                                                as Material,
  key _Acdoca.werks                                                                                                as Plant,
  key _Acdoca.lifnr                                                                                                as Supplier,
      //Start of AEUS_EXT 3000000992
      //  key _Acdoca.rwcur                                                                                                as TransactionCurrency,
      _Acdoca.rkcur                                                                                                as GlobalCurrency,
      //End of AEUS_EXT 3000000992
      _Acdoca.rhcur                                                                                                as CompanyCodeCurrency,
      case when _Acdoca.runit = '' or _Acdoca.runit is null then _Material.MaterialBaseUnit else _Acdoca.runit end as BaseUOM,

      //Start of AEUS_EXT 3000000992
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @DefaultAggregation: #SUM
      //      cast( _Acdoca.wsl as fis_wsl preserving type )                                                               as AmountInTransactionCurrency,
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @DefaultAggregation: #SUM
      cast( _Acdoca.ksl as fis_ksl preserving type )                                                               as AmountInGlobalCurrency,
      //End of AEUS_EXT 3000000992

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      cast( _Acdoca.hsl as fis_hsl preserving type )                                                               as AmountInCompanyCodeCurrency,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      cast( _Acdoca.msl as quan1_12 preserving type )                                                              as Quantity,

      //Start of AEUS_EXT 3000000992
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @DefaultAggregation: #SUM
      //      cast( 0 as abap.curr(23,2) )                                                                                 as EAmountInTransactionCurrency,
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @DefaultAggregation: #SUM
      cast( 0 as abap.curr(23,2) )                                                                                 as EAmountInGlobalCurrency,
      //End of AEUS_EXT 3000000992
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      cast( 0 as abap.curr(23,2) )                                                                                 as EAmountInCompanyCodeCurrency,
      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      cast( 0 as abap.quan( 23, 3 ) )                                                                              as EQuantity,

      _Material
}
where
  _Acdoca.budat <= $parameters.p_start

union all select from P_ACDOCA                                           as _Acdoca
  right outer join    ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCK_BS_GL' ) as _StockGL on _StockGL.low = _Acdoca.racct
association [1..1] to I_Material as _Material on _Material.Material = _Acdoca.matnr
{
  key _Acdoca.rldnr                                                                       as Ledger,
  key _Acdoca.rbukrs                                                                      as CompanyCode,
  key _Acdoca.racct                                                                       as GLAccount,
  key cast( _Acdoca.prctr as prctr preserving type )                                      as ProfitCenter,
  key _Acdoca.matnr                                                                       as Material,
  key _Acdoca.werks                                                                       as Plant,
  key _Acdoca.lifnr                                                                       as Supplier,
      //Start of AEUS_EXT 3000000992
      //  key _Acdoca.rwcur                                                                       as TransactionCurrency,
      _Acdoca.rkcur                                                                       as GlobalCurrency,
      // End of AEUS_EXT 3000000992
      _Acdoca.rhcur                                                                       as CompanyCodeCurrency,
      case when _Acdoca.runit = '' then _Material.MaterialBaseUnit else _Acdoca.runit end as BaseUOM,

      //Start of AEUS_EXT 3000000992
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @DefaultAggregation: #SUM
      //      cast( 0 as abap.curr(23,2) )                                                        as AmountInTransactionCurrency,
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @DefaultAggregation: #SUM
      cast( 0 as abap.curr(23,2) )                                                        as AmountInGlobalCurrency,
      //End of AEUS_EXT 3000000992
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      cast( 0 as abap.curr(23,2) )                                                        as AmountInCompanyCodeCurrency,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      cast( 0 as abap.quan( 23, 3 ) )                                                     as Quantity,

      //Start of AEUS_EXT 3000000992
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @DefaultAggregation: #SUM
      //      cast( _Acdoca.wsl as fis_wsl preserving type )                                      as EAmountInTransactionCurrency,
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @DefaultAggregation: #SUM
      cast( _Acdoca.ksl as fis_ksl preserving type )                                      as EAmountInGlobalCurrency,
      //End of AEUS_EXT 3000000992
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @DefaultAggregation: #SUM
      cast( _Acdoca.hsl as fis_hsl preserving type )                                      as EAmountInCompanyCodeCurrency,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      cast( _Acdoca.msl as quan1_12 preserving type )                                     as EQuantity,

      _Material
}
where
  _Acdoca.budat <= $parameters.p_end;
