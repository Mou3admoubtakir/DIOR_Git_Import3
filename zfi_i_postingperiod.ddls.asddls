@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Posting Period'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}

define view entity ZFI_I_PostingPeriod as select from I_FiscalYearPeriod
{

  key cast( '000' as abap.char( 3 ) ) as FiscalPeriod,
  'All' as FiscalText
}
union select from I_FiscalYearPeriod
{

 key cast (FiscalPeriod as abap.char( 3)) as FiscalPeriod,

 cast (FiscalPeriod  as abap.char( 3 )) as FiscalText
}
group by FiscalPeriod
