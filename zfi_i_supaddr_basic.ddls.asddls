//----------------------------------------------------------------------------------------------------------------
// CDS Description:
// Author/Developer      : GSUP_EXT (Supraja Garlapati)
// CDS View Name         : ZFI_I_SUPADDR_BASIC
// Title                 : Business Partners Suppliers Address Details
// Project Description   : AF-2500 (I_221) - BP Supplier SAP to PLM
// TSD Name              : TSD_SAP_I_221_V1.0_Business Partner
// Jira                  : DL-636 - Interface AF-2500 [SAP=>PLM] - Business Partners
// Interface ID          : AF-2500
// RICEFW ID             : I_221
// Charm                 : 3000002959
// WB Transport          : DS2K920017
// Created/Changed Date  : 2026-07-15
// Purpose               : Retrieves Business Partner address information for supplier master extraction.
//-----------------------------------------------------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'I_221 View for BP Supplier Details'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #BASIC
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #L,
    dataClass: #MASTER
}
define view entity ZFI_I_SUPADDR_BASIC
  as select from    I_BusinessPartnerAddress as _DefaultAddress
    left outer join ZPARAMETERS              as _parameters on  _parameters.ParamName = 'ADDRESS4'
                                                            and _parameters.RicefwId  = 'I_221'
                                                            and _parameters.Activ     = 'X'
{
  key  _DefaultAddress.BusinessPartner                                                             as BP,
  key  _DefaultAddress.AddressNumber                                                               as AddressNumber,
       concat_with_space(
       concat_with_space(
        concat_with_space(
          _DefaultAddress._Address.StreetName,
          _DefaultAddress._Address.CityName,
          1
        ),
        _DefaultAddress._Address.PostalCode,
        1
       ),
       _DefaultAddress._Address.Country,
       1
       )                                                                                           as Address,
       _DefaultAddress._Address.StreetName                                                         as Address1,
       concat_with_space(_DefaultAddress._Address.PostalCode, _DefaultAddress._Address.CityName,1) as Address2,
       _parameters.ParamValue                                                                      as Address4,
       _DefaultAddress._Address.CityName                                                           as CityName,
       _DefaultAddress._Address.PostalCode                                                         as PostalCode,
       _DefaultAddress._Address.Country                                                            as Country,
       _DefaultAddress._Address.CountyCode                                                         as CountryCode,
       _DefaultAddress._Address.CorrespondenceLanguage                                             as Lang

}
