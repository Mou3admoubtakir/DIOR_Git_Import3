@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Latest PO GR Max Date'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZFI_I_LAST_GR_MAXDATE_BASIC 
with parameters
    P_KeyDate : datum
as select from ZFI_I_POGR_LINES_BASIC( P_KeyDate: $parameters.P_KeyDate )
{
  key Material,
  key Plant,
      max( PostingDate ) as MaxPostingDate  
}
group by
  Material,
  Plant
