//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_MARGIN_FA_GRP1
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1006
//*&  Dev.Ref.      : STF-991
//*&  Title         : Report Margin Controlling
//*& Description: CDS view to fetch the Functional Area Groups(ONLY):
//*& - Net Sales
//*& - COGS
//*& - COST
//*& - None operating
//*&
//*&  Author        :       HCOL_EXT / Harry COLMAR
//*&  Creation Date :       15.08.2026
//*&  Transport Request :   DS2K919625 (wk)
//*&  CHARM         :       3000002901
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:
// TR   :
//
// Jira:
// Developer:
// Date:
// Description:
//---------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZFI_FAREAGRP_VH'
@AbapCatalog.compiler.compareFilter: true
//@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1006 Search Help 4 F.Area Group v2'
@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.dataCategory:#VALUE_HELP

@ClientHandling.algorithm: #SESSION_VARIABLE

@Search.searchable: true
define view ZFI_C_FUNCAREAGRP_VH2 as select from ZFI_I_MARGIN_FA_GRP1
{
    @Search: { defaultSearchElement: true, ranking: #HIGH}  
    @ObjectModel.text.element: [ 'FunctionAreaGroup' ]
    key FunctionAreaGroupSort,
    
    @Semantics.text: true
    @Search: { defaultSearchElement: true, ranking: #HIGH}    
    key FunctionAreaGroup as FunctionAreaGroup

//     @Search: { defaultSearchElement: true }
//    key FunctionalArea

}
