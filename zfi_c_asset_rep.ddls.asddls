//*&---------------------------------------------------------------------*
//*&  Object Name:   (Consumption CDS View) ZFI_C_ASSET_REP
//*&---------------------------------------------------------------------*
//*&  Project       : ACCT Asset
//*&  RICEFW        : ACC_R_1030
//*&  Dev.Ref.      : STF-993
//*&  Title         : Asset Report (IT)
//*&  Description   :
//*&  Consumption cds view for "Asset Report" Fiori App  
//*&  
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 11.06.2026
//*&  Transport Request : DS2K919696 (wk)
//*&  CHARM         : 3000002906
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:
// TR:
// Jira:
// Developer:
// Date:
// Description:
//---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ACC_R_1030 Consumpt.CDS for Asset Rep IT'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}

@UI.headerInfo: { 
  typeName: 'Asset', 
  typeNamePlural: 'Assets' }
  
define view entity ZFI_C_ASSET_REP

  as select from zfi_i_asset_rep
  
{       
      @Consumption.filter: { selectionType: #SINGLE, multipleSelections: false, mandatory: true}   
      @Consumption.valueHelpDefinition: [ { entity: { name: 'C_CompanyCodeValueHelp', element: 'CompanyCode' } } ]
      @UI.selectionField: [{position: 10}]
  key CompanyCode,

      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false } 
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_ASSET_VH', element: 'Asset'} },
                                        { additionalBinding: [{ element: 'CompCode',localElement: 'CompanyCode'},
                                                              { element: 'CreaDate',localElement: 'CreationDate'}]} ]                                                             
      @UI.lineItem: [ { position: 10, importance: #HIGH } , {cssDefault.width: '6rem'}]  
      @UI.selectionField: [{position: 30}]         
  key AssetNumber,
   
  key AssetSubNumber,
  
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_I_DEPRECIATIONAREA_VH', element: 'DeprecArea' } },
                                          { additionalBinding: [{ element: 'CompanyCode', localElement: 'CompanyCode'}]}] 
      @UI.selectionField: [{position: 70}] 
      @EndUserText.label: 'Depreciation Area'
  key DeprecArea,
  
      @UI.selectionField: [{position: 20}]  
      @Consumption.filter: { selectionType: #INTERVAL, multipleSelections: false, mandatory: true}
      CreationDate,
      
      @UI.selectionField: [{position: 60}] 
      @UI.lineItem: [ { position: 70 }, {cssDefault.width: '8rem'} ]
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false } 
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_ASSETSUPERNUM_VH', element: 'AssetSuperNumber' } } ]       
      @EndUserText.label:'Asset Super Number'    
      AssetSuperNumber,
      
      @UI.lineItem: [ { position: 20 }, {cssDefault.width: '15rem'} ]
      @EndUserText.label:'Asset Description'
      AssetDescription,
      
      @UI.lineItem: [ { position: 80 }, {cssDefault.width: '10rem'} ]
      @EndUserText.label:'Asset Description 2'
      AssetDescription2,
      
      @UI.lineItem: [ { position: 50, importance: #LOW }, {cssDefault.width: '8rem'} ]
      SerialNumber,
      
      @UI.lineItem: [ { position: 90 }, {cssDefault.width: '6rem'} ]
      @EndUserText.label:'Capitalization Date'      
      CapitalizedOn,
      
      @UI.selectionField: [{position: 50}]      
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false }
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_ASSETCLASS_VH', element: 'AssetClass' } } ]         
      Class,
      
      @UI.lineItem: [ { position: 30 }, {cssDefault.width: '10rem'}]
      @EndUserText.label:'Asset Class Description L'
      AssetClassDescriptionL,
      
      @UI.lineItem: [ { position: 40, importance: #LOW } ]
      @EndUserText.label:'Asset Class Description M'      
      AssetClassDescriptionM,
      
      @UI.selectionField: [{position: 50}]         
      @Consumption.filter: { selectionType: #RANGE, multipleSelections: true, mandatory: false } 
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZFI_LOCATION_VH', element: 'Location' } } ] 
      Location,
      
      @UI.lineItem: [ { position: 60 }, {cssDefault.width: '10rem'}]
      @EndUserText.label: 'Location Description'
      LocationDescription,
      
      Currency,
      
      @UI.lineItem: [ { position: 100, importance: #HIGH }, {cssDefault.width: '10rem'} ]
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label:'Acquisition Value'      
      CumulAcquisitionProdCosts

}
