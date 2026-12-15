//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002655
// TR:              DS2K917808
// Description:     Basic CDS View for Billing Doc.Pricing
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FBP_I_1023 Basic View for ANAPLAN Sales'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #S,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_ANAPLAN_SALES_PRICING_ITM
//  with parameters
//    p_kschl : kscha

  as select from prcd_elements as _Pricing

{
  key _Pricing.knumv,
  key _Pricing.kposn,
  key _Pricing.kschl,
  key _Pricing.stunr,
      _Pricing.zaehk,
      _Pricing.waerk,

      @Semantics.amount.currencyCode: 'waerk'
      _Pricing.kwert

} where _Pricing.kwert <> 0.00
