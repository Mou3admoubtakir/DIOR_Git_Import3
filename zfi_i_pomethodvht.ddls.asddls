@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'VH for Z PO method'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable
@ObjectModel.usageType.serviceQuality: #A
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.dataClass: #CUSTOMIZING
@ObjectModel.dataCategory: #TEXT
@ObjectModel.representativeKey: 'Code'
define view entity ZFI_I_POMethodVHT as select from dd07t
  association [0..*] to ZFI_I_POMethodVH as _Code
  on $projection.Code = _Code.Code
  association [0..1] to I_Language     as _Language
  on $projection.Language = _Language.Language

{

      @Search.defaultSearchElement: true
  key domvalue_l as Code,
      @Semantics.language: true
      @ObjectModel.foreignKey.association: '_Language'
  key ddlanguage as Language,
      @Search.defaultSearchElement: true
      @Semantics.text: true
      ddtext     as Description,
      @ObjectModel.association.type: [#TO_COMPOSITION_ROOT, #TO_COMPOSITION_PARENT]
      _Code,
      _Language


}
where
  domname = 'ZPO_METHOD'
