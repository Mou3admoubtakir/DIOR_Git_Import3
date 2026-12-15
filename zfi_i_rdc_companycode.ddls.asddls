@AbapCatalog.sqlViewName: 'ZVFI_RDC_BUKRS'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 RDC Company Codes'
define view ZFI_I_RDC_COMPANYCODE
  as select from     t001k                                       as _T001K
    right outer join ZFI_I_TVARVC_BASIC( p_varname:'ZFI_HK_DC' ) as _HKDC on _HKDC.low = _T001K.bwkey
{
  _T001K.bukrs as CompanyCode,
  _T001K.bwkey as Site
}
