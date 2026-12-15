//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_VENDOR_INFO
//*&---------------------------------------------------------------------*
//*&  Project       : FI AP                                    
//*&  Dev.Ref.      : Jira ACCT-1091 / STF-663   
//*&  Charm         : 3000001468                        
//*&  Title         : Vendor General Data
//*&  Description   : CDS View to fetch vendor data from LFA1, LFB1, LFM1,
//*&                  LFBK, BNKA, TIBAN table as it was in old SAP query 
//*&                  called "QUE_AROD_EX_01"             
//*&  Author        : HCOL_EXT / Harry COLMAR                            *
//*&  Creation Date : 28.08.2025                                         *
//*&  Transport Request : DS1K906380 (wk)                                *
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
//*&    Date   | Transport  |  Author  | Updates Descriptions            *
//*& ----------|------------|----------|---------------------------------*
//*& JJ.MM.YYYY|            |          |                                 *
//*&---------------------------------------------------------------------*
//*& 28.08.2025| DS1K906380 | HCOL_EXT |  Intial version                 *
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:   3000002249
// TR:      DS1K908629
// Jira:    STF-839
// Developer:   HCOL_EXT
// Date:        09.01.2026
// Description: LEGAL Sapphire - Add new fields to CDS for Japan:
// Payment method supplement, payment reason, Region, Bank Intruction Key
//*&---------------------------------------------------------------------*
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'STF-683 CDS View for MD Vendor info'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_VENDOR_INFO 
as select from  lfa1                as _Vendor
left outer join t002t               as _CountryKeyTxt       on _CountryKeyTxt.spras       = $session.user
                                                           and _CountryKeyTxt.sprsl       = _Vendor.land1

left outer join t005u               as _RegionTxt           on _RegionTxt.spras           = 'E'                             //+HCOL_EXT STF-839
                                                           and _RegionTxt.land1           = _Vendor.land1                   //+HCOL_EXT STF-839         
                                                           and _RegionTxt.bland           = _Vendor.regio                   //+HCOL_EXT STF-839
                                                         
left outer join lfb1                as _Vendor_CompCodeInfo on _Vendor_CompCodeInfo.lifnr = _Vendor.lifnr

left outer join farp_payt_rsn_tx    as _PaymentReasonTxt    on _PaymentReasonTxt.payt_rsn = _Vendor_CompCodeInfo.paytrsn   //+HCOL_EXT STF-839
                                                           and _PaymentReasonTxt.spras    = 'E'                            //+HCOL_EXT STF-839
                                                           
left outer join t042h               as _PaymentMethSuppTxt on _PaymentMethSuppTxt.uzawe = _Vendor_CompCodeInfo.uzawe       //+HCOL_EXT STF-839
                                                           and _PaymentMethSuppTxt.spras    = 'E'                          //+HCOL_EXT STF-839                                                           
                                                           
                                                           
left outer join lfm1                as _Vendor_PurOrgInfo   on _Vendor_PurOrgInfo.lifnr   = _Vendor.lifnr
left outer join lfbk                as _Vendor_BankInfo     on _Vendor_BankInfo.lifnr     = _Vendor.lifnr
left outer join bnka                as _Bank_Info           on _Bank_Info.banks           = _Vendor_BankInfo.banks
                                                           and _Bank_Info.bankl           = _Vendor_BankInfo.bankl
left outer join tiban               as _Iban                on _Iban.banks                = _Vendor_BankInfo.banks 
                                                           and _Iban.bankl                = _Vendor_BankInfo.bankl
                                                           and _Iban.bankn                = _Vendor_BankInfo.bankn
{
key _Vendor.lifnr              as VendorAccountNumber,
key _Vendor_CompCodeInfo.bukrs as CompanyCode,
key _Vendor_PurOrgInfo.ekorg   as PurchaseOrganization,  

//LFA1 Vendor General Info
_Vendor.land1 as CountryKey,
_Vendor.name1 as Name1,
_Vendor.ort01 as City,
//_Vendor.PFACH as POBox,
_Vendor.regio as Region,                            //+HCOL_EXT STF-839
@EndUserText.label: 'Region Desc.'                  //+HCOL_EXT STF-839
_RegionTxt.bezei as RegionTxt,                      //+HCOL_EXT STF-839
_Vendor.pstlz as PostalCode,
_Vendor.stras as StreetNumber,
_Vendor.sperr as CentralPostingBlock,               //Selection Input
_Vendor.sperm as CtrlImposedPurchasingBlock,
_Vendor.spras as LanguageKey,
_Vendor.stcd1 as TaxNumber1,
_Vendor.stcd2 as TaxNumber2,
_Vendor.telf1 as FirstTelephoneNbr,
_Vendor.telfx as FaxNumber,
_Vendor.stceg as VATRegistrationNbr,
_Vendor.confs as CentralAuthorizChangeStatus,
_Vendor.updat as DateOfConfirmedChanges,            //Date on Which the changes were confirmed
_Vendor.dtaws as InstructionKey,                    //+HCOL_EXT STF-839

//LFM1 Vendor Purchase Organization Info
_Vendor_PurOrgInfo.sperm as PurchasingBlockAtPurchOrgLevel,
_Vendor_PurOrgInfo.loevm as DeleteFlagVendorAtPurchLevel,
_Vendor_PurOrgInfo.waers as PurchaseOrderCurrency,
_Vendor_PurOrgInfo.zterm as PaymentTermKey,
_Vendor_PurOrgInfo.inco1 as Incoterms1,
_Vendor_PurOrgInfo.inco2 as Incoterms2,
_Vendor_PurOrgInfo.zmatkl as MaterialGroup,

//LFB1 Vendor Company Code info
_Vendor_CompCodeInfo.erdat as RecordCreationDate,
_Vendor_CompCodeInfo.ernam as UserNameWhoCreateRecord,
_Vendor_CompCodeInfo.sperr as PostingBlock4CompanyCode,              
_Vendor_CompCodeInfo.loevm as DeletionFlagAtCompanyCodeLevel,
_Vendor_CompCodeInfo.zwels as PaymentMethodsList,
_Vendor_CompCodeInfo.altkn as PreviousMasterRecordNbr,
_Vendor_CompCodeInfo.confs as AuthorizStatusAtCompanyCode,          
//_Vendor_CompCodeInfo.UPDAT as DateOfConfirmedChanges,               
_Vendor_CompCodeInfo.qsskz as WithholdingTaxCode,           
_Vendor_CompCodeInfo.qland as WithholdingTaxCountryKey,     

_Vendor_CompCodeInfo.paytrsn as PaymentReason,              //+HCOL_EXT STF-839
@EndUserText.label: 'Payment Reason Desc.'                  //+HCOL_EXT STF-839
_PaymentReasonTxt.descript   as PaymentReasonTxt,           //+HCOL_EXT STF-839         
_Vendor_CompCodeInfo.uzawe   as PaymentMethodSupp,          //+HCOL_EXT STF-839  
@EndUserText.label: 'Payment Meth.Supp Desc.'               //+HCOL_EXT STF-839
_PaymentMethSuppTxt.txt30    as PaymentMethodSuppTxt,       //+HCOL_EXT STF-839

//LFBK Vendor Bank info
_Vendor_BankInfo.banks as BankCountryKey,                   
_Vendor_BankInfo.bankl as BankKey,
_Vendor_BankInfo.bankn as BankAccountNbr,
_Vendor_BankInfo.bkont as BankControlKey,
_Vendor_BankInfo.bvtyp as PartnerBankType,
_Vendor_BankInfo.bkref as BankDetailRef,
_Vendor_BankInfo.koinh as AccountHolderName,


//TIBAN Bank Info
_Bank_Info.banka as BankName,
_Bank_Info.swift as SwiftCode,
_Bank_Info.bicky as BIC,
_Bank_Info.brnch as BankBranch,
_Bank_Info.ort01 as BankCity,                               //+HCOL_EXT STF-839 
_Iban.iban       as Iban,
_Iban.valid_from as IBANValidityStart
}

