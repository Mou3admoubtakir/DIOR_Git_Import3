@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier/Customer CompanyCode'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Analytics.dataCategory: #DIMENSION
define view entity ZFI_I_SUPP_CUST_COMP as select from I_CustomerCompany
{
    key Customer as SuppCustNumber,
    key CompanyCode as CompanyCode,
   
    _Customer.CustomerName as Name,
    'Customer' as Type
}
union all  select from I_SupplierCompany
{
    key I_SupplierCompany.Supplier as SuppCustNumber,
    key CompanyCode as CompanyCode,
 
    _Supplier.SupplierName as Name,
    'Vendor' as Type
    
}
