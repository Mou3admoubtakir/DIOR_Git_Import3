//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_INVOIC_PAYMENT_IDOC_LIST
//*&---------------------------------------------------------------------*
//*&  Project       : COUPA - Payment of Invoices
//*&  RICEFW        : I_732
//*&  Dev.Ref.      : Jira STF-947
//*&  Title         : Extraction des idocs pour réconciliation PBI
//*&  Description   : Get Idoc Segment data from EDIDC, EDID4 tables for
//*&  outbound message "PAYEXT"
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 30/03/2026
//*&  Transport Request : DS1K909560 (wk)
//*&                      DS1K909562 (cus)
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 30/03/2026| DS1K909560 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------*
// Revision History
// Charm:
// TR:
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_732: Coupa Invoice Payments'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #XL,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_I_INVOIC_PAYMENT_IDOC_LIST
  with parameters
    p_date : edi_ccrdat

  //Idoc Record
  as select from edidc as _Record

  //Idoc Data
    left outer join   edid4 as _Data on    _Data.docnum = _Record.docnum
                                     and ( _Data.segnam = 'E1IDKU1' or      //Payment Doc.
                                           _Data.segnam = 'E1EDK12'        //Reference (COUPA Invoice)
//                                          _Data.segnam = 'E1EDKA1'          //Vendor Id
                                        )
{
  key _Record.credat     as CreationDate,
  key _Record.status     as Status,
      _Record.docnum     as DocumentNumber,
      _Record.cretim     as CreationTime,

      cast('' as vblnr)  as PaymentDocNumber,
      cast('' as xblnr1) as CoupaInvoiceRef,
      _Data.segnam       as SegmentName,
      _Data.dtint2       as DataIntegerH,
      _Data.sdata        as DataH
}
where
  (
       _Record.credat >= $parameters.p_date
//    or _Record.upddat >= $parameters.p_date
  )
  and  _Record.direct = '1' //Outbound
  and  _Record.mestyp = 'PAYEXT'
  and  _Record.idoctp = 'PEXR2002'
  and ( _Record.status = '30' or _Record.status = '03' )
  and  _Record.rcvprn = 'ZCOUPA'
