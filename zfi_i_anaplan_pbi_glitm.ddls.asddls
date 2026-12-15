//----------------------------------------------------------------------
// Program Description: Root CDS View ZFI_I_ANAPLAN_PBI_GLITM
// Developer:       HCOL_EXT
// Creation Date:   2026-11-02
// RICEFW/Ref:      I_706 Anaplan/PowerBI GL Items Extraction
// Charm:           3000003355
// TR:              DS2K922573
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_706 ANAPLAN/PBI GL Items Extract.Root'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XXL,
    dataClass: #MIXED
}
define view entity ZFI_I_ANAPLAN_PBI_GLITM
  with parameters
    p_spras : spras,
    p_ktopl : ktopl
   
  as select from ZFI_I_ANAPLAN_PBI_GLITM_L1(p_ktopl : $parameters.p_ktopl, 
                                            p_spras: $parameters.p_spras) as _Journal
                                                                                                                                                                                                                                                                                                                                                              
{
  key _Journal.recid,
  key _Journal.rldnr,
  key _Journal.gjahr,
  key _Journal.belnr,
  key _Journal.docln,
  key _Journal.rbukrs,
      _Journal.blart,
      _Journal.rcntr,
      _Journal.prctr,
      _Journal.racct,
      _Journal.ktopl,
      _Journal.bktxt,
      _Journal.xblnr,
      _Journal.sgtxt,
      _Journal.aufnr,
      _Journal.ebeln,
      
      case when _Journal.gkoar <> '' then _Journal.gkoar
           else _Journal.gkart  end                                                                                                                  as gkoar, //Offsetting Account Type

      case when _Journal.gkont <> '' then _Journal.gkont 
           else _Journal.gkont1 end                                                                                                                   as gkont, //Offsetting Account Number


      cast('' as txt50_skat)                                                                                                                          as txt50,
      
      _Journal.usnam,
      _Journal.bldat,
      _Journal.budat,
      @Semantics.amount.currencyCode: 'rhcur'
      _Journal.hsl,
      _Journal.rhcur,
      @Semantics.amount.currencyCode: 'rwcur'
      _Journal.wsl,
      _Journal.rwcur,
      
      case when _Journal.matnr      <> '' then _Journal.matnr
           when _Journal.Material   <> '' then _Journal.Material
           else _Journal.matnr_copa end                                                                                                             as matnr,

      
      case when _Journal.ProductGroup   <> '' then _Journal.ProductGroup                         
           when _Journal.MaterialGroup  <> '' then _Journal.MaterialGroup
           else _Journal.matkl end                                                                                                                  as matkl,                    

      cast('' as wgbez)                                                                                                                             as wgbez,
      _Journal.lifnr,
      _Journal.name1,
      _Journal.rassc,
      _Journal.ebelp,
      _Journal.anln1,
      _Journal.anbwa,      
      _Journal.augbl,                                                                                                                                         //Clearing Doc
      case when _Journal.augdt1 > '00000000' then _Journal.augdt1
           else _Journal.augdt end                                                                                                                  as augdt, //Clearing Date

      case when _Journal.netdt > '00000000' then _Journal.netdt
           else cast('00000000' as netdt) end                                                                                                       as netdt, //Net Due Date

      case when _Journal.netdt > '00000000'
           and  _Journal.netdt < $session.system_date then cast( 'X' as zfi_due_net)
           else cast( '' as zfi_due_net) end                                                                                                        as due_net, //Net Due Indicator

      //Business Partner Reference Key
      _Journal.glaccount_type,
      _Journal.rfarea,
      _Journal.fkbtx,
      _Journal.segment,
      _Journal.segtx,
      
//Syrus Data  
      cast(
        substring( _Journal.Nature, instr( _Journal.Nature, '.' ) + 1, length( _Journal.Nature ) )
      as zcorfi006e_synat)                                                                                                                          as synat,
    
      _Journal.synatdescr,
      
      case when _Journal.CostCenterDepartment <> '' then cast(_Journal.CostCenterDepartment as abtei)
           else cast(_Journal.ProfitCenterDepartment as abtei) end                                                                                  as abtei,
            
      _Journal.zuonr,
      _Journal.caufn,
      _Journal.xreversed,

      _Journal.pay_date,  //Payment DateDate
      
      _Journal.aedat,     //Creation Date
      _Journal.eindt,     //PO Delivery Date
      _Journal.xref2

}  

