@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Latest PO GR Date and Quantity'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_LASTPURCHASEDATE_BASIC
  with parameters
    P_KeyDate : datum
  as select from ZFI_I_POGR_LINES_BASIC( P_KeyDate: $parameters.P_KeyDate )      as gr
    inner join   ZFI_I_LAST_GR_MAXDATE_BASIC( P_KeyDate: $parameters.P_KeyDate ) as latest on  latest.Material       = gr.Material
                                                                                           and latest.Plant          = gr.Plant
                                                                                           and latest.MaxPostingDate = gr.PostingDate

{
  key gr.Material,
  key gr.Plant,

      // Pos 17: Last Purchase Date (MAX Posting Date)
      @EndUserText.label: 'Last Purchase Date'
      latest.MaxPostingDate     as LastPurchaseDate,

      // Pos 18: Last GR Quantity (Sum of quantities on latest date)
      @EndUserText.label: 'Last GR Quantity'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum( gr.Quantity ) as LastGRQuantity,

      gr.BaseUnit
}
group by
  gr.Material,
  gr.Plant,
  latest.MaxPostingDate,
  gr.BaseUnit
