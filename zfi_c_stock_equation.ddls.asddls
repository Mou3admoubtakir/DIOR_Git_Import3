/////////////////////////////////////////////////////////////////////////
//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-10-02
// RICEFW/Ref:      R_096 Report for Stock Equation
// Charm:           3000000680
// TR:              DS2K906638
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000874
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 10/28/2024
// Description: Add Signs to amounts and quantities
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000992
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 11/29/2024
// Description: DPO-11124 - Add movement types, replace Transaction with global
//              currency.
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000001017
// TR: DS2K908742
// Developer: AEUS_EXT
// Date: 12/10/2024
// Description: DPO-11297:R_096 Additional Column for Amount and Quantity reconciliation
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000001045
// TR: DS2K908854
// Developer: AEUS_EXT
// Date: 12/13/2024
// Description: DPO-11297 - Add Currency and UOM to Reconciliation Columns: Amount and Quantity
//----------------------------------------------------------------------
// Charm: 3000001664
// TR: DS1K906852
// Developer: HCOL_EXT
// Date: 08/07/2025
// Description: STF-608 - Add "last season"(MARA-ZZ1_LSEASON_PRD) field 
//              to CDS output list
//----------------------------------------------------------------------

@AbapCatalog.sqlViewName: 'ZFISTKEQUATION'
@AbapCatalog.buffering.status: #NOT_ALLOWED
@AccessControl.authorizationCheck: #PRIVILEGED_ONLY

@VDM.viewType: #CONSUMPTION

@Analytics.settings.maxProcessingEffort: #HIGH
@Analytics.query: true
@ClientHandling.algorithm: #SESSION_VARIABLE
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.supportedCapabilities: [ #ANALYTICAL_QUERY ]
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED
@EndUserText.label: 'Stock Equation'
define view ZFI_C_STOCK_EQUATION
  with parameters

    @Semantics.businessDate.at: true
    @EndUserText.label: 'Start Date'
    @AnalyticsDetails.query.variableSequence: 11
    p_startdate : vdm_v_key_date,

    @AnalyticsDetails.query.variableSequence: 12
    @EndUserText.label: 'End Date'
    p_enddate   : budat

  as select from ZFI_I_STOCK_EQUATION_CUBE( p_start: $parameters.p_startdate,
                                            p_end: $parameters.p_enddate )
{
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: false, mandatory: true }
      @Consumption.derivation: { lookupEntity: 'I_Ledger',
      resultElement: 'Ledger',
      binding:
      [ { targetElement : 'IsLeadingLedger' ,
          type : #CONSTANT,
          value : 'X'
        }
      ]
      }
      @AnalyticsDetails.query.variableSequence: 10
  key Ledger,

      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.axis: #FREE
      @AnalyticsDetails.query.totals: #SHOW
  key Plant,

      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.display: #KEY_TEXT
      @AnalyticsDetails.query.axis: #FREE
      @AnalyticsDetails.query.totals: #SHOW
  key Material,

      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: true }
      @AnalyticsDetails.query.display: #KEY_TEXT
      @AnalyticsDetails.query.axis: #FREE
      @AnalyticsDetails.query.totals: #SHOW
  key CompanyCode,

      //      CompanyCodeCurrency,
      @AnalyticsDetails.query.axis: #FREE
      @AnalyticsDetails.query.totals: #SHOW
  key GLAccount,

      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
      @AnalyticsDetails.query.axis: #FREE
      @AnalyticsDetails.query.totals: #SHOW
  key ProfitCenter,

      @EndUserText.label: 'Supplier'
  key Supplier,

      @EndUserText.label: 'Generic Article'
      GenericArticle,

      @EndUserText.label: 'Material Color'
      MaterialColor,

      @EndUserText.label: 'Material Size'
      Size1,

      @EndUserText.label: 'Season'
      Season,

      @EndUserText.label: 'GTIN'
      Barcode,

      @EndUserText.label: 'Fashion Grade'
      FashionGrade,

      @EndUserText.label: 'Merchandise Category'
      MerchCategory,

      @EndUserText.label: 'External Merchandise Category'
      ExtMerchCateg,

      @EndUserText.label: 'Old Article Number'
      OldArticleNumber,

      @EndUserText.label: 'Last Season'                 //+HCOL_EXT STF-608
      LastSeason,                                       //+HCOL_EXT STF-608

      @EndUserText.label: 'Color Description'
      ColorDescription,

      @EndUserText.label: 'Supplier Name'
      SupplierName,

      @EndUserText.label: 'Supplier Country'
      SupplierCountry,

      // Units and Currencies
      // Start of AEUS_EXT 3000000992
      //@AnalyticsDetails.query.totals: #SHOW
      //      @EndUserText.label: 'Transaction Currency'
      //      TransactionCurrency                         as TransactionCurrency,

      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Global Currency'
      GlobalCurrency                              as GlobalCurrency,
      // End of AEUS_EXT 3000000992

      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Company Code Currency'
      CompanyCodeCurrency                         as CompanyCodeCurrency,
      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Base UOM'
      BaseUOM                                     as BaseUOM,
      @Consumption.hidden: true
      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Material Base Unit'
      MaterialBaseUnit                            as MaterialBaseUnit,
      @Consumption.hidden: true
      @AnalyticsDetails.query.totals: #SHOW
      @EndUserText.label: 'Material Currency'
      MaterialCurrency,


      //MEASURES
      //Start of AEUS_EXT 3000000874
      //Put Amount first before Quantity
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Open Bal. in Company Code Currency'
      @Consumption.hidden: false
      OpenBalInCoCodeCurr,
      //Start of AEUS_EXT 3000000992
      //      @Aggregation.default: #SUM
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @AnalyticsDetails.query.axis: #COLUMNS
      //      @EndUserText.label: 'Open Bal. in Trans Currency'
      //      @Consumption.hidden: false
      //      OpenBalInTransCurr,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Open Bal. in Global Currency'
      @Consumption.hidden: false
      OpenBalInGlobalCurr,
      //End of AEUS_EXT 3000000992
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Opening Quantity'
      @Consumption.hidden: false
      OpenQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Receipt in transit - Amount'
      ReceiptInTransitAmt,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Receipt in transit - Quantity'
      ReceiptInTransitQty,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode:  'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Receipt - Amount'
      ReceiptAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Receipt - Quantity'
      ReceiptQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Reverse/Supplier Return - Amount'
      ReverseAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Reverse/Supplier Return - Quantity'
      ReverseQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Sales - Amount'
      SalesAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Sales - Quantity'
      SalesQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Customer Return - Amount'
      CustRetAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Customer Return - Quantity'
      CustRetQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Transfer In - Amount'
      TransferInAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Transfer In - Quantity'
      TransferInQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Transfer Out - Amount'
      TransferOutAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Transfer Out - Quantity'
      TransferOutQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Net Exceptional In/Out - Amount'
      NetexioAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Net Exceptional In/Out - Quantity'
      NetexioQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Inv. Discrepancy In/Out - Amount'
      IndisioAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Inv. Discrepancy In/Out - Quantity'
      IndisioQuantity,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Destruction - Amount'
      DestructAmount,

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Destruction - Quantity'
      DestructQuantity,

      @DefaultAggregation: #FORMULA
      @AnalyticsDetails.query.formula : 'ReceiptInTransitAmt + ReceiptAmount + ReverseAmount + SalesAmount + CustRetAmount + TransferInAmount + TransferOutAmount + NetexioAmount + IndisioAmount + DestructAmount'
      @AnalyticsDetails.query.axis: #COLUMNS
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @EndUserText.label: 'EOP Calculated - Amount'
      cast( ReceiptInTransitAmt +
            ReceiptAmount +
            ReverseAmount +
            SalesAmount +
            CustRetAmount +
            TransferInAmount +
            TransferOutAmount +
            NetexioAmount +
            IndisioAmount +
            DestructAmount as abap.curr(23,2) )   as EOPCalculatedAmt,

      @DefaultAggregation: #FORMULA
      @AnalyticsDetails.query.formula : 'ReceiptInTransitQty + ReceiptQuantity + ReverseQuantity + SalesQuantity + CustRetQuantity + TransferInQuantity + TransferOutQuantity + NetexioQuantity + IndisioQuantity + DestructQuantity'
      @AnalyticsDetails.query.axis: #COLUMNS
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @EndUserText.label: 'EOP Calculated - Quantity'
      cast( ReceiptInTransitQty +
            ReceiptQuantity +
            ReverseQuantity +
            SalesQuantity +
            CustRetQuantity +
            TransferInQuantity +
            TransferOutQuantity +
            NetexioQuantity +
            IndisioQuantity +
            DestructQuantity as abap.quan(23,3) ) as EOPCalculatedQty,

      // Start of AEUS_EXT 3000001017
      @DefaultAggregation: #FORMULA
      @AnalyticsDetails.query.formula: '( CloseBalInCoCodeCurr - OpenBalInCoCodeCurr ) - ( ReceiptInTransitAmt + ReceiptAmount + ReverseAmount + SalesAmount + CustRetAmount + TransferInAmount + TransferOutAmount + NetexioAmount + IndisioAmount + DestructAmount )'
      @AnalyticsDetails.query.axis: #COLUMNS
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      @EndUserText.label: 'Amount Reconciliation'
      cast( 1 as abap.curr(23,2) )                as AmountRecon,

      @DefaultAggregation: #FORMULA
      @AnalyticsDetails.query.formula: '( CloseQuantity -  OpenQuantity ) - ( ReceiptInTransitQty +
            ReceiptQuantity +
            ReverseQuantity +
            SalesQuantity +
            CustRetQuantity +
            TransferInQuantity +
            TransferOutQuantity +
            NetexioQuantity +
            IndisioQuantity +
            DestructQuantity ) '
      @AnalyticsDetails.query.axis: #COLUMNS
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      @EndUserText.label: 'Quantity Reconciliation'
      //cast( CloseQuantity - OpenQuantity - EOPCalculatedQty as abap.quan(23,3) ) as QuantityRecon,
      cast( 1 as abap.quan(23,3) )                as QuantityRecon,
      // End of AEUS_EXT 3000001017

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Closing Bal. in Company Code Currency'
      @Consumption.hidden: false
      CloseBalInCoCodeCurr,
      // Start of AEUS_EXT 3000000992
      //      @DefaultAggregation: #SUM
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      @AnalyticsDetails.query.axis: #COLUMNS
      //      @EndUserText.label: 'Closing Bal. in Trans Currency'
      //      @Consumption.hidden: false
      //      CloseBalInTransCurr,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'GlobalCurrency'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Closing Bal. in Global Currency'
      @Consumption.hidden: false
      CloseBalInGlobalCurr,
      // End of AEUS_EXT 3000000992
      //End of AEUS_EXT 3000000874

      @DefaultAggregation: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUOM'
      @AnalyticsDetails.query.axis: #COLUMNS
      @EndUserText.label: 'Closing Quantity'
      @Consumption.hidden: false
      CloseQuantity
}
