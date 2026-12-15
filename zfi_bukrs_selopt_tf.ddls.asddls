@EndUserText.label: 'Table function for Company Code SelOpt'
define table function ZFI_BUKRS_SELOPT_TF
with parameters p_bukrs : wclause
returns {
  mandt : abap.clnt;
  bukrs : bukrs;
  
}
implemented by method zcl_amdp_helper=>get_bukrs;
