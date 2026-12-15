//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_IDOC_INV_COUPA2
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>                                     *
//*&  Dev.Ref.      : Jira PAPI-1475 / STF-504                           *
//*&  Title         : Extraction des idocs Coupa pour réconciliation PBI *
//*&  Description   : Get Idoc list in success status(53) based on follo-*
//*&  wing selection criterias:                                          *
//*& - message type: ZINVOIC02                                           *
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
@EndUserText.label: 'IDOC Data of Invoice Coupa'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,          -- S to XL
    dataClass: #MIXED
}

define view entity ZFI_I_IDOC_Inv_Coupa2 
with parameters p_from_date:edi_ccrdat

as select from edidc as a               //Idoc Record

inner join edids as b                   //Idoc Status
on  b.docnum = a.docnum
and b.status = a.status
and (b.stamid = 'M8' and b.stamno = '060')

left outer join rbkp as inv             //Invoice Receipt(Header)
on inv.belnr = b.stapa1
and inv.tcode = 'MR1M'
and inv.cpudt = b.logdat
//and inv.cputm = b.logtim

left outer join bkpf as c               //Accounting Document(Header)
on c.awkey = concat(inv.belnr,inv.gjahr)
and c.awtyp = 'RMRP'
{
    key a.docnum as DocumentNumber,
    key c.bukrs  as CompanyCode,
        c.xblnr  as InvoiceRef,     
        c.bktxt  as InvoiceId,
        a.status as Status,
        concat(b.stamid, b.stamno) as MessageCode,
        concat(concat('Document no. ',b.stapa1), ' created') 
                 as MessageText,
        b.credat as CreationDate,
        b.cretim as CreationTime

} where a.sndprn = 'ZCOUPA'
   and  a.mestyp = 'ZINVOIC02'          
   and  a.credat >= $parameters.p_from_date     -- Greater or egal
   and a.status = '53'
