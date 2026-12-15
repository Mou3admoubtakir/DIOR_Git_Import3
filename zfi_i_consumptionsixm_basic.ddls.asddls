@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption Last 6 Months'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_CONSUMPTIONSIXM_BASIC 
 with parameters 
    P_KeyDate : datum
   as select from I_MaterialDocumentItem
{
    key Material,
    key Plant,
    key Batch,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum( QuantityInBaseUnit ) as ConsumptionLastsixmonths,

      MaterialBaseUnit
}
where
      GoodsMovementType = '261'
  and PostingDate between
      dats_add_months( $parameters.P_KeyDate, -6, 'NULL' )
      and $parameters.P_KeyDate

group by
      Material,
      Plant,
      Batch,
      MaterialBaseUnit
