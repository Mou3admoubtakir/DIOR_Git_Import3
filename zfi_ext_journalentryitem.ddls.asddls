//*&---------------------------------------------------------------------*
//*&  Object Name:   (Extend View) ZFI_EXT_JOURNALENTRYITEM
//*&---------------------------------------------------------------------*
//*&  Project       : FCC                                                *
//*&  Dev.Ref.      : Jira FCC-531 / STF-666                           *
//*&  Charm         : 3000001662
//*&  Title         : Journal Entry Analyzer extension (Last season) 1/3 *
//*&  Description   : Extension of CDS 'E_JOURNALENTRYITEM' to add field                                                     
//*&  'Last Season' to the output columns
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
@AbapCatalog.sqlViewAppendName: 'ZSFI_JOURNALENTI'
@EndUserText.label: 'Extension for E_JounalEntryItem CDS View'
extend view E_JournalEntryItem with ZFI_EXT_JOURNALENTRYITEM
{
    @EndUserText.label: 'Last Season'
    Persistence.wwlsn_pa as LastSeason
}
