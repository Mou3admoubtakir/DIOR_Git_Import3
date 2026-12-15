@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Inventory Depr Last Consumption Date'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_LSTCONSUMPTIONDATE_BASIC
with parameters
    P_KeyDate : datum
  as select from I_MaterialDocumentItem
{
  key Material,
  key Plant,
  key Batch,
      max( PostingDate ) as LastConsumptionDate
}
where
  GoodsMovementType = '261' 
  and PostingDate       <= $parameters.P_KeyDate
group by
  Material,
  Plant,
  Batch
