//----------------------------------------------------------------------
// Program Description: Margin Report - P&L        
// Developer:       HCOL_EXT
// Creation Date:   2025-11-13
// RICEFW/Ref:      FCC_R_1006
// Charm:           3000002089
// TR:              DS1K907800
//----------------------------------------------------------------------
// Revision History
// Charm: 
// TR:              
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
// Revision History
// Charm:           3000002089
// TR:              DS1K908926
// Developer:       HCOL_EXT
// Date:            27.01.2026
// Description:     
// 1 - Add following fields to available list: Cost center, Profit center, 
//     G/L Account, Segment, Product, Product sold Group.
// 2 - Adjutment of measure column position as following:
//     P&L LY, Net Sales % LY, P&L TY, NET SALES % LY, VAR (LY & TY) , % VAR, Diff CA
//----------------------------------------------------------------------
// Revision History
// Charm:           3000002478
// TR:              DS1K909289
// Developer:       HCOL_EXT
// Date:            05.03.2026
// Description:     
//----------------------------------------------------------------------
// Revision History
// Charm:           3000002901
// TR:              DS2K919625
// Jira:            STF-991
// Developer:       HCOL_EXT
// Date:            10.06.2026
// Description:     
// - Change Analytical Query CDS view from DDLS View (V1) 
// to DDLS Analytical Projection View (V3)-> Performance optimization
// - Add new custom field “Functional Area Group” to the CDS output list.
//----------------------------------------------------------------------
@AccessControl.authorizationCheck: #NOT_ALLOWED     //-HCOL_EXT - STF-991 v2
@EndUserText.label: 'Margin Report - P&L'
@Metadata.ignorePropagatedAnnotations: true      

//Settings
@VDM.viewType: #CONSUMPTION
//@Analytics.query: true                            //-HCOL_EXT - STF-991 v2
@ObjectModel.supportedCapabilities: [ #ANALYTICAL_QUERY ]
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY

//Performance settings
@Analytics.settings.maxProcessingEffort: #HIGH
@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.serviceQuality: #D
@ObjectModel.usageType.dataClass: #MIXED

//Begin of replacement - HCOL_EXT - STF-991 v2
//define view ZFI_C_MARGING_REP             
define transient view entity ZFI_C_MARGING_REP
  provider contract analytical_query
//End of replacement - HCOL_EXT - STF-991 v2  
  with parameters
    @EndUserText.label:'Company Code'
    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_COMPANYCODE',
                                                   element: 'CompanyCode' } }]
    @Consumption.hidden :false
    p_companycode  : bukrs,

    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_CALENDARDATE',
                                                   element: 'CalendarYear' } }]
    @Consumption.hidden :false
    @EndUserText.label:'Fiscal Year'
    p_fiscalyear   : fis_gjahr,

// Begin of deletion - HCOL_EXT STF-887 
//    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_FISCALPERIODVALUELIST',
//                                                   element: 'FiscalPeriod' } }]
//    @Consumption.hidden :false
//    @EndUserText.label:'Fiscal Period'
//    p_fiscalperiod : poper,
// End of deletion - HCOL_EXT STF-887 

    @Consumption.hidden :true
    @Consumption.defaultValue:'X'
    @EndUserText.label: 'Invert Signs'
    p_invert       : xfeld

//Begin of replacement - HCOL_EXT - STF-991 v2
  as projection on ZFI_I_MARGING_CUBE(
                 p_companycode  : $parameters.p_companycode,
                 p_fiscalyear   : $parameters.p_fiscalyear,
                 p_invert       : $parameters.p_invert
                 ) as _Margin                 
//End of replacement - HCOL_EXT - STF-991 v2                 
               
{

      @AnalyticsDetails.query. axis: #FREE
/*key*/_Margin.CompanyCode,

      @AnalyticsDetails.query. axis: #FREE
/*key*/_Margin.FiscalYear,
      @AnalyticsDetails.query. axis: #FREE
       @Consumption.valueHelpDefinition: [{ entity: { name:    'I_FISCALPERIODVALUELIST',              //-HCOL_EXT STF-887 
                                                      element: 'FiscalPeriod' } }]                     //-HCOL_EXT STF-887  
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: false, mandatory: false }     //+HCOL_EXT STF-887 
/*key*/_Margin.FiscalPeriod,

      ------------------------------------------------------------------------------------------------------
      -- ROWS
      ------------------------------------------------------------------------------------------------------
      @AnalyticsDetails.query.axis: #FREE               //+HCOL_EXT STF-991 (ROWS -> FREE)
      FunctionalArea,
      
      @AnalyticsDetails.query.axis: #ROWS               //+HCOL_EXT STF-991
      @EndUserText.label: 'Function Area Group'         //-HCOL_EXT STF-991  
      FunctionAreaGroup,                                //+HCOL_EXT STF-991 

      ------------------------------------------------------------------------------------------------------
      -- FREE
      ------------------------------------------------------------------------------------------------------

      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
      AccountingDocument,

      @AnalyticsDetails.query. axis: #FREE
      LedgerGLLineItem,
      @AnalyticsDetails.query. axis: #FREE
      Ledger,
      @AnalyticsDetails.query. axis: #FREE
      SourceLedger,
      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
      _Margin.Plant,
//Begin of insertion - DS1K908926
      @AnalyticsDetails.query. axis: #FREE
      _Margin.CostCenter,
      @AnalyticsDetails.query. axis: #FREE      
      _Margin.ProfitCenter,
      @AnalyticsDetails.query. axis: #FREE      
      _Margin.GLAccount,
      @AnalyticsDetails.query. axis: #FREE      
      _Margin.Segment,
      @AnalyticsDetails.query. axis: #FREE      
      _Margin.SoldProduct,
      @AnalyticsDetails.query. axis: #FREE      
      _Margin.SoldProductGroup,
//End of insertion - DS1K908926
      @AnalyticsDetails.query. axis: #FREE      //+HCOL_EXT STF-887  
      PartnerCompany,                           //+HCOL_EXT STF-887
      @AnalyticsDetails.query. axis: #FREE      //+HCOL_EXT STF-887        
      AccountingDocumentType,                   //+HCOL_EXT STF-887      
      ------------------------------------------------------------------------------------------------------
      -- COLUMNS
      ------------------------------------------------------------------------------------------------------

      @AnalyticsDetails.query.axis: #COLUMNS
      _Margin.CompanyCodeCurrency,

      //Previous Year (Numerator)     
      @Aggregation.default: #SUM
      @Consumption.hidden: true                                                                
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'                             
      _Margin.TotalAmtInCompanyCcyPrevYear,

//Begin of insertion - HCOL_EXT - STF-887
      //Previous Year AMOUNT in Kilo (Numerator / 1000)
      @AnalyticsDetails.query.axis: #COLUMNS
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false                                     
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'Amount in CC (LY)'                                
      @Aggregation.default: #FORMULA
     (cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2)) / 1000) as TotalAmtInCompCcyPrevYear_K,
//End of insertion - HCOL_EXT - STF-887

      //Previous Year (Denominator)
      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
      @Aggregation.default: #SUM    
      @Consumption.hidden: true    
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'    
      Dtr_AmtInCompanyCcyPrevYear,     

      //Previous Year (Ratio = Numerator / Denominator) 
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false
      @EndUserText.label: ' % NET SALES LY'
      @Aggregation.default: #FORMULA
     case when cast($projection.dtr_amtincompanyccyprevyear as abap.dec(23,2)) = cast(0  as abap.dec(23,2)) then cast(0  as abap.dec(23,2))
        else ( cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccyprevyear as abap.dec(23,2))) * 100 end as PercentNetSalesPrevYear,

      //Current Year (Numerator)                             
      @Aggregation.default: #SUM
      @Consumption.hidden: true                                                               
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'                                
      _Margin.TotalAmtInCompanyCcyCurrYear,

//Begin of insertion - HCOL_EXT - STF-887
      //Current Year  AMOUNT in Kilo (Numerator/1000)
      @AnalyticsDetails.query.axis: #COLUMNS 
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false                                     
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @EndUserText.label: 'Amount in CC (TY)'                                
      @Aggregation.default: #FORMULA
     (cast($projection.totalamtincompanyccycurryear as abap.dec(23,2)) / 1000) as TotalAmtInCompCcyCurrYear_K,
//End of insertion - HCOL_EXT - STF-887

      //Current Year (Denominator)
      @Aggregation.default: #SUM
      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
      @Consumption.hidden: true    
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Dtr_AmtInCompanyCcyCurrYear,

      //Current Year (Ratio = Numerator / Denominator)
      @AnalyticsDetails.query.axis: #COLUMNS   
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false
      @EndUserText.label: '% NET SALES TY'
      @Aggregation.default: #FORMULA
      case when cast($projection.dtr_amtincompanyccycurryear as abap.dec(23,2)) = cast(0  as abap.dec(23,2)) then cast(0  as abap.dec(23,2))
        else ( cast($projection.totalamtincompanyccycurryear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccycurryear as abap.dec(23,2))) * 100 end as PercentNetSalesCurrYear,

      //Variance   
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: true                                         
      @Aggregation.default: #FORMULA
      cast(($projection.totalamtincompanyccycurryear - $projection.totalamtincompanyccyprevyear) as abap.dec(23,2)) as Variance,
      
      //Variance in Kilo (Variance/1000)
      @AnalyticsDetails.query.axis: #COLUMNS 
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false                                     
      @EndUserText.label: 'VAR(LY & TY)(Thousands)'                                
      @Aggregation.default: #FORMULA
      cast(($projection.totalamtincompanyccycurryear - $projection.totalamtincompanyccyprevyear) as abap.dec(23,2)) / 1000 as Variance_K,

      //Variance (Percent)
      @AnalyticsDetails.query.axis: #COLUMNS
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false
      @EndUserText.label: '%VAR'
      @Aggregation.default: #FORMULA
     ( cast($projection.Variance as abap.dec(23,2)) / cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2)) )*100 as PercentVariance,

      //Difference (Percent)
      @AnalyticsDetails.query.axis: #COLUMNS
      @AnalyticsDetails.query.decimals: 2
      @Consumption.hidden: false
      @EndUserText.label: '% Diff CA'
      @Aggregation.default: #FORMULA
      $projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear as PercentDeltaNetSales
}


////Previous version------------------------------------------------------------------------
//@AbapCatalog.sqlViewName: 'ZFIMARGINGREP'
//@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Margin Report - P&L'
//@Metadata.ignorePropagatedAnnotations: true      
// 
////Settings
//@VDM.viewType: #CONSUMPTION
//@Analytics.query: true
//@ObjectModel.supportedCapabilities: [ #ANALYTICAL_QUERY ]
//@ObjectModel.modelingPattern: #ANALYTICAL_QUERY
////Performance settings
//@Analytics.settings.maxProcessingEffort: #HIGH
//@ObjectModel.usageType.sizeCategory: #XXL
//@ObjectModel.usageType.serviceQuality: #D
//@ObjectModel.usageType.dataClass: #MIXED
// 
////@OData.publish: true //TEST
//define view ZFI_C_MARGING_REP
//  with parameters
//    @EndUserText.label:'Company Code'
//    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_COMPANYCODE',
//                                                   element: 'CompanyCode' } }]
//    @Consumption.hidden :false
//    p_companycode  : bukrs,
// 
//    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_CALENDARDATE',
//                                                   element: 'CalendarYear' } }]
//    @Consumption.hidden :false
//    @EndUserText.label:'Fiscal Year'
//    p_fiscalyear   : fis_gjahr,
// 
//// Begin of deletion - HCOL_EXT STF-887 
////    @Consumption.valueHelpDefinition: [{ entity: { name: 'I_FISCALPERIODVALUELIST',
////                                                   element: 'FiscalPeriod' } }]
////    @Consumption.hidden :false
////    @EndUserText.label:'Fiscal Period'
////    p_fiscalperiod : poper,
//// End of deletion - HCOL_EXT STF-887 
// 
//    @Consumption.hidden :true
//    @Consumption.defaultValue:'X'
//    @EndUserText.label: 'Invert Signs'
//    p_invert       : xfeld
// 
//  as select from ZFI_I_MARGING_CUBE(
//                 p_companycode  : $parameters.p_companycode,
//                 p_fiscalyear   : $parameters.p_fiscalyear,
////                 p_fiscalperiod : $parameters.p_fiscalperiod,                                         //-HCOL_EXT STF-887 
//                 p_invert       : $parameters.p_invert
//                 ) as _Margin
//               
//{
// 
//      @AnalyticsDetails.query. axis: #FREE
//  key _Margin.CompanyCode,
// 
//      @AnalyticsDetails.query. axis: #FREE
//  key _Margin.FiscalYear,
//      @AnalyticsDetails.query. axis: #FREE
//       @Consumption.valueHelpDefinition: [{ entity: { name:    'I_FISCALPERIODVALUELIST',              //-HCOL_EXT STF-887 
//                                                      element: 'FiscalPeriod' } }]                     //-HCOL_EXT STF-887  
//      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: false, mandatory: false }     //+HCOL_EXT STF-887 
//  key _Margin.FiscalPeriod,
// 
//      ------------------------------------------------------------------------------------------------------
//      -- ROWS
//      ------------------------------------------------------------------------------------------------------
//      @AnalyticsDetails.query.axis: #ROWS
//      FunctionalArea,
// 
//      ------------------------------------------------------------------------------------------------------
//      -- FREE
//      ------------------------------------------------------------------------------------------------------
// 
//      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
//      AccountingDocument,
// 
//      @AnalyticsDetails.query. axis: #FREE
//      LedgerGLLineItem,
//      @AnalyticsDetails.query. axis: #FREE
//      Ledger,
//      @AnalyticsDetails.query. axis: #FREE
//      SourceLedger,
//      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: true, mandatory: false }
//      _Margin.Plant,
////Begin of insertion - DS1K908926
//      @AnalyticsDetails.query. axis: #FREE
//      _Margin.CostCenter,
//      @AnalyticsDetails.query. axis: #FREE      
//      _Margin.ProfitCenter,
//      @AnalyticsDetails.query. axis: #FREE      
//      _Margin.GLAccount,
//      @AnalyticsDetails.query. axis: #FREE      
//      _Margin.Segment,
//      @AnalyticsDetails.query. axis: #FREE      
//      _Margin.SoldProduct,
//      @AnalyticsDetails.query. axis: #FREE      
//      _Margin.SoldProductGroup,
////End of insertion - DS1K908926
//      @AnalyticsDetails.query. axis: #FREE      //+HCOL_EXT STF-887  
//      PartnerCompany,                           //+HCOL_EXT STF-887
//      @AnalyticsDetails.query. axis: #FREE      //+HCOL_EXT STF-887        
//      AccountingDocumentType,                   //+HCOL_EXT STF-887      
//      ------------------------------------------------------------------------------------------------------
//      -- COLUMNS
//      ------------------------------------------------------------------------------------------------------
// 
//      @AnalyticsDetails.query.axis: #COLUMNS
//      _Margin.CompanyCodeCurrency,
// 
//      //Previous Year (Numerator)
////      @AnalyticsDetails.query.axis: #COLUMNS               //-HCOL_EXT TEST       
//      @Aggregation.default: #SUM
//      @Consumption.hidden: true                              //-HCOL_EXT TEST                                   
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
////      @EndUserText.label: 'P&L LY'                         //-HCOL_EXT TEST                                
//      _Margin.TotalAmtInCompanyCcyPrevYear,
// 
////Begin of insertion - HCOL_EXT - STF-887
//      //Previous Year (Numerator)
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA                   
//      @AnalyticsDetails.query.formula: '($projection.TotalAmtInCompanyCcyPrevYear / 1000)'   
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false                                     
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @EndUserText.label: 'P&L LY (Thousands)'                                
//      cast(1 as abap.dec(23,2)) as TotalAmtInCompCcyPrevYear_K,
////End of insertion - HCOL_EXT - STF-887
// 
//      //Previous Year (Denominator)
////      @AnalyticsDetails.query.axis: #COLUMNS
//      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
//      @DefaultAggregation: #SUM      
//      @Consumption.hidden: true
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'    
//      @EndUserText.label: 'P&L LY (Denominator)'
//      Dtr_AmtInCompanyCcyPrevYear,     
// 
//      //Previous Year (Ratio)
//      @DefaultAggregation:  #FORMULA
//      @AnalyticsDetails.query.formula: 'NODIM(NDIV0( $projection.TotalAmtInCompanyCcyPrevYear / $projection.Dtr_AmtInCompanyCcyPrevYear ) * 100)'   
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false
//      @EndUserText.label: ' % NET SALES LY'
//      cast(1 as abap.dec(23,2)) as PercentNetSalesPrevYear,
// 
//      //Current Year (Numerator)
////      @AnalyticsDetails.query.axis: #COLUMNS               //-HCOL_EXT TEST                                
//      @Aggregation.default: #SUM
//      @Consumption.hidden: true                              //-HCOL_EXT TEST                                  
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'   
////      @EndUserText.label: 'P&L TY'                         //-HCOL_EXT TEST                                 
//      _Margin.TotalAmtInCompanyCcyCurrYear,
// 
////Begin of insertion - HCOL_EXT - STF-887
//      //Previous Year (Numerator)
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA                   
//      @AnalyticsDetails.query.formula: '($projection.TotalAmtInCompanyCcyCurrYear / 1000)'   
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false                                     
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @EndUserText.label: 'P&L TY (Thousands)'                                
//      cast(1 as abap.dec(23,2)) as TotalAmtInCompCcyCurrYear_K,
////End of insertion - HCOL_EXT - STF-887
// 
//      //Current Year (Denominator)
////      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation: #SUM
//      @AnalyticsDetails.query.ignoreFurtherFilter.forElement: [ 'FunctionalArea' ]
//      @Consumption.hidden: true
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @EndUserText.label: 'P&L TY (Denominator)'
//      Dtr_AmtInCompanyCcyCurrYear,
// 
//      //Current Year (Ratio)
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA   
//      @AnalyticsDetails.query.formula: 'NODIM(NDIV0( $projection.TotalAmtInCompanyCcyCurrYear / $projection.Dtr_AmtInCompanyCcyCurrYear) * 100)'    
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false
//      @EndUserText.label: '% NET SALES TY'
//      cast(1 as abap.dec(23,2)) as PercentNetSalesCurrYear,
// 
////      @AnalyticsDetails.query.axis: #COLUMNS                     //-HCOL_EXT TEST 
//      @DefaultAggregation:  #FORMULA
//      @AnalyticsDetails.query.formula: 'TotalAmtInCompanyCcyCurrYear - TotalAmtInCompanyCcyPrevYear'
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: true                                    //+HCOL_EXT TEST     
////      @EndUserText.label: 'VAR(LY & TY)'                         //-HCOL_EXT TEST 
//      cast(1 as abap.dec(23,2)) as Variance,
// 
////Begin of insertion - HCOL_EXT - STF-887
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA                   
//      @AnalyticsDetails.query.formula: '(TotalAmtInCompanyCcyCurrYear - TotalAmtInCompanyCcyPrevYear) / 1000'   
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false                                     
//      @EndUserText.label: 'VAR(LY & TY)(Thousands)'                                
//      cast(1 as abap.dec(23,2)) as Variance_K,
////End of insertion - HCOL_EXT - STF-887
// 
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA
//       @AnalyticsDetails.query.formula: 'NODIM( NDIV0( $projection.Variance / TotalAmtInCompanyCcyPrevYear )*100 )'
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false
//      @EndUserText.label: '%VAR'
//      cast(1 as abap.dec(23,2)) as PercentVariance,
// 
//      @AnalyticsDetails.query.axis: #COLUMNS
//      @DefaultAggregation:  #FORMULA
//      @AnalyticsDetails.query.formula: '$projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear'
//      @AnalyticsDetails.query.decimals: 2
//      @Consumption.hidden: false
//      @EndUserText.label: '% Diff CA'
//      cast(1 as abap.dec(23,2)) as PercentDeltaNetSales
// 
//}
