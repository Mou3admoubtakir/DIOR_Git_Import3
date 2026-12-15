//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002655
// TR:              DS2K917808
// Description:     Consumption CDS View for Billing Data
//                  called from Abap Program "ZFI_1023_ANAPLAN_SALES"
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
// Charm:       3000003106
// TR:          DS2K920861
// Developer:   HCOL_EXT
// Date:        2026-08-17
// Description: Add new field "Cancelled" (VBRK-FLSTO) to the output
// list
//----------------------------------------------------------------------
// Charm:       3000003351
// TR:          DS2K922519
// Developer:   HCOL_EXT
// Date:        2026-10-30
// Description: Add new field "Moving Average Price" to the 
// output list (see CDS view ZSD_I_STOCKSNAP_COMP_NEW)
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FBP_I_1023 Consumpt.View 4 ANAPLAN Sales'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity ZFI_C_ANAPLAN_SALES 
as select from ZFI_I_ANAPLAN_SALES as _Doc

{

  key _Doc.BillingDocumentType                                                                                      as BillingDocumentType,
  key _Doc.CompanyCode                                                                                              as CompanyCode,
  key _Doc.TransactionDate                                                                                          as TransactionDate,
  key _Doc.BillingDocument                                                                                          as BillingDocument,
  key _Doc.BillingDocumentItem                                                                                      as BillingDocumentItem,
      _Doc.PricingDocument                                                                                          as PricingDocument,
      _Doc.TransactionId                                                                                            as TransactionId,
      _Doc.StoreRegister                                                                                            as StoreRegister,
      _Doc.Store                                                                                                    as Store,
      _Doc.ReceivingSite                                                                                            as ReceivingSite,
      _Doc.TransactionCEGID                                                                                         as TransactionCEGID,
      _Doc.ProductType                                                                                              as ProductType,
      _Doc.MerchendisingCategoryCode                                                                                as MerchendisingCategoryCode,
      _Doc.MerchendisingCategoryName                                                                                as MerchendisingCategoryName,

      @EndUserText.label: 'ProdHCode1'
      max(_Doc.ProductHierarchyLevelCode1)                                                                          as ProductHierarchyCodeL1,
      max(_Doc.ProductHierarchyLevelName1)                                                                          as ProductHierarchyNameL1,
      @EndUserText.label: 'ProdHCode2'
      max(_Doc.ProductHierarchyLevelCode2)                                                                          as ProductHierarchyCodeL2,
      max(_Doc.ProductHierarchyLevelName2)                                                                          as ProductHierarchyNameL2,
      @EndUserText.label: 'ProdHCode3'
      max(_Doc.ProductHierarchyLevelCode3)                                                                          as ProductHierarchyCodeL3,
      max(_Doc.ProductHierarchyLevelName3)                                                                          as ProductHierarchyNameL3,
      @EndUserText.label: 'ProdHCode4'
      max(_Doc.ProductHierarchyLevelCode4)                                                                          as ProductHierarchyCodeL4,
      max(_Doc.ProductHierarchyLevelName4)                                                                          as ProductHierarchyNameL4,


      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      _Doc.BillingQuantity                                                                                          as BillingQuantity,
      _Doc.BillingQuantityUnit                                                                                      as BillingQuantityUnit,

      //Discount --------------------------------------------------------------------------------
      cast(0 as abap.dec( 23,3 ))                                                                                   as DiscountAmount1,
      cast('' as vtxtk)                                                                                             as DiscountText1,

      cast(0 as abap.dec( 23,3 ))                                                                                   as DiscountAmount2,
      cast('' as vtxtk)                                                                                             as DiscountText2,

      //Pricing --------------------------------------------------------------------------------
      _Doc.Currency,
  
      max(_Doc.GrossValue )                                                                                         as GrossAmount,
 
      max(_Doc.RetailSalesWithoutTax)                                                                               as RetailSalesWithoutTax,

      cast(0 as abap.dec( 23,3 ))                                                                                   as TotalDiscountWithoutTax,           //Total Discount (Markdown & Discount)
 
      cast(max(_Doc.NetSalesWithoutTax) as abap.dec( 23,3 )) + cast(max(_Doc.TaxAmount) as abap.dec( 23,3 ))        as NetSalesWithTax,

      cast(max(_Doc.TaxAmount) as abap.dec( 23,3 ))                                                                 as TaxAmount,

      cast(max(_Doc.NetSalesWithoutTax) as abap.dec( 23,3 ))                                                        as NetSalesWithoutTax,           
 
      max(_Doc.ClientId)                                                                                            as ClientId,
      max(_Doc.LastSeason)                                                                                          as LastSeason,
      max(_Doc.Cancelled)                                                                                           as Cancelled,                          //+HCOL_EXT STF-1064
      
      cast(max(MovingAveragePrice) as abap.dec( 23,3 ))                                                             as MovingAveragePrice                  //+HCOL_EXT STF-1116
}

group by
  _Doc.BillingDocument,
  _Doc.BillingDocumentType,
  _Doc.CompanyCode,
  _Doc.BillingDocumentItem,
  _Doc.PricingDocument,
  _Doc.TransactionId,
  _Doc.StoreRegister,
  _Doc.Store,
  _Doc.ReceivingSite,
  _Doc.TransactionCEGID,
  _Doc.TransactionDate,
  _Doc.ProductType,
  _Doc.MerchendisingCategoryCode,
  _Doc.MerchendisingCategoryName,

  _Doc.BillingQuantity,
  _Doc.BillingQuantityUnit,

  _Doc.Currency;

