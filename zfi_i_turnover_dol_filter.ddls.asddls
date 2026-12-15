@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Filter period'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Turnover_Dol_Filter
  with parameters
    p_year          : gjahr,
    p_CompanyCode   : bukrs,
     p_PostingPeriod : abap.char( 3 )
  as select from ZFI_I_Turnover_Calc_Cumul  ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode )
{
  key CompanyCode     as CompanyCode,
  key FiscalYear      as FiscalYear,
      offsettingAccnt as offsettingAccnt,
      
     case  $parameters.p_PostingPeriod  when '000' then '000'
      else PostingPeriod
      end as PostingPeriod,
      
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
}
where
      CompanyCode = $parameters.p_CompanyCode
  and FiscalYear  = $parameters.p_year
