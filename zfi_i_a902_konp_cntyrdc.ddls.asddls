//----------------------------------------------------------------------
// Program Description:
// Developer:       EREL_EXT
// Creation Date:   2026-03-10
// RICEFW/Ref:      E_234 Missing PVG2 on article valuation v2
// Charm:           3000002511
// TR:              DS2K916433
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 
// TR: 
// Developer: 
// Date:  
// Description: 
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZV_CNTYINRDC'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material - Condition Amount'
define view ZFI_I_A902_KONP_CNTYRDC
as select from a902 as _A902

    left outer join konp as _KONP on _A902.knumh = _KONP.knumh
    left outer  join ZSD_I_TVARVC_BASIC( p_varname : 'ZFI_E234_TRANSFER_COND2' ) as _kschl on _A902.kschl = _kschl.low
{
    key _A902.land1 as land1,
    key _A902.matnr as matnr,
        _A902.knumh as knumh,
        _KONP.konwa as konwa,
        _kschl.low as kschl,
    @Semantics.amount.currencyCode: 'KONWA'
    @DefaultAggregation: #SUM
        _KONP.kbetr as kbetr
}
where _A902.datab <= $session.system_date
  and _A902.datbi >= $session.system_date
  and _A902.kschl = _kschl.low                  
   
