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
@AbapCatalog.sqlViewName: 'ZVFI_ACDOCA_AGG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 ACDOCA Aggregation'
define view ZFI_I_ACDOCA_AGG
  with parameters
    p_start : budat,
    p_end   : budat
  as select from    ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Acdoca
    left outer join ZFI_I_ACDOCA_CALC( p_start: $parameters.p_start, p_end: $parameters.p_end ) as _AcdocaCalc on  _AcdocaCalc.Ledger       = _Acdoca.Ledger
                                                                                                               and _AcdocaCalc.CompanyCode  = _Acdoca.CompanyCode
                                                                                                               and _AcdocaCalc.GLAccount    = _Acdoca.GLAccount
                                                                                                               and _AcdocaCalc.ProfitCenter = _Acdoca.ProfitCenter
                                                                                                               and _AcdocaCalc.Material     = _Acdoca.Material
                                                                                                               and _AcdocaCalc.Plant        = _Acdoca.Plant
                                                                                                               and _AcdocaCalc.Supplier     = _Acdoca.Supplier

  association [1..1] to I_Material    as _Material    on _Acdoca.Material = _Material.Material
  association [1..1] to I_CompanyCode as _CompanyCode on _Acdoca.CompanyCode = _CompanyCode.CompanyCode
{
  key  _Acdoca.Ledger,
  key  _Acdoca.CompanyCode,
  key  _Acdoca.GLAccount,
  key  _Acdoca.ProfitCenter,
  key  _Acdoca.Material,
  key  _Acdoca.Plant,
  key  _Acdoca.Supplier,
       // Start of AEUS_EXT 3000000992
       //       _AcdocaCalc.TransactionCurrency,
       _AcdocaCalc.GlobalCurrency,
       // End of AEUS_EXT 3000000992
       case when _AcdocaCalc.CompanyCodeCurrency = '' or _AcdocaCalc.CompanyCodeCurrency is null
            then _CompanyCode.Currency else _AcdocaCalc.CompanyCodeCurrency end as CompanyCodeCurrency,
       case when _AcdocaCalc.BaseUOM = '' or _AcdocaCalc.BaseUOM is null then _Material.MaterialBaseUnit
           else _AcdocaCalc.BaseUOM end                                         as BaseUOM,

       // Start of AEUS_EXT 3000000992
       //       @Semantics.amount.currencyCode: '_AcdocaCalc.TransactionCurrency'
       //       @DefaultAggregation: #SUM
       //       sum( _AcdocaCalc.AmountInTransactionCurrency )                           as AmountInTransactionCurrency,
       @Semantics.amount.currencyCode: '_AcdocaCalc.GlobalCurrency'
       @DefaultAggregation: #SUM
       sum( _AcdocaCalc.AmountInGlobalCurrency )                                as AmountInGlobalCurrency,
       // End of AEUS_EXT 3000000992

       @Semantics.amount.currencyCode: '_AcdocaCalc.CompanyCodeCurrency'
       @DefaultAggregation: #SUM
       sum( _AcdocaCalc.AmountInCompanyCodeCurrency )                           as AmountInCompanyCodeCurrency,

       @DefaultAggregation: #SUM
       @Semantics.quantity.unitOfMeasure: 'BaseUOM'
       sum( _AcdocaCalc.Quantity )                                              as Quantity,

       // Start of AEUS_EXT 3000000992
       //       @Semantics.amount.currencyCode: '_AcdocaCalc.TransactionCurrency'
       //       @DefaultAggregation: #SUM
       //       sum( _AcdocaCalc.EAmountInTransactionCurrency )                          as EAmountInTransactionCurrency,

       @Semantics.amount.currencyCode: '_AcdocaCalc.GlobalCurrency'
       @DefaultAggregation: #SUM
       sum( _AcdocaCalc.EAmountInGlobalCurrency )                               as EAmountInGlobalCurrency,
       // End of AEUS_EXT 3000000992
       @Semantics.amount.currencyCode: '_AcdocaCalc.CompanyCodeCurrency'
       @DefaultAggregation: #SUM
       sum( _AcdocaCalc.EAmountInCompanyCodeCurrency )                          as EAmountInCompanyCodeCurrency,
       @DefaultAggregation: #SUM
       @Semantics.quantity.unitOfMeasure: 'BaseUOM'
       sum( _AcdocaCalc.EQuantity )                                             as EQuantity,

       _Material,
       _CompanyCode
}
group by
  _Acdoca.Ledger,
  _Acdoca.CompanyCode,
  _Acdoca.GLAccount,
  _Acdoca.ProfitCenter,
  _Acdoca.Material,
  _Acdoca.Plant,
  _Acdoca.Supplier,
  //  _AcdocaCalc.TransactionCurrency,
  _AcdocaCalc.GlobalCurrency,
  _AcdocaCalc.CompanyCodeCurrency,
  _CompanyCode.Currency,
  _AcdocaCalc.BaseUOM,
  _Material.MaterialBaseUnit
