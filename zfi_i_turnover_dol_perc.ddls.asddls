@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Turnover with Percentage'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Turnover_Dol_Perc

  with parameters

    p_year          : gjahr,
    p_CompanyCode   : bukrs,
     p_PostingPeriod : abap.char( 3 )
  as select from ZFI_I_Dol_Total_Balance  ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode ,p_PostingPeriod:$parameters.p_PostingPeriod) as _Intent
    inner join   ZFI_I_SUPP_CUST_COMP                                                                                                                                  as _suppCust on  _Intent.CompanyCode     = _suppCust.CompanyCode
                                                                                                                                                                                    and _Intent.offsettingAccnt = _suppCust.SuppCustNumber
{
  key   _Intent.CompanyCode,
  key   _Intent.FiscalYear,
  key   _Intent.offsettingAccnt,
        _Intent.IntentNum,
        _Intent.ValidFrom,
        _Intent.ValidTo,
        // _suppCust.Type,
        @Semantics.amount.currencyCode:'Currency'
        _Intent.AmountPlafond,
        _Intent.Currency,
        @Semantics.amount.currencyCode:'Currency'
        _Intent.Invoices,
        @Semantics.amount.currencyCode:'Currency'

        _Intent.CreditNote,
        @Semantics.amount.currencyCode:'Currency'

        _Intent.Inv_CredNote_Total,
        @Semantics.amount.currencyCode:'Currency'
        _Intent.Balance,

        case when _Intent.Inv_CredNote_Total < 0 then
         cast( cast ( -1 * _Intent.Inv_CredNote_Total as abap.dec( 23, 2 )) / cast (_Intent.AmountPlafond as abap.dec( 23, 2 ) ) * 100 as abap.dec( 23, 2 ) )
         else
         cast( cast (_Intent.Inv_CredNote_Total as abap.dec( 23, 2 )) / cast (_Intent.AmountPlafond as abap.dec( 23, 2 ) ) * 100 as abap.dec( 23, 2 ) )
         end as PercentBalance


}
