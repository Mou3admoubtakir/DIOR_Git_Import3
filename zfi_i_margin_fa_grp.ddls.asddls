//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_MARGIN_FA_GRP
//*&---------------------------------------------------------------------*
//*&  Project       : <Project name>
//*&  RICEFW        : FCC_R_1006
//*&  Dev.Ref.      : STF-991
//*&  Title         : Report Margin Controlling
//*& Description: CDS view to create the following Functional Area Groups
//*& depending on the Functional Area:
//*& - Net Sales
//*& - COGS
//*& - COST
//*& - None operating
//*&
//*&  Author        :       HCOL_EXT / Harry COLMAR
//*&  Creation Date :       15.06.2026
//*&  Transport Request :   DS2K919625 (wk)
//*&  CHARM         :       3000002901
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
@EndUserText.label: 'FCC_R_1006 CDS View for Margin Report'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #C,
    sizeCategory: #M,
    dataClass: #MIXED
}

define view entity ZFI_I_MARGIN_FA_GRP
  as select from tvarvc      as _FARef

    inner join   hrrp_node_n as _FaHierarchy        on  _FaHierarchy.hrytyp         = '0112'
                                                    and _FaHierarchy.hryid          = 'H112/ZFBMARGIN'
                                                    and _FaHierarchy.parnode        = concat('0',_FARef.low)

left outer join hrrp_nodet_n as _FaHierarchyText    on  _FaHierarchyText.spras      = 'E'
                                                    and _FaHierarchyText.hrytyp     = _FaHierarchy.hrytyp
                                                    and _FaHierarchyText.hryid      = _FaHierarchy.hryid
                                                    and _FaHierarchyText.hrynode    = _FaHierarchy.parnode

{
  key _FaHierarchy.nodevalue as FunctionalArea,
      _FaHierarchy.parnode   as ParentNode,
      _FaHierarchy.nodetype  as NodeType,
      _FaHierarchyText.nodetxt as FunctionAreaGroup,
      case when _FARef.numb = '0000' then '0'
      else ltrim(cast(_FARef.numb as char4),'0') end as FunctionAreaGroupSort
    

}
where _FARef.name  = 'ZFCC_R_1006_FAGRP_NODE'
