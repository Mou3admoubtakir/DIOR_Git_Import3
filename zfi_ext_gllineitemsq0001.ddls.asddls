//*&---------------------------------------------------------------------*
//*&  Object Name:   (Extend View) ZFI_EXT_GLLINEITEMSQ0001
//*&---------------------------------------------------------------------*
//*&  Project       : FCC                                                *
//*&  Dev.Ref.      : Jira FCC-531 / STF-666                           *
//*&  Charm         : 3000001662
//*&  Title         : Journal Entry Analyzer extension (Last season)  3/3*
//*&  Description   : Extension of CDS 'C_GLLINEITEMSQ0001' to add                                                      
//*&  field 'Last Season' to the output columns
//*&  Author        : HCOL_EXT / Harry COLMAR                            *
//*&  Creation Date : 21/07/2025                                         *
//*&  Transport Request : DS1K906840 (wk)                                *
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 21/07/2025| DS1K906840 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------*
@AbapCatalog.sqlViewAppendName: 'ZSFI_GLLITMQ0001'
@EndUserText.label: 'Extension for Journal Entry Analyser'
extend view C_GLLineItemsQ0001 with ZFI_EXT_GLLINEITEMSQ0001
{
    I_GLAccountLineItemCube.LastSeason as LastSeason
}
