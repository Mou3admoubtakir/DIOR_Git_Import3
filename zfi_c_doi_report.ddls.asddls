@AbapCatalog.sqlViewName: 'ZFIDOIREPORT'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report'
@VDM.viewType: #CONSUMPTION
@Analytics.query: true
//@OData.publish: true
@Analytics.settings.maxProcessingEffort: #HIGH
@ClientHandling.algorithm: #SESSION_VARIABLE
@AbapCatalog.buffering.status: #NOT_ALLOWED
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.supportedCapabilities: [ #ANALYTICAL_QUERY ]
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
define view ZFI_C_DOI_REPORT 
  with parameters


    @Consumption.valueHelpDefinition:
        [ {
        entity: { name: 'I_CalendarYear',
               element: 'CalendarYear'}
        }]
    p_year        : gjahr,

    @Consumption.valueHelpDefinition:
        [ {
        entity: { name: 'I_CompanyCode',
               element: 'CompanyCode'}
        }]
    p_CompanyCode : bukrs,
    
       @Consumption.valueHelpDefinition:
        [ {
        entity: { name: 'ZFI_I_Periods',
               element: 'FiscalPeriod'}
        }]
    @Consumption.defaultValue: '000'
    @EndUserText.label: 'Posting Period'
    p_PostingPeriod : abap.char( 3 )
  as select from ZFI_DOL_CUBE  ( p_year : $parameters.p_year  , p_CompanyCode : $parameters.p_CompanyCode, p_PostingPeriod:$parameters.p_PostingPeriod)

  

{   
  @AnalyticsDetails.query.variableSequence: 20
  key  CompanyCode,
    @AnalyticsDetails.query.variableSequence: 10
  key  FiscalYear,
       //
       @AnalyticsDetails.query.totals: #SHOW
       @AnalyticsDetails.query.axis: #ROWS
       @EndUserText.label: 'Customer/Supplier Number'

       @Consumption.filter: {selectionType: #INTERVAL, multipleSelections: false, mandatory: false }
       @AnalyticsDetails.query.display: #KEY_TEXT
        @AnalyticsDetails.query.variableSequence: 40
  key  SuppCustNumber,


       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @AnalyticsDetails.query.axis: #ROWS
       @EndUserText.label: 'Intent number'
  key  IntentNum,

       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @AnalyticsDetails.query.axis: #ROWS
       @EndUserText.label: 'Valid from'
  key  ValidFrom,


       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @AnalyticsDetails.query.axis: #ROWS
       @EndUserText.label: 'Valid To'
  key  ValidTo,



       //       @AnalyticsDetails.query.totals: #HIDE
       //       @AnalyticsDetails.query.display: #TEXT
       //       @AnalyticsDetails.query.axis: #ROWS
       //       @EndUserText.label: 'Type'
       //       Type,

       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'Amount (Plafond)'
       @Aggregation.default: #SUM
       AmountPlafond,

       //       @Consumption.filter: {selectionType: #SINGLE, multipleSelections: false, mandatory: true }
       //       CompanyCode,

       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'Currency'
       Currency,


       @AnalyticsDetails.query.totals: #SHOW
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'Invoices'
       Invoices,

       @AnalyticsDetails.query.totals: #SHOW
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'CreditNote'
       CreditNote,

       @AnalyticsDetails.query.totals: #SHOW
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'Total'
       Inv_CredNote_Total,

       @AnalyticsDetails.query.totals: #HIDE
       @Semantics.amount.currencyCode:'Currency'
       @AnalyticsDetails.query.axis: #ROWS

       Balance,
       //       @AnalyticsDetails.query.totals: #SHOW
       //       @AnalyticsDetails.query.display: #TEXT
       //       @Consumption.hidden: true
       //       @EndUserText.label: 'Percentage'
       //       PercentBalance,
       @AnalyticsDetails.query.totals: #HIDE
       @AnalyticsDetails.query.display: #TEXT
       @EndUserText.label: 'Status'
       Status

}
where
  FiscalYear = $parameters.p_year
