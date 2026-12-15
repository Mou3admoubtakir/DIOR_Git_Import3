//*&---------------------------------------------------------------------
//*&  Object Name:   ZFI_I_MATERIALLEDGERCUBE_LIT (Intermediate CDS View)
//*&---------------------------------------------------------------------
//*&  Project       : Financial Cost Controlling                                    
//*&  Dev.Ref.      : STF-607                           
//*&  Title         : Article Inventory Values - Line Items
//*&  Description   : Copy of std Cds View I_MATERIALLEDGERCUBE_LIT with 
//    the additional custom features:
//    - Replacement of Std CDS view by his copy "ZFI_E_JOURNALENTRYITEM"
//    - 4 new following fields:     
//         - StorageLocation
//         - ProductStandardId
//         - ProductOldId
//         - LastSeason
//*&              
//*&  Author        : HCOL_EXT / Harry COLMAR                            
//*&  Creation Date : 26/06/2025                                         
//*&  Transport Request : DS1K906783 (wk)                                
//*&---------------------------------------------------------------------
//*& Revision History                                                    
//*&---------------------------------------------------------------------
//*&    Date   | Transport  |  Author  | Updates Descriptions            
//*& ----------|------------|----------|---------------------------------
//*& JJ.MM.YYYY|            |          |                                 
//*&---------------------------------------------------------------------
//*& 26/06/2025| DS1K906783 | HCOL_EXT |  Intial version                 
//*&---------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_MLCUBELIT'
@AbapCatalog.compiler.compareFilter: true
@ClientHandling.algorithm: #SESSION_VARIABLE
@VDM.viewType: #COMPOSITE
@Analytics: { 
  dataCategory: #CUBE 
}
@AccessControl.authorizationCheck: #CHECK
@ObjectModel: { 
  modelingPattern: #ANALYTICAL_CUBE,
  supportedCapabilities: [
    #ANALYTICAL_PROVIDER,
    #SQL_DATA_SOURCE,
    #CDS_MODELING_DATA_SOURCE ], 
  usageType: { 
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
  }
}
@Metadata: {
  allowExtensions: true,
  ignorePropagatedAnnotations: true
}
@Search.searchable: true
@EndUserText.label: 'Line Item for Material Ledger - Cube'


define view ZFI_I_MATERIALLEDGERCUBE_LIT
  as select from P_Materialledger_Cube_Lit
-- Std CDS viewis replaced by Custom CDS view below
  association [1..1] to ZFI_E_JOURNALENTRYITEM       as _Extension          on  $projection.SourceLedger       = _Extension.SourceLedger
                                                                            and $projection.CompanyCode        = _Extension.CompanyCode
                                                                            and $projection.FiscalYear         = _Extension.FiscalYear
                                                                            and $projection.AccountingDocument = _Extension.AccountingDocument
                                                                            and $projection.LedgerGLLineItem   = _Extension.LedgerGLLineItem
  association [0..1] to I_MaterialGroup          as _MaterialGroup          on  $projection.MaterialGroup = _MaterialGroup.MaterialGroup

{
      //      @ObjectModel.foreignKey.association: '_SourceLedger'
  key SourceLedger,
      @ObjectModel.foreignKey.association: '_CompanyCode'
  key CompanyCode,
      @ObjectModel.foreignKey.association: '_Ledger'
  key Ledger,
      @ObjectModel.foreignKey.association: '_GLAccountInChartOfAccounts'
  key GLAccount,
      @Semantics.fiscal.year: true
  key FiscalYear,
  key AccountingDocument,
  key LedgerGLLineItem,
      @ObjectModel.foreignKey.association: '_Material'
      @Search.defaultSearchElement: true
  key Material,

      @ObjectModel.foreignKey.association: '_ChartOfAccounts'
      ChartOfAccounts,
      AccountingDocumentType,
      ValuationArea,
      InventoryValuationType,
      @Semantics.fiscal.period: true
      FiscalPeriod,
      LedgerFiscalYear,
      PostingDate,
      MatlDocLatestPostgDate,
      ReferenceDocument,
      @ObjectModel.foreignKey.association: '_BusinessTransactionType'
      @ObjectModel.text.element: 'BusinessTransactionTypeName'
      BusinessTransactionType,
      @Semantics.text:true
      _BusinessTransactionType._Text[1:Language = $session.system_language].BusinessTransactionTypeName,
      DocumentDate,
      @ObjectModel.foreignKey.association: '_ProfitCenter'
      ProfitCenter,
      @ObjectModel.foreignKey.association: '_CostCenter'
      CostCenter,
      @ObjectModel.foreignKey.association: '_Segment'
      Segment,
      AccountingDocCreatedByUser,
      LastChangeDateTime,
      FiscalYearPeriod,
      ReferenceDocumentType,
      PurchasingDocument,
      ProductionOrder,
      TransactionTypeDetermination,
      @ObjectModel.foreignKey.association: '_MaterialGroup'
      @ObjectModel.text.element: 'MaterialGroupName'
      @Search.ranking: #HIGH
      MaterialGroup,
      @Semantics.text: true
      _MaterialGroup._Text[1:Language = $session.system_language].MaterialGroupName,
      MaterialValuationClass,
      InventoryValuationCategory,
      @ObjectModel.foreignKey.association: '_ControllingArea'
      ControllingArea,
      @ObjectModel.foreignKey.association: '_Plant'
      Plant,
      MaterialLedgerProcessType,
      MaterialLedgerCategory,

  -- Begin of insertion
//    STF-607  Additional fields
      _Extension.StorageLocation,  
//      _Extension.lgort_sid,         --Storage Location
//      _Extension.lgort_cid,         --Storage Location
      _Extension.ProductStandardId,
      _Extension.ProductOldId,
      _Extension.LastSeason,
  -- End of insertion 
      //----------------------------------------
      //KEY FIGURES
      //----------------------------------------
      @Semantics.currencyCode:true
      CompanyCodeCurrency,
      //  AdditionalCurrencyHName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'CompanyCodeCurrency'} }
      AmountInCompanyCodeCurrency,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'CompanyCodeCurrency'} }
      SlsPriceAmountInCoCodeCrcy,


      @Semantics.currencyCode:true
      GroupCurrency,
      //  AdditionalCurrencyKName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'GroupCurrency'} }
      AmountInGroupCurrency,

      @Semantics.currencyCode:true
      FreeDefinedCurrency1,
      //  AdditionalCurrencyOName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency1'} }
      AmountInFreeDefinedCurrency1,

      @Semantics.currencyCode:true
      FreeDefinedCurrency2,
      //  AdditionalCurrencyVName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency2'} }
      AmountInFreeDefinedCurrency2,

      @Semantics.currencyCode:true
      FreeDefinedCurrency3,
      //  AdditionalCurrencyBName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency3'} }
      AmountInFreeDefinedCurrency3,

      @Semantics.currencyCode:true
      FreeDefinedCurrency4,
      //  AdditionalCurrencyCName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency4'} }
      AmountInFreeDefinedCurrency4,

      @Semantics.currencyCode:true
      FreeDefinedCurrency5,
      //  AdditionalCurrencyDName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency5'} }
      AmountInFreeDefinedCurrency5,

      @Semantics.currencyCode:true
      FreeDefinedCurrency6,
      //  AdditionalCurrencyEName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency6'} }
      AmountInFreeDefinedCurrency6,

      @Semantics.currencyCode:true
      FreeDefinedCurrency7,
      //  AdditionalCurrencyFName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency7'} }
      AmountInFreeDefinedCurrency7,

      @Semantics.currencyCode:true
      FreeDefinedCurrency8,
      //  AdditionalCurrencyGName,
      @DefaultAggregation: #SUM
      @Semantics: { amount : {currencyCode: 'FreeDefinedCurrency8'} }
      AmountInFreeDefinedCurrency8,

      @Semantics.unitOfMeasure:true
      BaseUnit,
      @DefaultAggregation: #SUM
      @Semantics: { quantity : {unitOfMeasure: 'BaseUnit'} }
      InventoryQty,

      //----------------------------------------
      //Associations
      //----------------------------------------
      _GLAccountInChartOfAccounts,
      _ChartOfAccounts,
      _Segment,
      _Material,
      _CompanyCode,
      _Ledger,
      _ProfitCenter,
      _CostCenter,
      _CompanyCodeCurrency,
      _CostSourceUnit,
      _ControllingArea,
      _BusinessTransactionType,
      _Plant,
      _MaterialGroup

}
