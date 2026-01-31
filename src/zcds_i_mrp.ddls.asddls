@EndUserText.label: 'Custom Entity For MRP Report'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_MRP_REPORT'
 
 
 
@UI.headerInfo:   {
              typeName: 'MRP Details', typeNamePlural: 'MRP Details',
              title: {
                 type: #STANDARD,
                 value: 'Material'
 
                 }
 
              }
define root custom entity ZCds_i_mrp
{
      @UI.facet                      : [{
                                      id          : 'idinformation',
                                      purpose     : #STANDARD,
                                      type        :  #IDENTIFICATION_REFERENCE,
                                      label       :  'MRP Details',
                                  position    :  10 }
                           ]
 
  key client                         : abap.clnt;
 
@UI.hidden: true
   @EndUserText.label             : 'Material123'
@UI.lineItem                   : [{
      position                       : 5 ,
      label                          : 'Materials' }]
  key Material1                       : abap.char(20);
 
      @EndUserText.label             : 'Materials'
      @UI.selectionField             : [{
      position                       : 10
       }]
      @UI.lineItem                   : [{
      position                       : 10 ,
      label                          : 'Material' }]
      @UI.textArrangement            : #TEXT_FIRST
      @UI.identification             : [{ position: 10 , label: 'Material' }]
      @Consumption.valueHelpDefinition: [{ entity: {  element: 'Product'  , name: 'zI_PRODUCTPLANTBASIC_vh'  } }]
  key Material                       : abap.char(20);
 
 
@EndUserText.label             : 'MRP Area'
      @UI.lineItem                   : [{  hidden: true }]
      @UI.identification             : [{ position: 120 , label: 'MRP Area' }]
//      @Consumption.valueHelpDefinition: [{ entity: { element: 'mrparea', name: 'I_MRPArea' } }]
  key MRPArea                        : abap.numc(4); // Purchase Order Item
  
  
 
       @Consumption.filter.mandatory  : true
      @EndUserText.label             : 'MRP Plant'
      @UI.selectionField             : [{
      position                       : 130
       }]
      @UI.lineItem                   : [{
//      position                       : 130 ,
//      label                          : 'MRP Plant'
     hidden: true
       }]
      @UI.textArrangement            : #TEXT_FIRST
      @UI.identification             : [{ position: 130 , label: 'MRP Plant' }]
     @Consumption.valueHelpDefinition: [{ entity: { element: 'Plant', name: 'zI_PRODUCTPLANTBASIC_vh' } }]
            key MRPPlant               : abap.char(4);
 
       @UI.hidden: true
       @EndUserText.label             : 'Available Date'
      @UI.lineItem                   : [{
      position                       : 16 ,
      label                          : 'Available Date' }]
      @UI.identification             : [{ position: 16  , label: 'Available Date' }]
      key Mrpelementavailyorrqmtdate     : abap.char(8);
      
 
       @EndUserText.label             : 'Available Date'
       @UI.lineItem                   : [{
      position                       : 15 ,
      label                          : 'Available Date' }]
      key Mrpelementavailyorrqmtdate1     : abap.char(10);
      
      
      
      
       @EndUserText.label             : 'MRP Element'
      @UI.lineItem                   : [{
      position                       : 20 ,
      label                          : 'MRP Element' }]
      @UI.identification             : [{ position: 20 , label: 'MRP Element' }]
     key Mrpelementcategoryshortname    : abap.char(30);
      
    @EndUserText.label             : 'MRP Element Data'
      @UI.lineItem                   : [{
      position                       : 25 ,
      label                          : 'MRP Element Data' }]
      @UI.identification             : [{ position: 25 , label: 'MRP Element Data' }]
     key Sourcemrpelement               : abap.char(20);
 
     
      @EndUserText.label             : 'Receipt/Req Quantity'
      @UI.lineItem                   : [{
      position                       : 35 ,
      label                          : 'Receipt/Req Quantity' }]
      @UI.identification             : [{ position: 35 , label: 'Receipt/Req Quantity' }]
      Mrpelementopenquantity         : abap.char(10);
      
      
       @EndUserText.label             : 'Available Quantity'
      @UI.lineItem                   : [{
      position                       : 30 ,
      label                          : 'Available Quantity' }]
      @UI.identification             : [{ position: 30 , label: 'Available Quantity' }]
      Mrpavailablequantity           : abap.char(10);
      
 
      @EndUserText.label             : 'Puch Requisition /PO Qty'
      @UI.lineItem                   : [{
      position                       : 36,
      label                          : 'Puch Requisition /PO Qty ' }]
      @UI.identification             : [{ position: 36 , label: 'Puch Requisition /PO Qty' }]
      po_qty              : abap.char(10);
      
 
      @EndUserText.label             : 'UOM'
      @UI.lineItem                   : [{
      position                       : 38,
      label                          : 'UOM' }]
      @UI.identification             : [{ position: 38 , label: 'UOM' }]
      Materialbaseunit               : abap.char(10);
 
// 3/12/2001
     @EndUserText.label             : 'Materialdescription'
      @UI.lineItem                   : [{
      position                       : 11 ,
      label                          : 'Materialdescription' }]
      @UI.identification             : [{ position: 11 , label: 'Materialdescription ' }]
      Materialdescription              : abap.char(100);
      
     
      
      
 
}
 
 