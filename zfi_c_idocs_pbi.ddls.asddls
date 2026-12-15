//*&---------------------------------------------------------------------*
//*&  Object Name:   (Comsumption CDS View) ZFI_C_IDOCS_PBI  
//*&---------------------------------------------------------------------*
//*&  Project       : Power BI (Global Finance)   
//*&  Ricefw        : FHR_I_1001               
//*&  Dev.Ref.      : Jira FHBI-2264 / STF-632                          
//*&  Title         : Extraction des idocs pour réconciliation PBI 
//*&  Description   : CDS to expose Idoc status list to POWER BI via Odata     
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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_1001 Consuption View for PowerBI Idocs'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity ZFI_C_IDOCS_PBI 
//with parameters p_from_date:char8
as select from ZFI_I_IDOCS_PBI      //(p_from_date : $parameters.p_from_date )
{
    key CreationDate,
    key IdocMessageType,
    key LastStatus,  
        DocumentNumber,
        CreationTime,
        Sender,
        SenderPort,
        NumberOfSegments,
        Counter,
        IdocMessageVariant,
        IdocMessageFunction,        

//        FiscalYear,
        CompanyCode,
        Reference, 
        PostingDate,
        DocumentDate,        
        HeaderText,
        ItemText,    
        StatusCreationDate,
        StatusCreationTime,
        Status,
        UserName,
        MessageType,
        MessageId,
        MessageNumber,
        MessageParameter1,
        MessageParameter2,
        MessageParameter3,
        MessageParameter4
}
