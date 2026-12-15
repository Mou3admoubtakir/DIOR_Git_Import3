//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic Cube CDS View) ZFI_I_JNLENTRYITMCUBE
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1006
//*&  Dev.Ref.      : STF-746
//*&  Title         : Margin Report - P&L
//*&  Description   :
//*&  Fetch P&L data from CDS View 'I_JournalEntryItemCube' depending on
//*&  the 2 following options:
//*&  - Current fiscal year(p_fyear_ref=Y) and from 1st to input fiscal
//*&    period(p_fiscalperiod)
//*&  - Previous fiscal year(p_fyear_ref=Y-1) (all the fiscal periods)
//*&
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 20.11.2025
//*&  Transport Request : DS1K907800 (wk)
//*&  CHARM         : 3000002089
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:   3000002089
// TR:      DS1K908024
// Jira:    STF-746
// Developer:   HCOL_EXT
// Date:        03.12.2025
// Description: Perf.Optimization
//*&---------------------------------------------------------------------*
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
@EndUserText.label: 'FCC_R_1006 Marging report(level3)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_JNLENTRYITMCUBE
  with parameters
    p_companycode  : bukrs,
    p_fiscalyear   : fis_gjahr,
//    p_fiscalperiod : poper,       //-HCOL_EXT STF-887        
    p_fyear_ref    : abap.char( 3 ) //Fiscal year reference: 'Y'=current fiscal year, 'Y-1'=previous fiscal year

  as select from I_JournalEntryItemCube as _Journal

  association [0..1] to I_FunctionalArea as _FunctionalArea on $projection.FunctionalArea = _FunctionalArea.FunctionalArea //TEST Hierarchy

{

  key   _Journal.SourceLedger,
        @ObjectModel.foreignKey.association: '_CompanyCode'
  key   _Journal.CompanyCode, //MANDATORY
        @ObjectModel.foreignKey.association: '_FiscalYear'
  key   _Journal.FiscalYear,  //MANDATORY
//        @ObjectModel.foreignKey.association: '_FiscalPeriodForVariant'
//        @Semantics.fiscal.period: true
  key   _Journal.FiscalPeriod, 

  key   _Journal.AccountingDocument,
  key   _Journal.LedgerGLLineItem,
  key   _Journal.Ledger,

        _Journal.Plant,

        @ObjectModel.foreignKey.association: '_FunctionalArea' //TEST Hirarchy
        _Journal.FunctionalArea,

//Begin of insertion - DS1K908926
        _Journal.CostCenter,
        _Journal.ProfitCenter,
        _Journal.GLAccount,
        _Journal.Segment,
        _Journal.SoldProduct,
        _Journal.SoldProductGroup,
//End of insertion - DS1K908926
        _Journal.PartnerCompany,                    //+HCOL_EXT STF-887
        _Journal.AccountingDocumentType,            //+HCOL_EXT STF-887
        
        _Journal.CompanyCodeCurrency,

        $parameters.p_fyear_ref as FiscalYearRef,

        @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
        @DefaultAggregation: #SUM
        _Journal.AmountInCompanyCodeCurrency,

        _CompanyCode,
        _FiscalYear,
        _FunctionalArea 

}
where
        _Journal.SourceLedger   =  '0L'
  and   _Journal.CompanyCode    = $parameters.p_companycode
  and(
        $parameters.p_fyear_ref =  'Y'   //Current Fiscal Year(from 1 to selected fiscal period)
    and _Journal.FiscalYear     = $parameters.p_fiscalyear
//    and _Journal.FiscalPeriod   <= $parameters.p_fiscalperiod     //-HCOL_EXT STF-887

    or  $parameters.p_fyear_ref =  'Y-1' //Previous Fiscal Year (all fiscal periods)
    and _Journal.FiscalYear     = left(dats_add_months(cast( concat(concat($parameters.p_fiscalyear,substring(_Journal.FiscalPeriod,2,2)),'01') as abap.dats), -12, 'NULL'),4)

  )  
  and   _Journal.Ledger         =  '0L'
  and   _Journal.FunctionalArea <> ' '
