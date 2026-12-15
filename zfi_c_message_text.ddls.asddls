//*&---------------------------------------------------------------------*
//*&  Object Name:   (Comsumption CDS View) ZFI_C_MESSAGE_TEXT
//*&---------------------------------------------------------------------*
//*&  Project       : Power BI (Global Finance)
//*&  Dev.Ref.      : Jira FHBI-2264 / STF-632
//*&  Title         : Extraction des idocs pour réconciliation PBI
//*&  Description   : CDS to expose Message text list to POWER BI via Odata
//*&  service called "ZFI_GW_COUPA_INVOICE_SRV"
//*&  (Entity set ZFI_C_IDOCS_PBISet)
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 16/09/2025
//*&  Transport Request : DS1K907308 (wk)
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 16/09/2025| DS1K907308 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------*
//*& 16/01/2026| DS1K908734 | HCOL_EXT |  Code remediation for SAP
//*&                                      version 2025
//*&---------------------------------------------------------------------*
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FHR_I_1001 Consumption CDS View for MSG'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_C_MESSAGE_TEXT
  //  as select from Rswhm_Monitor_Msg_T as _Message      //-HCOL_EXT DS1K908734
  as select from ZFI_I_MESSAGE_TEXT as _Message           //+HCOL_EXT DS1K908734
{
  key _Message.langu  as LanguageId,
  key _Message.msgid  as MessageId,
  key _Message.msgno as MessageNumber,
      _Message.txtlg   as MessageText
}
