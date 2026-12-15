@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Calculate cumul'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Turnover_Calc_Cumul
  with parameters

    p_year        : gjahr,
    p_CompanyCode : bukrs
  as select from ZFI_I_Turnover_Cumul ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode ) as _bseg   
{
  key   _bseg.CompanyCode                                            as CompanyCode,
  key   _bseg.FiscalYear                                             as FiscalYear,
        _bseg.offsettingAccnt                                        as offsettingAccnt,
        _bseg.PostingPeriod                                          as PostingPeriod,      
        _bseg.PostingDate                                            as PostingDate,
        _bseg.Currency                                               as Currency,

        @Semantics.amount.currencyCode:'Currency'

        sum( _bseg.Invoices)                                         as Invoices,

        @Semantics.amount.currencyCode:'Currency'

        sum(_bseg.CreditNote    )                                    as CreditNote
}
group by
  _bseg.CompanyCode,
  _bseg.FiscalYear,
  _bseg.offsettingAccnt,
  _bseg.Currency,
  _bseg.PostingPeriod,
  _bseg.PostingDate
