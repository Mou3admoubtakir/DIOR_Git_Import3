@AbapCatalog.sqlViewName: 'ZVFI_MAT_VALUE'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E_234 Consumption View for Mat Valuation'
@VDM.viewType: #CONSUMPTION
@Search.searchable: false
define view ZFI_C_FIORI_MAT_VAL
as select from     mara        as _mara
    right outer join tvarvc      as _tv_mara on  _tv_mara.name = 'ZFI_E234_ARTICLE_STAT'
                                             and _mara.mstae   = _tv_mara.low
    inner join       mbew        as _mbew    on  _mara.matnr = _mbew.matnr
                                             and _mbew.lbkum = 0
    inner join       t001k       as _t001k   on _mbew.bwkey = _t001k.bwkey
    inner join       t001w       as _t001w   on _t001k.bwkey = _t001w.bwkey
    left outer join  nsdm_v_mseg as _mseg    on  _mara.matnr  = _mseg.matnr
                                             and _t001w.werks = _mseg.werks
    left outer join  mlit        as _mlit    on  _mbew.matnr  = _mlit.matnr
                                             and _t001k.bwkey = _mlit.bwkey
    left outer join  mlhd        as _mlhd    on  _mlit.belnr = _mlhd.belnr
                                             and _mlit.kjahr = _mlhd.kjahr
    right outer join tvarvc      as _tv_mlhd on  _tv_mlhd.name = 'ZFI_E234_REASON'
                                             and _mlhd.kongr   = _tv_mlhd.low
    left outer join a902 as _a902 on
                                     _t001w.land1 = _a902.land1
                                 and _mara.matnr = _a902.matnr
                                 and _a902.datab <= $session.system_date
                                 and _a902.datbi >= $session.system_date
    right outer join tvarvc as _tv_trans on _tv_trans.name = 'ZFI_E234_TRANSFER_COND'
                                        and _a902.kschl = _tv_trans.low
    left outer join a904 as _a904 on 
                                     _mara.matkl = _a904.matkl
                                 and _a904.datab <= $session.system_date
                                 and _a904.datbi >= $session.system_date
    right outer join tvarvc as _tv_freight on _tv_freight.name = 'ZFI_E234_FREIGHT_COND'
                                          and _a904.kschl = _tv_freight.low                           
    left outer join konp as _konp_a902 on _a902.knumh = _konp_a902.knumh 
                                      and _a902.kschl = _tv_trans.low
{
    @Consumption.filter.multipleSelections: true
    @Consumption.filter.selectionType: #RANGE
    @Consumption.valueHelpDefinition: [{ entity: {
    name : 'ZFI_I_ARTICLE_VH',
    element: 'matnr' } }]
    key _mara.matnr as matnr,
    @Consumption.filter.multipleSelections: true
    @Consumption.filter.selectionType: #RANGE
    @Consumption.valueHelpDefinition: [{ entity: {
    name : 'ZFI_I_SITE_VH',
    element: 'werks' } }]
    key _t001w.werks as werks,
    key _t001k.bwkey as bwkey,
    @Consumption.filter.multipleSelections: true
    @Consumption.filter.selectionType: #RANGE
    @Consumption.valueHelpDefinition: [{ entity: {
    name : 'ZFI_I_COMPANY_CODE_VH',
    element: 'CompanyCode' } }]
    key _t001k.bukrs as bukrs,
        @EndUserText.label: 'Stock Movement Count'
        count ( distinct _mseg.mblnr ) as matdoc_count,
        @EndUserText.label: 'Price Change Count'
        count ( distinct _mlit.belnr ) as mlit_count,
        @EndUserText.label: 'Price Change Count (PVG)'
        count ( distinct _mlhd.belnr ) as mlhd_count,
        @Consumption.hidden: false
        @EndUserText.label: 'Currency'
        _konp_a902.konwa as konwa,
        @Consumption.filter.multipleSelections: true
        @Consumption.filter.selectionType: #RANGE
        @Consumption.valueHelp: 'budat'
        @Consumption.hidden: false
        @EndUserText.label: 'Posting Date'
        _mseg.budat_mkpf               as budat,
        @EndUserText.label: 'Moving Average Price'
        @Semantics.amount.currencyCode: 'konwa'
        sum( _konp_a902.kbetr ) as movap
}

group by _mara.matnr,
         _t001k.bwkey,
         _t001k.bukrs,
         _t001w.werks,
         _konp_a902.konwa,
         _mseg.budat_mkpf
