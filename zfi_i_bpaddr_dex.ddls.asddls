/*----------------------------------------------------------------------*
 * CDS View Name         : ZFI_I_BPADDR_DEX
 * Object type           : Custom CDS wrapper / extraction view
 * Title                 : BP Address for Datasphere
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
 * Purpose               : Expose BP address assignment and postal address details at BusinessPartner + AddressNumber grain.
 *
 *----------------------------------------------------------------------*
 */

@AbapCatalog.viewEnhancementCategory: [ #NONE ]

@AccessControl.authorizationCheck: #NOT_REQUIRED

@Analytics.dataCategory: #FACT

@Analytics.dataExtraction: { enabled: true,
                             delta.changeDataCapture.mapping: [ { table: 'but020',
                                                                  role: #MAIN,
                                                                  viewElement: [ 'BusinessPartner', 'AddressNumber' ],
                                                                  tableElement: [ 'Partner', 'addrnumber' ] },
                                                                { table: 'adrc',
                                                                  role: #LEFT_OUTER_TO_ONE_JOIN,
                                                                  viewElement: [ 'AddressNumber' ],
                                                                  tableElement: [ 'addrnumber' ] } ] }

@EndUserText.label: 'BP Address for Datasphere'

@Metadata.ignorePropagatedAnnotations: true

@ObjectModel.supportedCapabilities: [ #EXTRACTION_DATA_SOURCE ]
@ObjectModel.usageType: { serviceQuality: #A, sizeCategory: #XL, dataClass: #MASTER }

define view entity ZFI_I_BPADDR_DEX
  as select from I_BusinessPartnerAddress as BPAddress

{
  key BPAddress.BusinessPartner            as BusinessPartner,
  key BPAddress.AddressNumber              as AddressNumber,

      BPAddress.ValidityStartDate          as ValidityStartDate,
      BPAddress.ValidityEndDate            as ValidityEndDate,
      BPAddress.BusinessPartnerAddressUUID as BusinessPartnerAddressUUID,
      BPAddress.BPTargetAddressID          as BPTargetAddressID,
      BPAddress.BPAddressMoveDateTime      as BPAddressMoveDateTime,

      BPAddress.CareOfName                 as CareOfName,
      BPAddress.FormOfAddress              as FormOfAddress,
      BPAddress.FullName                   as FullName,
      BPAddress.HouseNumber                as HouseNumber,
      BPAddress.StreetName                 as StreetName,
      BPAddress.HouseNumberSupplementText  as HouseNumberSupplementText,
      BPAddress.District                   as District,
      BPAddress.PostalCode                 as PostalCode,
      BPAddress.CityName                   as CityName,
      BPAddress.Country                    as Country,
      BPAddress.Region                     as Region,
      BPAddress.AddressTimeZone            as AddressTimeZone,
      BPAddress.TaxJurisdiction            as TaxJurisdiction,
      BPAddress.TransportZone              as TransportZone,
      BPAddress.CompanyPostalCode          as CompanyPostalCode,
      BPAddress.DeliveryServiceNumber      as DeliveryServiceNumber,
      BPAddress.POBox                      as POBox,
      BPAddress.POBoxIsWithoutNumber       as POBoxIsWithoutNumber,
      BPAddress.POBoxPostalCode            as POBoxPostalCode,
      BPAddress.POBoxLobbyName             as POBoxLobbyName,
      BPAddress.POBoxDeviatingCityName     as POBoxDeviatingCityName,
      BPAddress.POBoxDeviatingRegion       as POBoxDeviatingRegion,
      BPAddress.POBoxDeviatingCountry      as POBoxDeviatingCountry,
      BPAddress.CorrespondenceLanguage     as CorrespondenceLanguage,
      BPAddress.PrfrdCommMediumType        as PrfrdCommMediumType,
      BPAddress.StreetPrefixName           as StreetPrefixName,
      BPAddress.AdditionalStreetPrefixName as AdditionalStreetPrefixName,
      BPAddress.StreetSuffixName           as StreetSuffixName,
      BPAddress.AdditionalStreetSuffixName as AdditionalStreetSuffixName,
      BPAddress.HomeCityName               as HomeCityName,
      BPAddress.DeliveryServiceTypeCode    as DeliveryServiceTypeCode,
      BPAddress.AddressStreetUnusable      as AddressStreetUnusable,
      BPAddress.AddressPostBoxUnusable     as AddressPostBoxUnusable,
      BPAddress.Building                   as Building,
      BPAddress.Floor                      as Floor,
      BPAddress.RoomNumber                 as RoomNumber,
      BPAddress.County                     as County,
      BPAddress.CountyCode                 as CountyCode,
      BPAddress.TownshipCode               as TownshipCode,
      BPAddress.TownshipName               as TownshipName,
      BPAddress.CityFileTestStatus         as CityFileTestStatus,

      BPAddress.PhoneNumber                as PhoneNumber,
      BPAddress.PhoneNumberCountry         as PhoneNumberCountry,
      BPAddress.PhoneNumberExtension       as PhoneNumberExtension,
      BPAddress.FaxNumber                  as FaxNumber,
      BPAddress.FaxCountry                 as FaxCountry,
      BPAddress.FaxNumberExtension         as FaxNumberExtension,
      BPAddress.MobilePhoneNumber          as MobilePhoneNumber,
      BPAddress.MobilePhoneCountry         as MobilePhoneCountry,
      BPAddress.EmailAddress               as EmailAddress,
      BPAddress.URLFieldLength             as URLFieldLength,
      BPAddress.WebsiteURL                 as WebsiteURL
}
