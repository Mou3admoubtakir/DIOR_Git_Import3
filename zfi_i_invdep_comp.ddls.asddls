@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Composite View for Inve Depreciation'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #COMPOSITE

define view entity ZFI_I_INVDEP_COMP
  with parameters
    P_KeyDate     : datum,
    P_CompanyCode : bukrs
  as select from    ZFI_I_INVSTOCKQTY_BASIC                                            as Stk
  // =========================================================================
  // 1. Plant & Material Master Data Joins
  // =========================================================================
    inner join      I_Plant                                                            as Plnt    on Plnt.Plant = Stk.Plant
                                                                                                      

    left outer join I_Product                                                          as Mara    on Mara.Product = Stk.Material

    left outer join I_MaterialText                                                     as Mtx     on  Mtx.Material = Stk.Material
                                                                                                  and Mtx.Language = $session.system_language

    //left outer join I_MaterialStock                                                    as StkAttr on  StkAttr.Material        = Stk.Material
      //                                                                                            and StkAttr.Plant           = Stk.Plant
      //                                                                                         and StkAttr.StorageLocation = Stk.StorageLocation
      //                                                                                         and StkAttr.Batch           = Stk.Batch

  // Standard CDS for MBEW: I_ProductValuationBasic (For Valuation Class & Standard Price)
    left outer join I_ProductValuationBasic                                            as Val     on  Val.Product       = Stk.Material
                                                                                                  and Val.ValuationArea = Stk.Plant
                                                                                                  and Val.ValuationType = ''
                                                                                                  and Val.CompanyCode   = $parameters.P_CompanyCode

  // =========================================================================
  // 2. Joins to your 4 Custom Basic CDS Views
  // =========================================================================

  // Basic View 2: Open WIP Requirement
    left outer join ZFI_I_INVREQUIREMENT_BASIC                                         as Req     on  Req.Material = Stk.Material
                                                                                                  and Req.Plant    = Stk.Plant
                                                                                                  and Req.Batch    = Stk.Batch

  // Basic View 3: Last Consumption Date (261 GI)
    left outer join ZFI_I_LSTCONSUMPTIONDATE_BASIC( P_KeyDate: $parameters.P_KeyDate ) as GI      on  GI.Material = Stk.Material
                                                                                                  and GI.Plant    = Stk.Plant
                                                                                                  and GI.Batch    = Stk.Batch


  // Basic View 4: Consumption Last 6 Months (Passing P_KeyDate)
    left outer join ZFI_I_CONSUMPTIONSIXM_BASIC( P_KeyDate: $parameters.P_KeyDate )    as M6M     on  M6M.Material = Stk.Material
                                                                                                  and M6M.Plant    = Stk.Plant
                                                                                                  and M6M.Batch    = Stk.Batch

  // Basic View 5: Last Purchase Date & Last GR Quantity (Passing P_KeyDate)
    left outer join ZFI_I_LASTPURCHASEDATE_BASIC( P_KeyDate: $parameters.P_KeyDate )   as GR      on  GR.Material = Stk.Material
                                                                                                  and GR.Plant    = Stk.Plant
{
      // =====================================================================
      // Primary Keys (from ZFI_I_INVSTOCKQTY_BASIC)
      // =====================================================================
  key $parameters.P_CompanyCode                                              as CompanyCode,
  key Stk.Plant                                                          as Plant,
  key Stk.StorageLocation                                                as StorageLocation,
  key Stk.Material                                                           as Material,
  key Stk.Batch                                                          as Batch,
  key Stk.BatchSegment                                                       as BatchSegment,        // Pos 8
  //key coalesce(StkAttr.InventoryStockType, '')                               as InventoryStockType,
  //key coalesce(StkAttr.InventorySpecialStockType, '')                        as InventorySpecialStockType, 

      // =====================================================================
      //  Product & Plant Master Data Fields
      // =====================================================================
      Mtx.MaterialName                                                       as MaterialDescription, // Pos 2
      Mara.ProductType                                                       as MaterialType,        // Pos 3
      Plnt.PlantName                                                         as PlantDescription,    // Plant Description
      Mara.ProductGroup                                                      as MerchandiseCategory, // Material Group
      Mara.BaseUnit                                                          as BaseUom,             // UOM

      // =====================================================================
      // Pos 6 - 8: Stock & Batch Identifiers
      // =====================================================================

      Mara.ZZ1_LSEASON_PRD                                                   as LastSeasonUsed,      // Last Season Used
      
      
      //StkAttr.Supplier,

      Val.ValuationClass                                                     as ValuationClass,      // Pos 11

      // =====================================================================
      // Pos 14: Consumption Date
      // =====================================================================
      GI.LastConsumptionDate                                                 as LastConsumptionDate,

      // =====================================================================
      // Pos 15 - 16: Stocked Quantity & Base UoM
      // =====================================================================
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      Stk.StockedQuantity                                                    as StockedQuantity, // Pos 15

      cast( Mara.BaseUnit as meins )                                         as BaseUnit, // Pos 16 (from I_Product)

      // =====================================================================
      // Pos 17 - 20: Purchasing & Requirements
      // =====================================================================
      GR.LastPurchaseDate                                                    as LastPurchaseDate, // Pos 17

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast(coalesce(GR.LastGRQuantity, 0) as  abap.quan( 15, 3 ))            as LastGRQuantity, // Pos 18

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast(coalesce(Req.RequirementQuantity, 0) as  abap.quan( 15, 3 ))      as RequirementQuantity, // Pos 19

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast(coalesce(M6M.ConsumptionLastsixmonths, 0) as  abap.quan( 15, 3 )) as ConsumptionLast6M, // Pos 20

      // =====================================================================
      // Pos 21: Balance (Reliquat) = Stocked Quantity - Requirement
      // =====================================================================
      @EndUserText.label: 'Balance (Reliquat)'
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      cast( ( Stk.StockedQuantity - coalesce(Req.RequirementQuantity, 0) ) as abap.quan( 15, 3) )          as BalanceQuantity,


      // =====================================================================
      // Pos 22: Standard Valuation Price from I_ProductValuationBasic
      // =====================================================================
      @EndUserText.label: 'Standard Price'
      @Semantics.amount.currencyCode: 'Currency'
      Val.StandardPrice                                                      as StandardPrice, // Pos 22

      cast('EUR' as abap.cuky)                                               as Currency,

      // =====================================================================
      // Pos 29: Key Date from Input Parameter
      // =====================================================================
      @EndUserText.label: 'Key Date'
      $parameters.P_KeyDate                                                  as KeyDate,

      // =====================================================================
      // Pos 30: Run ID = <Timestamp/Date>_<User>
      // =====================================================================
      @EndUserText.label: 'Run ID'
      concat( cast( $session.system_date as abap.char(8) ),
              concat('_', $session.user) )                                   as RunID
}
