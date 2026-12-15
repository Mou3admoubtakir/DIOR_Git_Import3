//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002655
// TR:              DS2K917808
// Description:     Intermediat CDS View for Billing Doc.Pricing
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
// output list (see CDS ZSD_I_STOCKMOVE_COMP)
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FBP_I_1023 Composit.view 4 ANAPLAN Sales'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity ZFI_I_ANAPLAN_SALES
  as select from    I_BillingDocumentBasic         as _Header

    left outer join I_BillingDocumentItemBasic     as _Item       on _Header.BillingDocument = _Item.BillingDocument

  //Pricing
    left outer join ZFI_I_ANAPLAN_SALES_PRICING    as _Price      on  _Header.PricingDocument   = _Price.knumv
                                                                  and _Item.BillingDocumentItem = _Price.kposn

  //Product Hierarchy
    left outer join ZFI_I_ANAPLAN_PRODH_ITEM       as _ProdH      on  _Item.BillingDocument     = _ProdH.BillingDocument
                                                                  and _Item.BillingDocumentItem = _ProdH.BillingDocumentItem
  //Product Group Text
    left outer join I_ProductGroupText             as _ProdGpTxt  on  _Item.ProductGroup  = _ProdGpTxt.MaterialGroup
                                                                  and _ProdGpTxt.Language = 'E'
  //Profit Center Text
    left outer join I_ProfitCenterText             as _PCenterTxt on  _PCenterTxt.Language        = 'E'
                                                                  and _Item.ControllingArea       = _PCenterTxt.ControllingArea
                                                                  and _Item.ProfitCenter          = _PCenterTxt.ProfitCenter
                                                                  and _PCenterTxt.ValidityEndDate = '99991231'
  //Header Texts of Billing Document
    left outer join ZFI_I_ANAPLAN_BILLING_HEAD_TXT as _HeaderTxt  on _HeaderTxt.BillingDocument = _Header.BillingDocument

  //Last Season
    left outer join acdoca                         as _AccDoc     on  _AccDoc.rldnr              = '0L'
                                                                  and _Header.CompanyCode        = _AccDoc.rbukrs
                                                                  and _Header.FiscalYear         = _AccDoc.gjahr
                                                                  and _Header.AccountingDocument = _AccDoc.belnr
                                                                  and _AccDoc.awtyp              = 'VBRK'
                                                                  and _AccDoc.awref              = ltrim(_Header.BillingDocument, '0')                                                                                                             //(ALPHA = OUT)
                                                                  and _Item.BillingDocumentItem  = _AccDoc.awitem //(SAP Internal format)
  //Sales Document: Sold-To Party
    left outer join vbpa                           as _Partnr     on  _Partnr.vbeln = _Header.BillingDocument
                                                                  and _Partnr.posnr = '000000'
                                                                  and _Partnr.parvw = 'AG'
//Begin of insertion - HCOL_EXT - STF-1116 - DS2K922519 
//Material Valuation: Moving Average Price 
    left outer join Mbv_Mbew                       as _MatVal     on  _MatVal.matnr = _Item.Material
                                                                  and _MatVal.bwkey = _Item.Plant
                                                                  and _MatVal.bwtar = ' '
//End of insertion - HCOL_EXT - STF-1116 - DS2K922519                                                                   
{
  key _Header.BillingDocument,
  key _Header.BillingDocumentType,
  key _Header.CompanyCode,
  key _Item.BillingDocumentItem,
      _Header.PricingDocument,
      concat($projection.billingdocument,concat('/',concat(_Item.BillingDocumentItem,concat('/',substring(_Item._BillingDocumentBasic.BillingDocumentDate,3,4))))) as TransactionId,
      _Item.ControllingArea,
      _Item.ProfitCenter                                                                                                                                           as StoreRegister,
      _PCenterTxt.ProfitCenterName                                                                                                                                 as Store,
      _Partnr.kunnr                                                                                                                                                as ReceivingSite,
      _Item._BillingDocumentBasic.DocumentReferenceID                                                                                                              as TransactionCEGID,
      _Item._BillingDocumentBasic.BillingDocumentDate                                                                                                              as TransactionDate,
      _Item._Product.ProductType,
      _Item.ProductGroup                                                                                                                                           as MerchendisingCategoryCode,
      _ProdGpTxt.MaterialGroupName                                                                                                                                 as MerchendisingCategoryName,

      //Product Hierarchy ------------------------------------------------------------------------
      case when _ProdH.ProductHierarchyNodeLevel = '1' then _ProdH.ProductHierarchyNode     else '' end                                                            as ProductHierarchyLevelCode1,
      case when _ProdH.ProductHierarchyNodeLevel = '1' then _ProdH.ProductHierarchyNodeText else '' end                                                            as ProductHierarchyLevelName1,

      case when _ProdH.ProductHierarchyNodeLevel = '2' then _ProdH.ProductHierarchyNode     else '' end                                                            as ProductHierarchyLevelCode2,
      case when _ProdH.ProductHierarchyNodeLevel = '2' then _ProdH.ProductHierarchyNodeText else '' end                                                            as ProductHierarchyLevelName2,

      case when _ProdH.ProductHierarchyNodeLevel = '3' then _ProdH.ProductHierarchyNode     else '' end                                                            as ProductHierarchyLevelCode3,
      case when _ProdH.ProductHierarchyNodeLevel = '3' then _ProdH.ProductHierarchyNodeText else '' end                                                            as ProductHierarchyLevelName3,

      case when _ProdH.ProductHierarchyNodeLevel = '4' then _ProdH.ProductHierarchyNode     else '' end                                                            as ProductHierarchyLevelCode4,
      case when _ProdH.ProductHierarchyNodeLevel = '4' then _ProdH.ProductHierarchyNodeText else '' end                                                            as ProductHierarchyLevelName4,

      _Item.BillingQuantityUnit,
      
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      _Item.BillingQuantity,

      //Condition Price -------------------------------------------------------------------------
      _Price.waerk                                                                                                                                                 as Currency,
      @Semantics.amount.currencyCode: 'Currency'
      case when _Price.ConditionTypeCategory  = 'GV' then cast(_Price.kwert as abap.dec(23,3)) else cast( -9999999999999999999.999 as abap.dec(23,3)) end          as GrossValue,               //Gross Amount

      case when _Price.ConditionTypeCategory  = 'NV' then cast(_Price.kwert as abap.dec(23,3)) else cast( -9999999999999999999.999 as abap.dec(23,3)) end          as RetailSalesWithoutTax,    //Net Amount

      cast(_Item.TaxAmount as abap.dec(23,3))                                                                                                                      as TaxAmount,                //Tax Amount

      cast(_Item.NetAmount as abap.dec(23,3))                                                                                                                      as NetSalesWithoutTax,       //Discounted Net amount

      _HeaderTxt.ClientId,
      _AccDoc.wwlsn_pa                                                                                                                                             as LastSeason,
      _Header.BillingDocumentIsCancelled                                                                                                                           as Cancelled,                 //+HCOL_EXT STF-1064
      
      @Semantics.amount.currencyCode: 'Currency'
      cast(_MatVal.verpr as abap.dec(23,3))                                                                                                                        as MovingAveragePrice         //+HCOL_EXT STF-1116

}
