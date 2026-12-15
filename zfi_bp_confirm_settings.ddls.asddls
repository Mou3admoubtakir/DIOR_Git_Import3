@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FI_E_1108 Custo 4 Supplier Auto Confirm'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_BP_CONFIRM_SETTINGS
  with parameters
    p_system_id : syst_sysid,
    p_user_name : syst_uname
  as select from zallca015t_01
{
  key zcode    as Code,
  key zdomain  as FunctionalDomain,
  key zdata    as Data,
      zinput1  as Input1,
      zoutput1 as AllowedUser,
      zoutput2 as Validator


}
where
      zcode   = 'E_1108'
  and zdomain = 'MM'
  and zdata   = 'VENDOR'
  and zinput1 = 'ALLOWED_USER'
  and zinput2 = $parameters.p_system_id
  and zinput3 = $parameters.p_user_name
