/*----------------------------------------------------------------------*
 * CDS View Name         : ZFI_I_BPROLE_DEX
 * Object type           : Custom CDS wrapper / extraction view
 * Title                 : BP Role Assignment for Datasphere
 * Project Description   : AF-2511 (I_095) - SAP Business Partner to Anaplan
 * TSD Name              : TSD_SAP_I_095_V1.0_Business Partner
 * Jira                  : DL-631 - Interface AF-2511 [SAP=>Anaplan] - Business Partners
 * CHARM ID              : 3000002958
 * Interface ID          : AF-2511
 * RICEFW ID             : I_095
 * WB Transport          : DS2K920013
 * Author/Developer      : JANU_EXT (Anugrah James)
 * Created Date          : 2026-07-10
 * Last Changed Date     : 2026-07-31
 * Purpose               : Encapsulate I_BusinessPartner_to_BP_Role and expose BP role assignment fields for Datasphere.
 *
 *----------------------------------------------------------------------*
 */

@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@Analytics.dataCategory: #FACT
@Analytics.dataExtraction: { enabled: true, delta.changeDataCapture.automatic: true }

@EndUserText.label: 'BP Role Assignment for Datasphere'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.supportedCapabilities: [ #EXTRACTION_DATA_SOURCE ]
@ObjectModel.usageType: { serviceQuality: #A, sizeCategory: #M, dataClass: #MASTER }

define view entity ZFI_I_BPROLE_DEX
  as select from I_BusinessPartner_to_BP_Role as BPRole

{
  key BPRole.BusinessPartner     as BusinessPartner,
  key BPRole.BusinessPartnerRole as BusinessPartnerRole,

      BPRole.ValidFrom           as ValidFrom,
      BPRole.ValidTo             as ValidTo,
      BPRole.RoleCategory        as RoleCategory,
      BPRole.AuthorizationGroup  as AuthorizationGroup
}
