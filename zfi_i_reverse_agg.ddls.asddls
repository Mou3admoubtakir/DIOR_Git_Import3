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
// Charm:
// TR:
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_REVERSE_AGG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Reverse Aggregation'
define view ZFI_I_REVERSE_AGG
  with parameters
    p_start : budat,
    p_end   : budat
  as select from ZFI_I_REVERSE( p_start: $parameters.p_start , p_end: $parameters.p_end ) as _Reverse
  association [1..1] to I_Material as _Material on _Material.Material = _Reverse.ACMaterial
{
  key _Reverse.ACLedger,
  key _Reverse.ACCompanyCode,
  key _Reverse.ACMaterial,
  key _Reverse.ACPlant,
  key _Reverse.ACProfitCenter,
  key _Reverse.ACGLAccount,
  key _Reverse.ACSupplier,
      _Reverse.ReceiptInTransitCurr,
      case when _Reverse.MaterialBaseUnit = '' or  _Reverse.MaterialBaseUnit is null then _Material.MaterialBaseUnit
          else _Reverse.MaterialBaseUnit end as MaterialBaseUnit,

      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum( _Reverse.ReverseQuantity )        as ReverseQuantity,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'ReceiptInTransitCurr'
      sum ( _Reverse.ReverseAmount )         as ReverseAmount,

      _Material
}

group by
  ACLedger,
  ACCompanyCode,
  ACMaterial,
  ACPlant,
  ACProfitCenter,
  ACGLAccount,
  ACSupplier,
  ReceiptInTransitCurr,
  MaterialBaseUnit,
  _Material.MaterialBaseUnit
