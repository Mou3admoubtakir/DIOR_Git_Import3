@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CORFI24 extract to PB'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_C_CORFI24
//  with parameters
//    p_CompanyCode : bukrs,
//    @EndUserText.label: 'Start Date'
//    p_startdate   : budat,
//    @EndUserText.label: 'End Date'
//    p_enddate     : budat
  as select from faglflexa as fgl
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
       @Semantics.amount.currencyCode: 'Currency'
       fgl.hsl
       //syrus_acc,
       //syr_acc_des
}
where
      fgl.rbukrs    = '0200' //$parameters.p_CompanyCode
  and fgl.buzei     <> '000'
  and fgl.cost_elem <> ' '
  and fgl.activ     <> 'RKTU'
  and fgl.budat     >= '20241201' //$parameters.p_startdate
 // and fgl.budat     < '20250114' // $parameters.p_enddate
  and fgl.rldnr     =  '0L'
//  and t_param_Account.zcode = 'DEV024'
//  and t_param_Account.zdomain = 'CO'
//  and t_param_Account.zdata = 'GLACCOUNT'
