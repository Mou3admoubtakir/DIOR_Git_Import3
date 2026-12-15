//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_IDOC_STATUS
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>                                     *
//*&  Dev.Ref.      : Jira PAPI-1475 / STF-504                           *
//*&  Title         : Extraction des idocs Coupa pour réconciliation PBI *
//*&  Description   : Get Idoc Segment data from EDIDC, EDID4 tables for     
//*&  Coupa inbound messages(Invoice Receipt with PO, Accounting Doc.)   *                                                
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
//*& 27/06/2025| DS1K906697 | HCOL_EXT | Extension of "creation date" 
//*&           | DS1K906699 |          | selection (Greater or equal to 
//*&           |            |          | "from date" parameter
//*&           |            |          | Charm: 3000001620 
//*&           |            |          | Jira: STF-656 / PAPI-1475
//*&---------------------------------------------------------------------*
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IDOC Data (EDID4) of Invoice Coupa'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}  
define view entity ZFI_I_IDOC_Data 
with parameters p_from_date:edi_ccrdat

as select from edidc as a                                      //Idoc Record
inner join teds2 as b                                          //Short description of IDoc status values
  on b.status = a.status
inner join edid4 as c                                          //Idoc Data
  on c.docnum = a.docnum
  and ( c.segnam = 'E1EDKA1'          or                       //Company Code
        c.segnam = 'E1EDK01'          or                       //Invoice Reference
        c.segnam = 'ZFI_E1BPADOCURL'  or                       //Invoice ID
        c.segnam = 'E1BPACHE09' )                           
{
    key a.docnum     as DocumentNumber,
        a.status,
        a.credat     as CreationDate,
        a.cretim     as CreationTime,
        b.descrp,
        c.segnam     as SegmentName,
        c.dtint2     as DataIntegerH,
        c.sdata      as DataH
}
     where  a.sndprn = 'ZCOUPA'
      and ( a.mestyp = 'ZINVOIC02' or a.mestyp = 'ZACC_DOCUMENT03' )
      and   a.credat >= $parameters.p_from_date            //HCOL_EXT: Greater -> Greater or equal
      and   b.langua = $session.system_language 
