//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002656
// TR:              DS2K917804
// Description:     Header text of Billing Document(Client ID)
//----------------------------------------------------------------------
// Revision History-----------------------------------------------------
// Charm:
// TR:
// Developer:
// Date:  YYYY-MM-DD
// Description:
//----------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'FBP_I_1023 View ANAPLAN Sales:Headertxt'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #M,
    dataClass: #TRANSACTIONAL
}
define view entity ZFI_I_ANAPLAN_BILLING_HEAD_TXT as select from stxl
 
{   
key tdname                           as BillingDocument,
    cast('X' as abap.char( 40 ))     as ClientId  
}
where relid    = 'TX'
and tdobject   = 'VBBK'   
and tdid       = 'ZB03'    //Client ID
and tdspras    = 'E'
