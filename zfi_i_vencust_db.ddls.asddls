@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vendor/Customer intent additional field'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_VENCUST_DB 
with parameters
  p_year        : gjahr,
   p_CompanyCode   : bukrs
as select from zfi_vencust_db

{
    key partner_number as PartnerNumber,
    key zsuppcust_num as SuppCustNumber,
    key zsequence as Sequence,
    zintent_num as IntentNum,
    zintent_type as IntentType,
    zbukrs as CompanyCode,
    zamount as AmountPlafond,
    zvalid_from as ValidFrom,
    zvalid_to as ValidTo,
    zintent_recd as IntentReceptionDate
} where left(zvalid_from, 4) = $parameters.p_year
and zbukrs = $parameters.p_CompanyCode
