@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Active PO GR 101 Lines'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_POGR_LINES_BASIC
  with parameters 
  P_KeyDate : datum 
  as select from I_PurchaseOrderHistoryAPI01 as gr 
  
  // 1. Join Standard Released CDS View for EKPO (Item Master Data)
    inner join   I_PurchaseOrderItemAPI01   as po  on  po.PurchaseOrder     = gr.PurchaseOrder
                                                   and po.PurchaseOrderItem = gr.PurchaseOrderItem

    // 2. Left Outer Join Standard Released CDS View for EKBE to find reversals (102/106)
    left outer join I_PurchaseOrderHistoryAPI01 as rev 
    on  rev.PurchaseOrder                 = gr.PurchaseOrder
    and rev.PurchaseOrderItem             = gr.PurchaseOrderItem
    and rev.ReferenceDocument             = gr.PurchasingHistoryDocument
    and rev.ReferenceDocumentItem         = gr.PurchasingHistoryDocumentItem
    and rev.ReferenceDocumentFiscalYear   = gr.PurchasingHistoryDocumentYear
    and rev.PurchasingHistoryCategory     = '1' // Goods Receipt
    and ( rev.GoodsMovementType = '102' or rev.GoodsMovementType = '106' )
  
{
     key po.Material                                       as Material,
     key po.Plant                                          as Plant,
     key gr.PurchaseOrder                                  as PurchaseOrder,
     key gr.PurchaseOrderItem                              as PurchaseOrderItem,
     key gr.PurchasingHistoryDocument                      as MaterialDocument,
     key gr.PurchasingHistoryDocumentItem                  as MaterialDocumentItem,
     key gr.PurchasingHistoryDocumentYear                  as MaterialDocumentYear,
      gr.PostingDate                                       as PostingDate,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      gr.QuantityInBaseUnit                             as Quantity,

      gr.BaseUnit                                       as BaseUnit
}
where
      gr.PurchasingHistoryCategory = '1' // Goods Receipt
  and gr.GoodsMovementType         = '101'
  and gr.PostingDate              <= $parameters.P_KeyDate
  // 3. Keep only lines that were NOT reversed
  and rev.PurchasingHistoryDocument is null
