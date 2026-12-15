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
// Revision History-----------------------------------------------------
// Charm: 3000000992 
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 11/29/2024
// Description: DPO-11124 - Add movement types, replace Transaction with global
//              currency.
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_I_REVERSE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Reverse'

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

define view ZFI_I_REVERSE
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Reverse
    left outer join  matdoc                                                                      as _Matdoc      on  _Matdoc.matnr = _Reverse.Material
                                                                                                                 and _Matdoc.bukrs = _Reverse.CompanyCode
                                                                                                                 and _Matdoc.prctr = _Reverse.ProfitCenter
                                                                                                                 and _Matdoc.werks = _Reverse.Plant
                                                                                                                 and _Matdoc.lifnr = _Reverse.Supplier
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_RETURN_MOV' )                           as _ReverseType on _ReverseType.low = _Matdoc.bwart
{
  key _Reverse.Ledger                                                                          as ACLedger,
  key _Reverse.CompanyCode                                                                     as ACCompanyCode,
  key _Reverse.Material                                                                        as ACMaterial,
  key _Reverse.Plant                                                                           as ACPlant,
  key _Reverse.ProfitCenter                                                                    as ACProfitCenter,
  key _Reverse.GLAccount                                                                       as ACGLAccount,
  key _Reverse.Supplier                                                                        as ACSupplier,
      _Matdoc.waers                                                                            as ReceiptInTransitCurr,
      _Matdoc.header_counter                                                                   as HeaderCounter,
      _Matdoc.bukrs                                                                            as MaterialCompanyCode,
      _Matdoc.prctr                                                                            as MaterialProfitCenter,
      _Matdoc.matnr                                                                            as Material,
      _Matdoc.bwart                                                                            as MovementType,
      _Matdoc.budat                                                                            as MaterialPostingDate,
      _Matdoc.lifnr                                                                            as MaterialSupplier,
      _Matdoc.mblnr                                                                            as MaterialDocument,
      _Matdoc.zeile                                                                            as MaterialDocumentLine,
      _Matdoc.werks                                                                            as MaterialPlant,
      _Matdoc.umwrk                                                                            as MaterialIssuePlant,
      _Matdoc.meins                                                                            as MaterialBaseUnit,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                            as DCIndicator,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      //      cast(_Matdoc.menge as menge_d preserving type )  as ReverseQuantity,
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
           else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end as ReverseQuantity,

      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'ReceiptInTransitCurr'
      //      cast(_Matdoc.dmbtr as dmbtr_cs preserving type )                                         as ReverseAmount
      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
           else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as ReverseAmount
      // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
  //Start of AEUS_EXT 3000000952
  //and _Matdoc.cancelled <> 'X'
  //End of AEUS_EXT 3000000952
union all

select from        ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Reverse
  left outer join  matdoc                                                                      as _Matdoc       on  _Matdoc.matnr = _Reverse.Material
                                                                                                                and _Matdoc.bukrs = _Reverse.CompanyCode
                                                                                                                and _Matdoc.prctr = _Reverse.ProfitCenter
                                                                                                                and _Matdoc.werks = _Reverse.Plant
                                                                                                                and _Matdoc.lifnr = _Reverse.Supplier
  right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_TRANSFEROUT_MOV' )                      as _ReverseType  on _ReverseType.low = _Matdoc.bwart
  right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_HK_DC' )                                as _ReversePlant on  _ReversePlant.low <> _Matdoc.werks
                                                                                                                and _ReversePlant.low =  _Matdoc.umwrk
{
  key _Reverse.Ledger                                                                                            as ACLedger,
  key _Reverse.CompanyCode                                                                                       as ACCompanyCode,
  key _Reverse.Material                                                                                          as ACMaterial,
  key _Reverse.Plant                                                                                             as ACPlant,
  key _Reverse.ProfitCenter                                                                                      as ACProfitCenter,
  key _Reverse.GLAccount                                                                                         as ACGLAccount,
  key _Reverse.Supplier                                                                                          as ACSupplier,
      _Matdoc.waers                                                                                              as ReceiptInTransitCurr,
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
      _Matdoc.umwrk                                                                                              as MaterialIssuePlant,
      _Matdoc.meins                                                                                              as MaterialBaseUnit,
      // Start of AEUS_EXT 3000000874
      _Matdoc.shkzg                                                                                              as DCIndicator,

      //      _Matdoc.menge          as ReverseQuantity,
      //      _Matdoc.dmbtr          as ReverseAmount
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
           else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end                   as ReverseQuantity,

      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                             else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as ReverseAmount
      // End of AEUS_EXT 3000000874
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
    //Start of AEUS_EXT 3000000952
  and _Matdoc.cancelled <> 'X'

union all
select from        ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Reverse
  left outer join  matdoc                                                                      as _Matdoc       on  _Matdoc.matnr = _Reverse.Material
                                                                                                                and _Matdoc.bukrs = _Reverse.CompanyCode
                                                                                                                and _Matdoc.prctr = _Reverse.ProfitCenter
                                                                                                                and _Matdoc.werks = _Reverse.Plant
                                                                                                                and _Matdoc.lifnr = _Reverse.Supplier
  right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_REVERSE_MOV' )                      as _ReverseType  on _ReverseType.low = _Matdoc.bwart
  
{
  key _Reverse.Ledger                                                                                            as ACLedger,
  key _Reverse.CompanyCode                                                                                       as ACCompanyCode,
  key _Reverse.Material                                                                                          as ACMaterial,
  key _Reverse.Plant                                                                                             as ACPlant,
  key _Reverse.ProfitCenter                                                                                      as ACProfitCenter,
  key _Reverse.GLAccount                                                                                         as ACGLAccount,
  key _Reverse.Supplier                                                                                          as ACSupplier,
      _Matdoc.waers                                                                                              as ReceiptInTransitCurr,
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
      _Matdoc.umwrk                                                                                              as MaterialIssuePlant,
      _Matdoc.meins                                                                                              as MaterialBaseUnit,
      _Matdoc.shkzg                                                                                              as DCIndicator,
      case when _Matdoc.menge = 0 or _Matdoc.menge is null then 0
           else case _Matdoc.shkzg when 'H' then _Matdoc.menge * -1 else _Matdoc.menge end end                   as ReverseQuantity,

      case when _Matdoc.dmbtr = 0 or _Matdoc.dmbtr is null then 0
                             else case _Matdoc.shkzg when 'H' then _Matdoc.dmbtr * -1 else _Matdoc.dmbtr end end as ReverseAmount
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
  and _Matdoc.cancelled <> 'X'
  //End of AEUS_EXT 3000000952
