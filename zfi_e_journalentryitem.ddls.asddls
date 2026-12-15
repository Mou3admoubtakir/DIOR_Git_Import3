//*&---------------------------------------------------------------------
//*&  Object Name:   ZFI_E_JOURNALENTRYITEM (Base CDS View)
//*&---------------------------------------------------------------------
//*&  Project       : Financial Cost Controlling                                     
//*&  Dev.Ref.      : STF-607                           
//*&  Title         : Article Inventory Values - Line Items
//*&  Description   : Copy of std Cds View E_JOURNALENTRYITEM with 
//    the following custom features:
//    Additional joins to MATDOC & MARA tables to fetch Storage Location,
//    GTIN, Article old Id and Last season values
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
@AbapCatalog.sqlViewName: 'ZVFI_JOURNALMAT'
@AbapCatalog.preserveKey:true
@AbapCatalog.compiler.compareFilter:true 
@EndUserText.label: 'Incl.View 4 Journal Entry Itm & Material'
@VDM.viewType: #EXTENSION
@AccessControl.authorizationCheck: #PRIVILEGED_ONLY

@ObjectModel.usageType.sizeCategory: #XXL
@ObjectModel.usageType.dataClass:  #TRANSACTIONAL
@ObjectModel.usageType.serviceQuality: #D

//Do not use @ClientHandling.algorithm: #SESSION_VARIABLE for extension include views

define view ZFI_E_JOURNALENTRYITEM
  as select from acdoca as Persistence
  -- Begin of insertion
  left outer join matdoc as mt      on Persistence.awref  = mt.mblnr
                                   and Persistence.aworg  = mt.mjahr
                                   
  left outer join mara   as mr      on mt.matnr           = mr.matnr                                   
  -- End of insertion
{

  key Persistence.rldnr  as SourceLedger,
  key Persistence.rbukrs as CompanyCode,
  key Persistence.gjahr  as FiscalYear,
  key Persistence.belnr  as AccountingDocument,
  key Persistence.docln  as LedgerGLLineItem,
  -- Begin of insertion
      mt.lgort           as StorageLocation,
//      mt.lgort_sid,         --Storage Location
//      mt.lgort_cid,         --Storage Location
      mr.ean11           as ProductStandardId,
      mr.bismt           as ProductOldId,
      mr.zz1_lseason_prd as LastSeason
  -- End of insertion  

}where mt.zeile = right(Persistence.awitem,4)
