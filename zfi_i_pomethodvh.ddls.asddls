@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Z PO method TEXT'
@Metadata.ignorePropagatedAnnotations: true

@Search.searchable

@ObjectModel.compositionRoot: true

@ObjectModel.usageType.serviceQuality: #A

@ObjectModel.usageType.sizeCategory: #S

@ObjectModel.usageType.dataClass: #CUSTOMIZING

@Analytics.dataCategory: #DIMENSION

@ObjectModel.representativeKey: 'Code'

define view entity ZFI_I_POMethodVH as select from  dd07t
association [0..*] to ZFI_I_POMethodVHT as _Text
on $projection.Code = _Text.Code
{

@ObjectModel.text.association: '_Text'
@Search.defaultSearchElement: true
     key domvalue_l as Code,
     @ObjectModel.association.type: [#TO_COMPOSITION_CHILD]

_Text
}
where domname = 'ZPO_METHOD'

