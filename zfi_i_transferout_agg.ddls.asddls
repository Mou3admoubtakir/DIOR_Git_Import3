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
@AbapCatalog.sqlViewName: 'ZVFI_TRANOUT_AGG'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Transfer Out Aggregation'
define view ZFI_I_TRANSFEROUT_AGG
  with parameters
    p_start : budat,
    p_end   : budat
  as select from ZFI_I_TRANSFEROUT( p_start: $parameters.p_start , p_end: $parameters.p_end )
{
  key ACLedger,
  key ACCompanyCode,
  key ACMaterial,
  key ACPlant,
  key ACProfitCenter,
  key ACGLAccount,
  key ACSupplier,
      MaterialCurrency,
      MaterialBaseUnit,
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum( TransferOutQuantity ) as TransferOutQuantity,
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'MaterialCurrency'
      sum( TransferOutAmount )   as TransferOutAmount
}

group by
  ACLedger,
  ACCompanyCode,
  ACMaterial,
  ACPlant,
  ACProfitCenter,
  ACGLAccount,
  ACSupplier,
  MaterialCurrency,
  MaterialBaseUnit
