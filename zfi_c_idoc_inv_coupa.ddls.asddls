//*&---------------------------------------------------------------------*
//*&  Object Name:   (Consumption CDS View) ZFI_C_IDOC_INV_COUPA
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>                                     *
//*&  Dev.Ref.      : Jira PAPI-1475 / STF-504                           *
//*&  Title         : Extraction des idocs Coupa pour réconciliation PBI *
//*&  Description   : Get Idoc list in success status(53) based on follo-*
//*&  wing selection criterias:                                          *
//*& - message type: ZINVOIC02                                           * 
//*&                 ZACC_DOCUMENT03                                     *
//*& - Up to 2 months of idoc history                                    *
//*&                                                                     *
//*&  Author        : HCOL_EXT / Harry COLMAR                            *
//*&  Creation Date : 10/04/2025                                         *
//*&  Transport Request : DS1K906082 (wk)                                *
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 10/04/2025| DS1K906082 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------* 
//*& 27/06/2025| DS1K906697 | HCOL_EXT |  STF-656 PAPI1475 Perf Optim    *
//*&---------------------------------------------------------------------* 
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption view for Inv.Coupa(IDOC)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,              --HCOL_EXT: S -> XL
    dataClass: #MIXED
}
 
define view entity ZFI_C_IDOC_Inv_Coupa 
with parameters p_from_date:edi_ccrdat

as select from ZFI_I_IDOC_Inv_Coupa(p_from_date : $parameters.p_from_date) as _AccDocIdoc
{
    key DocumentNumber,
    key CompanyCode,
        InvoiceRef,      
        InvoiceId,
        Status,
        MessageCode,
        MessageText,
        CreationDate,
        CreationTime
} union select from ZFI_I_IDOC_Inv_Coupa2(p_from_date : $parameters.p_from_date) as _InvoiceIdoc

{
    key DocumentNumber,
    key CompanyCode,
        InvoiceRef,      
        InvoiceId,
        Status,
        MessageCode,
        MessageText,
        CreationDate,
        CreationTime    
}
