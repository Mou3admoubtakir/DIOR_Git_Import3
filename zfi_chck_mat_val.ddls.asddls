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
// Revision History-----------------------------------------------------
// Charm: 3000000979
// TR: DS2K906320
// Developer: AEUS_EXT
// Date:  2024-11-27
// Description: Change data type of parameter value
//----------------------------------------------------------------------
// Revision History
// Charm: 3000001881
// Jira:  STF-627
// TR:    DS1K907313
// Developer: HCOL_EXT
// Date:  2025-09-10
// Description: PVG2 Report Optimization
//----------------------------------------------------------------------*
// Revision History
// Charm: 3000001881
// Jira:  STF-743
// TR:    DS1K907456
// Developer: HCOL_EXT
// Date:  2025-10-06
// Description: Removal of 'p_from' & 'p_to' parameters
//----------------------------------------------------------------------*
// Revision History
// Charm: 3000002096
// Jira:  STF-761 / STF-762
// TR:    DS1K907816
// Developer: HCOL_EXT
// Date:  2025-11-05
// Description:
// The stock quantity(mbew.lbkum) is added to output list so update of 
// the price could be done for material with or without stock depending
// on the end-user choice
//----------------------------------------------------------------------*
@AbapCatalog.sqlViewName: 'ZVFI_CHK_MAT_VAL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AbapCatalog.dataMaintenance: #DISPLAY_ONLY
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Valuation for PVG2 Main'
define view ZFI_CHCK_MAT_VAL 
    with parameters
        p_mstae  : mstae,
//        p_from   : budat,                                 //-HCOL_EXT STF-743
//        p_to     : budat,                                 //-HCOL_EXT STF-743
////Begin of replacement - HCOL_EXT - DS1K907313        
//        p_reason : kongr,
//        p_bukrs  : wclause,
//        p_werks  : wclause,
//        p_matnr  : wclause,
//        p_trans  : wclause
        p_bukrs  : bukrs
////End of replacement - HCOL_EXT - DS1K907313
        
as select from
    ZFI_PVG2_MAT_VAL( p_mstae  : $parameters.p_mstae,
//                      p_from   : $parameters.p_from,      //-HCOL_EXT STF-743
//                      p_to     : $parameters.p_to,        //-HCOL_EXT STF-743
////Begin of replacement - HCOL_EXT - DS1K907313                         
//                      p_reason : $parameters.p_reason,
//                      p_bukrs  : $parameters.p_bukrs,
//                      p_werks  : $parameters.p_werks,
//                      p_matnr  : $parameters.p_matnr 
                      p_bukrs  : $parameters.p_bukrs
////End of replacement - HCOL_EXT - DS1K907313                         
                      ) as _pvg2
    left outer join ZFI_I_TRANSFER( p_mstae  : $parameters.p_mstae,
//                            p_from   : $parameters.p_from,    //-HCOL_EXT STF-743
//                            p_to     : $parameters.p_to,      //-HCOL_EXT STF-743
////Begin of replacement - HCOL_EXT - DS1K907313                               
//                            p_reason : $parameters.p_reason,
//                            p_bukrs  : $parameters.p_bukrs,
//                            p_werks  : $parameters.p_werks,
//                            p_matnr  : $parameters.p_matnr,
//                            p_trans  : $parameters.p_trans) as _transfer                              
                            p_bukrs  : $parameters.p_bukrs) as _transfer
////End of replacement - HCOL_EXT - DS1K907313                             
                                                            on _pvg2.land1 = _transfer.land1
                                                            and _pvg2.matnr = _transfer.matnr
                                                            and _pvg2.werks = _transfer.werks
                                                            and _pvg2.bwkey = _transfer.bwkey
                                                            and _pvg2.bukrs = _transfer.bukrs
   {
        key _pvg2.matnr as matnr,
        key _pvg2.werks as werks,
        key _pvg2.matkl as matkl,             //+HCOL_EXT STF-627 DS1K907313
        key _pvg2.bwkey as bwkey,
        key _pvg2.bukrs as bukrs_sel,
        key _pvg2.land1 as land1,
            _pvg2.waers as konwa,
////Begin of deletion - HCOL_EXT - STF-743 - DS1K907456 - 2025-10-06               
//            _pvg2.cpudt as cpudt,
//            _pvg2.cputm as cputm,
//            _pvg2.kongr as kongr,
////End of deletion - HCOL_EXT - STF-743 - DS1K907456 - 2025-10-06
            _pvg2.lbkum,                   //+HCOL_EXT - STF-762           
            @Semantics.amount.currencyCode: 'KONWA'
            @DefaultAggregation: #SUM
            //Changed by AEUS_EXT 3000000633
//            _transfer.transfer_price as transfer_price
            case when _transfer.transfer_price <> 0 then _transfer.transfer_price
                 when _transfer.satnr_price <> 0 then _transfer.satnr_price else 0 end as transfer_price

   }
   
group by _pvg2.matnr,
         _pvg2.bwkey,
         _pvg2.bukrs,
         _pvg2.werks,
         _pvg2.matkl,                       //+HCOL_EXT STF-627 DS1K907313         
         _pvg2.land1,
//         _pvg2.matdoc_count,              //-HCOL_EXT - STF-743
//         _pvg2.mlit_count,                //-HCOL_EXT - STF-743
//         _pvg2.mlhd_count,                //-HCOL_EXT - STF-743
         _pvg2.waers,
         _transfer.transfer_price,
         _transfer.satnr_price, //AEUS_EXT
//         _pvg2.cpudt,                     //-HCOL_EXT - STF-743
//         _pvg2.cputm,                     //-HCOL_EXT - STF-743
//         _pvg2.kongr;                     //-HCOL_EXT - STF-743
         _pvg2.lbkum;                       //+HCOL_EXT - STF-762 
         
         
         


