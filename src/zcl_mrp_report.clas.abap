CLASS zcl_mrp_report DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   data:
      username type string,
      pass type string.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_MRP_REPORT IMPLEMENTATION.


METHOD if_rap_query_provider~select.

    DATA:  plant TYPE c LENGTH 4.

    DATA(lv_top) = io_request->get_paging(  )->get_page_size(  ).


**********************************************

    DATA(off) = io_request->get_paging( )->get_offset(  ).
    DATA(pag) = io_request->get_paging( )->get_page_size( ).
    DATA(lv_max_rows) = COND #( WHEN lv_top = if_rap_query_paging=>page_size_unlimited THEN 0
                                ELSE lv_top ).
    DATA(lv_skip)    = io_request->get_paging( )->get_offset( ).
    DATA(lsort) = io_request->get_sort_elements( ) .
    DATA(lv_conditions) = io_request->get_filter(  )->get_as_sql_string(  ).
    DATA(lt_fields)  = io_request->get_requested_elements( ).
    DATA(lt_sort)    = io_request->get_sort_elements( ).

    DATA(set) = io_request->get_requested_elements( )."  --> could be used for optimizations
    DATA(lvs) = io_request->get_search_expression( ).
    DATA(filter1) = io_request->get_filter(  ).
    DATA(p1) = io_request->get_parameters(  ).
    DATA(p2) = io_request->get_requested_elements(  ).

    TRY.
        DATA(ran) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR ran.
    ENDTRY.


     DATA : lv_plant type string.
     DATA : lv_controller type string.

     DATA: lv_mrparea TYPE string.

    LOOP AT ran ASSIGNING FIELD-SYMBOL(<ls_ran>).
      CASE <ls_ran>-name.
        WHEN 'MATERIAL'.
          DATA(lv_material) = <ls_ran>-range.

            WHEN 'MRPPLANT'.
        READ TABLE <ls_ran>-range INTO DATA(ls_plant) WITH KEY sign = 'I' option = 'EQ'.

      "WHEN 'MRPAREA'.
          DATA(lv_area) = <ls_ran>-range.
          READ TABLE <ls_ran>-range INTO DATA(ls_area) WITH KEY sign = 'I' option = 'EQ'.

        lv_plant = ls_plant-low.
        lv_mrparea = ls_area-low.


      ENDCASE.
    ENDLOOP.

    DATA: lv_url TYPE string.
    DATA: attach_url TYPE string VALUE ''.
    DATA: token_http_client TYPE REF TO if_web_http_client,
          gt_return         TYPE STANDARD TABLE OF bapiret2.
    DATA : lv_url2 TYPE string.



*    lv_url = |https://my425943.s4hana.cloud.sap/sap/opu/odata/sap/API_MRP_MATERIALS_SRV_01/SupplyDemandItems|.

lv_url = |https://my427807.s4hana.cloud.sap/sap/opu/odata/sap/API_MRP_MATERIALS_SRV_01/SupplyDemandItems|.

   DATA(lv_filter) = |?$filter=MRPPlant eq '{ lv_plant }' and MRPArea eq '{ lv_mrparea }'|.

DATA(i_uri_path) =  |{ lv_url }{ lv_filter }|.
*
*DATA: lo_destination TYPE REF TO if_http_destination,
*          lo_client      TYPE REF TO if_web_http_client,
*          lo_request     TYPE REF TO if_web_http_request,
*          lo_response    TYPE REF TO if_web_http_response.
*
*
*
*    TRY.
*
*    lo_destination = cl_http_destination_provider=>create_by_comm_arrangement(
*        comm_scenario = 'ZTEST_CS'
*        service_id    = 'ZOUTBOUND_TEST_REST'
*        comm_system_id = 'AC5'
*        ).
*
*        token_http_client = cl_web_http_client_manager=>create_by_http_destination(
*        i_destination = cl_http_destination_provider=>create_by_url( lv_url ) ).
*      CATCH cx_web_http_client_error cx_http_dest_provider_error. "#EC NO_HANDLER
*        "handle exception
*    ENDTRY.
*
*
*    DATA(token_request) = token_http_client->get_http_request( ).
*    token_request->set_uri_path(
*     EXPORTING
*       i_uri_path = |{ lv_url }{ lv_filter }|
*      ).
*
*    token_request->set_header_fields(
*     VALUE #(
*               ( name = 'Accept' value = 'application/json' )
*               ( name = 'Content-Type'  value = 'application/json' )
*               ( name = 'Cache-Control' value = 'no-cache' )
*               ( name = 'x-csrf-token' value = 'fetch' )
*
**               ( name = 'Content-Type'  value = 'text/xml' )
**                ( name  = 'Response-Time'  value = '10000' ) " 10 seconds
*
*
*                ) ).
*
*
*
*
*TRY.
*        DATA(lv_token_response) = token_http_client->execute(
*                              i_method  = if_web_http_client=>get )->get_text(  ).
*
*
*      CATCH cx_web_http_client_error cx_web_message_error. "#EC NO_HANDLER
*        "handle exception
*    ENDTRY.


DATA: lo_destination TYPE REF TO if_http_destination,
      lo_client      TYPE REF TO if_web_http_client,
      lo_request     TYPE REF TO if_web_http_request,
      lo_response    TYPE REF TO if_web_http_response,
      lv_response    TYPE string.
data : lv_token_response TYPE string.
TRY.

    " 1️⃣ Get destination from Communication Arrangement
    lo_destination =
      cl_http_destination_provider=>create_by_comm_arrangement(
        comm_scenario  = 'ZTEST_CS'
*        service_id     = 'ZOUTBOUND_TEST_REST'
*        comm_system_id = 'AC5'
      ).

    " 2️⃣ Create HTTP client from destination
    lo_client =
      cl_web_http_client_manager=>create_by_http_destination(
        i_destination = lo_destination
      ).

  CATCH cx_http_dest_provider_error
        cx_web_http_client_error INTO DATA(lx_dest).

    " Handle destination/client error
    RETURN.
ENDTRY.


" 3️⃣ Create HTTP request
lo_request = lo_client->get_http_request( ).

" ❗ Pass ONLY relative URI path
 lo_request->set_uri_path(
    |/SupplyDemandItems?$filter=MRPPlant eq '{ lv_plant }' and MRPArea eq '{ lv_mrparea }'|
  ).
" 4️⃣ Set headers
lo_request->set_header_fields(
  VALUE #(
    ( name = 'Accept'        value = 'application/json' )
*    ( name = 'Content-Type' value = 'application/json' )
*    ( name = 'x-csrf-token' value = 'fetch' )
  )
).

TRY.

    " 5️⃣ Execute GET call (CSRF token fetch)
    lo_response =
      lo_client->execute(
        i_method = if_web_http_client=>get
      ).

    lv_token_response = lo_response->get_text( ).

  CATCH cx_web_http_client_error
        cx_web_message_error INTO DATA(lx_http).

    " Handle HTTP execution error
    RETURN.
ENDTRY.




















*DATA:
*      gv_username TYPE string,
*      gv_password TYPE string.

*gv_username = 'Z_BP_ATTACH_EMAIL'.
*gv_password = '3wXP5$eLPNmhkXVqUg27Yec3uHBrxb{{RtHAsiEJ'.

*    token_request->set_authorization_basic(
*EXPORTING
**i_username = 'Z_BP_ATTACH_EMAIL'
**i_password = '7xi<yZk)tt/(kE)(yL5\<zd7(e(gx9#5q7o5yZMa'
*
*"new id password
**i_username = 'Z_BP_ATTACH_EMAIL'
**i_password = '3wXP5$eLPNmhkXVqUg27Yec3uHBrxb{{RtHAsiEJ'
*i_username = gv_username
*i_password = gv_password
*).

*     out->write( lv_token_response ).
*
*
    TYPES : BEGIN OF ty_result,
            Material1                       TYPE c LENGTH 20,
              Material                       TYPE c LENGTH 20,
              Mrparea                        TYPE c LENGTH 4,
              Mrpplant                       TYPE c LENGTH 4,
              Mrpplanningsegment             TYPE c LENGTH 10,
              Mrpplanningsegmenttype         TYPE c LENGTH 10,
              Materialshortageprofile        TYPE c LENGTH 10,
              Demandcategorygroup            TYPE c LENGTH 10,
              Demandcategorygroupname        TYPE c LENGTH 30,
              Receiptcategorygroup           TYPE c LENGTH 10,
              Receiptcategorygroupname       TYPE c LENGTH 20,
              Materialbaseunit               TYPE c LENGTH 10,
              Materialbaseunitisocode        TYPE c LENGTH 30,
              Materialbaseunitsapcode        TYPE c LENGTH 10,
              Unitofmeasurename              TYPE c LENGTH 30,
              Unitofmeasuretext              TYPE c LENGTH 30,
              Materialexternalid             TYPE c LENGTH 30,
              Mrpavailability                TYPE c LENGTH 20,
              Materialsafetystockqty         TYPE c LENGTH 30,
              Mrpelementopenquantity         TYPE c LENGTH 10,
              Mrpavailablequantity           TYPE c LENGTH 10,
              Mrpelement                     TYPE c LENGTH 30,
            Mrpelementavailyorrqmtdate     TYPE datn,
                 Mrpelementavailyorrqmtdate1     TYPE C LENGTH 100,
*             Mrpelementavailyorrqmtdate     TYPE dats,
              Mrpelementbusinesspartner      TYPE c LENGTH 30,
              Mrpelementbusinesspartnername  TYPE c LENGTH 30,
              Mrpelementbusinesspartnertype  TYPE c LENGTH 20,
              Mrpelementcategory             TYPE c LENGTH 10,
              Mrpelementcategoryshortname    TYPE c LENGTH 30,
              Mrpelementcategoryname         TYPE c LENGTH 30,
              Mrpelementdocumenttype         TYPE c LENGTH 20,
              Mrpelementdocumenttypename     TYPE c LENGTH 30,
              Mrpelementispartiallydelivered TYPE c LENGTH 50,
              Mrpelementisreleased           TYPE c LENGTH 10,
              Mrpelementitem                 TYPE c LENGTH 10,
              Mrpelementquantityisfirm       TYPE c LENGTH 30,
              Mrpelementscheduleline         TYPE c LENGTH 10,
              Productionversion              TYPE c LENGTH 10,
              Sourcemrpelement               TYPE c LENGTH 20,
              Sourcemrpelementcategory       TYPE c LENGTH 10,
              Sourcemrpelementitem           TYPE c LENGTH 20,
              Sourcemrpelementscheduleline   TYPE c LENGTH 20,
              Storagelocation                TYPE c LENGTH 30,
              Timehorizoncode                TYPE c LENGTH 20,
              Exceptionmessagenumber         TYPE c LENGTH 50,
              Exceptionmessagetext           TYPE c LENGTH 50,
              Exceptionmessagenumber2        TYPE c LENGTH 50,
              Exceptionmessagetext2          TYPE c LENGTH 50,
              Periodtype                     TYPE c LENGTH 100,
              Periodorsegment                TYPE c LENGTH 100,
              Numberofworkdaysperperiod      TYPE c LENGTH 100,
              Numberofaggregateditems        TYPE c LENGTH 100,
              Mrpcontroller                  TYPE c LENGTH 10,
              Mrpelementreschedulingdate     TYPE c LENGTH 100,
              Plndindeprqmtversion           TYPE c LENGTH 100,
              Materialshortageprofilecount   TYPE c LENGTH 100,
              Mrpelementbpfullcombinedname   TYPE c LENGTH 100,
              Mrpelementbpshortcombinedname  TYPE c LENGTH 100,
              Mrpelementbpname1              TYPE c LENGTH 100,
              Materialdescription TYPE c LENGTH 100,
              po_qty type c LENGTH 10,
            END OF ty_result.



    DATA: it_result TYPE TABLE OF ty_result,
          it_final  TYPE TABLE OF ty_result,
          ls_final  TYPE  ty_result,
          it_output TYPE TABLE OF ty_result.

*    DATA: it_zmrpf4 type table of ZF4_MRPCUSTABLE,
*          wa_zmrpf4 type ZF4_MRPCUSTABLE.

    DATA:lv_string1      TYPE string,
         lv_string2      TYPE string,
         lv_string3      TYPE string,
         lv_final_string TYPE string,
         lv_mat          TYPE string,
         lv_rest         TYPE string.



    SPLIT lv_token_response AT '[' INTO lv_string2 lv_string3.

    lv_string3 = |{ '[' && lv_string3 }|.

    /ui2/cl_json=>deserialize(
     EXPORTING
     json =  lv_string3
     pretty_name = /ui2/cl_json=>pretty_mode-camel_case
     CHANGING
     data   = it_result
     ).





DATA(lv_flag) = 'x'.


    LOOP AT it_result ASSIGNING FIELD-SYMBOL(<wa_result>) WHERE Material IN lv_material
                                                            and    MRPArea  IN lv_area.
                                                           " and  mrpplant in ls_plant.
*                                                               and mrpcontroller IN lv_controller .



      ls_final-Material = <wa_result>-Material.
      ls_final-Mrparea  = <wa_result>-Mrparea.
      ls_final-Mrpplant = <wa_result>-Mrpplant.
      ls_final-Mrpplanningsegment = <wa_result>-Mrpplanningsegment.
      ls_final-Mrpplanningsegmenttype = <wa_result>-Mrpplanningsegmenttype.
      ls_final-Materialshortageprofile = <wa_result>-Materialshortageprofile.
      ls_final-Demandcategorygroup = <wa_result>-Demandcategorygroup.
      ls_final-Demandcategorygroupname = <wa_result>-Demandcategorygroupname.
      ls_final-Receiptcategorygroup = <wa_result>-Receiptcategorygroup.
      ls_final-Receiptcategorygroupname = <wa_result>-Receiptcategorygroupname.
      ls_final-Materialbaseunit = <wa_result>-Materialbaseunit.
      ls_final-Materialbaseunitisocode = <wa_result>-Materialbaseunitisocode.
      ls_final-Materialbaseunitsapcode  = <wa_result>-Materialbaseunitsapcode.
      ls_final-Unitofmeasurename = <wa_result>-Unitofmeasurename.
      ls_final-Unitofmeasuretext = <wa_result>-Unitofmeasuretext.
      ls_final-Materialexternalid = <wa_result>-Materialexternalid.
      ls_final-Mrpavailability  = <wa_result>-Mrpavailability.
      ls_final-Materialsafetystockqty = <wa_result>-Materialsafetystockqty.
      ls_final-Mrpelementopenquantity = <wa_result>-Mrpelementopenquantity.
      ls_final-Mrpavailablequantity = <wa_result>-Mrpavailablequantity.
      ls_final-Mrpelement = <wa_result>-Mrpelement.
      ls_final-Mrpelementavailyorrqmtdate = <wa_result>-Mrpelementavailyorrqmtdate.

      ls_final-Mrpelementbusinesspartner = <wa_result>-Mrpelementbusinesspartner.
      ls_final-Mrpelementbusinesspartnername = <wa_result>-Mrpelementbusinesspartnername.
      ls_final-Mrpelementbusinesspartnertype = <wa_result>-Mrpelementbusinesspartnertype.
      ls_final-Mrpelementcategory = <wa_result>-Mrpelementcategory.
      ls_final-Mrpelementcategoryshortname = <wa_result>-Mrpelementcategoryshortname.
      ls_final-Mrpelementcategoryname = <wa_result>-Mrpelementcategoryname.
      ls_final-Mrpelementdocumenttype = <wa_result>-Mrpelementdocumenttype.
      ls_final-Mrpelementdocumenttypename = <wa_result>-Mrpelementdocumenttypename.
      ls_final-Mrpelementispartiallydelivered = <wa_result>-Mrpelementispartiallydelivered.
      ls_final-Mrpelementisreleased = <wa_result>-Mrpelementisreleased.
      ls_final-Mrpelementitem = <wa_result>-Mrpelementitem.
      ls_final-Mrpelementquantityisfirm = <wa_result>-Mrpelementquantityisfirm.
      ls_final-Mrpelementscheduleline = <wa_result>-Mrpelementscheduleline.
      ls_final-Productionversion = <wa_result>-Productionversion.
      ls_final-Sourcemrpelement = <wa_result>-Sourcemrpelement.
      ls_final-Sourcemrpelementcategory = <wa_result>-Sourcemrpelementcategory.
      ls_final-Sourcemrpelementitem = <wa_result>-Sourcemrpelementitem.
      ls_final-Sourcemrpelementscheduleline = <wa_result>-Sourcemrpelementscheduleline.
      ls_final-Storagelocation = <wa_result>-Storagelocation.
      ls_final-Timehorizoncode = <wa_result>-Timehorizoncode.
      ls_final-Exceptionmessagenumber = <wa_result>-Exceptionmessagenumber.
      ls_final-Exceptionmessagetext = <wa_result>-Exceptionmessagetext.
      ls_final-Exceptionmessagenumber2 = <wa_result>-Exceptionmessagenumber2.
      ls_final-Exceptionmessagetext2 = <wa_result>-Exceptionmessagetext2.
      ls_final-Periodtype =  <wa_result>-Periodtype.
      ls_final-Periodorsegment = <wa_result>-Periodorsegment.
      ls_final-Numberofworkdaysperperiod = <wa_result>-Numberofworkdaysperperiod.
      ls_final-Numberofaggregateditems = <wa_result>-Numberofaggregateditems.
      ls_final-Mrpcontroller = <wa_result>-Mrpcontroller.
      ls_final-Mrpelementreschedulingdate = <wa_result>-Mrpelementreschedulingdate.
      ls_final-Plndindeprqmtversion = <wa_result>-Plndindeprqmtversion.
      ls_final-Materialshortageprofilecount = <wa_result>-Materialshortageprofilecount.
      ls_final-Mrpelementbpfullcombinedname = <wa_result>-Mrpelementbpfullcombinedname.
      ls_final-Mrpelementbpshortcombinedname = <wa_result>-Mrpelementbpshortcombinedname.
      ls_final-Mrpelementbpname1 = <wa_result>-Mrpelementbpname1.
       "add y smriti o 4/12/2025
      ls_final-PO_Qty  = <wa_result>-MRPElementOpenQuantity.

   append : ls_final to it_final.
clear : ls_final.
    ENDLOOP.



SELECT
c~product,
  c~PRODUCTDESCRIPTION
FROM i_productdescription WITH PRIVILEGED ACCESS AS c
WHERE Language eq 'E'
INTO TABLE @DATA(it_desc).
" Sort by Material first for grouping
SORT it_final BY Material.
LOOP AT it_final ASSIGNING FIELD-SYMBOL(<fs_final>).

*  DATA(lv_mat1) = |{ <fs_final>-material ALPHA = IN }|.  "Leading zeros add
DATA(lv_mat1) = |{ <fs_final>-material WIDTH = 18 PAD = '0' ALIGN = RIGHT }|.

  READ TABLE it_desc INTO DATA(ls_desc)
       WITH KEY product = lv_mat1.

  IF sy-subrc = 0 and ls_desc-Product is NOT INITIAL.
    <fs_final>-materialdescription = ls_desc-productdescription.
  ENDIF.

ENDLOOP.
DATA: lt_output_sorted TYPE TABLE OF ty_result,
          lt_stock         TYPE TABLE OF ty_result,
          lt_nonstock      TYPE TABLE OF ty_result,
          lv_current_mat   TYPE string.

    SORT it_final BY Material.

    LOOP AT it_final INTO DATA(ls_op).
      IF ls_op-Material <> lv_current_mat.
        " Append previous group: STOCK first, then NON-STOCK
        APPEND LINES OF lt_stock TO lt_output_sorted.
        APPEND LINES OF lt_nonstock TO lt_output_sorted.
        CLEAR: lt_stock, lt_nonstock.
        lv_current_mat = ls_op-Material.
      ENDIF.

      IF ls_op-MRPElementCategoryShortName = 'Stock'.
        ls_op-MRPElementOpenQuantity = '0'.
        APPEND ls_op TO lt_stock.
      ELSE.
        APPEND ls_op TO lt_nonstock.
      ENDIF.
    ENDLOOP.

    " Last group
    APPEND LINES OF lt_stock TO lt_output_sorted.
    APPEND LINES OF lt_nonstock TO lt_output_sorted.

    it_output = lt_output_sorted.

SORT it_final BY Material.

" Build final output table with blank separators
DATA: it_output_with_blanks TYPE TABLE OF ty_result,
      ls_blank              TYPE ty_result.  " All fields remain initial/blank

LOOP AT it_output ASSIGNING FIELD-SYMBOL(<ls_final>).
  APPEND <ls_final> TO it_output_with_blanks.

  AT END OF Material.
    " Append blank row after each material group
    CLEAR ls_blank.
    " Set minimal key values to avoid CDS key violations (adjust as needed)
    ls_blank-Material = <ls_final>-Material.  " Same material for reference
    ls_blank-MRPArea = ' '.
    ls_blank-MRPPlant = ' '.
    ls_blank-Mrpelementavailyorrqmtdate = ' '.  " Blank date
    ls_blank-Mrpelementcategoryshortname = ' '.  " Visual separator
    APPEND ls_blank TO it_output_with_blanks.
  ENDAT.
ENDLOOP.

" Remove last blank row if it exists (after final group)
IF lines( it_output_with_blanks ) > 0.
  READ TABLE it_output_with_blanks INTO DATA(ls_last) INDEX lines( it_output_with_blanks ).
  IF ls_last-Mrpelementcategoryshortname = '---'.
    DELETE it_output_with_blanks INDEX lines( it_output_with_blanks ).
  ENDIF.
ENDIF.

" Apply your existing post-processing and paging
SELECT * FROM @it_output_with_blanks AS it_output_with_blanks
  ORDER BY Material  " Maintain sort
  INTO TABLE @it_output
  OFFSET @lv_skip UP TO @lv_max_rows ROWS.


     SELECT COUNT( * )
    FROM @it_final AS it_final
    INTO @DATA(lv_totcount).


LOOP AT it_output INTO ls_op.

  IF ls_op-MRPElementCategoryShortName = 'Stock'.
    ls_op-MRPElementOpenQuantity = 0.

  ENDIF.

  IF ls_op-MRPElementCategoryShortName = 'Order'.
    ls_op-MRPAvailableQuantity = 0.
  ENDIF.

  IF ls_op-MRPElementCategoryShortName Ne 'PurchReq' AND ls_op-MRPElementCategoryShortName Ne 'PO item'.
    ls_op-po_qty = ''.
  ENDIF.

"
  IF ls_op-po_qty is Not INITIAL.
    ls_op-Mrpelementopenquantity = ''.
  ENDIF.


IF ls_op-MRPElementCategoryShortName = 'DependReq'.

    DATA(lv_source) = ls_op-SourceMRPElement.

    IF lv_source IS NOT INITIAL.

      "Now fetch PRODUCT from I_PlannedOrder
      SELECT SINGLE Product
             FROM I_PlannedOrder
             WHERE PlannedOrder = @lv_source
             INTO @ls_op-Sourcemrpelement .
SHIFT ls_op-SourceMRPElement LEFT DELETING LEADING '0'.

    ENDIF.

  ENDIF.

  MODIFY it_output FROM ls_op.

ENDLOOP.






LOOP AT it_output INTO DATA(ls_op1).

  ls_op1-material1 = ls_op1-material.

  IF ls_op1-mrparea IS INITIAL OR ls_op1-mrpplant IS INITIAL.
    ls_op1-material = ''.
    MODIFY it_output FROM ls_op1.
  ENDIF.

ENDLOOP.


LOOP AT it_output INTO ls_op1.



  " Date format conversion: YYYYMMDD to DD/MM/YYYY
  DATA(lv_day)   = ls_op1-mrpelementavailyorrqmtdate+6(2).
  DATA(lv_month) = ls_op1-mrpelementavailyorrqmtdate+4(2).
  DATA(lv_year)  = ls_op1-mrpelementavailyorrqmtdate+0(4).

  IF lv_day IS NOT INITIAL AND lv_month IS NOT INITIAL AND lv_year IS NOT INITIAL.

IF strlen( lv_day ) > 0  AND strlen( lv_month ) > 0 AND strlen( lv_year ) > 0.

    DATA(lv_formatted_date) = lv_day && '/' && lv_month && '/' && lv_year.
    ls_op1-mrpelementavailyorrqmtdate1 = lv_formatted_date.
ENDIF.

  ELSE.
    ls_op1-mrpelementavailyorrqmtdate1 = ''. " ya koi default value
  ENDIF.

  MODIFY it_output FROM ls_op1.

ENDLOOP.


    io_response->set_total_number_of_records( lv_totcount ).
    io_response->set_data( it_output ).

*endif.

  ENDMETHOD.
ENDCLASS.
