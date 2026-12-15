@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZCORFI24: France Extract data'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_C_CORFI_FR with parameters
    p_CompanyCode : bukrs,
    @EndUserText.label: 'Start Date'
    p_startdate   : budat,
    @EndUserText.label: 'End Date'
    p_enddate     : budat
    
  as select from ZFI_I_CORFI_FR(p_CompanyCode : $parameters.p_CompanyCode, p_startdate: $parameters.p_startdate, p_enddate: $parameters.p_enddate ) as zsyrus
   left outer join t001 as companies on companies.bukrs = zsyrus.rbukrs

{
   key  zsyrus.kostl,   
   key  zsyrus.budat,     
   key  zsyrus.syrus_acc,
   key  zsyrus.rbukrs as bukrs,
        zsyrus.syr_acc_des, 
        @Semantics.amount.currencyCode: 'RTCUR'
        sum(zsyrus.hsl) as tslvt,            
        companies.waers as RTCUR
       
}
group by zsyrus.kostl, zsyrus.budat, zsyrus.syrus_acc, zsyrus.syr_acc_des, zsyrus.rbukrs, companies.waers
