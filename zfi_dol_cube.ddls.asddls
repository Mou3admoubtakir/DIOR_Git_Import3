@AbapCatalog.sqlViewName: 'ZFIDOLCUBE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #CHECK
@Analytics.dataCategory: #CUBE
@VDM.viewType: #COMPOSITE
@EndUserText.label: 'Intent Report: Dol cube'
define view ZFI_DOL_CUBE

  with parameters

    p_year        : gjahr,
    p_CompanyCode : bukrs,
    p_PostingPeriod : abap.char( 3 )
  as select from ZFI_I_Turnover_Dol_Perc ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode ,p_PostingPeriod:$parameters.p_PostingPeriod)


  association [0..1] to I_CompanyCode                  as _CompanyCode    on  $projection.CompanyCode = _CompanyCode.CompanyCode                                                                     
  association [0..1] to ZFI_VENCUST_VH            as _SUPP_CUST_COMP on  $projection.SuppCustNumber = _SUPP_CUST_COMP.SuppCustNumber
  

{
       @ObjectModel.foreignKey.association: '_CompanyCode'
  key  CompanyCode,
  key  FiscalYear,
  key  IntentNum,
       @ObjectModel.foreignKey.association: '_SUPP_CUST_COMP'
  key  offsettingAccnt as SuppCustNumber,
  key  ValidFrom,
  key  ValidTo,

     //  Type,
       @Semantics.amount.currencyCode:'Currency'
       AmountPlafond,
       Currency,
       @Semantics.amount.currencyCode:'Currency'
       @Aggregation.default: #SUM
       Invoices,
       @Semantics.amount.currencyCode:'Currency'
       @Aggregation.default: #SUM
       CreditNote,

       @Semantics.amount.currencyCode:'Currency'
       @Aggregation.default: #SUM
       Inv_CredNote_Total,
       @Semantics.amount.currencyCode:'Currency'      
       Balance,
       PercentBalance,
       case  when  Balance > 0 then
                     case when PercentBalance < 80
                             then 'Plafond no exceeded'
                          else 'Plafond nearly exceeded'
                     end
             else 'Plafond Exceeded '
       end             as Status,


       //Assocations
    _CompanyCode,
       _SUPP_CUST_COMP
}
