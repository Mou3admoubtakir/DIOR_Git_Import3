//----------------------------------------------------------------------------------------------------------------
// CDS Description:
// Author/Developer      : GSUP_EXT (Supraja Garlapati)
// CDS View Name         : ZFI_I_SUPBP_BASIC
// Title                 : Business Partners Suppliers Details
// Project Description   : AF-2500 (I_221) - BP Supplier SAP to PLM
// TSD Name              : TSD_SAP_I_221_V1.0_Business Partner
// Jira                  : DL-636 - Interface AF-2500 [SAP=>PLM] - Business Partners
// Interface ID          : AF-2500
// RICEFW ID             : I_221
// Charm                 : 3000002959
// WB Transport          : DS2K920017
// Created/Changed Date  : 2026-07-15
// Purpose               : Returns Business Partners Suppliers associated with the required Business Partner role.
//-----------------------------------------------------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_221 View for BP Suppliers'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #BASIC
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity ZFI_I_SUPBP_BASIC
  as select from I_BusinessPartner            as _BP
    inner join   I_BusinessPartner_to_BP_Role as _BPRole     on _BP.BusinessPartner = _BPRole.BusinessPartner
    inner join   ZPARAMETERS                  as _parameters on  _BPRole.BusinessPartnerRole = _parameters.ParamValue
                                                             and _parameters.ParamName       = 'BP_ROLES'
                                                             and _parameters.RicefwId        = 'I_221'
                                                             and _parameters.Activ           = 'X'
{
  key _BP.BusinessPartner         as BusinessPartner,
  key _BPRole.BusinessPartnerRole as BusinessPartnerRole,
      _BP.BusinessPartnerName     as BusinessPartnerName,
      cast(
            case
              when _BP.BusinessPartnerIsBlocked = 'X'
                then 'Blocked'
              when _BP.IsMarkedForArchiving = 'X'
                then 'Archived'
              else 'Active'
             end as abap.char( 10 )
          )                       as ERPStatus,
      _BP.BusinessPartnerUUID     as BusinessPartnerUUID,
      _BP.LastChangeDate          as LastChangeDate,
      _BP.LastChangeTime          as LastChangeTime
}
