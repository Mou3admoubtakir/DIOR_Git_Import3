@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Posting Period'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@VDM.viewType: #BASIC
@ObjectModel.representativeKey: 'FiscalPeriod'
@Search.searchable: true
define view entity ZFI_I_Periods
  as select from ZFI_I_PostingPeriod
{
      @ObjectModel.text.element: ['FiscalText']
      @Search.defaultSearchElement:true
  key FiscalPeriod,
      @Semantics.text: true
      FiscalText

}
