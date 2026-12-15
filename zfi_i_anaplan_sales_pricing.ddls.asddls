//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002655
// TR:              DS2K917808
// Description:     Intermediate CDS View for Billing Doc.Pricing
//                  condition prices: ZGRV(Gross value), PN10(Net Sales w Tax), 
//                  ZMWS(Tax Amount), PNET(Net Sales w/o Tax)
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
@EndUserText.label: 'FBP_I_1023 View 4 ANAPLAN Sales(Pricing)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZFI_I_ANAPLAN_SALES_PRICING
 
//FULL_PRICE Final (Gross Value)
 as select from ZFI_ANAPLAN_SALES_PRICING_ITM  as _Pricing
  inner join ZSD_I_TVARVC_BASIC( p_varname : 'ZFBP_I_1023_GROSSVAL_CONDTY') as _GrossVal on _GrossVal.low = _Pricing.kschl

{
  key _Pricing.knumv,
  key _Pricing.kposn,
  key _Pricing.kschl,
  key _Pricing.stunr, 
  
      'GV'                       as ConditionTypeCategory,     //= Gross Value    
  cast(''    as vtxtk)           as ConditionText, 
      _Pricing.zaehk,   
      _Pricing.waerk,
      @Semantics.amount.currencyCode: 'waerk'
      _Pricing.kwert

}

//RETAIL SALES WITHOUT TAX (Net Amount)
union select from ZFI_ANAPLAN_SALES_PRICING_ITM  as _Pricing
   inner join ZSD_I_TVARVC_BASIC( p_varname : 'ZFBP_I_1023_NETVAL_CONDTY')   as _NetVal   on _NetVal.low   = _Pricing.kschl

{
  key _Pricing.knumv,
  key _Pricing.kposn,
  key _Pricing.kschl,
  key _Pricing.stunr, 

      'NV'                        as ConditionTypeCategory,      //= Net Value          
  cast(''    as vtxtk)           as ConditionText, 
      _Pricing.zaehk,   
      _Pricing.waerk,
      _Pricing.kwert

}
