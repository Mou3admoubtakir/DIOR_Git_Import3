//----------------------------------------------------------------------------------------------------------------
// CDS Description:
// Author/Developer      : GSUP_EXT (Supraja Garlapati)
// CDS View Name         : ZFI_I_SUPMID_BASIC
// Title                 : Business Partners MID ID
// Project Description   : AF-2500 (I_221) - BP Supplier SAP to PLM
// TSD Name              : TSD_SAP_I_221_V1.0_Business Partner
// Jira                  : DL-636 - Interface AF-2500 [SAP=>PLM] - Business Partners
// Interface ID          : AF-2500
// RICEFW ID             : I_221
// Charm                 : 3000002959
// WB Transport          : DS2K920017
// Created/Changed Date  : 2026-07-15
// Purpose               : Returns BP MID ID Number
//-----------------------------------------------------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_221 View for BP Suppliers MID'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #BASIC
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity ZFI_I_SUPMID_BASIC
  as select from I_BuPaIdentification as _Mid
    inner join   ZPARAMETERS          as _parameters on  _Mid.BPIdentificationType = _parameters.ParamValue
                                                     and _parameters.ParamName     = 'MID_IDNUMBER'
                                                     and _parameters.RicefwId      = 'I_221'
                                                     and _parameters.Activ         = 'X'
{
  key  _Mid.BusinessPartner        as BP,
  key  _Mid.BPIdentificationType   as IDType,
       _Mid.BPIdentificationNumber as IDNumber
}
