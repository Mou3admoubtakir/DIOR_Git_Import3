@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Production Order Requirements'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_INVREQUIREMENT_BASIC
  as select from I_ProductionOrderComponent as resb
  //inner join I_ManufacturingOrderItem as afpo
{
  key resb.Material,
  key resb.Plant,
  //key resb.ProductionPlant,
  key resb.Batch,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      sum( resb.RequiredQuantity - resb.WithdrawnQuantity ) as RequirementQuantity,

      resb.BaseUnit
}
where
      //resb.ReservationIsFinallyIssued = ''
  ( resb.RequiredQuantity - resb.WithdrawnQuantity ) > 0
group by
  resb.Material,
  resb.Plant,
  //resb.ProductionPlant,
  resb.Batch,
  resb.BaseUnit
