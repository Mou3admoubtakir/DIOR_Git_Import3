//*&---------------------------------------------------------------------
//*&  Object Name:   (Query Analytic CDS View) ZFI_C_GLACCLINEITM_SYRUS_QUERY
//*&---------------------------------------------------------------------
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1029
//*&  Charm         : 3000002859
//*&  Dev.Ref.      : STF-961
//*&  Title         :
//*&  Description   : Journal Entry Analyzer with Syrus Nature & Department
//*&  extension
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 02.06.2026
//*&  Transport Request : DS2K919348 (wk)
//*&---------------------------------------------------------------------
//*& Revision History
//*&---------------------------------------------------------------------
//*&    Date   | Transport  |  Author  | Updates Descriptions
//*& ----------|------------|----------|---------------------------------
//*& JJ.MM.YYYY|            |          |
//*&---------------------------------------------------------------------
//*& 02.06.2026| DS2K919348 | HCOL_EXT |  Intial version
//*&---------------------------------------------------------------------
//*& 23.09.2026| DS2K921723 | HCOL_EXT |  CHARM: 3000003253 
//*&                                   |  STF-1085 miscelanous changes:
//*&                                   | - Change the title
//*&                                   | - Add new fields to the output list
//*&                                   | - Fix sematic issues of each fields (ID & description)
//*&                                   | - Fix cardinality issue of Syrus Depart/Nature data fetching
//*&---------------------------------------------------------------------
//-------------------------------------------------
@AccessControl.authorizationCheck: #NOT_ALLOWED
//@EndUserText.label: 'FCC_R_1029 CDS JAnalyzer Nat&Dept(Syrus)'            //-HCOL_EXT STF-1085
@EndUserText.label: 'Journal Entry Analyzer Nature & Dpt'                   //+HCOL_EXT STF-1085
@Metadata.ignorePropagatedAnnotations: false      

//Settings
@VDM.viewType: #CONSUMPTION
//@Analytics.query: true
@ObjectModel.supportedCapabilities: [ #ANALYTICAL_QUERY ]
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY

//Performance settings
@Analytics.settings.maxProcessingEffort: #HIGH
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED

define transient view entity ZFI_C_GLACCLINEITM_SYRUS_Q
  provider contract analytical_query
  as projection on ZFI_I_GLACCLINEITM_SYRUS_CUB as _Rep
{

  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false , defaultValue: '0L'}
  @AnalyticsDetails.query.variableSequence: 70
  _Rep.Ledger,
  
  @AnalyticsDetails.query.axis: #FREE
  _Rep.SourceLedger,

  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: true }
  @AnalyticsDetails.query.variableSequence: 10
  @AnalyticsDetails.query.axis: #FREE
  _Rep.CompanyCode, 

  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: true }
  @AnalyticsDetails.query.variableSequence: 30
  @AnalyticsDetails.query.axis: #FREE
  _Rep.FiscalYear,  

  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
  @AnalyticsDetails.query.variableSequence: 40
  @AnalyticsDetails.query.axis: #FREE
  _Rep.FiscalPeriod,

  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
  @AnalyticsDetails.query.variableSequence: 50
  _Rep.AccountingDocument,

  @AnalyticsDetails.query.axis: #FREE
  _Rep.LedgerGLLineItem,

  @AnalyticsDetails.query.variableSequence: 20
  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
  @AnalyticsDetails.query.axis: #FREE
  _Rep.Plant,

  @AnalyticsDetails.query.variableSequence: 60
  @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
  @AnalyticsDetails.query.axis: #FREE
  _Rep.PostingDate,

//DIMENSIONS ---------------------------------------------------

  @AnalyticsDetails.query.axis: #ROWS
  @AnalyticsDetails.query.totals: #SHOW             //+HCOL_EXT STF-1085
  @UI.textArrangement: #TEXT_FIRST                  //+HCOL_EXT STF-1085
  _Rep.GLAccount,

  @AnalyticsDetails.query.axis: #ROWS
  _Rep.Nature,
  @AnalyticsDetails.query.axis: #ROWS  
 _Rep. NatureDescription,
  @AnalyticsDetails.query.axis: #ROWS
  _Rep.CostCenter,
  @AnalyticsDetails.query.axis: #ROWS
  _Rep.ProfitCenter,
  @AnalyticsDetails.query.axis: #ROWS
  _Rep.Department,
 
   @AnalyticsDetails.query.axis: #ROWS
  _Rep.FunctionalArea,
  
//-------------------------------------------------------------  
    //Begin of insertion - HCOL_EXT - STF-1085
    @AnalyticsDetails.query.axis: #FREE
    _Rep.Segment,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.AccountingDocumentType,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.GLAccountType,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.DocumentItemText,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.LastSeason,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.PartnerCompany,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.OrderID,
    @AnalyticsDetails.query.axis: #FREE
    _Rep.OffsettingAccount,
    
    @AnalyticsDetails.query.hidden
    _Rep.ChartOfAccounts,
    @AnalyticsDetails.query.hidden
    _Rep.OffsettingChartOfAccounts,
    @AnalyticsDetails.query.hidden    
    _Rep.OffsettingAccountType,    
    
    @AnalyticsDetails.query.axis: #FREE
    _Rep.BaseUnit,      
    //End of insertion - HCOL_EXT - STF-1085

  //MEASURES -------------------------------------
    
    @AnalyticsDetails.query.axis: #COLUMNS
    @Semantics.quantity.unitOfMeasure: 'BaseUnit'
    _Rep.Quantity,    
      
    @AnalyticsDetails.query.axis: #COLUMNS
    @Aggregation.default: #SUM
    @Consumption.hidden: false
    @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
    @Consumption.semanticObject: 'GLAccount'                    //+HCOL_EXT STF-1085
    _Rep.AmountInCompanyCodeCurrency,

    @AnalyticsDetails.query.axis: #COLUMNS
    _Rep.CompanyCodeCurrency,
    
    @AnalyticsDetails.query.axis: #FREE
    @Aggregation.default: #SUM
    @Consumption.hidden: false
    @Semantics.amount.currencyCode: 'TransactionCurrency'
    @Consumption.semanticObject: 'GLAccount'                    //+HCOL_EXT STF-1085    
    _Rep.AmountInTransactionCurrency,

    @AnalyticsDetails.query.axis: #FREE
    _Rep.TransactionCurrency,
    
//Begin of insertion - HCOL_EXT - STF-1085
    
//Association    
    _GLAccountInChartOfAccounts,  
    _ChartOfAccounts,
    _OffsettingChartOfAccounts,
    _OffsettingAccountType,
    _Nature
//End of insertion - HCOL_EXT - STF-1085   
  
}
