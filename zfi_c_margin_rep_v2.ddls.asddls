//----------------------------------------------------------------------
// Program Description: Margin Report - P&L V2
// Developer:       HCOL_EXT
// Creation Date:   2026-07-15
// RICEFW/Ref:      FCC_R_1006
// JIra:            STF-991/1029
// Charm:           3000002949:
// TR:              DS2K919963
// Description:     Consumption CDS View for Margin Report V2, a fiori
// app based on an Analytical List Page template
//----------------------------------------------------------------------
// Revision History
// Charm:
// TR:
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZFIMARGINREP2'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1006 CDS View for Margin Report v2'
@Metadata.ignorePropagatedAnnotations: true
//IMPORTANT
@Analytics.query: true
@OData.publish: true
// service Odata: ZFI_C_MARGIN_REP_V2_CDS

@ObjectModel.usageType:{
    serviceQuality: #D,
    sizeCategory: #XXL,
    dataClass: #MIXED
}


//Chart Type, dimensions(X-Asis) & measures(Y-Axis) settings
@UI.chart: [{
    qualifier: 'MarginByFunctionArea',
   
    chartType: #COMBINATION_DUAL,   
    dimensions:  [ 'FunctionAreaGroupSort' ] ,
    measures:  [ 'TotalAmtInCompanyCcyCurrYear', 'TotalAmtInCompanyCcyPrevYear','Variance',
                 'PercentNetSalesPrevYear', 'PercentNetSalesCurrYear',
                 'PercentVariance', 'PercentDeltaNetSales'],
    title: 'By Functional Area Group',
    dimensionAttributes:[
    {dimension: 'FunctionAreaGroupSort'     ,role: #CATEGORY}
    ],

    measureAttributes:[
    {measure: 'TotalAmtInCompanyCcyCurrYear', role: #AXIS_1},       
    {measure: 'TotalAmtInCompanyCcyPrevYear', role: #AXIS_1},
    {measure: 'Variance'                    , role: #AXIS_1},

    {measure: 'PercentNetSalesCurrYear'     , role: #AXIS_2},
    {measure: 'PercentNetSalesPrevYear'     , role: #AXIS_2},
    {measure: 'PercentVariance'             , role: #AXIS_2},
    {measure: 'PercentDeltaNetSales'        , role: #AXIS_2} 
    ]
 }]
 
//Chart: X-Asis "SortOrder" settings
@UI.presentationVariant: [{ qualifier: 'MarginByFunctionArea',
                            sortOrder: [{ by: 'FunctionAreaGroupSort', direction: #ASC }],
                            visualizations: [{ type: #AS_CHART, qualifier: 'MarginByFunctionArea'}]
                         }                         
                         ]
                         

//End of insertion - HCOL_EXT - STF-1029 ----------------------------
define view ZFI_C_MARGIN_REP_V2
  with parameters
    @Consumption.hidden :false
    @Consumption.valueHelpDefinition: [{ entity: { name: 'C_CompanyCodeValueHelp',
                                                   element: 'CompanyCode' } }]
    @EndUserText.label:'Company Code'
    p_companycode : bukrs,

    @Consumption.hidden :false
    @EndUserText.label:'Fiscal Year'
    p_fiscalyear  : fis_gjahr,

    @Consumption.hidden :true
    @Consumption.defaultValue:'X'
    @EndUserText.label: 'Invert Signs'
    p_invert      : xfeld                     

  as select from ZFI_I_MARGING_CUBE( p_companycode  : $parameters.p_companycode,
                                       p_fiscalyear   : $parameters.p_fiscalyear,
                                       p_invert       : $parameters.p_invert
                                       ) as _Margin
                                                                         
{
      @UI.lineItem: [ { position: 10 }, {cssDefault.width: '4rem'} ]
  key CompanyCode,
      @UI.lineItem: [ { position: 20 }, {cssDefault.width: '4rem'} ]
  key FiscalYear,
      @UI.hidden: true  
      @UI.lineItem: [ { position: 30 }, {cssDefault.width: '4rem'} ]
  key FiscalPeriod,
      @UI.hidden: true  
      @UI.lineItem: [ { position: 40 }, {cssDefault.width: '4rem'} ]
      FunctionalArea,

      @Semantics.text: true
      @EndUserText.label: 'Functional Area Group'
      FunctionAreaGroup,

      @UI.selectionField: [{position: 30}]
      @UI.lineItem: [ { position: 50 }, {cssDefault.width: '6rem'} ]
//      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false}
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_C_FUNCAREAGRP_VH2', element: 'FunctionAreaGroupSort'}, 
                                            additionalBinding: [{element: 'FunctionAreaGroup'}]} ]
//      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_C_FUNCAREAGRP_VH', element: 'FunctionAreaGroupSort'}}]                                                          
      @UI.textArrangement: #TEXT_ONLY
//      @ObjectModel.text.element: ['FunctionAreaGroup']
//      @Search.defaultSearchElement: true
//      @Search.fuzzinessThreshold: 0.8
      @EndUserText.label: 'Functional Area Group'
      FunctionAreaGroupSort,

      SourceLedger,
      AccountingDocument,
      LedgerGLLineItem,
      Ledger,
      @UI.hidden: true      
      @UI.lineItem: [ { position: 60 }, {cssDefault.width: '2rem'} ]
      Plant,
      CostCenter,
      ProfitCenter,
      @UI.selectionField: [{position: 40}]
      @UI.lineItem: [ { position: 70 }, {cssDefault.width: '6rem'} ]
      GLAccount,
      Segment,
      SoldProduct,
      SoldProductGroup,
      PartnerCompany,
      AccountingDocumentType,


      CompanyCodeCurrency,

      //Previous Year (Numerator)
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @UI.lineItem: [ { position: 80 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default: #SUM
      @AnalyticsDetails.query.decimals: 2
      @EndUserText.label: 'Amount in CC(LY)'
      TotalAmtInCompanyCcyPrevYear,

      //Previous Year (Numerator)
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @UI.lineItem: [ { position: 80 }, {cssDefault.width: '5rem'} ]
//      @Aggregation.default:  #FORMULA
//      @AnalyticsDetails.query.formula: '($projection.TotalAmtInCompanyCcyPrevYear / 1000)'
      @AnalyticsDetails.query.decimals: 2
      @AnalyticsDetails.query.scaling: 3 // Scales numbers by 10^3 (divides by 1,000)
      @EndUserText.label: 'Amount in CC(LY)(Thousands)'
//      cast(0 as abap.dec(23,2))                as TotalAmtInCompCcyPrevYear_K,
      $projection.totalamtincompanyccyprevyear as TotalAmtInCompCcyPrevYear_K,

      //Previous Year (Denominator)
      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'Amount in CC(LY)(Denominator)'
      Dtr_AmtInCompanyCcyPrevYear,

      //Previous Year (Ratio)
      @UI.lineItem: [ { position: 90 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: 'NODIM(NDIV0( $projection.TotalAmtInCompanyCcyPrevYear / $projection.Dtr_AmtInCompanyCcyPrevYear ) * 100)'
      @AnalyticsDetails.query.decimals: 2
      @EndUserText.label: ' % NET SALES LY'
      cast(0 as abap.dec(23,2))                as PercentNetSalesPrevYear,

      //---------------------------------------------------------------------------------------
      
      //Current Year (Numerator)      
      @UI.lineItem: [ { position: 100 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @AnalyticsDetails.query.decimals: 2
      @EndUserText.label: 'Amount in CC(TY)'
      TotalAmtInCompanyCcyCurrYear,

      //Current Year (Numerator)
      //      @UI.lineItem: [ { position: 100 }, {cssDefault.width: '5rem'} ]
      //      @Aggregation.default:  #FORMULA
      //      @AnalyticsDetails.query.formula: '$projection.TotalAmtInCompanyCcyCurrYear / 1000'
      @AnalyticsDetails.query.decimals: 2
      @AnalyticsDetails.query.scaling: 3 // Scales numbers by 10^3 (divides by 1,000)
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'Amount in CC(TY)(Thousands)'
      //      cast(0 as abap.dec(23,2)) as TotalAmtInCompCcyCurrYear_K,
      $projection.totalamtincompanyccycurryear as TotalAmtInCompCcyCurrYear_K,

      //Current Year (Denominator)
      @Aggregation.default: #SUM
      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'Amount in CC(TY)(Denominator)'
      Dtr_AmtInCompanyCcyCurrYear,

      //Current Year (Ratio)
      @UI.lineItem: [ { position: 110 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: 'NODIM(NDIV0( $projection.TotalAmtInCompanyCcyCurrYear / $projection.Dtr_AmtInCompanyCcyCurrYear) * 100)'
      @AnalyticsDetails.query.decimals: 2
      @AnalyticsDetails.query.scaling: 3 // Scales numbers by 10^3 (divides by 1,000)
      @EndUserText.label: '% NET SALES TY'
      cast(0 as abap.dec(23,2))                as PercentNetSalesCurrYear,

      //Variance
      @UI.lineItem: [ { position: 120 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: '$projection.TotalAmtInCompanyCcyCurrYear - $projection.TotalAmtInCompanyCcyPrevYear'
      //      @AnalyticsDetails.query.decimals: 2
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'VAR(LY & TY)'
      cast(0 as abap.dec(23,2))                as Variance,

      //Variance (Kilo)
      @UI.hidden: true
      @UI.lineItem: [ { position: 120 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: '($projection.TotalAmtInCompanyCcyCurrYear - $projection.TotalAmtInCompanyCcyPrevYear)'
      @AnalyticsDetails.query.decimals: 2
      @AnalyticsDetails.query.scaling: 3 // Scales numbers by 10^3 (divides by 1,000)
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'VAR(LY & TY)(Thousands)'
      cast(0 as abap.dec(23,2))                as Variance_K,

      //Variance in percentage (%)
      @UI.lineItem: [ { position: 130 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: 'NODIM( NDIV0( $projection.Variance / $projection.TotalAmtInCompanyCcyPrevYear ) )'
      @AnalyticsDetails.query.decimals: 2
      @EndUserText.label: '%VAR'
      cast(0 as abap.dec(23,2))                as PercentVariance,

      //Delta CA (%)
      @UI.lineItem: [ { position: 140 }, {cssDefault.width: '5rem'} ]
      @Aggregation.default:  #FORMULA
      @AnalyticsDetails.query.formula: 'NODIM($projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear)'
      @AnalyticsDetails.query.decimals: 2
      @EndUserText.label: '% Diff CA'
      cast(0 as abap.dec(23,2))                as PercentDeltaNetSales
        
}


//TEST ---------------------------------------------------------------
//@AbapCatalog.sqlViewName: 'ZFIMARGINREP2'
//@AbapCatalog.compiler.compareFilter: true
////@AbapCatalog.preserveKey: true
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'FCC_R_1006 CDS View for Margin Report v2'
//@Metadata.ignorePropagatedAnnotations: true
//@Analytics.query: true
//
//@ObjectModel.usageType:{
//    serviceQuality: #D,
//    sizeCategory: #XXL,
//    dataClass: #MIXED
//}
//
//@UI.chart: [{
//    chartType: #COLUMN_DUAL ,
//    dimensions:  [ 'FunctionAreaGroup' ] ,
//    measures:  [ 'TotalAmtInCompanyCcyPrevYear','TotalAmtInCompanyCcyCurrYear','Variance',
//                 'PercentNetSalesPrevYear', 'PercentNetSalesCurrYear',
//                 'PercentVariance', 'PercentDeltaNetSales'],
//    title: 'By Functional Area Group',
//    dimensionAttributes:[{
//        dimension: 'FunctionAreaGroup',
//        role: #CATEGORY
//    }],
//    measureAttributes:[{
//        measure: 'TotalAmtInCompanyCcyCurrYear',
//        role: #AXIS_1
//    }
//    ,
//    {
//        measure: 'TotalAmtInCompanyCcyPrevYear',
//        role: #AXIS_1
//    }
//    ,
//    {
//        measure: 'Variance',
//        role: #AXIS_1
//    }
//    ,
//    {
//        measure: 'PercentNetSalesCurrYear',
//        role: #AXIS_2
//    }
//    ,
//    {
//        measure: 'PercentNetSalesPrevYear',
//        role: #AXIS_2
//    },
//    {
//        measure: 'PercentVariance',
//        role: #AXIS_2
//    }
//    ,
//    {
//        measure: 'PercentDeltaNetSales',
//        role: #AXIS_2
//    }
//
//    ]
// }]
////End of insertion - HCOL_EXT - STF-1029 ----------------------------
//define view ZFI_C_MARGIN_REP_V2
//  with parameters
//    @Consumption.hidden :false
//    @Consumption.valueHelpDefinition: [{ entity: { name: 'C_CompanyCodeValueHelp',
//                                                   element: 'CompanyCode' } }]
//    @EndUserText.label:'Company Code'
//    p_companycode : bukrs,
//
//    @Consumption.hidden :false
//    @EndUserText.label:'Fiscal Year'
//    p_fiscalyear  : fis_gjahr,
//
//    @Consumption.hidden :true
//    @Consumption.defaultValue:'X'
//    @EndUserText.label: 'Invert Signs'
//    p_invert      : xfeld
//
//as select from ZFI_I_MARGING_CUBE( p_companycode  : $parameters.p_companycode,
//                                     p_fiscalyear   : $parameters.p_fiscalyear,
//                                     p_invert       : $parameters.p_invert
//                                     ) as _Margin
//{
//     @UI.lineItem: [ { position: 10 }, {cssDefault.width: '4rem'} ]
//  key CompanyCode,
//      @UI.lineItem: [ { position: 20 }, {cssDefault.width: '4rem'} ]
//  key FiscalYear,
//      @UI.lineItem: [ { position: 30 }, {cssDefault.width: '4rem'} ]
//  key FiscalPeriod,
//      @UI.lineItem: [ { position: 40 }, {cssDefault.width: '4rem'} ]
//      FunctionalArea,
//      @UI.selectionField: [{position: 30}]
//      @UI.lineItem: [ { position: 50 }, {cssDefault.width: '6rem'} ]
//      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
//      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_C_FUNCAREAGRP_VH', element: 'FunctionAreaGroup'}} ]
//      @EndUserText.label: 'Functional Area Group'
//      FunctionAreaGroup,
//      SourceLedger,
//      AccountingDocument,
//      LedgerGLLineItem,
//      Ledger,
//      @UI.lineItem: [ { position: 60 }, {cssDefault.width: '2rem'} ]
//      Plant,
//      CostCenter,
//      ProfitCenter,
//      @UI.selectionField: [{position: 40}]
//      @UI.lineItem: [ { position: 70 }, {cssDefault.width: '6rem'} ]
//      GLAccount,
//      Segment,
//      SoldProduct,
//      SoldProductGroup,
//      PartnerCompany,
//      AccountingDocumentType,
//
//
//      CompanyCodeCurrency,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @UI.lineItem: [ { position: 80 }, {cssDefault.width: '5rem'} ]
//      @Aggregation.default: #SUM
//      TotalAmtInCompanyCcyPrevYear,
//
//      //    TotalAmtInCompCcyPrevYear_K,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @Aggregation.default: #SUM
//      Dtr_AmtInCompanyCcyPrevYear,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @UI.lineItem: [ { position: 90 }, {cssDefault.width: '5rem'} ]
//      @Aggregation.default: #SUM
//      TotalAmtInCompanyCcyCurrYear,
//
//      //    TotalAmtInCompCcyCurrYear_K,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @Aggregation.default: #SUM
//      Dtr_AmtInCompanyCcyCurrYear,
//
//
//      //TEST ------------------------------------------------------
//      //=================== MESURES NoDim (pour les ratios) ===================
//      //  Ces 4 champs doivent EXISTER dans ZFI_I_MARGING_CUBE (voir étape 1 message précédent)
//      @DefaultAggregation: #SUM
//      @Consumption.hidden: true
//      TotalAmtInCompanyCcyPY_NoDim,
//
//      @DefaultAggregation: #SUM
//      @Consumption.hidden: true
//      Dtr_AmtInCompanyCcyPY_NoDim,
//
//      @DefaultAggregation: #SUM
//      @Consumption.hidden: true
//      TotalAmtInCompanyCcyCY_NoDim,
//
//      @DefaultAggregation: #SUM
//      @Consumption.hidden: true
//      Dtr_AmtInCompanyCcyCY_NoDim,
//
//      //=================== MESURES CALCULÉES (#FORMULA) ===================
//      @EndUserText.label: '% Net Sales LY'
//      @DefaultAggregation: #AVG
//      @EndUserText.quickInfo: 'Percent of Net Sales - Last Year'
//      @UI.lineItem: [ { position: 100 }, {cssDefault.width: '5rem'} ]
//      case when $projection.dtr_amtincompanyccypy_nodim <> 0
//           then  ( sum(TotalAmtInCompanyCcyPY_NoDim) / sum(Dtr_AmtInCompanyCcyPY_NoDim) ) * 100
//           else 0
//      end                                        as PercentNetSalesPrevYear,
////      (sum(TotalAmtInCompanyCcyPY_NoDim) / sum(Dtr_AmtInCompanyCcyPY_NoDim) ) * 100             as PercentNetSalesPrevYear,
//
//      @EndUserText.label: '% Net Sales TY'
//      @DefaultAggregation: #AVG
//      @EndUserText.quickInfo: 'Percent of Net Sales - Current Year'
//      @UI.lineItem: [ { position: 110 }, {cssDefault.width: '5rem'} ]
//      case when  sum(Dtr_AmtInCompanyCcyCY_NoDim) <> 0
//           then ( sum(TotalAmtInCompanyCcyCY_NoDim) /  sum(Dtr_AmtInCompanyCcyCY_NoDim)) * 100
//           else 0
//      end                                        as PercentNetSalesCurrYear,
////      ( sum(TotalAmtInCompanyCcyCY_NoDim) /  sum(Dtr_AmtInCompanyCcyCY_NoDim)) * 100            as PercentNetSalesCurrYear,
//
//      @EndUserText.label: 'Variance'
//      @DefaultAggregation: #AVG
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @UI.lineItem: [ { position: 120 }, {cssDefault.width: '5rem'} ]
//      sum(TotalAmtInCompanyCcyCurrYear) - sum(TotalAmtInCompanyCcyPrevYear)                     as Variance,
//
//      @EndUserText.label: '% Variance'
//      @DefaultAggregation: #AVG
//      case when  sum(TotalAmtInCompanyCcyPY_NoDim) <> 0
//           then ((  sum(TotalAmtInCompanyCcyCY_NoDim - TotalAmtInCompanyCcyPY_NoDim))
//                  /  sum(TotalAmtInCompanyCcyPY_NoDim) ) * 100
//           else 0
//      end                                        as PercentVariance
////      ( (sum(TotalAmtInCompanyCcyCY_NoDim) - sum(TotalAmtInCompanyCcyPY_NoDim))
////        /  sum(TotalAmtInCompanyCcyPY_NoDim) ) * 100                                            as PercentVariance,
//
////      @EndUserText.label: '% Diff CA'
////      @DefaultAggregation: #AVG
////      @UI.lineItem: [ { position: 130 }, {cssDefault.width: '5rem'} ]
////       ( sum(TotalAmtInCompanyCcyCY_NoDim) /  sum(Dtr_AmtInCompanyCcyCY_NoDim)) * 100
////      - ( sum(TotalAmtInCompanyCcyPY_NoDim) / sum(Dtr_AmtInCompanyCcyPY_NoDim) ) * 100         as PercentDeltaNetSales
//
//
//}group by
//CompanyCode,
//FiscalYear,
//FiscalPeriod,
//
//      FunctionalArea,
//
//      FunctionAreaGroup,
//      SourceLedger,
//      AccountingDocument,
//      LedgerGLLineItem,
//      Ledger,
//
//      Plant,
//      CostCenter,
//      ProfitCenter,
//
//      GLAccount,
//      Segment,
//      SoldProduct,
//      SoldProductGroup,
//      PartnerCompany,
//      AccountingDocumentType,
//
//      CompanyCodeCurrency,
//      zero,
//      TotalAmtInCompanyCcyPrevYear,
//
//      Dtr_AmtInCompanyCcyPrevYear,
//
//      TotalAmtInCompanyCcyCurrYear,
//
//      Dtr_AmtInCompanyCcyCurrYear,
//
//      TotalAmtInCompanyCcyPY_NoDim,
//
//      Dtr_AmtInCompanyCcyPY_NoDim,
//
//      TotalAmtInCompanyCcyCY_NoDim,
//
//      Dtr_AmtInCompanyCcyCY_NoDim
