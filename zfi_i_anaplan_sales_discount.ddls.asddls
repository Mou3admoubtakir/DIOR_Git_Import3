//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002655
// TR:              DS2K917808
// Description:     Basic CDS View for the Discount Reason
//                  (Amount & Description)
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Jira:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
// Charm:       3000002956
// TR:          DS2K920001, DS2K920007
// Jira:        STF-1012
// Developer:   HCOL_EXT
// Date:        2026.07.01
// Description: Handle discount net amount (no longer Gross amount)
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FBP_I_1023 Basic View for ANAPLAN Sales'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}

define view entity ZFI_I_ANAPLAN_SALES_DISCOUNT
//  as select from    I_BillingDocumentBasic                                         as _Header
// 
//    inner join      prcd_elements                                                  as _Pricing  on _Header.PricingDocument = _Pricing.knumv
// 
//    inner join      t685                                                           as _Cond     on  _Cond.kvewe    = 'A'
//                                                                                                and _Cond.kappl    = 'V'
//                                                                                                and _Pricing.kschl = _Cond.kschl
// 
//    left outer join t685t                                                          as _CondTxt  on  _CondTxt.spras = 'E'
//                                                                                                and _CondTxt.kvewe = 'A'
//                                                                                                and _Cond.kappl    = _CondTxt.kappl
//                                                                                                and _Cond.kschl    = _CondTxt.kschl
// 
////    left outer join ZSD_I_TVARVC_BASIC( p_varname : 'ZFBP_I_1023_MARKDOWN_CONDTY') as _MarkDown on _Pricing.kschl = _MarkDown.low
//{
//  key _Pricing.knumv                           as PricingDocument,
//  key _Pricing.kposn                           as PricingDocumentItem,
//      _Pricing.kschl                           as ConditionType,
////      _MarkDown.low                            as MarkdownConditionType,
//      _CondTxt.vtext                           as ConditionTypeText,
// 
//      _Pricing.waerk                           as Currency,
//      @Semantics.amount.currencyCode: 'Currency'
//      cast(_Pricing.kwert as abap.dec( 23,3 )) as ConditionAmount
// 
//}
//where
//      _Pricing.kappl         =  'V'
//  and ( 
//        left(_Pricing.kschl,2) =  'MD'  or      //Discount
//        left(_Pricing.kschl,3) =  'ZED'         //Discount of ECommerce billings
//      )
//  and _Pricing.kwert         <> 0.00

//TEST V2 //+HCOL_EXT - STF-1012 -------------------------------------------------------------------------------------------
//---------------------------------
//Discounts without Tax
//---------------------------------
  as select from    I_BillingDocumentBasic                                         as _Header

    inner join      prcd_elements                                                  as _Pricing  on _Header.PricingDocument = _Pricing.knumv

    inner join ZSD_I_TVARVC_BASIC( p_varname : 'ZFBP_I_1023_DISCOUNT_CONDTY')      as _CondWithoutTax  on _Pricing.kschl = _CondWithoutTax.low            

    inner join      t685                                                           as _Cond     on  _Cond.kvewe    = 'A'
                                                                                                and _Cond.kappl    = 'V'
                                                                                                and _Pricing.kschl = _Cond.kschl

    left outer join t685t                                                          as _CondTxt  on  _CondTxt.spras = 'E'
                                                                                                and _CondTxt.kvewe = 'A'
                                                                                                and _Cond.kappl    = _CondTxt.kappl
                                                                                                and _Cond.kschl    = _CondTxt.kschl
{
  key _Pricing.knumv                           as PricingDocument,
  key _Pricing.kposn                           as PricingDocumentItem,
      _Pricing.kschl                           as ConditionType,
      _CondTxt.vtext                           as ConditionTypeText,
       ''                                      as WithTaxIndicator,
      _Pricing.waerk                           as Currency,
      @Semantics.amount.currencyCode: 'Currency'
      cast(_Pricing.kwert as abap.dec( 23,3 )) as ConditionAmount

}
where
      _Pricing.kappl         =  'V'      
  and _Pricing.kwert         <> 0.00
  
//---------------------------------
//Discounts with Tax
//---------------------------------
  union select from    I_BillingDocumentBasic                                      as _Header

    inner join      prcd_elements                                                  as _Pricing  on _Header.PricingDocument = _Pricing.knumv

    inner join ZSD_I_TVARVC_BASIC( p_varname : 'ZFBP_I_1023_DISCOUNT_CONDTY_TX')   as _CondWithTax     on _Pricing.kschl = _CondWithTax.low                
    inner join      t685                                                           as _Cond     on  _Cond.kvewe    = 'A'
                                                                                                and _Cond.kappl    = 'V'
                                                                                                and _Pricing.kschl = _Cond.kschl

    left outer join t685t                                                          as _CondTxt  on  _CondTxt.spras = 'E'
                                                                                                and _CondTxt.kvewe = 'A'
                                                                                                and _Cond.kappl    = _CondTxt.kappl
                                                                                                and _Cond.kschl    = _CondTxt.kschl
{
  key _Pricing.knumv                           as PricingDocument,
  key _Pricing.kposn                           as PricingDocumentItem,
      _Pricing.kschl                           as ConditionType,
      _CondTxt.vtext                           as ConditionTypeText,
       'X'                                      as WithTaxIndicator,
       
      _Pricing.waerk                           as Currency,
      cast(_Pricing.kwert as abap.dec( 23,3 )) as ConditionAmount

}
where
      _Pricing.kappl         =  'V'      
  and _Pricing.kwert         <> 0.00
