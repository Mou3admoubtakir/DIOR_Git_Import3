//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic Cube CDS View) ZFI_I_MARGING_CUBE
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1006
//*&  Dev.Ref.      : STF-746
//*&  Title         : Report Margin Controlling
//*&  Description   :
//*&
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 14.11.2025
//*&  Transport Request : DS1K907800 (wk)
//*&  CHARM         : 3000002089
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:   3000002089
// TR   :   DS1K908061 (wk)
//          DS1K908170 (cus)
// Jira:    STF-746
// Developer: HCOL_EXT
// Date:      19.12.2025
// Description:
//---------------------------------------------------------------------
// Revision History
// Charm:           3000002089
// TR:              DS1K908926
// Developer:       HCOL_EXT
// Date:            27.01.2026
// Description:     
// 1 - Add following fields to available list: Cost center, Profit center, 
//     G/L Account, Segment, Product, Product sold Group.
//----------------------------------------------------------------------
// Revision History
// Charm:           3000002478
// TR:              DS1K909289
// Developer:       HCOL_EXT
// Date:            05.03.2026
// Description:     
// 1 - Input parameter "Fiscal Period" is no longer mandatory
//   (removal of parameter "p_fiscalperiod")
// 2 - Add the following fields to the list of the available fields
//      * PartnerCompany                                
//      * AccountingDocumentType
//----------------------------------------------------------------------
// Revision History
// Charm:           3000002901
// TR:              DS2K919625
// Jira:            STF-991
// Developer:       HCOL_EXT
// Date:            10.06.2026
// Description:     
//Add Function Area groups to the association to handle the following
// groups: Net Sales, COGS, COST & Others FA 
//----------------------------------------------------------------------
//@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
//@AccessControl: { authorizationCheck: #CHECK,
//                  personalData.blocking: #REQUIRED,
//                  privilegedAssociations: [ '_CompanyCode' ] }
@Analytics.dataCategory: #CUBE

@EndUserText.label: 'FCC_R_1006: CDS View for Marging Report'
@Metadata: { ignorePropagatedAnnotations: true,
             allowExtensions: true }
@ObjectModel: { //representativeKey: 'LedgerGLLineItem',
                usageType: { sizeCategory: #XXL,
                dataClass:  #MIXED,
                serviceQuality: #D },
                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
                modelingPattern: #ANALYTICAL_CUBE }
@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
        viewType: #COMPOSITE } 
       
define view entity ZFI_I_MARGING_CUBE
  with parameters
    p_companycode  : bukrs,
    p_fiscalyear   : fis_gjahr,
//    p_fiscalperiod : poper,                                                               //-HCOL_EXT STF-887
    p_invert       : xfeld

  as select from ZFI_I_MARGING_DATA( p_companycode  : $parameters.p_companycode,
                                     p_fiscalyear   : $parameters.p_fiscalyear
//                                     p_fiscalperiod : $parameters.p_fiscalperiod          //-HCOL_EXT STF-887
                                    ) as _Journal

  association [0..1] to I_CompanyCode    as _CompanyCode    on $projection.CompanyCode = _CompanyCode.CompanyCode
//  association [0..1] to I_FiscalYear     as _FiscalYear     on $projection.FiscalYear = _FiscalYear.FiscalYear
  association [0..1] to I_FunctionalArea as _FunctionalArea on $projection.FunctionalArea = _FunctionalArea.FunctionalArea
  
  association [0..1] to ZFI_I_MARGIN_FA_GRP as _FAGroup on $projection.FunctionalArea = _FAGroup.FunctionalArea     //+HCOL_EXT STF-991
{
      @ObjectModel.foreignKey.association: '_CompanyCode'
  key _Journal.CompanyCode, //MANDATORY
//      @ObjectModel.foreignKey.association: '_FiscalYear'
  key _Journal.FiscalYear,  //MANDATORY
//      @ObjectModel.foreignKey.association: '_FiscalPeriodForVariant' 
      @Semantics.fiscal.period: true
  key _Journal.FiscalPeriod, 

      @ObjectModel.foreignKey.association: '_FunctionalArea' //TEST Hiearachy
      _Journal.FunctionalArea,
      
      _FAGroup.FunctionAreaGroup     as FunctionAreaGroup,       //+HCOL_EXT STF-991
      _FAGroup.FunctionAreaGroupSort as FunctionAreaGroupSort,    //+HCOL_EXT STF-991
      _Journal.SourceLedger,

      _Journal.AccountingDocument,
      _Journal.LedgerGLLineItem,
      _Journal.Ledger,

      _Journal.Plant,
//Begin of insertion - DS1K908926
      _Journal.CostCenter,
      _Journal.ProfitCenter,
      _Journal.GLAccount,
      _Journal.Segment,
      _Journal.SoldProduct,
      _Journal.SoldProductGroup,
//End of insertion - DS1K908926
      PartnerCompany,                    //+HCOL_EXT STF-887
      AccountingDocumentType,            //+HCOL_EXT STF-887
      
      _Journal.CompanyCodeCurrency,
     
      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case $parameters.p_invert when 'X' then _Journal.TotalAmtInCompanyCcyPrevYear*-1
                                         else _Journal.TotalAmtInCompanyCcyPrevYear end as TotalAmtInCompanyCcyPrevYear,

      cast(1 as abap.dec(23,2)) as TotalAmtInCompCcyPrevYear_K,                                                 //+HCOL_EXT - STF-887

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case $parameters.p_invert when 'X' then _Journal.Dtr_AmtInCompanyCcyPrevYear*-1
                                         else _Journal.Dtr_AmtInCompanyCcyPrevYear end  as Dtr_AmtInCompanyCcyPrevYear,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case $parameters.p_invert when 'X' then _Journal.TotalAmtInCompanyCcyCurrYear*-1
                                         else _Journal.TotalAmtInCompanyCcyCurrYear end as TotalAmtInCompanyCcyCurrYear,

      cast(1 as abap.dec(23,2)) as TotalAmtInCompCcyCurrYear_K,                                                 //+HCOL_EXT - STF-887

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      case $parameters.p_invert when 'X' then _Journal.Dtr_AmtInCompanyCcyCurrYear*-1
                                         else _Journal.Dtr_AmtInCompanyCcyCurrYear end  as Dtr_AmtInCompanyCcyCurrYear,

//      //TEST - Begin ------------------------------
      @DefaultAggregation: #SUM
      case $parameters.p_invert when 'X' then get_numeric_value(_Journal.TotalAmtInCompanyCcyPrevYear)*-1 
                                         else get_numeric_value(_Journal.TotalAmtInCompanyCcyPrevYear) end as TotalAmtInCompanyCcyPY_NoDim,

      @DefaultAggregation: #SUM
      case $parameters.p_invert when 'X' then get_numeric_value(_Journal.Dtr_AmtInCompanyCcyPrevYear )*-1
                                         else get_numeric_value(_Journal.Dtr_AmtInCompanyCcyPrevYear ) end  as Dtr_AmtInCompanyCcyPY_NoDim,

      @DefaultAggregation: #SUM
      case $parameters.p_invert when 'X' then get_numeric_value(_Journal.TotalAmtInCompanyCcyCurrYear )*-1
                                         else get_numeric_value(_Journal.TotalAmtInCompanyCcyCurrYear ) end as TotalAmtInCompanyCcyCY_NoDim,

      @DefaultAggregation: #SUM
      case $parameters.p_invert when 'X' then get_numeric_value(_Journal.Dtr_AmtInCompanyCcyCurrYear )*-1
                                         else get_numeric_value(_Journal.Dtr_AmtInCompanyCcyCurrYear ) end  as Dtr_AmtInCompanyCcyCY_NoDim,


//      cast(1 as abap.dec(23,2))                                                         as PercentNetSalesPrevYear,
//
//      cast(1 as abap.dec(23,2))                                                         as PercentNetSalesCurrYear,
//
//      cast(1 as abap.dec(23,2))                                                         as Variance,
//
//      cast(1 as abap.dec(23,2))                                                         as Variance_K,         //+HCOL_EXT - STF-887
//      
//      cast(1 as abap.dec(23,2))                                                         as PercentVariance,
//
//      cast(1 as abap.dec(23,2))                                                         as PercentDeltaNetSales,
      //TEST - End
      _CompanyCode,
//      _FiscalYear,
      _FunctionalArea,
      _FAGroup          //+HCOL_EXT STF-991

}

