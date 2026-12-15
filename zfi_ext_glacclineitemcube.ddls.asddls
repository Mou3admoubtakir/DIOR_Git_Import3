//*&---------------------------------------------------------------------*
//*&  Object Name:   (Extend View) ZFI_EXT_GLAccLineItemCube
//*&---------------------------------------------------------------------*
//*&  Project       : FCC                                                *
//*&  Dev.Ref.      : Jira FCC-531 / STF-666                           *
//*&  Charm         : 3000001662
//*&  Title         : Journal Entry Analyzer extension (Last season)  2/3*
//*&  Description   : Extension of CDS 'I_GLACCOUNTLINEITEMCUBE' to add                                                      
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
@AbapCatalog.sqlViewAppendName: 'ZSFI_GLLITMCUBE'
@EndUserText.label: 'Extension for I_GLAccountLineItemCube'
extend view I_GLAccountLineItemCube with ZFI_EXT_GLAccLineItemCube
{
    _Extension.LastSeason as LastSeason
}
