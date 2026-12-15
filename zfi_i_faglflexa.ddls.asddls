@AbapCatalog.sqlViewName: 'ZFIIFAGLFLEXA'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZCORFI24: OdataService'
define view ZFI_I_faglflexa 
  with parameters
    p_CompanyCode : bukrs,
    @EndUserText.label: 'Start Date'
    p_startdate   : budat,
    @EndUserText.label: 'End Date'
    p_enddate     : budat
  as select from fglv_faglflexa as fgl
   left outer join zallca015t_01 as t_param_Account on fgl.racct between  concat( '0000', t_param_Account.zinput1)    and concat( '0000', t_param_Account.zinput2)
  //  inner join ZALLCA015T_01 as t_param_GLsubstit on fgl.racct between  t_param_Account.zinput1 and t_param_Account.zinput2

{
  key  fgl.ryear,
  key  fgl.docnr,
  key  fgl.rldnr,
  key  fgl.rbukrs,
  key  fgl.docln,
       fgl.racct,
       fgl.cost_elem,
       fgl.prctr,
       fgl.rwcur as Currency,
       fgl.budat,
       fgl.buzei,
       fgl.activ,
       @Semantics.amount.currencyCode: 'Currency'
       fgl.hsl
       //syrus_acc,
       //syr_acc_des
}
where
      fgl.rbukrs    = $parameters.p_CompanyCode
  and fgl.budat     >= $parameters.p_startdate
  and fgl.budat     <= $parameters.p_enddate
  and fgl.rldnr     =  '0L'
  and t_param_Account.zcode = 'DEV024'
  and t_param_Account.zdomain = 'CO'
  and t_param_Account.zdata = 'GLACCOUNT'
