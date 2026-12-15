@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Turnover with Total'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Turnover_Dol_Total
  with parameters

    p_year          : gjahr,
    p_CompanyCode   : bukrs,
     p_PostingPeriod : abap.char( 3 )
  as select from     ZFI_I_BP_Turnover_Dol  ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode , p_PostingPeriod:$parameters.p_PostingPeriod) as _bseg
    right outer join ZFI_I_VENCUST_DB  ( p_year : $parameters.p_year, p_CompanyCode : $parameters.p_CompanyCode)                                                                                                    as _suppCustIntentDB on  _suppCustIntentDB.SuppCustNumber =       _bseg.offsettingAccnt
                                                                                                                                                                                              and _bseg.PostingDate                between _suppCustIntentDB.ValidFrom and _suppCustIntentDB.ValidTo
{
  key _suppCustIntentDB.CompanyCode,
  key $parameters.p_year               as FiscalYear,
      _suppCustIntentDB.SuppCustNumber as offsettingAccnt,
      _suppCustIntentDB.IntentNum,
      _suppCustIntentDB.ValidFrom,
      _suppCustIntentDB.ValidTo,
      @Semantics.amount.currencyCode:'Currency'
      _suppCustIntentDB.AmountPlafond,
      cast ('EUR' as abap.cuky( 5 )) as Currency,// hard coded because it is for Italy and it is always EUR and in table ZFI_I_VENCUST_DB no information for currency
      @Semantics.amount.currencyCode:'Currency'
      sum(_bseg.Invoices )             as Invoices,
      @Semantics.amount.currencyCode:'Currency'
      sum (_bseg.CreditNote)           as CreditNote,

      @Semantics.amount.currencyCode:'Currency'
      sum (_bseg.Inv_CredNote_Total )  as Inv_CredNote_Total
}
group by
  _suppCustIntentDB.CompanyCode,
  _bseg.FiscalYear,
  _suppCustIntentDB.SuppCustNumber,
  //_bseg.PostingPeriod,
  _suppCustIntentDB.IntentNum,
  _suppCustIntentDB.ValidFrom,
  _suppCustIntentDB.ValidTo,
  _suppCustIntentDB.AmountPlafond,
  _bseg.Currency
