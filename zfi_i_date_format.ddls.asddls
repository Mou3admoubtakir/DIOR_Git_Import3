//*&---------------------------------------------------------------------*
//*&  Object Name:   (Basic CDS View) ZFI_I_DATE_FORMAT
//*&---------------------------------------------------------------------*
//*&  Project       : FI Mass Posting
//*&  RICEFW        : FI_R_716
//*&  Dev.Ref.      : STF-1164
//*&  Title         : 
//*&  Description   : Get Date format of the end user
//*&  (Table USR01)
//*&
//*&  Author        : HCOL_EXT / Harry COLMAR
//*&  Creation Date : 18.11.2026
//*&  Transport Request : DS2K923009 (wk)
//*&                      
//*&  CHARM         : 3000003393
//*&---------------------------------------------------------------------*
//*& Revision History                                                    *
//*&---------------------------------------------------------------------*
// Charm:
// TR:
// Jira:
// Developer:
// Date:
// Description:
//---------------------------------------------------------------------
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'R_716 FI Mass Posting - Date Format'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_DATE_FORMAT as select from usr01
{
 key  bname,
 case when datfm = '1'                                  then cast('DDMY' as char4 )
      when datfm = '2' or datfm = '3'                   then cast('DMDY' as char4 )
      when datfm = '4' or datfm = '5' or datfm = '6'    then cast('DDMY' as char4 )
     else cast('DYMD' as char4 ) end                                                    as date_fm
 
}where bname = $session.user
