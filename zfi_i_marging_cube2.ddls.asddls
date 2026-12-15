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
////@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
////@AccessControl: { authorizationCheck: #CHECK,
////                  personalData.blocking: #REQUIRED,
////                  privilegedAssociations: [ '_CompanyCode' ] }
////@Analytics.query: true
////@Analytics.dataCategory: #CUBE
//
//@EndUserText.label: 'FCC_R_1006: CDS View for Marging Report'
//@Metadata: { ignorePropagatedAnnotations: true,
//             allowExtensions: true }
//@ObjectModel: { //representativeKey: 'LedgerGLLineItem',
//                usageType: { sizeCategory: #XXL,
//                dataClass:  #MIXED,
//                serviceQuality: #D },
//                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
//                modelingPattern: #ANALYTICAL_CUBE
//                }
//@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
//        viewType: #COMPOSITE }
//define view entity ZFI_I_MARGING_CUBE2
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
//  //TEST Perf-------
//  as select from ZFI_I_MARGING_CUBE( p_companycode  : $parameters.p_companycode,
//                                     p_fiscalyear   : $parameters.p_fiscalyear,
//                                     p_invert       : $parameters.p_invert
//                                     ) as _Margin
//{
//
//  key CompanyCode,
//
//  key FiscalYear,
//
//  key FiscalPeriod,
//
//      FunctionalArea,
//
//      @EndUserText.label: 'Functional Area Group'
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
//
//      CompanyCodeCurrency,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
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
//      @Aggregation.default: #SUM
//      TotalAmtInCompanyCcyCurrYear,
//
//      //    TotalAmtInCompCcyCurrYear_K,
//
//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      @Aggregation.default: #SUM
//      Dtr_AmtInCompanyCcyCurrYear
//
//      //TEST ------------------------------------------------------
//      //      @EndUserText.label: ' % NET SALES LY'
//      ////     case when cast($projection.dtr_amtincompanyccyprevyear as abap.dec(23,2)) = cast(0  as abap.dec(23,2)) then cast(0  as abap.dec(23,2))
//      ////        else ( cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccyprevyear as abap.dec(23,2))) * 100 end as PercentNetSalesPrevYear,
//      //      @Aggregation.default: #FORMULA
//      //case when cast(abs($projection.dtr_amtincompanyccyprevyear) as abap.dec(23,2)) > 0  then cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccyprevyear as abap.dec(23,2)) *100
//      //    else cast(0  as abap.dec(23,2)) end                                                                                                                                                 as PercentNetSalesPrevYear,
//      //
//      //
//      //      @EndUserText.label: '% NET SALES TY'
//      ////      case when cast($projection.dtr_amtincompanyccycurryear as abap.dec(23,2)) = cast(0  as abap.dec(23,2)) then cast(0  as abap.dec(23,2))
//      ////        else ( cast($projection.totalamtincompanyccycurryear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccycurryear as abap.dec(23,2))) * 100 end as PercentNetSalesCurrYear,
//      //      @Aggregation.default: #FORMULA
//      //case when cast(abs($projection.dtr_amtincompanyccycurryear) as abap.dec(23,2)) > 0 then cast($projection.totalamtincompanyccycurryear as abap.dec(23,2)) / cast($projection.dtr_amtincompanyccycurryear as abap.dec(23,2)) *100
//      //else cast(0  as abap.dec(23,2)) end                                                                                                                                                     as PercentNetSalesCurrYear,
//      //
//      //
//      //      @EndUserText.label: 'Variance'
//      //      @Aggregation.default: #FORMULA
//      //      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      ////      cast($projection.totalamtincompanyccycurryear as abap.dec(23,2)) - cast($projection.totalamtincompanyccyprevyear as abap.dec(23,2))                                               as Variance,
//      //     ($projection.totalamtincompanyccycurryear - $projection.totalamtincompanyccyprevyear)                                               as Variance,
//      //
//      //      @EndUserText.label: '%VAR'
//      ////      case when cast(TotalAmtInCompanyCcyPrevYear as abap.dec(23,2)) = cast(0  as abap.dec(23,2)) then cast(0  as abap.dec(23,2))
//      ////      else ( cast($projection.Variance as abap.dec(23,2)) / cast(TotalAmtInCompanyCcyPrevYear as abap.dec(23,2)) )*100 end           as PercentVariance,
//      //      @Aggregation.default: #FORMULA
//      //case when cast(abs(TotalAmtInCompanyCcyPrevYear) as abap.dec(23,2)) > 0 then  cast($projection.Variance as abap.dec(23,2)) / cast(TotalAmtInCompanyCcyPrevYear as abap.dec(23,2)) *100
//      //else cast(0  as abap.dec(23,2)) end                                                                                                                                                     as PercentVariance,
//      //
//      //
//      //      @EndUserText.label: '% Diff CA'
//      //      @Aggregation.default: #FORMULA
//      //      $projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear                                                                                                         as PercentDeltaNetSales
//
//      //TEST - Begin
//      //      @DefaultAggregation: #SUM
//      //      sum(TotalAmtInCompanyCcyPY_NoDim) as TotalAmtInCompanyCcyPY_NoDim,
//      //      @DefaultAggregation: #SUM
//      //      sum(Dtr_AmtInCompanyCcyPY_NoDim)  as Dtr_AmtInCompanyCcyPY_NoDim,
//      //      @DefaultAggregation: #SUM
//      //      sum(TotalAmtInCompanyCcyCY_NoDim) as TotalAmtInCompanyCcyCY_NoDim,
//      //      @DefaultAggregation: #SUM
//      //      sum(Dtr_AmtInCompanyCcyCY_NoDim)  as Dtr_AmtInCompanyCcyCY_NoDim,
//      //TEST - End
//
//
//
//      //      @Aggregation.default: #FORMULA
//      //      case when abs($projection.dtr_amtincompanyccypy_nodim) > 0 then ( $projection.totalamtincompanyccypy_nodim / $projection.dtr_amtincompanyccypy_nodim ) *100
//      //          else cast(0  as abap.dec(23,2)) end                                               as PercentNetSalesPrevYear,
//      //
//      //      @Aggregation.default: #FORMULA
//      //      case when abs($projection.dtr_amtincompanyccycy_nodim) > 0 then ( $projection.totalamtincompanyccycy_nodim /  $projection.dtr_amtincompanyccycy_nodim ) *100
//      //      else cast(0  as abap.dec(23,2)) end                                                   as PercentNetSalesCurrYear,
//      //
//      //      @Aggregation.default: #FORMULA
//      //      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      //      ($projection.totalamtincompanyccycurryear - $projection.totalamtincompanyccyprevyear) as Variance,
//      //
//      //      @Aggregation.default: #FORMULA
//      //      case when abs($projection.totalamtincompanyccypy_nodim) > 0 then  (cast($projection.Variance as abap.dec(23,2)) / $projection.totalamtincompanyccypy_nodim) *100
//      //      else cast(0  as abap.dec(23,2)) end                                                   as PercentVariance,
//      //
//      //      @Aggregation.default: #FORMULA
//      //      $projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear             as PercentDeltaNetSales
//      //TEST ------------------------------------------------------
//}


//@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
//@AccessControl: { authorizationCheck: #CHECK,
//                  personalData.blocking: #REQUIRED,
//                  privilegedAssociations: [ '_CompanyCode' ] }
@Analytics.query: true
//@Analytics.dataCategory: #CUBE

@EndUserText.label: 'FCC_R_1006: CDS View for Marging Report'
@Metadata: { ignorePropagatedAnnotations: true,
             allowExtensions: true }
@ObjectModel: {
                usageType: { sizeCategory: #XXL,
                dataClass:  #MIXED,
                serviceQuality: #D },
                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
                modelingPattern: #ANALYTICAL_CUBE
                }
@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
        viewType: #COMPOSITE }

define view entity ZFI_I_MARGING_CUBE2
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
  //TEST Perf-------
  as select from ZFI_I_MARGING_CUBE( p_companycode  : $parameters.p_companycode,
                                     p_fiscalyear   : $parameters.p_fiscalyear,
                                     p_invert       : $parameters.p_invert
                                     ) as _Margin
{

  key CompanyCode,

  key FiscalYear,

  key FiscalPeriod,

      FunctionalArea,

      @EndUserText.label: 'Functional Area Group'
      FunctionAreaGroup,
      SourceLedger,
      AccountingDocument,
      LedgerGLLineItem,
      Ledger,

      Plant,
      CostCenter,
      ProfitCenter,

      GLAccount,
      Segment,
      SoldProduct,
      SoldProductGroup,
      PartnerCompany,
      AccountingDocumentType,


      CompanyCodeCurrency,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      TotalAmtInCompanyCcyPrevYear,

      //    TotalAmtInCompCcyPrevYear_K,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      Dtr_AmtInCompanyCcyPrevYear,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      TotalAmtInCompanyCcyCurrYear,

      //    TotalAmtInCompCcyCurrYear_K,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      @Aggregation.default: #SUM
      Dtr_AmtInCompanyCcyCurrYear,

      //TEST ------------------------------------------------------
      //=================== MESURES NoDim (pour les ratios) ===================
      //  Ces 4 champs doivent EXISTER dans ZFI_I_MARGING_CUBE (voir étape 1 message précédent)
      @DefaultAggregation: #SUM
      @Consumption.hidden: true
      TotalAmtInCompanyCcyPY_NoDim,

      @DefaultAggregation: #SUM
      @Consumption.hidden: true
      Dtr_AmtInCompanyCcyPY_NoDim,

      @DefaultAggregation: #SUM
      @Consumption.hidden: true
      TotalAmtInCompanyCcyCY_NoDim,

      @DefaultAggregation: #SUM
      @Consumption.hidden: true
      Dtr_AmtInCompanyCcyCY_NoDim,

      //=================== MESURES CALCULÉES (#FORMULA) ===================
      

      @EndUserText.label: '% Net Sales LY'
      @DefaultAggregation: #FORMULA
      @EndUserText.quickInfo: 'Percent of Net Sales - Last Year'
      case when abs( $projection.dtr_amtincompanyccypy_nodim ) > 0
           then  ( $projection.totalamtincompanyccypy_nodim / $projection.dtr_amtincompanyccypy_nodim ) * 100
           else cast( 0 as abap.dec(15,4) )
      end                                        as PercentNetSalesPrevYear,

      @EndUserText.label: '% Net Sales TY'
      @DefaultAggregation: #FORMULA
      @EndUserText.quickInfo: 'Percent of Net Sales - Current Year'      
      case when abs( $projection.dtr_amtincompanyccycy_nodim ) > 0
           then ($projection.totalamtincompanyccycy_nodim / $projection.dtr_amtincompanyccycy_nodim) * 100
           else cast( 0 as abap.dec(15,4) )
      end                                        as PercentNetSalesCurrYear,

      @EndUserText.label: 'Variance'
      @DefaultAggregation: #FORMULA
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      ( $projection.totalamtincompanyccycurryear - $projection.totalamtincompanyccyprevyear) as Variance,

      @EndUserText.label: '% Variance'
      @DefaultAggregation: #FORMULA
      case when abs( $projection.totalamtincompanyccypy_nodim ) > 0
           then (( $projection.totalamtincompanyccycy_nodim - $projection.totalamtincompanyccypy_nodim)
                  / $projection.totalamtincompanyccypy_nodim) * 100
           else cast( 0 as abap.dec(15,4) )
      end                                        as PercentVariance,

      @EndUserText.label: '% Diff CA'
      @DefaultAggregation: #FORMULA
      ($projection.PercentNetSalesCurrYear - $projection.PercentNetSalesPrevYear)      as PercentDeltaNetSales
      //TEST ------------------------------------------------------
}
