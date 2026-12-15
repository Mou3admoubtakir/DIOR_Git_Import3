/////////////////////////////////////////////////////////////////////////
//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-10-02
// RICEFW/Ref:      R_096 Report for Stock Equation
// Charm:           3000000680
// TR:              DS2K906638
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000874
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 10/28/2024
// Description: Add Signs to amounts and quantities
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000952
// TR: DS2K908338
// Developer: AEUS_EXT
// Date: 11/21/2024
// Description: Add cancellation check and movement type 647
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_RCPT_MATDOC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Receipt'

@Analytics: { dataCategory: #CUBE }
@Metadata: { ignorePropagatedAnnotations: true,
             allowExtensions: true }
@ObjectModel: {
                usageType: { sizeCategory: #XXL,
                dataClass:  #MIXED,
                serviceQuality: #D },
                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
                modelingPattern: #ANALYTICAL_CUBE }
@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
        viewType: #COMPOSITE }
define view ZFI_I_RECEIPT
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Acdoca
    left outer join  matdoc                                                                      as _Matdoc      on  _Matdoc.matnr = _Acdoca.Material
                                                                                                                 and _Matdoc.bukrs = _Acdoca.CompanyCode
                                                                                                                 and _Matdoc.prctr = _Acdoca.ProfitCenter
                                                                                                                 and _Matdoc.werks = _Acdoca.Plant
                                                                                                                 and _Matdoc.lifnr = _Acdoca.Supplier
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_RECEIPT_MOV' )                          as _ReceiptType on _ReceiptType.low = _Matdoc.bwart
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_DC_SUPPLIERS')                          as _Suppliers   on _Suppliers.low = _Matdoc.lifnr
{
  key _Acdoca.Ledger                                                                                       as ACLedger,
  key _Acdoca.CompanyCode                                                                                  as ACCompanyCode,
  key _Acdoca.Material                                                                                     as ACMaterial,
  key _Acdoca.Plant                                                                                        as ACPlant,
  key _Acdoca.ProfitCenter                                                                                 as ACProfitCenter,
  key _Acdoca.GLAccount                                                                                    as ACGLAccount,
  key _Acdoca.Supplier                                                                                     as ACSupplier,
      _Matdoc.waers                                                                                        as ReceiptInTransitCurr,
      _Matdoc.meins                                                                                        as MaterialBaseUnit,
      _Matdoc.header_counter                                                                               as HeaderCounter,
      _Matdoc.bukrs                                                                                        as MaterialCompanyCode,
      _Matdoc.prctr                                                                                        as MaterialProfitCenter,
      _Matdoc.matnr                                                                                        as Material,
      _Matdoc.bwart                                                                                        as MovementType,
      _Matdoc.budat                                                                                        as MaterialPostingDate,
      _Matdoc.lifnr                                                                                        as MaterialSupplier,
      _Matdoc.mblnr                                                                                        as MaterialDocument,
      _Matdoc.zeile                                                                                        as MaterialDocumentLine,
      _Matdoc.werks                                                                                        as MaterialPlant,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                                        as DCIndicator,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      _Matdoc.menge          as ReceiptQuantity,
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
                       else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end as ReceiptQuantity,

      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'ReceiptInTransitCurr'
      //      _Matdoc.dmbtr                                                                                        as ReceiptAmount
      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                       else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as ReceiptAmount
      // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end

union all

select distinct from ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start,
                                                        p_end: $parameters.p_end ) as _Acdoca
  left outer join    matdoc                                                        as _Matdoc      on  _Matdoc.matnr = _Acdoca.Material
                                                                                                   and _Matdoc.bukrs = _Acdoca.CompanyCode
                                                                                                   and _Matdoc.prctr = _Acdoca.ProfitCenter
                                                                                                   and _Matdoc.werks = _Acdoca.Plant
                                                                                                   and _Matdoc.lifnr = _Acdoca.Supplier
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_RECEIPT_MOV' )            as _ReceiptType on _ReceiptType.low = _Matdoc.bwart
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_DC_SUPPLIER1')            as _TransferIn1 on _TransferIn1.name = 'ZFI_DC_SUPPLIER1'
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_DC_SUPPLIER2')            as _TransferIn2 on _TransferIn2.name = 'ZFI_DC_SUPPLIER2'
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_DC_SUPPLIER3')            as _TransferIn3 on _TransferIn3.name = 'ZFI_DC_SUPPLIER3'
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_DC_SUPPLIER4')            as _TransferIn4 on _TransferIn4.name = 'ZFI_DC_SUPPLIER4'
  right outer join   ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_HK_DC' )                  as _Sites       on _Sites.low = _Matdoc.werks
{
  key _Acdoca.Ledger                                                                                             as ACLedger,
  key _Acdoca.CompanyCode                                                                                        as ACCompanyCode,
  key _Acdoca.Material                                                                                           as ACMaterial,
  key _Acdoca.Plant                                                                                              as ACPlant,
  key _Acdoca.ProfitCenter                                                                                       as ACProfitCenter,
  key _Acdoca.GLAccount                                                                                          as ACGLAccount,
  key _Acdoca.Supplier                                                                                           as ACSupplier,
      _Matdoc.waers                                                                                              as ReceiptInTransitCurr,
      _Matdoc.meins                                                                                              as MaterialBaseUnit,
      _Matdoc.header_counter                                                                                     as HeaderCounter,
      _Matdoc.bukrs                                                                                              as MaterialCompanyCode,
      _Matdoc.prctr                                                                                              as MaterialProfitCenter,
      _Matdoc.matnr                                                                                              as Material,
      _Matdoc.bwart                                                                                              as MovementType,
      _Matdoc.budat                                                                                              as MaterialPostingDate,
      _Matdoc.lifnr                                                                                              as MaterialSupplier,
      _Matdoc.mblnr                                                                                              as MaterialDocument,
      _Matdoc.zeile                                                                                              as MaterialDocumentLine,
      _Matdoc.werks                                                                                              as MaterialPlant,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                                              as DCIndicator,
      //      _Matdoc.menge          as ReceiptQuantity,
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
                             else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end as ReceiptQuantity,

      //      _Matdoc.dmbtr          as ReceiptAmount
      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                       else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end       as ReceiptAmount

      // End of AEUS_EXT 3000000874
}
where
        _Matdoc.budat    > $parameters.p_start
  and   _Matdoc.budat    <= $parameters.p_end
  and(
        _Acdoca.Supplier <> _TransferIn1.low
    and _Matdoc.lifnr    <> _TransferIn1.low
  )
  and(
        _Acdoca.Supplier <> _TransferIn2.low
    and _Matdoc.lifnr    <> _TransferIn2.low
  )
  and(
        _Acdoca.Supplier <> _TransferIn3.low
    and _Matdoc.lifnr    <> _TransferIn3.low
  )
  and(
        _Acdoca.Supplier <> _TransferIn4.low
    and _Matdoc.lifnr    <> _TransferIn4.low
  )
    //Start of AEUS_EXT 3000000952
  and _Matdoc.cancelled <> 'X'
  //End of AEUS_EXT 3000000952
