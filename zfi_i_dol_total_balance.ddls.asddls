@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Calc Balance'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Dol_Total_Balance
  with parameters

    p_year        : gjahr,
    p_CompanyCode : bukrs,
     p_PostingPeriod : abap.char( 3 )
  as select from ZFI_I_Turnover_Dol_Total ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode ,p_PostingPeriod:$parameters.p_PostingPeriod)
{

  key CompanyCode,
  key FiscalYear,
      offsettingAccnt,
      IntentNum,
      ValidFrom,
      ValidTo,
      AmountPlafond,
      Currency,
      @Semantics.amount.currencyCode:'Currency'
      Invoices,
      @Semantics.amount.currencyCode:'Currency'
      CreditNote,
      @Semantics.amount.currencyCode:'Currency'
      Inv_CredNote_Total,

     
//      case when Inv_CredNote_Total is null then
//         cast(AmountPlafond as abap.curr( 23, 2 ))
//      else
       coalesce(cast (AmountPlafond as abap.dec( 23, 2 )), 0) - coalesce(cast (Inv_CredNote_Total as abap.dec( 23, 2 )), 0)
       as Balance

}
