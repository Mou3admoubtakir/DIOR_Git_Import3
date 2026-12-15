@AbapCatalog.sqlViewName: 'ZVFI_HK_DC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 RDC Sites'
define view ZFI_I_HK_DC
  as select from     t001k                 as _T001K
    right outer join ZFI_I_RDC_COMPANYCODE as _HKDC on _HKDC.CompanyCode = _T001K.bukrs
{
  _T001K.bukrs as CompanyCode,
  _T001K.bwkey as Site
}
