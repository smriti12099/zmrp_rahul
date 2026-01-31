@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'value help for production plant'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zI_PRODUCTPLANTBASIC_vh as select from I_ProductPlantBasic as mo
association [0..*] to I_ProductDescription as _material on  mo.Product =  _material.Product
association [0..*] to I_Plant as _plant on  mo.Plant =  _plant.Plant    
{ 
key mo.Product,
        mo.Plant,
        _material.ProductDescription,
        _plant.PlantName
    
}
