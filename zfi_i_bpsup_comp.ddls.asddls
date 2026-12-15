//----------------------------------------------------------------------------------------------------------------
// CDS Description:
// Author/Developer      : GSUP_EXT (Supraja Garlapati)
// CDS View Name         : ZFI_I_BPSUP_COMP
// Title                 : Business Partners Suppliers Details
// Project Description   : AF-2500 (I_221) - BP Supplier SAP to PLM
// TSD Name              : TSD_SAP_I_221_V1.0_Business Partner
// Jira                  : DL-636 - Interface AF-2500 [SAP=>PLM] - Business Partners
// Interface ID          : AF-2500
// RICEFW ID             : I_221
// Charm                 : 3000002959
// WB Transport          : DS2K920017
// Created/Changed Date  : 2026-07-15
// Purpose               : Composite CDS view that consolidates Business Partner, supplier, address, role,
//                         and tax details for supplier master extraction.
//-----------------------------------------------------------------------------------------------------------------

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_221 BP Supplier Details'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #COMPOSITE
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #XL,
    dataClass: #MIXED
}
define view entity ZFI_I_BPSUP_COMP
  //To fetch Supplier Basic Data with the required Business Partner role.
  as select from ZFI_I_SUPBP_BASIC   as _SupplBase
  //To fetch Supplier Address Details
    inner join   ZFI_I_SUPADDR_BASIC as _SupplAdd on _SupplBase.BusinessPartner = _SupplAdd.BP
  //To Fetch Supplier MID Id from BP ID
  association [0..1] to ZFI_I_SUPMID_BASIC          as _MID          on _SupplBase.BusinessPartner = _MID.BP
  //To fetch Supplier Tax Details
  association [0..*] to I_Businesspartnertaxnumber  as _TaxDetails   on _SupplBase.BusinessPartner = _TaxDetails.BusinessPartner
  //To fetch Supplier Company Details
  association [0..*] to I_SupplierCompany           as _SupplierComp on _SupplBase.BusinessPartner = _SupplierComp.Supplier
  //To fetch Supplier of the BP
  association [0..1] to I_SupplierToBusinessPartner as _Supplier     on _SupplBase.BusinessPartnerUUID = _Supplier.BusinessPartnerUUID
  //To fetch Customer of the BP
  association [0..1] to I_CustomerToBusinessPartner as _Customer     on _SupplBase.BusinessPartnerUUID = _Customer.BusinessPartnerUUID
{
  key  _SupplBase.BusinessPartner          as BusinessPartner,
       _SupplBase.BusinessPartnerRole      as BusinessPartnerRole,
       _SupplAdd.AddressNumber             as AddressNumber,
       _MID.IDType                         as MIDIdType,
       _TaxDetails.BPTaxType               as TaxType,
       _SupplierComp.CompanyCode           as CompanyCode,
       case
       when _SupplBase.BusinessPartnerRole = 'FLVN00' or _SupplBase.BusinessPartnerRole = 'FLVN01'
       then
       _Supplier.Supplier
       end                                 as Supplier,
       case
       when _SupplBase.BusinessPartnerRole = 'FLCU00' or _SupplBase.BusinessPartnerRole = 'FLCU01'
       then _Customer.Customer
       end                                 as Customer,
       _SupplBase.BusinessPartnerName      as BusinessPartnerName,
       _SupplBase.ERPStatus                as ERPStatus,
       _SupplAdd.Address                   as Address,
       _SupplAdd.Address1                  as Address1,
       _SupplAdd.Address2                  as Address2,
       _SupplAdd.Address4                  as Address4,
       _SupplAdd.CityName                  as CityName,
       _SupplAdd.PostalCode                as PostalCode,
       _SupplAdd.CountryCode               as CountryCode,
       _SupplAdd.Country                   as Country,
       _TaxDetails.BPTaxNumber             as VATRegistrationNumber,
       _SupplierComp.PreviousAccountNumber as PreviousAccountNumber,
       _SupplierComp.Currency              as Currency,
       _SupplBase.LastChangeDate           as LastChangedDate,
       _SupplBase.LastChangeTime           as LastChangedTime,
       _MID.IDNumber                       as MID
}
