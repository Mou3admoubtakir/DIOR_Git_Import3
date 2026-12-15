//*&---------------------------------------------------------------------
//*&  Object Name:   ZFI_C_MLLINEITEM (Consumption CDS View)
//*&---------------------------------------------------------------------
//*&  Project       : Financial Cost Controlling                                     
//*&  Dev.Ref.      : STF-607                           
//*&  Title         : Article Inventory Values - Line Items
//*&  Description   : Copy of std Cds View C_MLLINEITEM with 4 additional
//*&  fields:     
//    - StorageLocation
//    - ProductStandardId
//    - ProductOldId
//    - LastSeason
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
@AbapCatalog: {
  sqlViewName: 'ZVFI_CMLLINEITEM',
  compiler.compareFilter: true,
  buffering.status: #NOT_ALLOWED
}
@ClientHandling.algorithm: #SESSION_VARIABLE

@EndUserText.label: 'Material Inventory Values - Line Items'
@VDM.viewType: #CONSUMPTION
@Analytics: {
  query: true,
  settings.maxProcessingEffort: #HIGH
}
@AccessControl.authorizationCheck: #PRIVILEGED_ONLY

@Metadata: {
  allowExtensions: true,
  ignorePropagatedAnnotations: true
}

@ObjectModel: {
  usageType: {
    serviceQuality: #D,
    sizeCategory: #XL,
    dataClass: #MIXED
  }
}

define view ZFI_C_MLLINEITEM

  with parameters
    @Environment.systemField: #SYSTEM_DATE
    P_StartDate : vdm_v_start_date,
    P_EndDate   : vdm_v_end_date

  as select from ZFI_I_MATERIALLEDGERCUBE_LIT

{

  //----------------------------------------
  //ROWS
  //----------------------------------------

  @Consumption: {
    filter: {
      selectionType: #SINGLE,
      multipleSelections: true,
      mandatory: true
    },
    semanticObject: 'CompanyCode'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 1,
      axis: #ROWS
    }
  }
  CompanyCode,

  @Consumption: {
    filter: {
      selectionType: #SINGLE,
      multipleSelections: true,
      mandatory: false
    },
    semanticObject: 'Plant'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 2,
      axis: #ROWS
    }
  }
  Plant,

  @Consumption.filter: {
    selectionType: #SINGLE,
    multipleSelections: false,
    mandatory: true,
    defaultValue: '0L'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 3,
      axis: #ROWS
    }
  }
  Ledger,

  @Consumption: {
    filter: {
      selectionType: #SINGLE,
      multipleSelections: true,
      mandatory: false
    },
    semanticObject: 'GLAccount'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 4,
      axis: #ROWS
    }
  }
  GLAccount,

  @Consumption: {
    filter: {
      selectionType: #SINGLE,
      multipleSelections: true,
      mandatory: false
    },
    semanticObject: 'MaterialGroup'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 5,
      axis: #ROWS
    }
  }
  MaterialGroup,

  @Consumption: {
    filter: {
      selectionType: #SINGLE,
      multipleSelections: true,
      mandatory: false
    },
    semanticObject: 'Material'
  }
  @AnalyticsDetails: {
    query: {
      variableSequence : 6,
      axis: #ROWS
    }
  }
  Material,

  @AnalyticsDetails.query.axis: #ROWS
  BusinessTransactionType,

  @AnalyticsDetails.query.axis: #ROWS
  PostingDate,

  @AnalyticsDetails.query.axis: #ROWS
  @Consumption.semanticObject: 'AccountingDocument'
  AccountingDocument,

  //----------------------------------------
  // FREE
  //----------------------------------------

  @AnalyticsDetails.query.axis: #FREE
  @Consumption.semanticObject: 'ChartOfAccounts'
  ChartOfAccounts,

  @AnalyticsDetails.query.axis: #FREE
  @Consumption.semanticObject: 'CostCenter'
  CostCenter,

  @AnalyticsDetails.query.axis: #FREE
  @Consumption.semanticObject: 'ProfitCenter'
  ProfitCenter,

  @AnalyticsDetails.query.axis: #FREE
  @Consumption.semanticObject: 'Segment'
  Segment,

  @AnalyticsDetails.query.axis: #FREE
  InventoryValuationType,

  @AnalyticsDetails.query.axis: #FREE
  FiscalPeriod,

  @AnalyticsDetails.query.axis: #FREE
  LedgerFiscalYear,

  @AnalyticsDetails.query.axis: #FREE
  FiscalYearPeriod,

  @AnalyticsDetails.query.axis: #FREE
  MaterialValuationClass,

  @AnalyticsDetails.query.axis: #FREE
  InventoryValuationCategory,

  @AnalyticsDetails.query.axis: #FREE
  LedgerGLLineItem,

  @AnalyticsDetails.query.axis: #FREE
  ReferenceDocument,

  @AnalyticsDetails.query.axis: #FREE
  ReferenceDocumentType,

  @AnalyticsDetails.query.axis: #FREE
  DocumentDate,

  @AnalyticsDetails.query.axis: #FREE
  AccountingDocumentType,

  @AnalyticsDetails.query.axis: #FREE
  PurchasingDocument,

  @AnalyticsDetails.query.axis: #FREE
  ProductionOrder,

  @AnalyticsDetails.query.axis: #FREE
  AccountingDocCreatedByUser,

  @AnalyticsDetails.query.axis: #FREE
  LastChangeDateTime,

  @AnalyticsDetails.query.axis: #FREE
  MaterialLedgerProcessType,

  @AnalyticsDetails.query.axis: #FREE
  MaterialLedgerCategory,

  -- Begin of insertion
// STF-607  Additional fields
    StorageLocation,
//   lgort_sid,         --Storage Location
//   lgort_cid,         --Storage Location
   ProductStandardId,
   ProductOldId,
   LastSeason,
  -- End of insertion 

  //----------------------------------------
  //KEY FIGURES
  //----------------------------------------
  @AnalyticsDetails.query.axis: #COLUMNS
  InventoryQty,

  @AnalyticsDetails.query.axis: #COLUMNS
  AmountInCompanyCodeCurrency,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden: true
    }
  }
  SlsPriceAmountInCoCodeCrcy,

  @AnalyticsDetails.query.axis: #COLUMNS
  AmountInGroupCurrency,

  @AnalyticsDetails.query.axis: #COLUMNS
  AmountInFreeDefinedCurrency1,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency2,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency3,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency4,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency5,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency6,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency7,

  @AnalyticsDetails: {
    query: {
      axis: #COLUMNS,
      hidden : true
    }
  }
  AmountInFreeDefinedCurrency8

}

where
  PostingDate between $parameters.P_StartDate and $parameters.P_EndDate
