//----------------------------------------------------------------------
// Topic:           S4H->ANAPLAN Interface (Billing data)
// Developer:       HCOL_EXT
// Creation Date:   02.04.2026
// RICEFW/Ref:      FBP_I_1023 Outbound Interface S4H -> ANAPLAN
// Charm:           3000002656
// TR:              DS2K917804
// Description:     Product Hierarchies(Code + Description) of Billing 
//                  Document Items: level 1 to level 4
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
@EndUserText.label: 'FBP_I_1023 CDS 4 ANAPLAN Sales(ProdHier)'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZFI_I_ANAPLAN_PRODH_ITEM 
//Product Hierarchy Level 1
as select from I_BillingDocumentItemBasic        as _Item

    left outer join I_ProductHierarchyNode       as _PrdH         on  _PrdH.ProductHierarchyNode       = substring( _Item.ProductHierarchyNode,1,2) 
                                                                  and _PrdH.ProductHierarchyNodeLevel  = '1'
                                                                                            
    left outer join I_ProductHierarchyNodeText   as _PrdHTxt      on  _PrdH.ProductHierarchyNode      =  _PrdHTxt.ProductHierarchyNode
                                                                  and _PrdHTxt.Language               = 'E'   
{   
    key _Item.BillingDocument,
    key _Item.BillingDocumentItem,
        _PrdH.ProductHierarchyNodeLevel,  
        _PrdH.ProductHierarchyNode,
        _PrdHTxt.ProductHierarchyNodeText

} where _Item.ProductHierarchyNode <> ''

//Product Hierarchy Level 2
union select from I_BillingDocumentItemBasic     as _Item

    left outer join I_ProductHierarchyNode       as _PrdH         on   _PrdH.ProductHierarchyNode       = substring( _Item.ProductHierarchyNode,1,6) 
                                                                  and _PrdH.ProductHierarchyNodeLevel   = '2' 
                                                                                       
    left outer join I_ProductHierarchyNodeText   as _PrdHTxt      on  _PrdH.ProductHierarchyNode        =  _PrdHTxt.ProductHierarchyNode
                                                                  and _PrdHTxt.Language                 = 'E'   
{   
    key _Item.BillingDocument,
    key _Item.BillingDocumentItem,
        _PrdH.ProductHierarchyNodeLevel,
        _PrdH.ProductHierarchyNode,
        _PrdHTxt.ProductHierarchyNodeText

} where _Item.ProductHierarchyNode <> ''

//Product Hierarchy Level 3
union select from I_BillingDocumentItemBasic     as _Item

    left outer join I_ProductHierarchyNode       as _PrdH         on  _PrdH.ProductHierarchyNode        = substring(_Item.ProductHierarchyNode,1,9) 
                                                                  and _PrdH.ProductHierarchyNodeLevel   = '3'
                                                                                        
    left outer join I_ProductHierarchyNodeText   as _PrdHTxt      on  _PrdH.ProductHierarchyNode        =  _PrdHTxt.ProductHierarchyNode
                                                                  and _PrdHTxt.Language                 = 'E'   
{   
    key _Item.BillingDocument,
    key _Item.BillingDocumentItem,
        _PrdH.ProductHierarchyNodeLevel,
        _PrdH.ProductHierarchyNode,
        _PrdHTxt.ProductHierarchyNodeText

} where _Item.ProductHierarchyNode <> ''

//Product Hierarchy Level 4
union select from I_BillingDocumentItemBasic     as _Item

    left outer join I_ProductHierarchyNode       as _PrdH         on  _PrdH.ProductHierarchyNode        =  _Item.ProductHierarchyNode 
                                                                  and _PrdH.ProductHierarchyNodeLevel   = '4'
                                                                                        
    left outer join I_ProductHierarchyNodeText   as _PrdHTxt      on  _PrdH.ProductHierarchyNode        =  _PrdHTxt.ProductHierarchyNode                                                                  and _PrdHTxt.Language                 = 'E'   
{   
    key _Item.BillingDocument,
    key _Item.BillingDocumentItem,
        _PrdH.ProductHierarchyNodeLevel,
        _PrdH.ProductHierarchyNode,
        _PrdHTxt.ProductHierarchyNodeText

} where _Item.ProductHierarchyNode <> ''
