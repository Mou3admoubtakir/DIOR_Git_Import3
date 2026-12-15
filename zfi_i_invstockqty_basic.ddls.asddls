@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View: Stocked Quantity'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_INVSTOCKQTY_BASIC 
    as select from nsdm_e_mchb as mchb
{
    key mchb.matnr                                        as Material,
    key mchb.werks                                        as Plant,
    key mchb.lgort                                        as StorageLocation,
    key mchb.charg                                        as Batch,
        mchb.sgt_scat                                     as BatchSegment,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( 
        coalesce(mchb.clabs, 0) +
        coalesce(mchb.cinsm, 0) +
        coalesce(mchb.ceinm, 0) +
        coalesce(mchb.cspem, 0) +
        coalesce(mchb.cretm, 0) 
        as abap.quan( 13, 3 ) )                       as StockedQuantity,
 
      cast( '' as meins ) as BaseUnit
}

