*&----------------------------------------------------------------------
*& Program Description: Report (Pool-program) for RFIDYYWT User-Exit
*& Developer:       HCOL_EXT
*& Creation Date:   2026-10-07
*& RICEFW/Ref:      ACC_E_1097
*& JIra:            STF-1052
*& Charm:           3000003147
*& TR:              DS1K910031
*&                  DS1K910033
*& Description: Program to generate the "certificazione ritenuta acconto"
*& for Italy in Excel format.
*& It is trigger in routine exit of the standard program "RFIDYYWT"
*& (tcode S_P00_07000134) depending on the customizing via tcode SPRO:
*& Financial Accounting > Financial Accounting Global Settings >
*& Withholding Tax > Extended Withholding Tax > Generic Withholding Tax
*& Reporting > Define Output Groups
*&----------------------------------------------------------------------
*& Revision History
*& Charm:
*& TR:
*& Developer:
*& Date:
*& Description:
*&----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*& Report ZZTEST_EXCEL_EXPORT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zfi_e_1097_export_certif_it.

TYPE-POOLS ole2.
DATA: go_excel     TYPE ole2_object,   " Excel object
      go_mapl      TYPE ole2_object,   " list of workbooks
      go_map       TYPE ole2_object,   " workbook
      go_worksheet TYPE ole2_object,   " Worksheet
      go_cell      TYPE ole2_object,   " Cell Range
      go_range     TYPE ole2_object.

TYPES:BEGIN OF ty_data.
TYPES index TYPE numc4.
TYPES partner_no TYPE partnerno.
TYPES truxs_s_text_data(4096) TYPE c.
TYPES: END OF ty_data.

TYPES tty_data TYPE STANDARD TABLE OF ty_data.

FIELD-SYMBOLS: <fs> TYPE any.

DATA: wc_sheets LIKE sy-index.  "no.of sheets
DATA: it_tabemp   TYPE filetable,
      gd_subrcemp TYPE i.

CONSTANTS wl_c09(2) TYPE n VALUE 09.

CLEAR wc_sheets.

DATA: gt_filedata TYPE tty_data.

DATA: gv_index              TYPE numc4,
      gv_ole_error          TYPE xfeld,
      gv_current_partner_no TYPE partnerno.

DEFINE ole_check_error.
  IF &1 NE 0.
    MESSAGE e001(zz) WITH &1.
    EXIT.
  ENDIF.
END-OF-DEFINITION.

*--------------------------------------------------------------------*
*OUTPUT_CREATION
*--------------------------------------------------------------------*
* Entry Point
*--------------------------------------------------------------------*
FORM output_creation
            USING wa_idwtglob   TYPE idwtglob
                  i_idwtcompcd  TYPE ty_idwtcompcd
                  i_idwtpartner TYPE ty_idwtpartner
                  i_idwtfidoc   TYPE ty_idwtfidoc
         CHANGING i_idwterror   TYPE ty_idwterror.

  TYPES: BEGIN OF ty_wht_total,
           bukrs       TYPE bukrs,
           partnerno   TYPE partnerno,
           wt_amrexmp1 TYPE wt_rexmp1,
           wt_qsshb    TYPE wt_bs1,
           wt_taxhb    TYPE wt_fwste,
           wt_qbshb    TYPE wt_wt1,
           wrbtr       TYPE wt_wrbtr,
           wt_paybb    TYPE wt_paybb,
         END OF ty_wht_total.

  TYPES tty_wht_totals TYPE STANDARD TABLE OF ty_wht_total.

  CONSTANTS: lc_so_date TYPE string VALUE '(RFIDYYWT)p_budat-low',##NO_TEXT
             lc_tab     TYPE char1 VALUE cl_abap_char_utilities=>horizontal_tab,
             lc_nwl     TYPE char1 VALUE cl_abap_char_utilities=>newline.

  DATA: lt_wht_totals TYPE tty_wht_totals.

  DATA ls_wht_total TYPE ty_wht_total.

  DATA: lv_result      TYPE p LENGTH 16 DECIMALS 2,
        lv_filename    TYPE localfile,
        lv_data        TYPE string,
        lv_fiscal_year TYPE gjahr,
        lv_partnerno   TYPE partnerno,
        lv_index       TYPE i,
        lv_date        TYPE char10,
        lv_bldat       TYPE char10,
        lv_augdt       TYPE char10,
        lv_WT_AMREXMP1 TYPE char23,
        lv_wt_qsshb    TYPE char23,
        lv_wt_taxhb    TYPE char23,
        lv_wht_percent TYPE char23,
        lv_wt_qbshb    TYPE char23,
        lv_wrbtr       TYPE char23,
        lv_wt_paybb    TYPE char23.

  FIELD-SYMBOLS: <lfs_date> TYPE syst_datum.

  "Init
  PERFORM f_init.

*Paste parameters to local variable
  DATA(lt_idwtfidoc) = i_idwtfidoc.
  DATA(lt_idwpartner) = i_idwtpartner.

* Determine "Fiscal Year" from selection option value (screen of RFIDYYWT)
  ASSIGN (lc_so_date) TO <lfs_date>.
  IF sy-subrc = 0.
    lv_fiscal_year = <lfs_date>(4).
  ENDIF.


  LOOP AT lt_idwpartner INTO DATA(ls_idwpartner).
    "Init
    CLEAR: lv_date, lt_wht_totals[].

    IF lv_partnerno <> ls_idwpartner-partnerno.
      lv_index += 1.
      lv_partnerno = ls_idwpartner-partnerno.
      "Save current Data Keys (Sheet No, Partner Number)
      PERFORM f_set_data_key USING lv_index
                                   ls_idwpartner-partnerno.
    ENDIF.

*Header section: Title
*--------------------------------------------------------------------*
    lv_data = lv_data && TEXT-t01.  "'CERTIFICAZIONE DEI COMPENSI E DELLE PROVVIGIONI ASSOGGETTATI A RITENUTA ALLA FONTE'.
    PERFORM f_save_data CHANGING lv_data.
    lv_data = lv_data && TEXT-t02.  "('(D.P.R. 29/09/1973 n. 600)').
    PERFORM f_save_data CHANGING lv_data.
    lv_data = lv_data && TEXT-t03.  "('Si certifica di aver corrisposto a:.').
    lv_data = lv_data && lc_nwl. PERFORM f_save_data CHANGING lv_data.

*Header section: address
*--------------------------------------------------------------------*

    REPLACE ALL OCCURRENCES OF ' / ' IN ls_idwpartner-wt_short_addr WITH '¤'.
    SPLIT ls_idwpartner-wt_short_addr AT '¤' INTO TABLE DATA(lt_tmp).
    LOOP AT lt_tmp INTO DATA(ls_tmp).

      DATA(lv_count) = sy-tabix.
      CONDENSE ls_tmp.

      CASE lv_count.
        WHEN 1.       "Map First Name & Last Name
          lv_data = lv_data && lc_tab.
          lv_data = lv_data && TEXT-h01.                    "Label
          lv_data = lv_data && lc_tab && lc_tab && ls_tmp.  "Value
          PERFORM f_save_data CHANGING lv_data.

        WHEN 2.       "Map Address (part1)
          lv_data = lv_data && lc_tab.
          lv_data = lv_data && TEXT-h02.                    "Label
          lv_data = lv_data && lc_tab && lc_tab && ls_tmp.  "Value

        WHEN OTHERS.   "Concatenate Address (part 1 & part2)
          lv_data = lv_data && | | && ls_tmp.               "Value
      ENDCASE.
    ENDLOOP.
    IF sy-subrc = 0.
      "End of Address
      PERFORM f_save_data CHANGING lv_data.
    ENDIF.

    "Fiscal Code.
    lv_data = lv_data && lc_tab.
    lv_data = lv_data && TEXT-h03.                                "Label
    lv_data = lv_data && lc_tab && lc_tab && ls_idwpartner-stcd1. "Value
    PERFORM f_save_data CHANGING lv_data.

    "VAT Code.
    lv_data = lv_data && lc_tab.
    lv_data = lv_data && TEXT-h04.                                "Label
    lv_data = lv_data && lc_tab && lc_tab && ls_idwpartner-stceg. "Value
    PERFORM f_save_data CHANGING lv_data.

    "Skip a line
    lv_data = lv_data && lc_nwl.

    "Fiscal year
    lv_data = lv_data && lc_tab.
    lv_data = lv_data && TEXT-h05 && lc_tab && lv_fiscal_year.     "Label
    PERFORM f_save_data CHANGING lv_data.                          "Value

*Item section: Table Title
    "('i seguenti compensi su cui sono state operate e versate le ritenute d''acconto specificate').
*--------------------------------------------------------------------*
    lv_data = lv_data && TEXT-st1.
    PERFORM f_save_data CHANGING lv_data.

    "Skip a line
    lv_data = lv_data && lc_nwl.

*Item section: Build table Header
*--------------------------------------------------------------------*
    lv_data = lv_data && TEXT-i01 && lc_tab.   "('N. Invoice')
    lv_data = lv_data && TEXT-i02 && lc_tab.   "('Invoice Date')
    lv_data = lv_data && TEXT-i03 && lc_tab.   "('Month/Year Payment')
    lv_data = lv_data && TEXT-i04 && lc_tab.   "('Amount not subjected WHT')
    lv_data = lv_data && TEXT-i05 && lc_tab.   "('Amount subjected WHT')
    lv_data = lv_data && TEXT-i06 && lc_tab.   "('VAT amount')
    lv_data = lv_data && TEXT-i07 && lc_tab.   "('WHT %')
    lv_data = lv_data && TEXT-i08 && lc_tab.   "('WHT amount')
    lv_data = lv_data && TEXT-i10 && lc_tab.   "('Total')
    lv_data = lv_data && TEXT-i11 && lc_tab.   "('Net Paid')
    PERFORM f_save_data CHANGING lv_data.

*Item section: Build table Item
    LOOP AT lt_idwtfidoc INTO DATA(ls_idwtfidoc) WHERE bukrs     = ls_idwpartner-bukrs
                                                   AND partnerno = ls_idwpartner-partnerno.
*     Paste the values of the structure to local variables
      lv_wt_amrexmp1 = ls_idwtfidoc-wt_amrexmp1.  "Amount not subjected WHT
      lv_wt_qsshb = ls_idwtfidoc-wt_qsshb.        "Amount subjected WHT
      lv_wt_taxhb = ls_idwtfidoc-wt_taxhb.        "VAT Amount (Doc. Currency)
      lv_wt_qbshb = ls_idwtfidoc-wt_qbshb.        "WHT Amount (Doc. Currency)
      lv_wrbtr    = ls_idwtfidoc-wrbtr.           "Amount (Doc. Currency)
      lv_wt_paybb = ls_idwtfidoc-wt_paybb.        "Net Paid
      "Calculate WHT percentage: WHT Amount divided by Amount subjected WTH (base amount)
      IF ls_idwtfidoc-wt_qsshb <> 0.
        CLEAR lv_result.
        lv_result = ( ls_idwtfidoc-wt_qbshb / ls_idwtfidoc-wt_qsshb ) * 100.
      ELSE.
        lv_result = '0.00'.

      ENDIF.
      lv_wht_percent = lv_result.
*
      "Convert Date to output format
      WRITE ls_idwtfidoc-bldat TO lv_bldat DD/MM/YYYY.
      WRITE ls_idwtfidoc-augdt TO lv_augdt DD/MM/YYYY.

      CONDENSE ls_idwtfidoc-xblnr.
      "Add data to curent item
      lv_data = lv_data && |{ ls_idwtfidoc-xblnr }| && lc_tab.
      lv_data = lv_data && lv_bldat       && lc_tab.
      lv_data = lv_data && lv_augdt       && lc_tab.
      lv_data = lv_data && lv_wt_amrexmp1 && lc_tab.
      lv_data = lv_data && lv_wt_qsshb    && lc_tab.
      lv_data = lv_data && lv_wt_taxhb    && lc_tab.
      lv_data = lv_data && lv_wht_percent && lc_tab.
      lv_data = lv_data && lv_wt_qbshb    && lc_tab.
      lv_data = lv_data && lv_wrbtr       && lc_tab.
      lv_data = lv_data && lv_wt_paybb    && lc_tab.
      PERFORM f_save_data CHANGING lv_data.

*Item section: Total calculation
      ls_wht_total = CORRESPONDING #( ls_idwtfidoc ).
      COLLECT ls_wht_total INTO lt_wht_totals.

      DELETE lt_idwtfidoc.

      CLEAR:lv_bldat,lv_augdt,lv_WT_AMREXMP1,lv_wt_qsshb,lv_wt_taxhb,
            lv_wt_qbshb,lv_wht_percent,lv_wrbtr,lv_wt_paybb,ls_wht_total.

    ENDLOOP.
    IF sy-subrc = 0.
*      Paste the total amounts to local variables
      lv_wt_amrexmp1 = lt_wht_totals[ 1 ]-wt_amrexmp1.
      lv_wt_qsshb = lt_wht_totals[ 1 ]-wt_qsshb.
      lv_wt_taxhb = lt_wht_totals[ 1 ]-wt_taxhb.
      lv_wt_qbshb = lt_wht_totals[ 1 ]-wt_qbshb.
      lv_wrbtr    = lt_wht_totals[ 1 ]-wrbtr.
      lv_wt_paybb = lt_wht_totals[ 1 ]-wt_paybb.

      "Shift by 2 cells on the right (Alignment purpose)
      lv_data = lv_data && lc_tab && lc_tab.

*Map TOTAL's row
      lv_data = lv_data && TEXT-if1 && lc_tab.              "Label ('TOTALI ANNUI')
      lv_data = lv_data && lv_wt_amrexmp1 && lc_tab.        "Total Amount not subjected WHT
      lv_data = lv_data && lv_wt_qsshb && lc_tab.           "Total Amount subjected WHT
      lv_data = lv_data && lv_wt_taxhb && lc_tab && lc_tab. "Total VAT Amount (Doc. Currency)
      lv_data = lv_data && lv_wt_qbshb && lc_tab.           "Total WHT Amount (Doc. Currency)
      lv_data = lv_data && lv_wrbtr && lc_tab.              "Total Amount (Doc. Currency)
      lv_data = lv_data && lv_wt_paybb && lc_tab.           "Total Net Paid
      PERFORM f_save_data CHANGING lv_data.
*IF2  Sum
    ENDIF.

    "Skip 2 lines
    lv_data = lv_data && lc_nwl.
    lv_data = lv_data && lc_nwl.

*Footer section: Date & Signature
*--------------------------------------------------------------------*
    "Shift by 2 cells on the right (Alignment purpose)
    lv_data = lv_data && lc_tab && lc_tab.

*Date
    WRITE sy-datum TO lv_date DD/MM/YYYY.
    lv_data = lv_data && TEXT-f01 && lc_tab && |{ lv_date }|.   "Label & Value

    "Shift by 4 cells on the right (Alignment purpose)
    lv_data = lv_data && lc_tab && lc_tab && lc_tab && lc_tab.

*Signature:
    lv_data = lv_data && TEXT-f02.    "Timbro e firma del sostituto d'imposta
    PERFORM f_save_data CHANGING lv_data.

    "Skip a line
    lv_data = lv_data && lc_nwl.
    PERFORM f_save_data CHANGING lv_data.

  ENDLOOP.

*Set the number of Excel Sheets
  wc_sheets = lv_index.

  "Build file name
  lv_filename = |certif_| && |{ sy-datum }_| && |{ sy-uzeit }| && |.xlsx|.

  "Display file explorer of end-user (need file location for downloading action)
  PERFORM f_display_download_popup USING lv_filename.

ENDFORM.

*--------------------------------------------------------------------*
*F_DISPLAY_DOWNLOAD_POPUP
*--------------------------------------------------------------------*
* Display File Explorer on End User local machine
*--------------------------------------------------------------------*
FORM f_display_download_popup USING iv_filename TYPE localfile.

  DATA lt_data TYPE truxs_t_text_data.

  DATA lv_current_directory TYPE string.
  DATA lv_user_action TYPE i.
  DATA lv_file_name          TYPE string.
  DATA lv_path_and_file TYPE string.

  DATA lv_file_type TYPE char10 VALUE 'ASC'.         ##NO_TEXT
  DATA lv_file_length    TYPE i.
*  DATA append           TYPE c.
  DATA lv_window_title TYPE string VALUE 'Download'.  ##NO_TEXT

  CHECK gt_filedata[] IS NOT INITIAL AND
        iv_filename IS NOT INITIAL.

*Paste input parameters to local variable
  lt_data = VALUE #( FOR wa IN gt_filedata ( wa-truxs_s_text_data ) ).
  lv_file_name  = iv_filename.

*Display file explorer popup
  CALL METHOD cl_gui_frontend_services=>file_save_dialog
    EXPORTING
      default_file_name    = lv_file_name
      window_title         = lv_window_title
    CHANGING
      filename             = lv_file_name
      path                 = lv_current_directory
      fullpath             = lv_path_and_file
      user_action          = lv_user_action
    EXCEPTIONS
      cntl_error           = 1
      error_no_gui         = 2
      not_supported_by_gui = 3
      OTHERS               = 4.
  IF sy-subrc <> 0.
    "An error occurred while the file explorer was opening.
    MESSAGE i001(zfi1097) DISPLAY LIKE 'W'.  ##NO_TEXT
    "Force action to cancel status
    lv_user_action = 9.
  ENDIF.

  IF lv_user_action = 0.
    "Paste full path selected by the end-user to local variable
    DATA(lv_fullpath) = CONV localfile( lv_path_and_file ).

    "Create the Excel File
    PERFORM create_excel USING lv_fullpath.

    CALL METHOD cl_gui_cfw=>flush
      EXCEPTIONS
        OTHERS = 1.
  ENDIF.

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  create_excel
*&---------------------------------------------------------------------*
* Routine to create the Excel with N Sheets where N stand for number of
* Suppliers.
* Each Sheet name corresponds to the each supplier ID (LIFNR)
*----------------------------------------------------------------------*
FORM create_excel USING iv_filename TYPE localfile.

  DATA lt_data TYPE truxs_t_text_data.
  DATA lv_sheets TYPE i.

  DATA(lv_fullpath) = iv_filename.
  lv_sheets = wc_sheets.

* START THE EXCEL APPLICATION
  CREATE OBJECT go_excel 'EXCEL.APPLICATION'.
  PERFORM err_hdl. CHECK gv_ole_error IS INITIAL.

* PUT EXCEL IN FRONT
  SET PROPERTY OF go_excel  'VISIBLE' = 0.
  PERFORM err_hdl. CHECK gv_ole_error IS INITIAL.

* CREATE AN EXCEL WORKBOOK OBJECT
  CALL METHOD OF go_excel 'WORKBOOKS' = go_mapl.
  PERFORM err_hdl. CHECK gv_ole_error IS INITIAL.

  SET PROPERTY OF go_excel 'SheetsInNewWorkbook' = wc_sheets. "no of sheets
  PERFORM err_hdl. CHECK gv_ole_error IS INITIAL.

  CALL METHOD OF go_mapl 'ADD' = go_map.
  PERFORM err_hdl. CHECK gv_ole_error IS INITIAL.

*Fill each Excel Sheet with Supplier data
  DO lv_sheets TIMES.
    DATA(lv_index) = sy-index.

    "Fetch Supplier data by index
    CLEAR lt_data.
    lt_data[] = VALUE #( FOR wa IN gt_filedata WHERE ( index = lv_index ) ( wa-truxs_s_text_data ) ).

    IF lt_data[] IS NOT INITIAL.

      "Get Supplier Number which matches to the index
      DATA(lv_partner_no) = gt_filedata[ index = lv_index ]-partner_no.

      "Name the sheet with Supplier Number then paste the corresponding data to the sheet
      PERFORM f_supplier_details USING lv_index
                                       lv_partner_no
                                       lt_data[].

      "Hearder formatting: merge cells
      PERFORM f_merge_cells USING 'A1' 'J1'.  "Text-T01 CERTIFICAZIONE...
      PERFORM f_merge_cells USING 'A2' 'J2'.  "Text-T02 (D.P.R. 29/09/1973 n. 600)
      PERFORM f_merge_cells USING 'A3' 'J3'.  "Text-T03 Si certifica di aver corrisposto a:

      "Address formatting: merge cells
      PERFORM f_merge_cells USING 'B5' 'C5'.PERFORM f_merge_cells USING 'D5' 'H5'.  "Text-H01 Name
      PERFORM f_merge_cells USING 'B6' 'C6'.PERFORM f_merge_cells USING 'D6' 'H6'.  "Text-H03 Address
      PERFORM f_merge_cells USING 'B7' 'C7'.PERFORM f_merge_cells USING 'D7' 'H7'.  "Text-H04 Fiscal Code
      PERFORM f_merge_cells USING 'B8' 'C8'.PERFORM f_merge_cells USING 'D8' 'H8'.  "Text-H05 VAT Code

      "Table Subtitle formatting: merge cells
      PERFORM f_merge_cells USING 'A11' 'J11'."Text-ST1 i seguenti compensi...

    ENDIF.
    CLEAR: lv_index, lv_partner_no.
    FREE OBJECT go_worksheet.
  ENDDO.

  FREE OBJECT go_range.

  GET PROPERTY OF go_excel 'ActiveSheet' = go_map.
  GET PROPERTY OF go_excel 'ActiveWorkbook' = go_mapl.

  CALL FUNCTION 'FLUSH'
    EXCEPTIONS
      cntl_system_error = 1
      cntl_error        = 2
      OTHERS            = 3.
  IF sy-subrc = 0.

    CALL METHOD OF go_map 'SAVEAS'
      EXPORTING
        #1 = lv_fullpath.
  ENDIF.

  CALL METHOD OF go_mapl 'CLOSE'.
  CALL METHOD OF go_excel 'QUIT'.

  FREE OBJECT go_mapl.
  FREE OBJECT go_map.
  FREE OBJECT go_excel.

ENDFORM.                    "create_excel
*&---------------------------------------------------------------------*
*&      Form  ERR_HDL
*&---------------------------------------------------------------------*
*   OLE Error message
*----------------------------------------------------------------------*
FORM err_hdl.

  IF sy-subrc <> 0.
    gv_ole_error = abap_true.
    MESSAGE i002(zfi1097) WITH sy-subrc DISPLAY LIKE 'W'.
  ENDIF.

ENDFORM.                    "ERR_HDL

*&---------------------------------------------------------------------*
*&      Form  f_supplier_details
*&---------------------------------------------------------------------*
*  Routine to format some cells (bold, alignment) and paste the
*  text data(it_filedata[]) to the current sheet
*----------------------------------------------------------------------*
*  -->  iv_sheet_no        Excel Sheet Number
*  -->  iv_sheetname       Excel Sheet Name
*  -->  it_filedata[]      Content to be paste to the Excel Sheet
*----------------------------------------------------------------------*
FORM f_supplier_details USING iv_sheet_no TYPE i
                              iv_sheetname TYPE partnerno
                              it_filedata TYPE truxs_t_text_data.

  DATA: lv_lines          TYPE i,
        lv_sheet_name(50) TYPE c.

*Paste parameter value to local variables
  DATA(lt_filedata) = it_filedata.
  lv_sheet_name = iv_sheetname.
  wc_sheets = iv_sheet_no.

*Activating the worksheet and giving a name to it
  CALL METHOD OF go_excel 'WORKSHEETS' = go_worksheet
    EXPORTING
    #1 = wc_sheets.
  CALL METHOD OF go_worksheet 'ACTIVATE'.

  SET PROPERTY OF go_worksheet 'NAME' = lv_sheet_name.

*Formatting the cells: (row|column|align|bold)
  PERFORM f_format_cell USING 1 1 3 abap_true.   "Text-T01 CERTIFICAT...
  PERFORM f_format_cell USING 2 1 3 abap_true.   "Text-T02 (D.P.R. 29/09/1973 n. 600)
  PERFORM f_format_cell USING 3 1 3 abap_false.  "Text-T03 Si certifica di aver corrisposto a:

  PERFORM f_format_cell USING 7 4 1 abap_false.  "Text-H04 Fiscal Code
  PERFORM f_format_cell USING 11 1 3 abap_false. "Text-ST1 i seguenti compensi...

  DATA l_rc TYPE i.
*DATA download into excel first sheet
  CALL METHOD cl_gui_frontend_services=>clipboard_export
    IMPORTING
      data         = lt_filedata[]
    CHANGING
      rc           = l_rc
    EXCEPTIONS
      cntl_error   = 1
      error_no_gui = 2
      OTHERS       = 4.
  IF sy-subrc <> 0.

  ENDIF.

  CALL METHOD OF go_worksheet 'Paste'.

ENDFORM.                    " f_supplier_details
*&---------------------------------------------------------------------*
*&      Form  F_MERGE_CELLS
*&---------------------------------------------------------------------*
*  Merge the cells in the range from the following cell position:
*  - iv_from_cell to
*  - iv_to_cell
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
FORM f_merge_cells USING iv_from_cell TYPE char5
                         iv_to_cell TYPE char5.

  CHECK iv_from_cell IS NOT INITIAL AND
        iv_to_cell IS NOT INITIAL.

  "Select the range to be merge
  CALL METHOD OF go_excel 'Range' = go_range
    EXPORTING
      #1 = iv_from_cell
      #2 = iv_to_cell.

  "Merge the selected cells
  SET PROPERTY OF go_range 'Merge' = 1.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_format_cell
*&---------------------------------------------------------------------*
*& Allow to format the cell located at position (iv_row, iv_column)
*& Available options are:
*& - Horizontal alignment (1=left, 2=Right, 3=Center)
*& - Font in bold (1=Yes, 0=No)
*&---------------------------------------------------------------------*
*&      --> ROW
*&      --> COL
*&      --> BOLD
*&---------------------------------------------------------------------*
FORM f_format_cell  USING   iv_row TYPE i
                            iv_col TYPE i
                            iv_h_align TYPE i    "1 left, 2 Right, 3 center
                            iv_bold TYPE xfeld.

  DATA lo_font           TYPE ole2_object.

  CHECK iv_row IS NOT INITIAL AND
        iv_col IS NOT INITIAL.

  CALL METHOD OF go_worksheet 'Cells' = go_cell
    EXPORTING
      #1 = iv_row
      #2 = iv_col.

*Cell format = TEXT
  SET PROPERTY OF go_cell 'NumberFormat' = '@'.

*Horizontale alignment setting
  CASE iv_h_align.
    WHEN 1 OR 2 OR 3.
      SET PROPERTY OF go_cell 'HorizontalAlignment' = iv_h_align.
    WHEN OTHERS.
      SET PROPERTY OF go_cell 'HorizontalAlignment' = 1. "Left by default
  ENDCASE.

*Font is Bold?
  IF iv_bold = abap_true.
    GET PROPERTY OF go_cell 'Font'    = lo_font.
    SET PROPERTY OF lo_font 'Bold' = 1.                 "bold

    FREE OBJECT lo_font.
  ENDIF.

  FREE OBJECT go_cell.

ENDFORM.
*--------------------------------------------------------------------*
* F_SET_DATA_KEY
*--------------------------------------------------------------------*
* Save row data key in global variables (GV_INDEX & GV_CURRENT_PARTNER_NO)
*--------------------------------------------------------------------*
FORM f_set_data_key USING iv_index TYPE syst_tabix
                          iv_partnerno TYPE partnerno.
  gv_index = iv_index.
  gv_current_partner_no = |{ iv_partnerno ALPHA = OUT }|.

ENDFORM.
*--------------------------------------------------------------------*
* F_SAVE_DATA
*--------------------------------------------------------------------*
* Save current row data (CV_DATA) in global table GT_FILEDATA
*--------------------------------------------------------------------*
FORM f_save_data CHANGING cv_data TYPE string.
  DATA ls_filedata TYPE ty_data.

*Paste data of current line to local structure
  ls_filedata-index = gv_index.
  ls_filedata-partner_no = gv_current_partner_no.
  ls_filedata-truxs_s_text_data = cv_data.

*Save data of current line in table
  APPEND ls_filedata TO gt_filedata.
  CLEAR cv_data.

ENDFORM.
*--------------------------------------------------------------------*
* F_INIT
*--------------------------------------------------------------------*
* Clearing of global variables
*--------------------------------------------------------------------*
FORM f_init.
  CLEAR: wc_sheets, gt_filedata,gv_index,gv_current_partner_no,
         gv_ole_error.

ENDFORM.
