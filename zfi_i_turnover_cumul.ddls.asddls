@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Intent Report: Turnover_Cumul bseg'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_Turnover_Cumul
  with parameters

    p_year        : gjahr,
    p_CompanyCode : bukrs
  as select from bseg as _bseg
  association [0..1] to I_AccountingDocument as _AccountingDocumentHeader on  _AccountingDocumentHeader.CompanyCode        = _bseg.bukrs
                                                                          and _AccountingDocumentHeader.AccountingDocument = _bseg.belnr
                                                                          and _AccountingDocumentHeader.FiscalYear         = _bseg.gjahr
{
  key _bseg.bukrs                            as CompanyCode,
  key _bseg.gjahr                            as FiscalYear,
      _bseg.gkart                            as OffstAcctType,
      _bseg.gkont                            as offsettingAccnt,
      _bseg.h_bldat                          as PostingDate,     
      cast(concat('0', SUBSTRING (_bseg.h_bldat  ,5,2)) as abap.char( 3)) as PostingPeriod,
      _AccountingDocumentHeader.Currency     as Currency,
      @Semantics.amount.currencyCode:'Currency'
      @Aggregation.default: #SUM
      case when ( (_bseg.gkart = 'K' and (_bseg.bschl = '31' or _bseg.bschl = '22' or _bseg.bschl = '34' ) ) or
                  (_bseg.gkart = 'D' and (_bseg.bschl = '01' or _bseg.bschl = '12' or _bseg.bschl = '04' ) ) )
            then  sum(_bseg.wrbtr)
        end                                  as Invoices,

      @Semantics.amount.currencyCode:'Currency'
      @Aggregation.default: #SUM
      case when ( (_bseg.gkart = 'K' and (_bseg.bschl = '21' or _bseg.bschl = '32' or _bseg.bschl = '24' ) ) or
                (_bseg.gkart = 'D' and (_bseg.bschl = '02' or _bseg.bschl = '11' or _bseg.bschl = '14' ) ) )
          then

                     sum(_bseg.wrbtr) * -1

      end                                    as CreditNote


}
where
           _bseg.bukrs = $parameters.p_CompanyCode
  and      _bseg.gjahr = $parameters.p_year
  // todo enhance the where condition
  and(
    (
           _bseg.gkart = 'K'
      and(
           _bseg.bschl = '31'
        or _bseg.bschl = '22'
        or _bseg.bschl = '34'
      )
    )
    or(
           _bseg.gkart = 'D'
      and(
           _bseg.bschl = '01'
        or _bseg.bschl = '12'
        or _bseg.bschl = '04'
      )
    )
    or(
           _bseg.gkart = 'K'
      and(
           _bseg.bschl = '21'
        or _bseg.bschl = '32'
        or _bseg.bschl = '24'
      )
    )
    or(
           _bseg.gkart = 'D'
      and(
           _bseg.bschl = '02'
        or _bseg.bschl = '11'
        or _bseg.bschl = '14'
      )
    )
  )
group by
  _bseg.bukrs,
  _bseg.gjahr,
  _bseg.gkart,
  _bseg.gkont,
  _bseg.bschl,
  _bseg.h_monat,
  _AccountingDocumentHeader.Currency,
  _bseg.h_bldat
