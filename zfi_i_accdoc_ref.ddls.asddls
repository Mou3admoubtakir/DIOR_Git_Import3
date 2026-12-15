//----------------------------------------------------------------------
// Program Description: Basic CDS View ZFI_I_ACCDOC_REF
// Developer:       HCOL_EXT
// Creation Date:   2026-11-02
// RICEFW/Ref:      I_706 Anaplan/PowerBI GL Items Extraction
// Fetch Accounting Doc.Data: Clearing Date, Net Due Date, Offsetting 
// Account Number & Type, Reference
// Charm:           3000003355
// TR:              DS2K922573
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_706 ANAPLAN/PBI GLItems: Clearing'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #XXL,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_I_ACCDOC_REF
  as select from bseg
{
  key bukrs,
  key belnr,
  key gjahr,  
  key buzei,
      augdt,    //Clearing Date
      netdt,    //Net Due Date
      gkart,    //Offsetting Account Type
      gkont,    //Offsetting Account Number
      xref2     //Reference

}
where augdt <> '00000000'
   or netdt <> '00000000'
   or gkart <> ''
   or gkont <> ''
   or xref2 <> ''
