@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: BP_Turnover Dol'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Analytics.dataCategory: #DIMENSION
define view entity ZFI_I_BP_Turnover_Dol
  with parameters

    p_year          : gjahr,
    p_CompanyCode   : bukrs,
     p_PostingPeriod : abap.char( 3 )
  as select from ZFI_I_Turnover_Dol_Filter  ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode ,p_PostingPeriod:$parameters.p_PostingPeriod)
{
  key CompanyCode     as CompanyCode,
  key FiscalYear      as FiscalYear,
      offsettingAccnt as offsettingAccnt,      
      PostingDate     as PostingDate,
      Currency        as Currency,
      @Semantics.amount.currencyCode:'Currency'
      @Aggregation.default: #SUM
      Invoices,
      @Semantics.amount.currencyCode:'Currency'
      @Aggregation.default: #SUM
      CreditNote      as CreditNote,
      @Semantics.amount.currencyCode:'Currency'
      @Aggregation.default: #SUM
      case when  Invoices is not null and CreditNote is not null
            then CreditNote +  Invoices
          else
            case when  Invoices is not null then  Invoices
            else CreditNote
            end
          end         as Inv_CredNote_Total
} where PostingPeriod = $parameters.p_PostingPeriod

