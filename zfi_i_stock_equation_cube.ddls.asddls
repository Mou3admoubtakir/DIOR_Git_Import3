////////////////////////////////////////////////////////////////////////
//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-10-02
// RICEFW/Ref:      R_096 Report for Stock Equation
// Charm:           3000000680
// TR:              DS2K906638
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000874
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 10/28/2024
// Description: Add Signs to amounts and quantities
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000992
// TR: DS2K907723
// Developer: AEUS_EXT
// Date: 11/29/2024
// Description: DPO-11124 - Add movement types, replace Transaction with global
//              currency.
//----------------------------------------------------------------------
// Charm: 3000001664
// TR: DS1K906852
// Developer: HCOL_EXT
// Date: 08/07/2025
// Description: STF-608 - Add "last season"(MARA-ZZ1_LSEASON_PRD) field 
//              to CDS output list
//----------------------------------------------------------------------
@AbapCatalog: { sqlViewName: 'ZFISTKEQUA',
                buffering.status: #NOT_ALLOWED,
                compiler.compareFilter: true,
                preserveKey: true }
@AccessControl: { authorizationCheck: #NOT_REQUIRED,
                  personalData.blocking: #REQUIRED }
@Analytics: { dataCategory: #CUBE }
@ClientHandling.algorithm: #SESSION_VARIABLE
@ObjectModel: { usageType: { sizeCategory: #XXL,
                dataClass:  #MIXED,
                serviceQuality: #D },
                supportedCapabilities: [#ANALYTICAL_PROVIDER, #SQL_DATA_SOURCE, #CDS_MODELING_DATA_SOURCE],
                modelingPattern: #ANALYTICAL_CUBE }
@Metadata: { ignorePropagatedAnnotations: true,
             allowExtensions: true }
@VDM: { lifecycle.contract.type: #PUBLIC_LOCAL_API,
        viewType: #COMPOSITE }
@EndUserText.label: 'Stock Equation'
define view ZFI_I_STOCK_EQUATION_CUBE
  with parameters
    p_start : budat,
    p_end   : budat
  as select from     ZFI_I_ACDOCA_SEL( p_start: $parameters.p_start, p_end : $parameters.p_end ) as _Acdoca_main
    right outer join ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCK_BS_GL' )                          as _StockGL        on _StockGL.low = _Acdoca_main.GLAccount
    left outer join  ZFI_I_ACDOCA_AGG( p_start: $parameters.p_start,
                                            p_end: $parameters.p_end )                           as _Acdoca         on  _Acdoca.Material     = _Acdoca_main.Material
                                                                                                                    and _Acdoca.CompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Acdoca.Ledger       = _Acdoca_main.Ledger
                                                                                                                    and _Acdoca.ProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Acdoca.GLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Acdoca.Plant        = _Acdoca_main.Plant
                                                                                                                    and _Acdoca.Supplier     = _Acdoca_main.Supplier

    left outer join  ZVFI_I_MATDOCA_AGG( p_start: $parameters.p_start,
                                     p_end: $parameters.p_end )                                  as _MaterialRecord on  _MaterialRecord.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _MaterialRecord.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _MaterialRecord.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _MaterialRecord.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _MaterialRecord.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _MaterialRecord.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _MaterialRecord.ACSupplier     = _Acdoca_main.Supplier

    left outer join  ZFI_I_RECEIPT_AGG( p_start: $parameters.p_start,
                                p_end: $parameters.p_end )                                       as _Receipts       on  _Receipts.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Receipts.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Receipts.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Receipts.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Receipts.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Receipts.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Receipts.ACSupplier     = _Acdoca_main.Supplier


    left outer join  ZFI_I_REVERSE_AGG( p_start: $parameters.p_start,
                                p_end: $parameters.p_end )                                       as _Reverse        on  _Reverse.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Reverse.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Reverse.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Reverse.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Reverse.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Reverse.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Reverse.ACSupplier     = _Acdoca_main.Supplier


    left outer join  ZFI_I_SALES_AGG( p_start: $parameters.p_start,
                                p_end: $parameters.p_end )                                       as _Sales          on  _Sales.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Sales.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Sales.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Sales.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Sales.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Sales.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Sales.ACSupplier     = _Acdoca_main.Supplier


    left outer join  ZFI_I_CUSTRET_AGG( p_start: $parameters.p_start,
                                p_end: $parameters.p_end )                                       as _CustRet        on  _CustRet.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _CustRet.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _CustRet.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _CustRet.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _CustRet.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _CustRet.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _CustRet.ACSupplier     = _Acdoca_main.Supplier
    left outer join  ZFI_I_TRANSFERIN_AGG( p_start: $parameters.p_start,
                                    p_end: $parameters.p_end )                                   as _TransferIn     on  _TransferIn.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _TransferIn.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _TransferIn.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _TransferIn.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _TransferIn.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _TransferIn.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _TransferIn.ACSupplier     = _Acdoca_main.Supplier

    left outer join  ZFI_I_TRANSFEROUT_AGG( p_start: $parameters.p_start,
                                        p_end: $parameters.p_end )                               as _TransferOut    on  _TransferOut.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _TransferOut.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _TransferOut.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _TransferOut.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _TransferOut.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _TransferOut.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _TransferOut.ACSupplier     = _Acdoca_main.Supplier

    left outer join  ZFI_I_NETEXIO_AGG( p_start: $parameters.p_start,
                     p_end: $parameters.p_end )                                                  as _Netexio        on  _Netexio.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Netexio.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Netexio.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Netexio.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Netexio.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Netexio.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Netexio.ACSupplier     = _Acdoca_main.Supplier

    left outer join  ZFI_I_INDISIO_AGG( p_start: $parameters.p_start,
                     p_end: $parameters.p_end )                                                  as _Indisio        on  _Indisio.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Indisio.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Indisio.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Indisio.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Indisio.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Indisio.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Indisio.ACSupplier     = _Acdoca_main.Supplier

    left outer join  ZFI_I_DESTRUCT_AGG( p_start: $parameters.p_start,
                     p_end: $parameters.p_end )                                                  as _Destruct       on  _Destruct.ACLedger       = _Acdoca_main.Ledger
                                                                                                                    and _Destruct.ACCompanyCode  = _Acdoca_main.CompanyCode
                                                                                                                    and _Destruct.ACMaterial     = _Acdoca_main.Material
                                                                                                                    and _Destruct.ACProfitCenter = _Acdoca_main.ProfitCenter
                                                                                                                    and _Destruct.ACPlant        = _Acdoca_main.Plant
                                                                                                                    and _Destruct.ACGLAccount    = _Acdoca_main.GLAccount
                                                                                                                    and _Destruct.ACSupplier     = _Acdoca_main.Supplier
  //**** ASSOCIATIONS ****//
  association [0..1] to Z_I_ProductHier_Product as _Product        on $projection.Material = _Product.Product
  association [1..1] to mara                    as _MaterialMaster on $projection.Material = _MaterialMaster.matnr
  association [1..1] to I_Material              as _MaterialVh     on $projection.Material = _MaterialVh.Material
  association [1..1] to Z_I_MATERIAL_COLOR      as _MaterialColor  on $projection.Material = _MaterialColor.Material
  association [0..1] to I_Supplier              as _Supplier       on $projection.Supplier = _Supplier.Supplier
  association [1..1] to I_CompanyCode           as _CompanyCode    on $projection.CompanyCode = _CompanyCode.CompanyCode
{
  key  _Acdoca_main.Ledger                                                          as Ledger,
  key  _Acdoca_main.CompanyCode                                                     as CompanyCode,
  key  _Acdoca_main.GLAccount                                                       as GLAccount,
  key  _Acdoca_main.ProfitCenter                                                    as ProfitCenter,
       @ObjectModel.foreignKey.association: '_Product'
  key  _Acdoca_main.Material                                                        as Material,
  key  _Acdoca_main.Plant                                                           as Plant,
       @ObjectModel.foreignKey.association: '_Supplier'
  key  _Acdoca_main.Supplier                                                        as Supplier,

       // Additional Dimensions
       _MaterialMaster.gennr                                                        as GenericArticle,
       _MaterialMaster.color                                                        as MaterialColor,
       _MaterialMaster.size1                                                        as Size1,
       _MaterialMaster.saiso                                                        as Season,
       _MaterialMaster.ean11                                                        as Barcode,
       _MaterialMaster.fashgrd                                                      as FashionGrade,
       _MaterialMaster.matkl                                                        as MerchCategory,
       _MaterialMaster.extwg                                                        as ExtMerchCateg,
       _MaterialMaster.bismt                                                        as OldArticleNumber,
       _MaterialMaster.zz1_lseason_prd                                              as LastSeason,              //+HCOL_EXT STF-668
       _MaterialColor.MaterialColorDescription                                      as ColorDescription,
       _Supplier.SupplierName                                                       as SupplierName,
       _Supplier.Country                                                            as SupplierCountry,


       //MATDOC units and currencies
       case when _MaterialRecord.MaterialBaseUnit = '' or  _MaterialRecord.MaterialBaseUnit is null then _MaterialMaster.meins
            else _MaterialRecord.MaterialBaseUnit end                               as MaterialBaseUnit,
       case when _MaterialRecord.MaterialCurrency = '' or _MaterialRecord.MaterialCurrency is null then _CompanyCode.Currency
            else _MaterialRecord.MaterialCurrency end                               as MaterialCurrency,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Receipt in Transit - Quantity'
       cast( case when _MaterialRecord.ReceiptInTransitQty = 0 or _MaterialRecord.ReceiptInTransitQty is null then 0
                  else _MaterialRecord.ReceiptInTransitQty end as abap.quan(23,3) ) as ReceiptInTransitQty,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Receipt in transit - Amount'
       cast( case when _MaterialRecord.ReceiptInTransitAmt = 0 or _MaterialRecord.ReceiptInTransitAmt is null then 0
                  else _MaterialRecord.ReceiptInTransitAmt end as abap.curr(23,2) ) as ReceiptInTransitAmt,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Receipt - Quantity'
       cast( case when _Receipts.ReceiptQuantity = 0 or _Receipts.ReceiptQuantity is null then 0
                  else _Receipts.ReceiptQuantity end as abap.quan(23,3) )           as ReceiptQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Receipt - Amount'
       cast( case when _Receipts.ReceiptAmount = 0 or _Receipts.ReceiptAmount is null then 0
                  else _Receipts.ReceiptAmount end as abap.curr(23,2) )             as ReceiptAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Reverse/Supplier Return - Quantity'
       cast( case when _Reverse.ReverseQuantity = 0 or _Reverse.ReverseQuantity is null then 0
                  else _Reverse.ReverseQuantity end as abap.quan(23,3) )            as ReverseQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Reverse/Supplier Return - Amount'
       cast( case when _Reverse.ReverseAmount = 0 or _Reverse.ReverseAmount is null then 0
                  else _Reverse.ReverseAmount end as abap.curr(23,2) )              as ReverseAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Sales - Quantity'
       cast( case when _Sales.SalesQuantity = 0 or _Sales.SalesQuantity is null then 0
            else _Sales.SalesQuantity end as abap.quan(23,3) )                      as SalesQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Sales - Amount'
       cast( case when _Sales.SalesAmount = 0 or _Sales.SalesAmount is null then 0
            else _Sales.SalesAmount end as abap.curr(23,2) )                        as SalesAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Customer Return - Quantity'
       cast( case when _CustRet.CustRetQuantity = 0 or _CustRet.CustRetQuantity is null then 0
            else _CustRet.CustRetQuantity end as abap.quan(23,3) )                  as CustRetQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Customer Return - Amount'
       cast( case when _CustRet.CustRetAmount  = 0 or _CustRet.CustRetAmount  is null then 0
            else _CustRet.CustRetAmount  end as abap.curr(23,2) )                   as CustRetAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Transfer In - Quantity'
       cast( case when _TransferIn.TransferInQuantity = 0 or _TransferIn.TransferInQuantity is null then 0
            else _TransferIn.TransferInQuantity end as abap.quan(23,3) )            as TransferInQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Transfer In - Amount'
       cast( case when _TransferIn.TransferInAmount   = 0 or _TransferIn.TransferInAmount   is null then 0
            else _TransferIn.TransferInAmount  end as abap.curr(23,2) )             as TransferInAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Transfer Out - Quantity'
       cast( case when _TransferOut.TransferOutQuantity = 0 or _TransferOut.TransferOutQuantity is null then 0
            else _TransferOut.TransferOutQuantity end as abap.quan(23,3) )          as TransferOutQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Transfer Out - Amount'
       cast( case when _TransferOut.TransferOutAmount   = 0 or _TransferOut.TransferOutAmount   is null then 0
            else _TransferOut.TransferOutAmount   end as abap.curr(23,2) )          as TransferOutAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Net Exceptional In/Out - Quantity'
       cast( case when _Netexio.NetexioQuantity = 0 or _Netexio.NetexioQuantity is null then 0
            else _Netexio.NetexioQuantity end as abap.quan(23,3) )                  as NetexioQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       cast( case when _Netexio.NetexioAmount   = 0 or _Netexio.NetexioAmount   is null then 0
                  else _Netexio.NetexioAmount   end as abap.curr(23,2) )            as NetexioAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Inv. Discrepancy In/Out - Quantity'
       cast( case when _Indisio.IndisioQuantity = 0 or _Indisio.IndisioQuantity is null then 0
            else _Indisio.IndisioQuantity end as abap.quan(23,3) )                  as IndisioQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Inv. Discrepancy In/Out - Amount'
       cast( case when _Indisio.IndisioAmount   = 0 or _Indisio.IndisioAmount   is null then 0
            else _Indisio.IndisioAmount   end as abap.curr(23,2) )                  as IndisioAmount,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       @EndUserText.label: 'Destruction - Amount'
       cast( case when _Destruct.DestructQuantity = 0 or _Destruct.DestructQuantity is null then 0
            else _Destruct.DestructQuantity end as abap.quan(23,3) )                as DestructQuantity,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       @EndUserText.label: 'Destruction - Quantity'
       cast( case when _Destruct.DestructAmount   = 0 or _Destruct.DestructAmount   is null then 0
                  else _Destruct.DestructAmount   end as abap.curr(23,2) )          as DestructAmount,

       //Quantity units and Currency Codes
       // Start of AEUS_EXT 3000000992
       //       _Acdoca.TransactionCurrency                                                  as TransactionCurrency,
       _Acdoca.GlobalCurrency                                                       as GlobalCurrency,
       // End of AEUS_EXT 3000000992
       _Acdoca.CompanyCodeCurrency                                                  as CompanyCodeCurrency,
       _Acdoca.BaseUOM                                                              as BaseUOM,

       //Quantities and Amounts
       // Start of AEUS_EXT 3000000992
       //       @Aggregation.default: #SUM
       //       @Semantics.amount.currencyCode: 'TransactionCurrency'
       //       cast( _Acdoca.AmountInTransactionCurrency  as fis_wsl preserving type )      as OpenBalInTransCurr,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'GlobalCurrency'
       cast( _Acdoca.AmountInGlobalCurrency as fis_ksl preserving type )            as OpenBalInGlobalCurr,
       // End of AEUS_EXT 3000000992
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
       cast( _Acdoca.AmountInCompanyCodeCurrency  as fis_hsl preserving type )      as OpenBalInCoCodeCurr,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'BaseUOM'
       cast( _Acdoca.Quantity as quan1_12 preserving type )                         as OpenQuantity,
       // Start of AEUS_EXT 3000000992
       //       @DefaultAggregation: #SUM
       //       @Semantics.amount.currencyCode: 'TransactionCurrency'
       //       cast( _Acdoca.EAmountInTransactionCurrency as fis_wsl preserving type )      as CloseBalInTransCurr,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'GlobalCurrency'
       cast( _Acdoca.EAmountInGlobalCurrency as fis_ksl preserving type )           as CloseBalInGlobalCurr,
       // End of AEUS_EXT 3000000992
       @DefaultAggregation: #SUM
       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
       cast( _Acdoca.EAmountInCompanyCodeCurrency as fis_hsl preserving type )      as CloseBalInCoCodeCurr,

       @DefaultAggregation: #SUM
       @Semantics.quantity.unitOfMeasure: 'BaseUOM'
       cast( _Acdoca.EQuantity as quan1_12 preserving type )                        as CloseQuantity,

       @Aggregation.default: #SUM
       @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
       cast( 1 as abap.quan(23,3) )                                                 as EOPCalculatedQty,
       @Aggregation.default: #SUM
       @Semantics.amount.currencyCode: 'MaterialCurrency'
       cast( 1 as abap.curr(23,2) )                                                 as EOPCalculatedAmt,


       //Associations
       _Product,
       _MaterialMaster,
       _MaterialVh,
       _MaterialColor,
       _Supplier
}

group by
  _Acdoca_main.Ledger,
  _Acdoca_main.CompanyCode,
  _Acdoca_main.GLAccount,
  _Acdoca_main.ProfitCenter,
  _Acdoca_main.Material,
  _Acdoca_main.Plant,
  _Acdoca_main.Supplier,
  _MaterialMaster.gennr,
  _MaterialMaster.color,
  _MaterialMaster.size1,
  _MaterialMaster.saiso,
  _MaterialMaster.ean11,
  _MaterialMaster.fashgrd,
  _MaterialMaster.matkl,
  _MaterialMaster.extwg,
  _MaterialMaster.bismt,
  _MaterialMaster.zz1_lseason_prd,              //+HCOL_EXT STF-668
  _MaterialColor.MaterialColorDescription,
  _Supplier.SupplierName,
  _Supplier.Country,

  _MaterialRecord.MaterialBaseUnit,
  _MaterialRecord.MaterialCurrency,

  _MaterialRecord.ReceiptInTransitQty,
  _MaterialRecord.ReceiptInTransitAmt,

  _Receipts.ReceiptQuantity,
  _Receipts.ReceiptAmount,

  _Reverse.ReverseQuantity,
  _Reverse.ReverseAmount,

  _Sales.SalesQuantity,
  _Sales.SalesAmount,

  _CustRet.CustRetQuantity,
  _CustRet.CustRetAmount,
  _TransferIn.TransferInQuantity,
  _TransferIn.TransferInAmount,
  _TransferOut.TransferOutQuantity,
  _TransferOut.TransferOutAmount,
  _Netexio.NetexioQuantity,
  _Netexio.NetexioAmount,
  _Indisio.IndisioQuantity,
  _Indisio.IndisioAmount,
  _Destruct.DestructQuantity,
  _Destruct.DestructAmount,
  // Start of AEUS_EXT 3000000992
  //  _Acdoca.TransactionCurrency,
  _Acdoca.GlobalCurrency,
  // End of AEUS_EXT 3000000992
  _Acdoca.CompanyCodeCurrency,
  _Acdoca.BaseUOM,
  // Start of AEUS_EXT 3000000992
  //  _Acdoca.AmountInTransactionCurrency,
  _Acdoca.AmountInGlobalCurrency,
  // End of AEUS_EXT 3000000992
  _Acdoca.AmountInCompanyCodeCurrency,
  _Acdoca.Quantity,
  // Start of AEUS_EXT 3000000992
  //  _Acdoca.EAmountInTransactionCurrency,
  _Acdoca.EAmountInGlobalCurrency,
  // Start of AEUS_EXT 3000000992
  _Acdoca.EAmountInCompanyCodeCurrency,
  _Acdoca.EQuantity,
  _MaterialMaster.meins,
  _CompanyCode.Currency
