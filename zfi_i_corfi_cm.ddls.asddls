@AbapCatalog.sqlViewName: 'ZFICORFICMI'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZCORFI24: Core Model Extract data'
define view ZFI_I_CORFI_CM with parameters
    p_CompanyCode : bukrs,
    @EndUserText.label: 'Start Date'
    p_startdate   : budat,
    @EndUserText.label: 'End Date'
    p_enddate     : budat
  as select from fglv_faglflexa as fgl
   left outer join zallca015t_01 as t_param_Account on fgl.racct between  concat( '0000', t_param_Account.zinput1)    and concat( '0000', t_param_Account.zinput2)
   left outer join zcorfi006t_glnat as glnat on fgl.racct = concat( '0000',glnat.racct)
   left outer join zcorfi006t_cmcc as cmcc on fgl.prctr = cmcc.prctr
//   left outer join zcorfi006t_frdes as frdes on fgl.prctr = frdes.prctr
   left outer join zcorfi006t_cmnd as cmnd on glnat.syrus_nat = cmnd.syrus_nat and cmnd.destination = substring(fgl.prctr,8,2)
   left outer join zcorfi006t_usacc as usacc on cmnd.syrus_acc = usacc.syrus_acc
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
       dats_tims_to_tstmp(fgl.budat,'000000',abap_system_timezone( $session.client,'NULL' ),$session.client,'NULL' ) as budat,      
       fgl.buzei,
       fgl.activ,
       @Semantics.amount.currencyCode: 'Currency'
       fgl.hsl,
       glnat.syrus_nat,
       fgl.rcntr,
       cmcc.kostl,
//case cmcc.kostl
//    when ' ' then fgl.rcntr
//    else cmcc.kostl
//end as kostl,
       

       substring(fgl.prctr,8,2) as Destination,
      cmnd.syrus_acc,
      usacc.syr_acc_des 
       
}
where fgl.rbukrs    = $parameters.p_CompanyCode
  and fgl.budat     >= $parameters.p_startdate
  and fgl.budat     <= $parameters.p_enddate
  and fgl.rldnr     =  '0L'
  and t_param_Account.zcode = 'DEV024'
  and t_param_Account.zdomain = 'CO'
  and t_param_Account.zdata = 'GLACCOUNT'
