@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IDOC Last Status(EDIDS)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_IDOC_STATUS
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>                                     *
//*&  Dev.Ref.      : Jira PAPI-1475 / STF-504                           *
//*&  Title         : Extraction des idocs Coupa pour réconciliation PBI *
//*&  Description   : Get Idoc Status data from EDIDS table                                                     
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
define view entity ZFI_I_IDOC_Status as select from edids  as a 

left outer join dd07t as b
on b.domvalue_l = a.statyp       
{
    key a.docnum,
        a.logdat,
        a.logtim,
        a.countr,
        a.status,
        b.ddtext                   as StatusDescription,
        concat(a.stamid, a.stamno) as MessageCode,
        a.statxt                   as messagetext,
        a.stapa1,
        a.stapa2,
        a.stapa3,
        a.stapa4,
        a.statyp,
        a.stamid,
        a.stamno

}where a.statyp <> ' '
   and b.domname = 'EDI_SYMSTY'
   and b.ddlanguage = $session.system_language         
