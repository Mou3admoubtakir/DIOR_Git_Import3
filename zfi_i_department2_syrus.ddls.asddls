//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1029
//*&  Dev.Ref.      : STF-1085
//*&  Title         : Journal Entry Analyzer(Syrus Nature & department)
//*& Description: CDS view to fetch the department prior to the Cost Center
//*& or from the profit center at second place
//*&
//*&  Author        :       HCOL_EXT / Harry COLMAR
//*&  Creation Date :       02.10.2026
//*&  Transport Request :   DS2K921723, DS2K922366 (wk)
//*&  CHARM         :       3000003253
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:   
// TR   :   
//
// Jira:
// Developer:
// Date:
// Description:
//---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FCC_R_1006 Departement SYRUS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity ZFI_I_DEPARTMENT2_SYRUS
  as select from I_CostCenter       as _CostCenter
//    inner join   Z_FI_SYRUS_MAPPING as _Syrus on _Syrus.department = _CostCenter.Department
{

  key _CostCenter.ControllingArea as ControllingArea,
      //  key CostCenter      as Center,
  key _CostCenter.CostCenter      as CostCenter,
  key cast('' as prctr)           as ProfitCenter,
      @Semantics.businessDate.to: true
  key _CostCenter.ValidityEndDate as ValidityEndDate,
//  key _Syrus.Account,
//  key _Syrus.functionalArea,    
//      _Syrus.department           as Department,
//      _Syrus.NatureCode           as Nature,
    _CostCenter.Department           as Department,
      'X'             as CostCenterIndicator
}
where _CostCenter.ControllingArea = 'CDGC'          //+DS2K922366
  and _CostCenter.CostCenter      <> ''
  and _CostCenter.ValidityEndDate =  '99991231'
  and _CostCenter.Department      <> ''

union select from I_ProfitCenter     as _ProfitCenter
//  inner join      Z_FI_SYRUS_MAPPING as _Syrus on _Syrus.department = _ProfitCenter.Department
{

  key _ProfitCenter.ControllingArea as ControllingArea,
      //  key ProfitCenter    as Center,
  key cast('' as kostl)             as CostCenter,
  key _ProfitCenter.ProfitCenter    as ProfitCenter, //Profit Center

  key _ProfitCenter.ValidityEndDate as ValidityEndDate,
//  key _Syrus.Account,
//  key _Syrus.functionalArea,  
//      _Syrus.department             as Department,
//      _Syrus.NatureCode             as Nature,
      _ProfitCenter.Department        as Department,
      ''             as CostCenterIndicator
}
where _ProfitCenter.ControllingArea = 'CDGC'        //+DS2K922366
  and _ProfitCenter.ProfitCenter    <> ''
  and _ProfitCenter.ValidityEndDate =  '99991231'
  and _ProfitCenter.Department      <> ''
