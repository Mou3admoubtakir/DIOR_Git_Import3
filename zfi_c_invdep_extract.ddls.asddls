@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Inventory Depreciation Extract Report'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #CONSUMPTION

define root view entity ZFI_C_INVDEP_EXTRACT
  with parameters
    // Parameter 1: Mandatory Key Date (Defaults to System Date)
    @EndUserText.label: 'Key Date'
    @Environment.systemField: #SYSTEM_DATE
    P_KeyDate     : datum,

    // Parameter 2: Mandatory Company Code (Defaults to U117)
    @EndUserText.label: 'Company Code'
    //@Consumption.defaultValue: 'U117'
    @Consumption.valueHelpDefinition: [{
        entity: { name: 'I_CompanyCodeStdVH', element: 'CompanyCode' }
      }]
    P_CompanyCode : bukrs

  as select from ZFI_I_INVDEP_COMP( P_KeyDate:     $parameters.P_KeyDate,
                                    P_CompanyCode: $parameters.P_CompanyCode )

{
      // =====================================================================
      // 1. Company Code
      // =====================================================================
      @UI.lineItem: [{ position: 5 }]
      @EndUserText.label: 'Company Code'
  key CompanyCode,

      // =====================================================================
      // 2. Site / Plant (Filter: Mandatory, Multi-select ITWA, ITWB)
      // =====================================================================
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 40 }]
      @EndUserText.label: 'Site / Plant'
      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_PlantStdVH', element: 'Plant' } }]
      @Consumption.filter.mandatory: true
      @Consumption.filter.selectionType: #RANGE
      @Consumption.filter.multipleSelections: true
     // @Consumption.filter: {
       //    selectionType: #RANGE,
         //  multipleSelections: true }
  key Plant,

      // =====================================================================
      // 3. Storage Location (Filter: Optional, Multi-select)
      // =====================================================================
      @UI.selectionField: [{ position: 30 }]
      @UI.lineItem: [{ position: 60 }]
      @EndUserText.label: 'Storage Location'
      @Consumption.valueHelpDefinition: [{ entity: { name: 'I_StorageLocationStdVH', element: 'StorageLocation' } }]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
  key StorageLocation,

      // =====================================================================
      // 4. Article Number / Material (Filter: Optional, Wildcard search)
      // =====================================================================
      @UI.selectionField: [{ position: 40 }]
      @UI.lineItem: [{ position: 10 }]
      @EndUserText.label: 'Article Number'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Consumption.valueHelpDefinition: [{
       entity: { name: 'I_ProductStdVH', element: 'Product' } }]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
  key Material,

      // =====================================================================
      // 5. Batch Number (Filter: Optional, Multi-select)
      // =====================================================================
      @UI.selectionField: [{ position: 50 }]
      @UI.lineItem: [{ position: 70 }]
      @EndUserText.label: 'Batch Number'
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'I_BatchStdVH', element: 'Batch' },
        additionalBinding: [
          { localElement: 'Material', element: 'Material' },
          { localElement: 'Plant',    element: 'Plant' }
        ]
      }]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
  key Batch,

      // =====================================================================
      // Stock Types & Subcontractor (Pos 6 - 8)
      // =====================================================================
      // @UI.lineItem: [{ position: 62 }]
      //@EndUserText.label: 'Stock Type'
      //key InventoryStockType,


      //@UI.lineItem: [{ position: 64 }]
      //@EndUserText.label: 'Special Stock Indicator'
      //key InventorySpecialStockType,

      // Filter: Optional, Multi-select
      @UI.selectionField: [{ position: 60 }]
      @UI.lineItem: [{ position: 80 }]
      @EndUserText.label: 'Batch Segment'
      //  @Consumption.valueHelpDefinition: [{
       // entity: { name: 'I_SegmentationStructureValueVH', element: 'SegmentValue' }
      //}]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
  key BatchSegment,

      // =====================================================================
      // Master Data Descriptions & Categories (Pos 2 - 5)
      // =====================================================================
      @UI.lineItem: [{ position: 20 }]
      @EndUserText.label: 'Article Description'
      @Search.defaultSearchElement: true
      MaterialDescription,

      @UI.lineItem: [{ position: 30 }]
      @EndUserText.label: 'Article Type'
      MaterialType,

      @UI.lineItem: [{ position: 45 }]
      @EndUserText.label: 'Plant Description'
      PlantDescription,

      @UI.lineItem: [{ position: 55 }]
      @EndUserText.label: 'Merchandise Category'
      MerchandiseCategory,


      // @UI.lineItem: [{ position: 66 }]
      //@EndUserText.label: 'Subcontractor'
      //Supplier,

      // =====================================================================
      // Valuation Class (Filter: Optional, Multi-select) (Pos 11)
      // =====================================================================
      @UI.selectionField: [{ position: 70 }]
      @UI.lineItem: [{ position: 110 }]
      @EndUserText.label: 'Valuation Class'
      //@Consumption.valueHelpDefinition: [{
       // entity: { name: 'I_ValuationClass', element: 'ValuationClass' }
      // }]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
      ValuationClass,

      // =====================================================================
      // Last Season Used (Filter: Optional, Multi-select) (Pos 12)
      // =====================================================================
      @UI.selectionField: [{ position: 80 }]
      @UI.lineItem: [{ position: 120 }]
      @EndUserText.label: 'Last Season Used'
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true }
      LastSeasonUsed,

      // =====================================================================
      // Consumption Date (Pos 14)
      // =====================================================================
      @UI.lineItem: [{ position: 140 }]
      @EndUserText.label: 'Last Consumption Date'
      LastConsumptionDate,

      // =====================================================================
      // Stocked Quantity (Pos 15) & Base UoM (Pos 16)
      // =====================================================================
      @UI.lineItem: [{ position: 150 }]
      @EndUserText.label: 'Stocked Quantity'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      StockedQuantity,

      //@Semantics.unitOfMeasure: true
      BaseUnit,

      // =====================================================================
      // Purchasing History (Pos 17 - 18)
      // =====================================================================
      @UI.lineItem: [{ position: 170 }]
      @EndUserText.label: 'Last Purchase Date'
      LastPurchaseDate,

      @UI.lineItem: [{ position: 180 }]
      @EndUserText.label: 'Last GR Quantity'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      LastGRQuantity,

      // =====================================================================
      // Requirements & 6M Consumption (Pos 19 - 20)
      // =====================================================================
      @UI.lineItem: [{ position: 190 }]
      @EndUserText.label: 'Requirement'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      RequirementQuantity,

      @UI.lineItem: [{ position: 200 }]
      @EndUserText.label: 'Consumption Last 6 Months'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      ConsumptionLast6M,

      // =====================================================================
      // Balance (Reliquat) (Pos 21) = Stocked Quantity - Requirement
      // =====================================================================
      @UI.lineItem: [{ position: 210 }]
      @EndUserText.label: 'Balance (Reliquat)'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      BalanceQuantity,

      // =====================================================================
      // Standard Price (Pos 22) & Currency
      // =====================================================================
      @UI.lineItem: [{ position: 220 }]
      @EndUserText.label: 'Standard Price'
      @Semantics.amount.currencyCode: 'Currency'
      StandardPrice,

      // @Semantics.currencyCode: true
      Currency,

      // =====================================================================
      // Extraction Run Metadata (Pos 29 - 30)
      // =====================================================================
      @UI.lineItem: [{ position: 290 }]
      @EndUserText.label: 'Key Date'
      KeyDate,

      @UI.lineItem: [{ position: 300 }]
      @EndUserText.label: 'Run ID'
      RunID
}
