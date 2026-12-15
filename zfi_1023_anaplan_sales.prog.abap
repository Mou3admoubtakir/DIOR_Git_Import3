*&---------------------------------------------------------------------*
*&  Object Name:   ZFI_1023_ANAPLAN_INVOICES_INT
*&---------------------------------------------------------------------*
*&  Project       : ANAPLAN
*&  RICEFW        : FBP_I_1023
*&  Dev.Ref.      : Jira FIRHANA-4051 / STF-922
*&  Charm         : 3000002603
*&  Title         : OBD Interface SAH -> ANAPLAN: SD Billing flow
*&  Description   : Extract the Billing documents in S4HANA then export
*&  the data in CSV file format to the following ROSAP directory:
*&  /mnt/svge4-s4hro001/???/ANAPLAN/MIDDLE_EAST/SALES/<FILENAME>
*&
*&  NOTES:
*&  ??? is the placeholder of the SAP system ID such as PS1...
*&  <FILENAME> is the name of the CSV file(S4H_BILLINGS_YYYYMMDD_HHMMSS.csv)
*&  (these 2 parameters are maintained in customizing table "zallca015t_01"
*&   --> see method "M_GET_PATH)
*&
*&  Author        : HCOL_EXT / Harry COLMAR                            *
*&  Creation Date : 02.04.2026                                         *
*&  Transport Request : DS1K909593 (wk)                                *
*&                      DS1K909595(cus)
*&---------------------------------------------------------------------*
*& Revision History                                                    *
*&---------------------------------------------------------------------*
*&    Date   | Transport  |  Author  | Updates Descriptions            *
*& ----------|------------|----------|---------------------------------*
*& JJ.MM.YYYY|            |          |                                 *
*&---------------------------------------------------------------------*
*& 02.04.2026| DS1K909593 | HCOL_EXT |  Intial version                 *
*&---------------------------------------------------------------------*
*& 29.04.2026| DS2K920001 | HCOL_EXT | STF-1012:
*&           |            |          |- Full Price calculationin case
*&           |            |          |   of 100% Discount.
*&           |            |          |- Full Price calculation in case
*&           |            |          |   of negative Tax Amount.
*&           |            |          |- Set negative sign of billing
*&           |            |          |quantity in case of Return Invoice
*&---------------------------------------------------------------------*
*& 17.08.2026| DS2K920861 | HCOL_EXT | STF-1064:
*&           |            |          |- Conversion of amounts to output
*&           |            |          |  format based on table TCURX.
*&           |            |          |- add "cancel" status to the out-
*&           |            |          |  put list of the report
*&---------------------------------------------------------------------*
*& 30.10.2026| DS2K922519 | HCOL_EXT | STF-1116:
*&           |            |          |- Add new field "Moving Average
*&           |            |          | Price" to the output list
*&           |            |          | (i.e CDS view ZSD_I_STOCKMOVE_COMP)
*&---------------------------------------------------------------------*
*& Report ZFI_1023_ANAPLAN_SALES
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT ZFI_1023_ANAPLAN_SALES.


INCLUDE zfi_1023_anaplan_sales_top IF FOUND.
INCLUDE zfi_1023_anaplan_sales_scr IF FOUND.
INCLUDE zfi_1023_anaplan_sales_cls IF FOUND.
INCLUDE zfi_1023_anaplan_sales_frm IF FOUND.

INITIALIZATION.
*Set default date range: from 1st of the month to today's date
  s_date = VALUE #(  sign   = 'I'
                     option = 'BT'
                     low    = |{ sy-datum(6) }01|
                     high   = sy-datum ).

START-OF-SELECTION.


  DATA(lo_inv) = NEW zlcl_sd_invoice( iv_path  = p_path
                                      is_date  = s_date
                                      ir_bukrs = s_bukrs[]
                                      ir_fkart = s_fkart[]
                                      ir_mtart = s_mtart[]
                                      ir_vbeln = s_vbeln[] ).
* Get data
  lo_inv->m_select_data(  ).

*Save and create the file
  lo_inv->m_export_file(  ).

END-OF-SELECTION.

*Display logs
  lo_inv->m_logs( ).
