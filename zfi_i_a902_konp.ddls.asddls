//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-08-23
// RICEFW/Ref:      E_234 PVG2 Material Valuation
// Charm:           3000000633
// TR:              DS2K906320
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 
// TR: 
// Developer: 
// Date:  
// Description: 
//----------------------------------------------------------------------
// Revision History
// Charm: 3000001881
// Jira:  STF-627
// TR:    DS1K907313
// Developer: HCOL_EXT
// Date:  2025-09-10
// Description: PVG2 Report Optimization
//----------------------------------------------------------------------*
@AbapCatalog.sqlViewName: 'ZV_A902KONP'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material - Condition Amount'
define view ZFI_I_A902_KONP 
//with parameters p_kschl : wclause               //-HCOL_EXT STF-627
as select from a902 as _A902

    left outer join konp as _KONP on _A902.knumh = _KONP.knumh
//    left outer join ZFI_KSCHL_SELOPT_TF( p_kschl: $parameters.p_kschl ) as _kschl on _A902.kschl = _kschl.kschl               //-HCOL_EXT STF-627
    left outer  join      ZSD_I_TVARVC_BASIC( p_varname : 'ZFI_E234_TRANSFER_COND' ) as _kschl on _A902.kschl = _kschl.low      //+HCOL_EXT STF-627
{
    key _A902.land1 as land1,
    key _A902.matnr as matnr,
        _A902.knumh as knumh,
        _KONP.konwa as konwa,
    @Semantics.amount.currencyCode: 'KONWA'
    @DefaultAggregation: #SUM
        _KONP.kbetr as kbetr
}
where _A902.datab <= $session.system_date
  and _A902.datbi >= $session.system_date
//  and _A902.kschl = _kschl.kschl               //-HCOL_EXT STF-627
  and _A902.kschl = _kschl.low                   //+HCOL_EXT STF-627
   
