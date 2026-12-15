//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_ACCDOC_H_PBI 
//*&---------------------------------------------------------------------*
//*&  Project       : Power BI (Global Finance)                          
//*&  Dev.Ref.      : Jira FHBI-2264 / STF-632                          
//*&  Title         : Extraction des idocs pour réconciliation PBI 
//*&  Description   : Get Acc.Doc.Header vs Idoc status in success status     
//*&  (tables EDIDS, BKPF)                                                  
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
@EndUserText.label: 'FHR_I_1001 CDS View for EDIDC BKPF merge'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity ZFI_I_ACCDOC_H_PBI 
as select from edids    as _Status
inner join bkpf         as _Header   on  (_Header.awtyp = 'BKPFF' and _Header.awkey = _Status.stapa2)
inner join bseg         as _Item     on   _Item.bukrs   = _Header.bukrs 
                                     and  _Item.belnr   = _Header.belnr
                                     and  _Item.gjahr   = _Header.gjahr
                                     and  _Item.buzei   = '001'                                                   
{
    key _Status.docnum,
    cast(_Header.gjahr as char4) as gjahr,
        _Header.belnr,
        _Header.bukrs,
        _Header.blart,
        _Header.xblnr, 
    cast(_Header.budat as char8) as budat,
        _Header.bktxt,    
    cast(_Header.bldat as char8) as bldat,
        _Item.sgtxt
        
}
//where _Status.status = '53'
//and ( (_Status.stamid = 'RW' and _Status.stamno = '605') )
