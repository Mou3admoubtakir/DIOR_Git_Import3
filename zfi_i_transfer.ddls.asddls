//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-04-15
// RICEFW/Ref:      E_234 PVG2 Material Valuation
// Charm:           3000000157
// TR:              DS2K901839
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm: 3000000633
// TR: DS2K906320
// Developer: AEUS_EXT
// Date:  2024-08-23
// Description: Additional logic to use SATNR when getting the amount
//----------------------------------------------------------------------
// Revision History
// Charm: 3000001881
// Jira:  STF-627
// TR:    DS1K907313
// Developer: HCOL_EXT
// Date:  2025-09-10
// Description: PVG2 Report Optimization
//----------------------------------------------------------------------*
// Charm: 3000001881
// Jira:  STF-743
// TR:    DS1K907456
// Developer: HCOL_EXT
// Date:  2025-10-06
// Description: Removal of 'p_from' & 'p_to' parameters
//----------------------------------------------------------------------*
// Developer:       EREL_EXT
// Creation Date:   2026-03-12
// RICEFW/Ref:      E_234 Missing PVG2 on article valuation
// Charm:           3000002511
// TR:              DS2K916433
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'E_234 Basic View for Transfer Price'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_TRANSFER
  with parameters
    p_mstae  : mstae,     
//    p_from   : budat,                                                 //-HCOL_EXT STF-743
//    p_to     : budat,                                                 //-HCOL_EXT STF-743
////Begin of replacement - HCOL_EXT - DS1K907313      
//    p_reason : kongr,
//    p_bukrs  : wclause,
//    p_werks  : wclause,
//    p_matnr  : wclause,
//    p_trans  : wclause
    p_bukrs  : bukrs
////End of replacement - HCOL_EXT - DS1K907313    

  as select from    ZFI_PVG2_MAT_VAL( p_mstae  : $parameters.p_mstae,
//                                      p_from   : $parameters.p_from,    //-HCOL_EXT STF-743
//                                      p_to     : $parameters.p_to,      //-HCOL_EXT STF-743
    ////Begin of replacement - HCOL_EXT - DS1K907313                                 
    //                                 p_reason : $parameters.p_reason,
    //                                 p_bukrs  : $parameters.p_bukrs,
    //                                 p_werks  : $parameters.p_werks,
    //                                 p_matnr  : $parameters.p_matnr 
                                      p_bukrs  : $parameters.p_bukrs
    ////End of replacement - HCOL_EXT - DS1K907313                                 
                                     ) as _pvg2
  // Start of AEUS_EXT 3000000633
  //    left outer join a902                                                 as _a902        on  _pvg2.land1 = _a902.land1
  //                                                                                         and _pvg2.matnr = _a902.matnr // or _pvg2.satnr = _a902.matnr )
  //                                                                                         and _a902.datab <= $session.system_date
  //                                                                                         and _a902.datbi >= $session.system_date
  //    left outer join konp                                                 as _konp        on _a902.knumh = _konp.knumh
  // End of AEUS_EXT 3000000633
////Begin of deletion - HCOL_EXT - STF-627  
//    left outer join ZFI_I_A902_KONP ( p_kschl: $parameters.p_trans ) as _matnr on  _pvg2.land1 = _matnr.land1
//                                                                            and _pvg2.matnr = _matnr.matnr
//    left outer join ZFI_I_A902_KONP ( p_kschl: $parameters.p_trans ) as _satnr on  _pvg2.land1 = _satnr.land1
//                                                                            and _pvg2.satnr = _satnr.matnr
////End of deletion - HCOL_EXT - STF-627 
//Begin of insertion - HCOL_EXT - STF-627  
    left outer join ZFI_I_A902_KONP as _matnr on  _pvg2.land1 = _matnr.land1
                                              and _pvg2.matnr = _matnr.matnr
    left outer join ZFI_I_A902_KONP as _satnr on  _pvg2.land1 = _satnr.land1
                                              and _pvg2.satnr = _satnr.matnr
//End of insertion - HCOL_EXT - STF-627  

//Begin of + EREL_EXT 3000002511

    left outer join ZSD_I_TVARVC_BASIC( p_varname : 'ZFI_E234_RTL_CO_CTRY_AS_RDC' ) as _RCCAR on _RCCAR.low = $parameters.p_bukrs

    left outer join ZFI_I_A902_KONP_CNTYRDC as _matnr_pvg2 on  _pvg2.land1 = _matnr_pvg2.land1
                                                             and _pvg2.matnr = _matnr_pvg2.matnr
                                                             
    left outer join ZFI_I_A902_KONP_CNTYRDC as _satnr_pvg2 on  _pvg2.land1 = _satnr_pvg2.land1
                                                             and _pvg2.satnr = _satnr_pvg2.matnr
                                                             
//End of + EREL_EXT 3000002511

{
  key _pvg2.matnr  as matnr,
  key _pvg2.satnr  as satnr,
  key _pvg2.werks  as werks,
  key _pvg2.bwkey  as bwkey,
  key _pvg2.bukrs  as bukrs,
  key _pvg2.land1  as land1,
  key _pvg2.waers  as konwa,
  key _satnr.knumh as knumh,
      @Semantics.amount.currencyCode: 'KONWA'
      @DefaultAggregation: #SUM
      //        sum( _konp.kbetr ) as transfer_price
//Begin of + EREL_EXT 3000002511
//      _matnr.kbetr  as transfer_price,
      case when _RCCAR.low is not initial and _matnr_pvg2.kbetr is not initial
        then _matnr_pvg2.kbetr
        else _matnr.kbetr
      end as transfer_price,
      
      @Semantics.amount.currencyCode: 'KONWA'
      @DefaultAggregation: #SUM
//      _satnr.kbetr as satnr_price
      case when _RCCAR.low is not initial and _satnr_pvg2.kbetr is not initial
        then _satnr_pvg2.kbetr 
        else _satnr.kbetr
      end as satnr_price
//End of + EREL_EXT 3000002511

}
// Start of AEUS_EXT 3000000633
//where
//  _a902.kschl = _trans_kschl.kschl

//group by
//  _pvg2.matnr,
//  _pvg2.satnr,
//  _pvg2.bwkey,
//  _pvg2.bukrs,
//  _pvg2.werks,
//  _pvg2.land1,
//  _pvg2.waers,
//  _satnr.knumh,
//  _matnr.kbetr,
//  _satnr.kbetr
