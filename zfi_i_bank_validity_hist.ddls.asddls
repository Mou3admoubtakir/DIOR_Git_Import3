//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_VENDOR_BANK_HIST
//*&---------------------------------------------------------------------*
//*&  Project       : FI AP                                    
//*&  Dev.Ref.      : Jira ACCT-1091 / STF-663   
//*&  Charm         : 3000001468                        
//*&  Title         : Vendor General Data
//*&  Description   : CDS View to track changes on Vendor IBAN such as:
//*&   - Bank Ctry/Reg               
//*&   - Bank Key
//*&   - Bank Account  
//*&   - Control Key  
//*&   - Iban                                                            
//*& 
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
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'STF-683 CDS View 4 Bank Validity Changes'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_BANK_VALIDITY_HIST 
as select from cdpos   as _Item_Hist     
inner join cdhdr       as _Header_Hist      on _Header_Hist.objectclas  = 'IBAN'
                                           and _Header_Hist.objectid    = _Item_Hist.objectid
                                           and _Header_Hist.changenr    = _Item_Hist.changenr 
//                                           and _Header_Hist.change_ind  = 'U'
left outer join usr21  as _User             on _User.bname              = _Header_Hist.username                                           
left outer join adrp   as _Address          on _Address.persnumber      = _User.persnumber 
left outer join usr02  as _UserGroup        on _UserGroup.bname         = _Header_Hist.username                                                         
{
    key _Item_Hist.objectclas as ObjectClass,
    key _Item_Hist.objectid   as ObjectId,
        _Item_Hist.fname      as FieldName,
     max(_Header_Hist.udate)  as ChangedOn,    
       _Header_Hist.username  as ChangedBy,
       _Address.name_last     as LastName,
       _Address.name_first    as FirstName,
       _UserGroup.class       as UserGroup
                                                      
}where _Item_Hist.tabname       = 'TIBAN'    
 and ( _Item_Hist.fname         = 'VALID_FROM' and _Item_Hist.value_new     = '99991231' or
       _Item_Hist.fname         = 'IBAN'       or        //Iban
       _Item_Hist.fname         = 'BANKS'      or        //Bank Ctry/Reg
       _Item_Hist.fname         = 'BANKL'      or        //Bank Key
       _Item_Hist.fname         = 'BANKN'      or        //Bank Account
       _Item_Hist.fname         = 'BKONT' )              //Control Key
group by 
_Item_Hist.objectclas,
_Item_Hist.objectid,
_Item_Hist.fname,
_Header_Hist.username,
_Header_Hist.tcode,
_Address.name_last,
_Address.name_first,
_UserGroup.class
//define view entity ZFI_I_BANK_VALIDITY_HIST 
//as select from cdhdr   as _Header_Hist    
//inner join     cdpos   as _Item_Hist        on _Item_Hist.objectclas    = _Header_Hist.objectclas
//                                           and _Item_Hist.objectid      = _Header_Hist.objectid
//                                           and _Item_Hist.changenr      = _Header_Hist.changenr
//                                           and _Item_Hist.tabname       = 'TIBAN'    
//                                           and _Item_Hist.fname         = 'VALID_FROM' 
//                                           and _Item_Hist.chngind       = 'U'
//                                           and _Item_Hist.value_new     = '99991231'
//left outer join usr21  as _User             on _User.bname              = _Header_Hist.username                                           
//left outer join adrp   as _Address          on _Address.persnumber      = _User.persnumber 
//left outer join usr02  as _UserGroup        on _UserGroup.bname         = _Header_Hist.username                                                         
//{
//    key _Header_Hist.objectclas as ObjectClass,
//    key _Header_Hist.objectid   as ObjectId,
//       max(_Header_Hist.udate)  as ChangedOn,
//       _Header_Hist.username    as ChangedBy,
////       _Header_Hist.tcode      as Tcode
//       _Address.name_last       as LastName,
//       _Address.name_first      as FirstName,
//       _UserGroup.class         as UserGroup
//                                                      
//}where _Header_Hist.objectclas  = 'IBAN'
//   and _Header_Hist.change_ind  = 'U'
//   
//group by 
//_Header_Hist.objectclas,
//_Header_Hist.objectid,
//_Header_Hist.username,
//_Address.name_last,
//_Address.name_first,
//_UserGroup.class

