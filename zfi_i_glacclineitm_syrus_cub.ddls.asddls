//*&---------------------------------------------------------------------
//*&  Object Name:   (Extension CDS View) ZFI_I_GLACCLINEITM_SYRUS_CUB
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
//*&             DS2K922366            |  STF-1085 miscelanous changes:
//*&                                   | - Change the title
//*&                                   | - Add new fields to the output list
//*&                                   | - Fix sematic issues of each fields (ID & description)
//*&                                   | - Fix cardinality issue of Syrus Depart/Nature data fetching
//*&---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Analytics: { dataCategory: #CUBE }
@EndUserText.label: 'FCC_R_1029 CDS JAnalyzer +Syrus Nat&Dept'
@Metadata: { ignorePropagatedAnnotations: false,            
             allowExtensions: true }
@ObjectModel: { usageType: { sizeCategory: #XXL,
                dataClass:  #MIXED,
                serviceQuality: #D },
                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
                modelingPattern: #ANALYTICAL_CUBE }
@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
        viewType: #COMPOSITE }
define view entity ZFI_I_GLACCLINEITM_SYRUS_CUB
//  as select from    I_JournalEntryItemCube  as _Journal
as select from I_GLAccountLineItem as _Journal

//Begin of replacement - HCOL_EXT - STF-1085
  //    left outer join I_CostCenter           as _CostCenter on  _Journal.ControllingArea     = _CostCenter1.ControllingArea
  //                                                           and _Journal.CostCenter          = _CostCenter1.CostCenter
  //                                                           and _CostCenter1.ValidityEndDate = '99991231'
  //
  //    left outer join Z_FI_SYRUS_MAPPING     as _Syrus       on  _Syrus.Account          = ltrim(
  //      _Journal.GLAccount, '0'
  //    )
  //                                                           and _Journal.FunctionalArea = _Syrus.functionalArea
  //                                                           and _CostCenter.Department = _Syrus.department
  
//    left outer join Z_FI_SYRUS_MAPPING      as _Nature on _Nature.Account         = ltrim(_Journal.GLAccount, '0')
    association[0..1] to  ZFI_ACCOUNT_NATURE_SYRUS  as _Nature              on _Journal.GLAccount            =  _Nature.Account                  //+DS2K922366
    
    association[0..1] to  ZFI_I_DEPARTMENT2_SYRUS   as _Syrus               on  _Journal.ControllingArea    = _Syrus.ControllingArea
                                                                            and _Journal.CostCenter         = _Syrus.CostCenter
//                                                                          and _Syrus.Account              = ltrim(_Journal.GLAccount, '0')     //-DS2K922366
                                                                            and _Syrus.ProfitCenter         = ' '

    association[0..1] to ZFI_I_DEPARTMENT2_SYRUS    as _Syrus2              on  _Journal.ControllingArea    = _Syrus2.ControllingArea
                                                                           and _Journal.ProfitCenter        = _Syrus2.ProfitCenter
                    //                                                       and _Syrus2.Account            = ltrim(_Journal.GLAccount, '0')     //-DS2K922366
                                                                           and _Syrus2.CostCenter           = ' '
//End of replacement - HCOL_EXT - STF-1085

    association [0..1] to I_CompanyCode             as _CompanyCode             on  $projection.CompanyCode             = _CompanyCode.CompanyCode
    association [0..1] to I_FunctionalArea          as _FunctionalArea          on  $projection.FunctionalArea          = _FunctionalArea.FunctionalArea
 
  //Begin of insertion - HCOL_EXT - STF-1085
  //Associations to handle all properties of the dimensions(such as "ID & Description", value helps of the filter...)
    association [0..1] to I_Ledger                 as _SourceLedger             on  $projection.SourceLedger            = _SourceLedger.Ledger
    association [0..1] to I_Ledger                 as _Ledger                   on  $projection.Ledger                  = _Ledger.Ledger
    
    association [0..1] to I_FiscalYearForCompanyCode  as _FiscalYear            on  $projection.FiscalYear              = _FiscalYear.FiscalYear
                                                                                and $projection.CompanyCode             = _FiscalYear.CompanyCode
    association [1..1] to I_FiscalYearVariant      as _FiscalYearVariant             on  $projection.FiscalYearVariant = _FiscalYearVariant.FiscalYearVariant
    association [0..1] to I_FiscalYearForVariant   as _LedgerFiscalYearForVariant    on  $projection.LedgerFiscalYear  = _LedgerFiscalYearForVariant.FiscalYear
                                                                                    and $projection.FiscalYearVariant = _LedgerFiscalYearForVariant.FiscalYearVariant
                                                                                    
    association [0..1] to I_FiscalPeriodForVariant as _FiscalPeriodForVariant   on  $projection.LedgerFiscalYear        = _FiscalPeriodForVariant.FiscalYear
                                                                                and $projection.FiscalPeriod            = _FiscalPeriodForVariant.FiscalPeriod
                                                                                and $projection.FiscalYearVariant       = _FiscalPeriodForVariant.FiscalYearVariant
                                                                                    
    association [0..1] to I_JournalEntry           as _JournalEntry             on  $projection.CompanyCode             = _JournalEntry.CompanyCode
                                                                                and $projection.FiscalYear              = _JournalEntry.FiscalYear
                                                                                and $projection.AccountingDocument      = _JournalEntry.AccountingDocument
    association [0..1] to I_AccountingDocumentType as _AccountingDocumentType   on  $projection.AccountingDocumentType  = _AccountingDocumentType.AccountingDocumentType                                                                                
                                                                                
    association [0..1] to I_Plant                  as _Plant                    on  $projection.Plant                   = _Plant.Plant
//    association [0..1] to I_GLAccount              as _GLAccount                on  $projection.CompanyCode             = _GLAccount.CompanyCode
//                                                                                and $projection.GLAccount               = _GLAccount.GLAccount
    association [0..1] to I_GLAccountInChartOfAccounts as _CorporateGroupAccount         on  $projection.CorporateGroupChartOfAccounts = _CorporateGroupAccount.ChartOfAccounts
                                                                                         and $projection.CorporateGroupAccount         = _CorporateGroupAccount.GLAccount
    association [0..1] to I_ChartOfAccounts            as _CorporateGroupChartOfAccounts on  $projection.CorporateGroupChartOfAccounts = _CorporateGroupChartOfAccounts.ChartOfAccounts
//    
    association [0..1] to I_GLAccountType          as _GLAccountType            on  $projection.GLAccountType           = _GLAccountType.GLAccountType

    association [0..1] to I_ControllingArea        as _ControllingArea          on  $projection.ControllingArea         = _ControllingArea.ControllingArea
    association [0..1] to I_CostCenter             as _CostCenter               on  $projection.ControllingArea         = _CostCenter.ControllingArea
                                                                                and $projection.CostCenter              = _CostCenter.CostCenter
                                                                              
    association [0..1] to I_ProfitCenter           as _ProfitCenter             on  $projection.ControllingArea         = _ProfitCenter.ControllingArea
                                                                                and $projection.ProfitCenter            = _ProfitCenter.ProfitCenter

    association [0..1] to I_FinancialAccountType  as _OffsettingAccountType     on  $projection.OffsettingAccountType    = _OffsettingAccountType.FinancialAccountType                                                                              
    association [0..1] to I_ChartOfAccounts       as _OffsettingChartOfAccounts on $projection.OffsettingChartOfAccounts = _OffsettingChartOfAccounts.ChartOfAccounts

    association [0..1] to I_OffsettingAccount     as _OffsettingAccount         on  $projection.OffsettingChartOfAccounts = _OffsettingAccount.ChartOfAccounts
                                                                                and $projection.OffsettingAccountType     = _OffsettingAccount.OffsettingAccountType
                                                                                and $projection.OffsettingAccount         = _OffsettingAccount.OffsettingAccount
                                                                                
    association [0..1] to I_UnitOfMeasure         as _BaseUnit                  on  $projection.BaseUnit = _BaseUnit.UnitOfMeasure
                                                                                  
    association [0..1] to I_Currency               as _TransactionCurrency    on  $projection.TransactionCurrency       = _TransactionCurrency.Currency
    association [1..1] to I_Currency               as _CompanyCodeCurrency    on  $projection.CompanyCodeCurrency       = _CompanyCodeCurrency.Currency

    association [0..1] to I_Segment                as _Segment                on  $projection.Segment                   = _Segment.Segment
  
    association [0..1] to I_Partnercompany         as _PartnerCompany         on  $projection.PartnerCompany            = _PartnerCompany.PartnerCompany
    association [0..1] to I_InternalOrder          as _InternalOrder          on  $projection.OrderID                   = _InternalOrder.InternalOrder

  //To get "Last Season" value
    association [0..1] to I_GLAccountLineItemCube  as _LastSeason             on  $projection.Ledger             = _LastSeason.Ledger
                                                                              and $projection.SourceLedger       = _LastSeason.SourceLedger
                                                                              and $projection.CompanyCode        = _LastSeason.CompanyCode
                                                                              and $projection.FiscalYear         = _LastSeason.FiscalYear
                                                                              and $projection.AccountingDocument = _LastSeason.AccountingDocument
                                                                              and $projection.LedgerGLLineItem   = _LastSeason.LedgerGLLineItem   
                                                                                                                                                                                                                                   
    //End of insertion - HCOL_EXT - STF-1085
        
{       

        @ObjectModel.foreignKey.association: '_SourceLedger'            
  key   _Journal.SourceLedger,
        @ObjectModel.foreignKey.association: '_CompanyCode'
  key   _Journal.CompanyCode, //MANDATORY
        @ObjectModel.foreignKey.association: '_FiscalYear'                           
  key   _Journal.FiscalYear,  //MANDATORY
        @ObjectModel.foreignKey.association: '_FiscalPeriodForVariant'
        @Semantics.fiscal.period: true
  key   _Journal.FiscalPeriod,
        @ObjectModel.foreignKey.association: '_JournalEntry'           
  key   _Journal.AccountingDocument,
  key   _Journal.LedgerGLLineItem,
        @ObjectModel.foreignKey.association: '_Ledger'                  
  key   _Journal.Ledger,
         
        @ObjectModel.foreignKey.association: '_LedgerFiscalYearForVariant'
         @Semantics.fiscal.year: true
        _Journal.LedgerFiscalYear,
        @ObjectModel.foreignKey.association: '_FiscalYearVariant'
        @Semantics.fiscal.yearVariant: true
        _Journal.FiscalYearVariant,
        
        _Journal.PostingDate,
        @ObjectModel.foreignKey.association: '_Plant'                   
        _Journal.Plant,

        @ObjectModel.foreignKey.association: '_GLAccountInChartOfAccounts'      //HCOL_EXT - STF-1085
        _Journal.GLAccount,
       
        @ObjectModel.foreignKey.association: '_CostCenter'              
        _Journal.CostCenter,
        @ObjectModel.foreignKey.association: '_ProfitCenter'            
        _Journal.ProfitCenter,

        //Begin of insertion - HCOL_EXT - STF-1085
        @ObjectModel.foreignKey.association: '_ControllingArea'
        _Journal.ControllingArea,
        
        @ObjectModel.foreignKey.association: '_ChartOfAccounts'
        _Journal.ChartOfAccounts,      
        
        @ObjectModel.foreignKey.association: '_CorporateGroupChartOfAccounts'
        _Journal._ChartOfAccounts.CorporateGroupChartOfAccounts                       as CorporateGroupChartOfAccounts,       
        @ObjectModel.foreignKey.association: '_CorporateGroupAccount'
        _Journal._GLAccountInChartOfAccounts.CorporateGroupAccount                    as CorporateGroupAccount,
       
        @ObjectModel.foreignKey.association: '_Segment'                 
        _Journal.Segment,
        @ObjectModel.foreignKey.association: '_AccountingDocumentType'  
        _Journal.AccountingDocumentType,
        @ObjectModel.foreignKey.association: '_GLAccountType'           
        _Journal.GLAccountType,
        _Journal.DocumentItemText,
        _LastSeason.LastSeason,
        @ObjectModel.foreignKey.association: '_PartnerCompany'          
        _Journal.PartnerCompany,
        @ObjectModel.foreignKey.association: '_InternalOrder'                   
        _Journal.OrderID,
        @ObjectModel.foreignKey.association: '_OffsettingChartOfAccounts'
        _Journal.OffsettingChartOfAccounts,
        @ObjectModel.foreignKey.association: '_OffsettingAccountType'
        _Journal.OffsettingAccountType,        
        @ObjectModel.foreignKey.association: '_OffsettingAccount'      
        _Journal.OffsettingAccount,
        @ObjectModel.foreignKey.association: '_BaseUnit'
        _Journal.BaseUnit,
        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        _Journal.Quantity,
        //End of insertion - HCOL_EXT - STF-1085
        
        //Begin of replacement - HCOL_EXT - STF-1085
        @ObjectModel.foreignKey.association: '_FunctionalArea'          
        _Journal.FunctionalArea,
        //        _Syrus.Nature,
        //        _Syrus.Department as Department,
        
        @ObjectModel.text.element: [ 'NatureDescription' ]
        @EndUserText.label: 'Syrus Nature Code'
////       _Nature.Account                                                   as Nature,             //-DS2K922366
        _Nature.Nature                                                         as Nature,           //+DS2K922366
        @Semantics.text: true
         @EndUserText.label: 'Syrus Nature Description'
        _Nature.NatureDescription                                              as NatureDescription,  //+DS2K922366
        
        @EndUserText.label: 'Syrus Department Code'
        case when _Syrus.CostCenterIndicator = 'X' then _Syrus.Department
             else _Syrus2.Department end                                     as Department,  

        //End of replacement - HCOL_EXT - STF-1085
             
        @ObjectModel.foreignKey.association: '_CompanyCodeCurrency'     
        _Journal.CompanyCodeCurrency,

        @Aggregation.default: #SUM
        @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
        _Journal.AmountInCompanyCodeCurrency,
        
        @ObjectModel.foreignKey.association: '_TransactionCurrency'
        _Journal.TransactionCurrency,
        @Aggregation.default: #SUM
        @Semantics.amount.currencyCode: 'TransactionCurrency'
        _Journal.AmountInTransactionCurrency,


        //Association
        _CompanyCode,
        _FunctionalArea,

        //Begin of insertion - HCOL_EXT - STF-1085
        _SourceLedger,
        _Ledger,
        _FiscalYear,   
        _FiscalYearVariant, 
        _LedgerFiscalYearForVariant,
        _FiscalPeriodForVariant,    
        _JournalEntry,
        _Plant,
//        _GLAccount,
        _CorporateGroupAccount,
        _CorporateGroupChartOfAccounts,
        _Journal._GLAccountInChartOfAccounts,  
        _Journal._ChartOfAccounts,
        _ControllingArea,
        _CostCenter,
        _ProfitCenter,
        _Segment,
        _AccountingDocumentType,        
        _GLAccountType,        
        _PartnerCompany,
        _InternalOrder,
        
        _OffsettingChartOfAccounts,
        _OffsettingAccountType,
        _OffsettingAccount,
        _BaseUnit,
        
        _TransactionCurrency,
        _CompanyCodeCurrency,
        _Nature
        //End of insertion - HCOL_EXT - STF-1085

}
