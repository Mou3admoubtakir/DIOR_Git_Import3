//----------------------------------------------------------------------
// Program Description: Basic CDS View ZFI_I_ANAPLAN_PBI_GLITM_L1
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
// Charm:       3000003355
// TR:          DS2K923496
// Developer:   HCOL_EXT
// Date:        2026-11-25
// Description: Fix of date format in field "RECID": 2026010 -> 202610
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_706 ANAPLAN/PBI GL Items Extract.L1'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XXL,
    dataClass: #MIXED
}
define view entity ZFI_I_ANAPLAN_PBI_GLITM_L1
  with parameters
    p_spras : spras,
    p_ktopl : ktopl
        
//////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
///// V1 
  as select from    acdoca                                                      as _Journal

  //Accounting Doc Item: BSEG
    left outer join ZFI_I_ACCDOC_REF                                            as _BsegRef     on _BsegRef.bukrs                   = _Journal.rbukrs
                                                                                                and _BsegRef.belnr                  = _Journal.belnr
                                                                                                and _BsegRef.gjahr                  = left(_Journal.budat, 4)
                                                                                                and _BsegRef.buzei                  = right(_Journal.docln, 3)
    //Time-Dependent Asset Allocations
    left outer join anlz                                                        as _AssetAlloc  on  _AssetAlloc.bukrs               = _Journal.rbukrs
                                                                                                and _AssetAlloc.anln1               = _Journal.anln1
                                                                                                and _AssetAlloc.anln2               = '0000'
                                                                                                and _AssetAlloc.bdatu               = '99991231'
  //Syrus Nature by Account
    left outer join ZFI_I_ANAPLAN_PBI_SYRUS_NAT(p_spras : $parameters.p_spras ) as _Nature      on _Nature.Account                  = _Journal.racct
      
      //Accounting Doc header: BKPF
      association [0..1] to I_AccountingDocument                                as _AccDoc       on  _AccDoc.CompanyCode            = _Journal.rbukrs
                                                                                                and _AccDoc.FiscalYear              = _Journal.gjahr
                                                                                                and _AccDoc.AccountingDocument      = _Journal.belnr
      //Material: Material Group                        
      association [0..1] to I_Product                                           as _Mat          on  _Mat.Product                   = _Journal.matnr
      
      //Functional Area Text
      association [0..1] to I_FunctionalAreaText                                as _FAreaTxt     on  _FAreaTxt.Language             = $parameters.p_spras
                                                                                                and _FAreaTxt.FunctionalArea        = _Journal.rfarea
    
    
      association [0..1] to I_SegmentText                                       as _SegTxt       on _SegTxt.Language                = $parameters.p_spras
                                                                                                and _SegTxt.Segment                 = _Journal.segment
    
      //Purchase Order(Header)
      association [0..1] to I_PurchaseOrder                                     as _Po           on _Journal.ebeln                  = _Po.PurchaseOrder
                                                                                                and _Journal.rbukrs                 = _Po.CompanyCode
    
      //Purchase Order(Item)
      association [0..1] to I_PurchaseOrderItem                                 as _PoItm        on  _Journal.ebeln                 = _PoItm.PurchaseOrder
                                                                                                 and _Journal.ebelp                 = _PoItm.PurchaseOrderItem
                                                                                                 and (
                                                                                                    _PoItm.Material                 is not initial
                                                                                                    or _PoItm.MaterialGroup         is not initial
                                                                                                  )
    
      //Purchase Order(Item)
      association [0..1] to I_PurchaseOrderScheduleLine                         as _PoSchdl      on  _Journal.ebeln                 = _PoSchdl.PurchaseOrder
                                                                                                 and _Journal.ebelp                 = _PoSchdl.PurchaseOrderItem
                                                                                                 and _PoSchdl.ScheduleLine          = '0001'
                                                                                                 and _PoSchdl.ScheduleLineDeliveryDate is not initial
    
      association [0..1] to I_Supplier                                          as _Supplier     on  _Supplier.Supplier             = _Journal.lifnr
    
    
      association [0..1] to I_CostCenter                                        as _CostCenter   on  _CostCenter.ControllingArea    =  _Journal.kokrs
                                                                                                 and _CostCenter.CostCenter         =  _Journal.rcntr
                                                                                                 and _CostCenter.ValidityEndDate    =  '99991231'
                                                                                                 and _CostCenter.Department         <> ''
    
      association [0..1] to I_ProfitCenter                                      as _ProfitCenter on  _ProfitCenter.ControllingArea  =  _Journal.kokrs
                                                                                                 and _ProfitCenter.ProfitCenter     =  _Journal.prctr
                                                                                                 and _ProfitCenter.ValidityEndDate  =  '99991231'
                                                                                                 and _ProfitCenter.Department       <> ''
{
  key concat( concat( concat( concat( concat( concat( _Journal.belnr, '_' ), _Journal.docln ),  '_' ), _Journal.rbukrs ),  '_' ), left(_Journal.budat,6) ) as recid,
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
      _AccDoc.AccountingDocumentHeaderText                                                                                                               as bktxt,
      _AccDoc.DocumentReferenceID                                                                                                                        as xblnr,
      _Journal.sgtxt,
      _Journal.aufnr,
      _Journal.ebeln,
      _Journal.gkoar,
      _BsegRef.gkart, //Offsetting Account Type

      _Journal.gkont,
      _BsegRef.gkont                                                                                                                                     as gkont1, //Offsetting Account Number

      _Journal.usnam,
      _Journal.bldat,
      _Journal.budat,
      @Semantics.amount.currencyCode: 'rhcur'
      _Journal.hsl,
      _Journal.rhcur,
      @Semantics.amount.currencyCode: 'rwcur'
      _Journal.wsl,
      _Journal.rwcur,

      _Journal.matnr,
      _PoItm.Material,
      _Journal.matnr_copa, //as matnr,


      _Mat.ProductGroup,
      _PoItm.MaterialGroup,
      _Journal.matkl,      //as matkl,

      _Journal.lifnr,
      _Supplier.OrganizationBPName1                                                                                                                      as name1,
      _Journal.rassc,
      _Journal.ebelp,
      _Journal.anln1,
      _Journal.anbwa,
      _Journal.augbl, //Clearing Doc
      _BsegRef.augdt                                                                                                                                     as augdt1, //Clearing Date
      _Journal.augdt,

      _BsegRef.netdt, //Net Due Date


      //Business Partner Reference Key
      _Journal.glaccount_type,
      _Journal.rfarea,
      _FAreaTxt.FunctionalAreaName                                                                                                                       as fkbtx,
      _Journal.segment,
      _SegTxt.SegmentName                                                                                                                                as segtx,

      _Nature.Nature,
      cast(_Nature.NatureDescription as zcorfi006e_synat_descr)                                                                                            as synatdescr,
      
      _CostCenter.Department                                                                                                                             as CostCenterDepartment,
      _ProfitCenter.Department                                                                                                                           as ProfitCenterDepartment,

      _Journal.zuonr,
      _AssetAlloc.caufn,
      _Journal.xreversed,

      cast(_BsegRef.augdt as zfi_pay_date)                                                                                                               as pay_date, //Payment DateDate

      cast(_Po.CreationDate as zfi_po_date)                                                                                                              as aedat, //Creation Date
      cast(_PoSchdl.ScheduleLineDeliveryDate as zfi_po_deliv_date)                                                                                       as eindt, //PO Delivery Date
      _BsegRef.xref2

}

