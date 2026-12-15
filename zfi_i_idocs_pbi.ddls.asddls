//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_IDOCS_PBI
//*&---------------------------------------------------------------------*
//*&  Project       : Power BI (Global Finance)
//*&  Dev.Ref.      : Jira FHBI-2264 / STF-632
//*&  Title         : Extraction des idocs pour réconciliation PBI
//*&  Description   : Get Idoc Segment data from EDIDC, EDID4 tables for
//*&  inbound messages(M3_DEV, ETL_TL_DEV, NEO_DEV, KYRIBA_QUA)
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 08/09/2025
//*&  Transport Request : DS1K907308 (wk)
//*&                      DS1K907375 (cus)
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 08/09/2025| DS1K907308 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------*
// Revision History
// Charm:       3000001879
// TR:          DS1K908068 (wk)
// Developer:   HCOL_EXT
// Date:        04.12.2025
// Description: Code Optimization
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_1001 PBI:Global FI(Idoc list EDIDC)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #XL,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_I_IDOCS_PBI
  //with parameters p_from_date:char8

  //Idoc Record
  as select from    edidc as _Record
  ////Short description of IDoc status values
  //inner join teds2                    as b            on  b.status        = _Record.status
  //Idoc Data
    inner join      edid4 as _Data      on  _Data.docnum = _Record.docnum
                                        and _Data.segnam = 'E1BPACHE09'


    left outer join edids as _Status    on _Status.docnum = _Record.docnum
  //left outer join ZFI_I_ACCDOC_H_PBI  as _AccDoc      on  _AccDoc.docnum  = _Record.docnum
//    left outer join bkpf  as _AccDocHdr on _AccDocHdr.belnr = '0'
//    left outer join bseg  as _AccDocPos on  _AccDocPos.bukrs = _AccDocHdr.bukrs
//                                        and _AccDocPos.belnr = _AccDocHdr.belnr
//                                        and _AccDocPos.gjahr = _AccDocHdr.gjahr
//                                        and _AccDocPos.buzei = '001'
{
      //EDIDC Control Record
  key _Record.credat      as CreationDate,
  key _Record.mestyp      as IdocMessageType,
      //    key _Record.sndprn,
  key _Record.status      as LastStatus,
      _Record.docnum      as DocumentNumber,
      _Record.cretim      as CreationTime,
      _Record.sndpor      as SenderPort,
      _Record.sndprn      as Sender,
      _Record.mescod      as IdocMessageVariant,
      _Record.mesfct      as IdocMessageFunction,
      _Record.maxsegnum   as NumberOfSegments,

      //BKPF Accouting Document Header
      //        _AccDocHdr.gjahr       as FiscalYear,
      //        _AccDocHdr.belnr           as AccDocumentNumber,
      //        _AccDocHdr.bukrs           as CompanyCode,
      //        _AccDocHdr.xblnr           as Reference,
      //        _AccDocHdr.budat           as PostingDate,
      //        _AccDocHdr.bktxt           as HeaderText,
      //        _AccDocHdr.bldat           as DocumentDate,
      ////BSEG Accounting Document Item
      //        _AccDocPos.sgtxt           as ItemText,
      //BKPF Accouting Document Header
      cast('' as belnr_d) as AccDocumentNumber,
      cast('' as bukrs)   as CompanyCode,
      cast('' as xblnr1)  as Reference,
      cast('' as budat)   as PostingDate,
      cast('' as bktxt)   as HeaderText,
      cast('' as bldat)   as DocumentDate,
      //BSEG Accounting Document Item
      cast('' as sgtxt)   as ItemText,

      //EDIDS Status Record
      _Status.credat      as StatusCreationDate,
      _Status.cretim      as StatusCreationTime,
      _Status.status      as Status,
      _Status.uname       as UserName,
      _Status.statyp      as MessageType,
      _Status.stamid      as MessageId,
      _Status.stamno      as MessageNumber,
      _Status.stapa1      as MessageParameter1,
      _Status.stapa2      as MessageParameter2,
      _Status.stapa3      as MessageParameter3,
      _Status.stapa4      as MessageParameter4,
      _Status.countr      as Counter,

      _Data.segnam        as SegmentName,
      _Data.dtint2        as DataIntegerH,
      _Data.sdata         as DataH
}
where
          _Record.direct =  '2' //Inbound
  and(
          _Record.mestyp =  'ACC_DOCUMENT'
    or    _Record.mestyp =  'ZACC_DOCUMENT03'
  )
  //      and   _Record.credat >= DATS_ADD_MONTHS($session.system_date, -12 , 'FAIL' )         //$parameters.p_from_date
  and(
    (
          _Record.status =  '53'
      and _Status.status =  '51'
    )
    or    _Record.status <> '53'
  )
