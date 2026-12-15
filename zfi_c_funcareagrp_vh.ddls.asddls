//----------------------------------------------------------------------
// Program Description: Margin Report - P&L        
// Developer:       HCOL_EXT
// Creation Date:   2026-07-15
// RICEFW/Ref:      FCC_R_1006
// JIra:            STF-991/1029
// Charm:           3000002949: 
// TR:              DS2K919963
// Description:     Search Help for Functional Area Group
//----------------------------------------------------------------------
// Revision History
// Charm: 
// TR:              
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1006 Search Help 4 F.Area Group'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #M,
    dataClass: #MIXED
}
@ObjectModel.resultSet.sizeCategory: #XS

//@OData.publish: true
@Search.searchable: true
define view entity ZFI_C_FUNCAREAGRP_VH as select from ZFI_I_MARGIN_FA_GRP1
{
    @Search: { defaultSearchElement: true, ranking: #HIGH}  
    @ObjectModel.text.element: [ 'FunctionAreaGroup' ]
    key FunctionAreaGroupSort,
    
    @Semantics.text: true
    @Search: { defaultSearchElement: true, ranking: #HIGH, fuzzinessThreshold: 0.7 }    
    key FunctionAreaGroup as FunctionAreaGroup

////     @Search: { defaultSearchElement: true }
//    key FunctionalArea

}

