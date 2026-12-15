@AbapCatalog.sqlViewName: 'ZVFI_MATDOC_KEY'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 MATDOC Key Fields'
define view ZFI_I_MATDOC_KEY
  with parameters
    p_start : budat,
    p_end   : budat
  as select distinct from matdoc                                              as _Matdoc

    right outer join      ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_MOVEMENT_KEY' ) as _Movement on _Movement.low = _Matdoc.bwart
{

  _Matdoc.bukrs as CompanyCode,
  _Matdoc.prctr as ProfitCenter,
  _Matdoc.matnr as Material,
  _Matdoc.werks as Plant,
  _Matdoc.lifnr as Supplier
}
where
      _Matdoc.budat >= $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
