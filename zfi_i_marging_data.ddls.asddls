//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic Cube CDS View) ZFI_I_MARGING_DATA
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1006
//*&  Dev.Ref.      : STF-746
//*&  Title         : Margin Report - P&L
//*&  Description   :
//*&  CDS View to merge data from 2 different sources:
//*&  - CDS View "ZFI_I_JnlEntryItmCube" where Fiscal year = value from parameter
//*&  - CDS View "ZFI_I_JnlEntryItmCube" where Fiscal year = value from parameter - 1 year
//*&
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 20.11.2025
//*&  Transport Request : DS1K907800 (wk)
//*&  CHARM         : 3000002089
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:
// TR:
// Jira:
// Developer:
// Date:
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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1006: Marging Report(level2)'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_MARGING_DATA
  with parameters
    p_companycode  : bukrs,
    p_fiscalyear   : fis_gjahr
//    p_fiscalperiod : fins_fiscalperiod                                                          //-HCOL_EXT STF-887

  //P&L Data (Current Year)
  as select from ZFI_I_JNLENTRYITMCUBE(  p_companycode  : $parameters.p_companycode,
                                         p_fiscalyear   : $parameters.p_fiscalyear,
//                                         p_fiscalperiod : $parameters.p_fiscalperiod,           //-HCOL_EXT STF-887
                                         p_fyear_ref    : 'Y'   //Current Fiscal Year
                                      )  as _Journal                   

{
  key CompanyCode,  //MANDATORY
  key FiscalYear,   //MANDATORY
  key FiscalPeriod, //MANDATORY
      SourceLedger,
      AccountingDocument,
      LedgerGLLineItem,
      Ledger,
      Plant,
      FunctionalArea,
      FiscalYearRef, //Fiscal Year Reference: Y=current fiscal year, Y-1=previous fiscal year
//Begin of insertion - DS1K908926
      _Journal.CostCenter,
      _Journal.ProfitCenter,
      _Journal.GLAccount,
      _Journal.Segment,
      _Journal.SoldProduct,
      _Journal.SoldProductGroup,
//End of insertion - DS1K908926
      PartnerCompany,                    //HCOL_EXT STF-887
      AccountingDocumentType,            //HCOL_EXT STF-887
      
      CompanyCodeCurrency,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      cast(0 as abap.curr(23,2))                           as TotalAmtInCompanyCcyPrevYear,

      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      cast(0 as abap.curr(23,2))                           as Dtr_AmtInCompanyCcyPrevYear,


      @DefaultAggregation: #SUM
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      cast(AmountInCompanyCodeCurrency as abap.curr(23,2)) as TotalAmtInCompanyCcyCurrYear,


      @DefaultAggregation: #SUM                                                                       
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      cast(0 as abap.curr(23,2))                           as Dtr_AmtInCompanyCcyCurrYear
      
}

//P&L Data (Previous Year)
union all select from ZFI_I_JNLENTRYITMCUBE(  p_companycode  : $parameters.p_companycode,
                                              p_fiscalyear   : $parameters.p_fiscalyear,
//                                              p_fiscalperiod : $parameters.p_fiscalperiod,           //-HCOL_EXT STF-887
                                              p_fyear_ref    : 'Y-1'   //Previous Fiscal Year
                                           )    
{
  key CompanyCode,  //MANDATORY
  key FiscalYear,   //MANDATORY
  key FiscalPeriod, //MANDATORY
      SourceLedger,
      AccountingDocument,
      LedgerGLLineItem,
      Ledger,
      Plant,
      FunctionalArea,
      FiscalYearRef, //Fiscal Year Reference: Y=current fiscal year, Y-1=previous fiscal year
//Begin of insertion - DS1K908926
      CostCenter,
      ProfitCenter,
      GLAccount,
      Segment,
      SoldProduct,
      SoldProductGroup,
//End of insertion - DS1K908926
      PartnerCompany,                    //HCOL_EXT STF-887
      AccountingDocumentType,            //HCOL_EXT STF-887
      
      CompanyCodeCurrency,

      cast(AmountInCompanyCodeCurrency as abap.curr(23,2)) as TotalAmtInCompanyCcyPrevYear,

      cast(0 as abap.curr(23,2))                           as Dtr_AmtInCompanyCcyPrevYear,

      cast(0 as abap.curr(23,2))                           as TotalAmtInCompanyCcyCurrYear,

      cast(0 as abap.curr(23,2))                           as Dtr_AmtInCompanyCcyCurrYear
      
}
union all select from ZFI_TF_JNLENTRYITMCUBE(clnt:  $session.client,
                                              IMP_RBUKRS: $parameters.p_companycode,
                                              IMP_GJAHR: $parameters.p_fiscalyear
//                                              IMP_POPER: $parameters.p_fiscalperiod           //-HCOL_EXT STF-887
                                              ) as _Journal
{
  key CompanyCode,  //MANDATORY
  key FiscalYear,   //MANDATORY
  key FiscalPeriod, //MANDATORY
      SourceLedger,
      AccountingDocument,
      LedgerGLLineItem,
      Ledger,
      Plant,
      FunctionalArea,
      FiscalYearRef, //Fiscal Year Reference: Y=current fiscal year, Y-1=previous fiscal year
//Begin of insertion - DS1K908926
      _Journal.CostCenter,
      _Journal.ProfitCenter,
      _Journal.GLAccount,
      _Journal.Segment,
      _Journal.SoldProduct,
      _Journal.SoldProductGroup,
//End of insertion - DS1K908926
      PartnerCompany,                    //HCOL_EXT STF-887
      AccountingDocumentType,            //HCOL_EXT STF-887
      
      CompanyCodeCurrency,

      cast(0  as abap.curr(23,2))                          as TotalAmtInCompanyCcyPrevYear,

      cast(Dtr_AmtInCompanyCcyPrevYear as abap.curr(23,2)) as Dtr_AmtInCompanyCcyPrevYear,

      cast(0 as abap.curr(23,2))                           as TotalAmtInCompanyCcyCurrYear,

      cast(Dtr_AmtInCompanyCcyCurrYear as abap.curr(23,2)) as Dtr_AmtInCompanyCcyCurrYear
      

}

