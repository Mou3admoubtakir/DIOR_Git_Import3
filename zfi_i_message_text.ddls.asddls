//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_MESSAGE_TEXT
//*&---------------------------------------------------------------------*
//*&  Project       : Power BI (Global Finance)
//*&  Dev.Ref.      : Jira FHBI-2264 / STF-632
//*&  Title         : Extraction des idocs pour réconciliation PBI
//*&  Description   : Basic view to fetch message data from T100

//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 16/01/2026
//*&  Transport Request : DS1K908734 (wk)
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 16/01/2026| DS1K908734 | HCOL_EXT |  Code remediation for SAP
//*&                                      version 2025
//*&---------------------------------------------------------------------*
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FHR_I_1001 Basic CDS View for MSG'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_MESSAGE_TEXT
  as select from t100 as _Message            
{
  key _Message.sprsl  as langu,
  key _Message.arbgb  as msgid,
  key _Message.msgnr  as msgno,
      _Message.text   as txtlg
}
