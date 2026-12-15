*&---------------------------------------------------------------------*
*&  Include           ZFI_CREATE_IDOC_COUPA_INT_TOP
*&---------------------------------------------------------------------*

TYPES : BEGIN OF gty_tab,
          col1(8048) TYPE c,
         END OF gty_tab.

TYPES:  BEGIN OF gty_header,
          record_type(13)       TYPE c,
          id(10)                TYPE c,
          created_at(35)        TYPE c,
          updated_at(35)        TYPE c,
*Start of Mod RCAN26042019
*          title(35)             TYPE c,
          title(50)             TYPE c,
*End of Mod RCAN26042019
          status(30)            TYPE c,
          submitted_at(35)      TYPE c,
          auditor_note(30)      TYPE c,
          reject_reason(30)     TYPE c,
          paid(4)               TYPE c,
          total(10)             TYPE c,
          audit_score(10)       TYPE c,
          currency(6)           TYPE c,
          exp_by_email(40)      TYPE c,
          exp_by_emp_no(10)     TYPE c,
          exp_by_id(10)         TYPE c,
          exp_by_login(20)      TYPE c,
          exp_by_fullname(40)   TYPE c,
          created_by_email(40)  TYPE c,
          created_by_emp_no(10) TYPE c,
          created_by_id(10)     TYPE c,
          created_by_login(20)  TYPE c,
          created_by_lf(40)     TYPE c,
          upd_by_email(40)      TYPE c,
          upd_by_emp_no(10)     TYPE c,
          upd_by_id(10)         TYPE c,
          upd_by_login(20)      TYPE c,
          upd_by_lnam_fnam(40)  TYPE c,
          event_id(15)          TYPE c,
          event_status(15)      TYPE c,
          event_created_at(35)  TYPE c,
          event_updated_at(35)  TYPE c,
          event_cr_by_email(40) TYPE c,
          event_crea_emp_no(10) TYPE c,
          event_crea_by_id(10)  TYPE c,
          event_by_login(20)    TYPE c,
          event_lname_fname(40) TYPE c,
          event_upd_email(40)   TYPE c,
          event_upd_empno(10)   TYPE c,
          event_upd_by_id(10)   TYPE c,
          event_upd_login(20)   TYPE c,
          event_upd_by_lf(40)   TYPE c,
          appr_crea_at(35)      TYPE c,
          appr_updated_at(35)   TYPE c,
          position(3)           TYPE c,
          appr_chain_id(15)     TYPE c,
          appr_status(15)       TYPE c,
          approval_date(30)     TYPE c,
          approval_notes(40)    TYPE c,
          approval_type(35)     TYPE c,
          approvable_type(35)   TYPE c,
          approvable_id(20)     TYPE c,
          appr_upd_by_email(40) TYPE c,
          appr_upd_by_empno(10) TYPE c,
          appr_upd_by_id(10)    TYPE c,
          appr_upd_by_login(20) TYPE c,
          appr_by_lf(40)        TYPE c,
          custom_field1(10)      TYPE c,
          custom_field2(10)      TYPE c,
          custom_field3(10)      TYPE c,
          custom_field4(10)      TYPE c,
          custom_field5(10)      TYPE c,
          custom_field6(10)      TYPE c,
          custom_field7(10)      TYPE c,
          custom_field8(10)      TYPE c,
          custom_field9(10)      TYPE c,
          custom_field10(10)      TYPE c,
 END OF gty_header.

TYPES:  BEGIN OF gty_lines,
          record_type(15)     TYPE c,   "Record Type
          id(6)               TYPE c,   "ID
          line_id(6)          TYPE c,   "Line ID
          line_number(4)      TYPE c,   "Line Number
          po_line_id(6)       TYPE c,   "PO Order Line ID
          created_at(35)      TYPE c,     "Created at
          updated_at(35)      TYPE c,     "Updated-At
*Start of Mod RCAN26042019
*          description(35)     TYPE c,     "Description
          description(50)     TYPE c,     "Description
*End of Mod RCAN26042019
          merchant(35)        TYPE c,     "Merchant
          reason(35)          TYPE c,     "Reason
          amount(35)          TYPE c,    "Amount
          currency(35)        TYPE c,    "Currency
          account_total(35)   TYPE c,    "Account Total
          account_currency(35) TYPE c,    "Accounting Currency
          expense_date(35)     TYPE c,    "Expense Date
          exp_cat_name(35)     TYPE c,    "Expense Category Name
          account_code(35)     TYPE c,    "Account Code
          account_seg1(35)     TYPE c,    "Account Segment 1
          account_seg2(35)     TYPE c,    "Account Segment 2
          account_seg3(35)     TYPE c,    "Account Segment 3
          account_seg4(35)     TYPE c,    "Account Segment 4
          account_seg5(35)     TYPE c,    "Account Segment 5
          account_seg6(35)     TYPE c,    "Account Segment 6
          account_seg7(35)     TYPE c,    "Account Segment 7
          account_seg8(35)     TYPE c,    "Account Segment 8
          account_seg9(35)     TYPE c,    "Account Segment 9
          account_seg10(35)     TYPE c,    "Account Segment 10
          account_seg11(35)     TYPE c,    "Account Segment 11
          account_seg12(35)     TYPE c,    "Account Segment 12
          account_seg13(35)     TYPE c,    "Account Segment 13
          account_seg14(35)     TYPE c,    "Account Segment 14
          account_seg15(35)     TYPE c,    "Account Segment 15
          account_seg16(35)     TYPE c,    "Account Segment 16
          account_seg17(35)     TYPE c,    "Account Segment 17
          account_seg18(35)     TYPE c,    "Account Segment 18
          account_seg19(35)     TYPE c,    "Account Segment 19
          account_seg20(35)     TYPE c,    "Account Segment 20
          chart_of_account(35)  TYPE c,    "Chart of Account
          bud_period(35)        TYPE c,    "Budget Period
          ex_source_name(35)    TYPE c,    "External Source Name
          ext_source_data(35)   TYPE c,    "External Source Data
          ext_source_ref(35)    TYPE c,    "External Source Ref
* begin add AELY05092018
          imported_amount(35)   TYPE c,    "Imported-Amount
          account_number(35)    TYPE c,    "Account Number
          employee_number(35)   TYPE c,    "Employee Number
          first_name(35)        TYPE c,    "First Name
          last_name(35)         TYPE c,    "Last Name
* end add AELY05092018
          custom_field1(10)      TYPE c,
          custom_field2(10)      TYPE c,
          custom_field3(10)      TYPE c,
          custom_field4(10)      TYPE c,
          custom_field5(10)      TYPE c,
          custom_field6(10)      TYPE c,
          custom_field7(10)      TYPE c,
          custom_field8(10)      TYPE c,
          custom_field9(10)      TYPE c,
          custom_field10(10)      TYPE c,
          custom_field11(10)      TYPE c,
          custom_field12(10)      TYPE c,
          custom_field13(10)      TYPE c,
          custom_field14(10)      TYPE c,
          custom_field15(10)      TYPE c,
          custom_field16(10)      TYPE c,
          custom_field17(10)      TYPE c,
          custom_field18(10)      TYPE c,
          custom_field19(10)      TYPE c,
          custom_field20(10)      TYPE c,

        END OF gty_lines.

TYPES: BEGIN OF gty_line2,
          id               TYPE i,   "ID
          line_id          TYPE i,   "Line ID
          line_number      TYPE i,   "Line Number
          created_at(35)      TYPE c,
       END OF gty_line2.

*Start of Insert RCA25042019



*Start of Insert RCA25042019

* begin add AELY24072018
TYPES : BEGIN OF ty_taxcode,
          id(10)              TYPE c,
          line(10)            TYPE c,
          taxcode             TYPE e1bpacgl09-tax_code,
          mwsbp               TYPE mwsbp,
          amountht            TYPE mwsbp,
          comment(20)         TYPE c,
        END OF ty_taxcode.

DATA: gs_e1bpactx09    TYPE e1bpactx09.
DATA: wa_e1bpactx09    TYPE e1bpactx09.
DATA: gt_e1bpactx09    TYPE TABLE OF e1bpactx09.

DATA : gv_count_vendor   TYPE i.
* end add AELY24072018

DATA: gt_line2 TYPE STANDARD TABLE OF gty_line2,
      gs_line2 TYPE gty_line2.

DATA: gt_header TYPE STANDARD TABLE OF gty_header,
      gt_lines TYPE STANDARD TABLE OF gty_lines,
      gs_header TYPE gty_header,
      gs_lines TYPE gty_lines.

DATA: gt_tab TYPE STANDARD TABLE OF gty_tab,
      wa_itab TYPE gty_tab.

* Start of Insert - ACS070317++
DATA: gt_tab2 TYPE STANDARD TABLE OF gty_tab,
      wa_itab2 TYPE gty_tab.

DATA: g_string(8048) TYPE c.
* End of Insert -  ACS070317++

DATA : gst_e1bpache09 TYPE e1bpache09,
       gst_e1bpacgl09 TYPE e1bpacgl09,
       gst_e1bpacap09 TYPE e1bpacap09,
       gst_e1bpaccr09 TYPE e1bpaccr09.

DATA: gs_taxcode            TYPE ty_taxcode.          "+AELY24072018
DATA: gs_t001               TYPE t001.                "+AELY24072018
DATA: gt_taxcode            TYPE TABLE OF ty_taxcode. "+AELY24072018
DATA: gt_taxcode2           TYPE TABLE OF ty_taxcode. "+AELY24072018

DATA  : gt_edidc TYPE TABLE OF edidc,
        gt_edidd TYPE TABLE OF edidd.

DATA : gst_edidc TYPE edidc,
       gst_edidd TYPE edidd.

DATA: gv_bapicurr TYPE bapicurr-bapicurr.

DATA: gv_error_indicator TYPE c.

DATA : gv_counter   TYPE i,
       gv_file_counter TYPE i.

DATA:
  BEGIN OF gs_file,
    directory(75) TYPE c,              " name of directory.
                                       " (possibly truncated.)
    name(75)    TYPE c,                " name of entry.
                                       " (possibly truncated.)
    type(10)    TYPE c,                " type of entry: directory, file
    len(8)      TYPE p,                " length in bytes
    owner(8)    TYPE c,                " owner of the entry
    mtime(6)    TYPE p,                " last modification date,
                                       " seconds since 1970
    mode(9)     TYPE c,                " like "rwx-r-x--x":
                                       " protection mode
    errno(3)    TYPE c,
    errmsg(40)  TYPE c,
    mod_date    TYPE d,
    mod_time(8) TYPE c,                " hh:mm:ss
    subrc LIKE sy-subrc,
END OF gs_file.

DATA:
  gt_file LIKE gs_file OCCURS 0.

*DATA:
*  G_DIRECTORY(500),
*  G_DIRECTORY_SELECTED(500),
*  G_FILEMASK(200),
*  G_OK.

DATA: ifile LIKE STANDARD TABLE OF gs_file,"file_info, "filetable, "TYPE TABLE OF  salfldir WITH HEADER LINE.
      w_file LIKE gs_file.

CONSTANTS : gc_e            TYPE c VALUE 'E',
            gc_s            TYPE c VALUE 'S',
            gc_w            TYPE c VALUE 'W',
            gc_msgclass(6)  TYPE c VALUE 'ZMM',
            gc_i            TYPE c VALUE 'I'.


*// Start of Modification - SREY - 22Feb2018
DATA: it_zallca015t_01 TYPE STANDARD TABLE OF zallca015t_01,
      gs_zallca015t_01 TYPE zallca015t_01,    "+AELY24072018
      wa_zallca015t_01 TYPE zallca015t_01.
*// End of Modification - SREY - 22Feb2018

*Start of Insert RCAN26042019
TYPES:
        BEGIN OF ty_errfile,
          dir   TYPE string,
          file  TYPE string,
          count TYPE string,
          inv   TYPE string,
        END OF ty_errfile,

        BEGIN OF ty_errentry,
          file TYPE string,
          line TYPE string,
        END OF ty_errentry,

        BEGIN OF ty_archfl,
          file TYPE string,
          count TYPE i,
          inv  TYPE string,
        END OF ty_archfl,

        BEGIN OF ty_invoice,
          id TYPE string,
          inv TYPE string,
          other TYPE string,
        END OF ty_invoice,

        BEGIN OF ty_indxinv,
          count TYPE i,
          inv TYPE string,
        END OF ty_indxinv,

 BEGIN OF ty_tab,
          dir  TYPE string,
          file TYPE string,
        END OF ty_tab,

    BEGIN OF ty_write,
      string TYPE string,
    END OF ty_write.

DATA:
      t_file_list  TYPE STANDARD TABLE OF ty_tab,
      wa_file_list TYPE ty_tab,

      w_line     TYPE string,
      w_errfile  TYPE ty_errfile,
      t_errfile  TYPE STANDARD TABLE OF ty_errfile,
      t_errfile2 TYPE STANDARD TABLE OF ty_errfile,
      w_archfl   TYPE ty_archfl,
      t_archfl   TYPE STANDARD TABLE OF ty_archfl,
      w_errentry TYPE ty_errentry,
      t_errentry TYPE STANDARD TABLE OF ty_errentry,
      w_inverr TYPE ty_indxinv,
      t_inverr TYPE STANDARD TABLE OF ty_indxinv,
      t_baby   TYPE STANDARD TABLE OF ty_indxinv, "(+)RCA08072019
      w_baby   TYPE ty_indxinv,                   "(+)RCA08072019
      w_invoice TYPE ty_invoice,
      w_inv_l   TYPE string,
      w_error(1)    TYPE c,
      lv_count TYPE i,
      lv_inv TYPE string,

  t_write TYPE STANDARD TABLE OF ty_write,
  w_write TYPE ty_write,
  w_string_att    TYPE string,
  w_filex(512)      TYPE c,
  w_ok TYPE c,
  w_file_counter    TYPE i,
  w_send_mail TYPE c,
  t_text TYPE bcsy_text,
  y_text LIKE LINE OF t_text,
  t_content_text TYPE soli_tab,
  y_content_text TYPE soli,
  t_param TYPE STANDARD TABLE OF zallca015t_01,
  y_param TYPE zallca015t_01,
  w_ccode TYPE char4,          "(+)RCA08072019
  v_send_mail TYPE c.


CONSTANTS:
  c_baby TYPE char4 VALUE '0300',                  "(+)RCA08072019
  c_zcode TYPE zallca015t_01-zcode VALUE 'COR027',
  c_mm TYPE zallca015t_01-zdomain VALUE 'MM',
  c_coupa  TYPE zallca015t_01-zdata VALUE 'COUPA',
  c_filemask(5) TYPE c VALUE '*.csv',
  c_specchar TYPE zallca015t_01-zinput1 VALUE 'SPECCHAR',
  c_mail_ldif TYPE zallca015t_01-zinput1 VALUE 'MAIL_LDIF',
  c_mail_text TYPE zallca015t_01-zinput1 VALUE 'MAIL_TEXT',
  c_id_st TYPE thead-tdid VALUE 'ST',
  c_object_text TYPE thead-tdobject VALUE 'TEXT'.

CONSTANTS: c_comma TYPE c VALUE ',',
           c_po    TYPE string VALUE '',
           c_nopo  TYPE string VALUE '',
           c_other TYPE string VALUE '',

*          booleans for readable coding
           c_false TYPE c VALUE ' ',
           c_true  TYPE c VALUE 'X'.
*End of Insert RCAN26042019
