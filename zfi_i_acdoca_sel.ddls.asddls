/////////////////////////////////////////////////////////////////////////
//----------------------------------------------------------------------
// Program Description:
// Developer:       AEUS_EXT
// Creation Date:   2024-10-02
// RICEFW/Ref:      R_096 Report for Stock Equation
// Charm:           3000000680
// TR:              DS2K906638
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:
// Description:
//----------------------------------------------------------------------
@AbapCatalog.sqlViewName: 'ZVFI_ACDOCA_SEL'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_096 ACDOCA Selection'
@ClientHandling: { type: #CLIENT_DEPENDENT,
                   algorithm: #SESSION_VARIABLE }

define view ZFI_I_ACDOCA_SEL
  with parameters
    p_start : budat,
    p_end   : budat
  as select distinct from acdoca                                             as _Acdoca

    right outer join      ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCK_BS_GL' ) as _StockGL on _StockGL.low = _Acdoca.racct
{
  _Acdoca.rldnr  as Ledger,
  _Acdoca.rbukrs as CompanyCode,
  _Acdoca.prctr  as ProfitCenter,
  _Acdoca.racct  as GLAccount,
  _Acdoca.matnr  as Material,
  _Acdoca.werks  as Plant,
  _Acdoca.lifnr  as Supplier
}

where
  _Acdoca.budat <= $parameters.p_end


union select distinct from matdoc                                              as _Matdoc
  left outer join          I_Ledger                                            as _Ledger   on _Ledger.IsLeadingLedger = 'X'
  right outer join         ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_MOVEMENT_KEY' ) as _Movement on _Movement.low = _Matdoc.bwart
  right outer join         ZFI_I_TVARVC_BASIC( p_varname: 'ZFI_STOCK_BS_GL' )  as _StockGL  on _StockGL.name = 'ZFI_STOCK_BS_GL'
{
  _Ledger.Ledger as Ledger,
  _Matdoc.bukrs  as CompanyCode,
  _Matdoc.prctr  as ProfitCenter,
  _StockGL.low   as GLAccount,
  _Matdoc.matnr  as Material,
  _Matdoc.werks  as Plant,
  _Matdoc.lifnr  as Supplier
}
where
      _Matdoc.budat > $parameters.p_start
  and _Matdoc.budat <= $parameters.p_end
