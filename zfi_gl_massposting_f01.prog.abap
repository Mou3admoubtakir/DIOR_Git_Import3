*&---------------------------------------------------------------------*
*& Include          ZFI_GL_MASSPOSTING_F01
*&---------------------------------------------------------------------*


FORM f_server_type CHANGING p_server.

  DATA:
    lt_dynp_value_tab TYPE STANDARD TABLE OF dynpread,
    ls_dynp_value_tab TYPE dynpread.

  FREE: p_server, lt_dynp_value_tab.

  FREE: ls_dynp_value_tab.
  ls_dynp_value_tab-fieldname = 'P_PSRV'.
  APPEND ls_dynp_value_tab TO lt_dynp_value_tab.
  FREE: ls_dynp_value_tab.
  ls_dynp_value_tab-fieldname = 'P_ASRV'.
  APPEND ls_dynp_value_tab TO lt_dynp_value_tab.

  CALL FUNCTION 'DYNP_VALUES_READ'
    EXPORTING
      dyname     = sy-repid
      dynumb     = sy-dynnr
    TABLES
      dynpfields = lt_dynp_value_tab.

  READ TABLE lt_dynp_value_tab INTO ls_dynp_value_tab
                           WITH KEY fieldname = 'P_PSRV'.
  IF sy-subrc IS INITIAL AND ls_dynp_value_tab-fieldvalue IS NOT INITIAL.
    p_server = 'P'.
  ELSE.
    READ TABLE lt_dynp_value_tab INTO ls_dynp_value_tab
                             WITH KEY fieldname = 'P_ASRV'.
    IF sy-subrc IS INITIAL AND ls_dynp_value_tab-fieldvalue IS NOT INITIAL.
      p_server = 'A'.
    ENDIF.
  ENDIF.

ENDFORM.


FORM f_pc_explorer  CHANGING p_path.

  DATA:
    lv_path TYPE localfile.

  lv_path = p_path.

  CALL FUNCTION 'F4_FILENAME'
    IMPORTING
      file_name = lv_path.

  p_path = lv_path.


ENDFORM.


FORM f_rosap_explorer  CHANGING p_path.

  DATA:
    lv_directory TYPE char40,
    lv_log       TYPE filename-fileintern.

  SELECT zoutput1,
   zoutput2
   UP TO 1 ROWS
   FROM zallca015t_01
   INTO (@DATA(lv_out1), @lv_log)
   WHERE zcode = 'DEV038'
     AND zdomain = 'XX'
     AND zdata = 'PATH'
     AND zinput1 = @sy-sysid
     AND zinput2 = 'ZPB'
   ORDER BY PRIMARY KEY.
  ENDSELECT.
  IF sy-subrc IS INITIAL.
    CALL FUNCTION 'FILE_GET_NAME'
      EXPORTING
        client           = sy-mandt
        operating_system = sy-opsys
        logical_filename = lv_log
      IMPORTING
        file_name        = gv_path
      EXCEPTIONS
        file_not_found   = 1
        OTHERS           = 2.
    IF sy-subrc IS INITIAL .
      REPLACE ALL OCCURRENCES OF '???' IN gv_path WITH lv_out1.
      lv_directory = gv_path.
    ENDIF.
  ENDIF.


  CALL FUNCTION '/SAPDMC/LSM_F4_SERVER_FILE'
    EXPORTING
      directory        = lv_directory
      filemask         = ' '
    IMPORTING
      serverfile       = p_path
    EXCEPTIONS
      canceled_by_user = 1
      OTHERS           = 2.
  IF sy-subrc <> 0.
    FREE: p_path.
  ENDIF.


ENDFORM.


FORM f_read_file USING p_map      TYPE xfeld
                       p_filename TYPE string.

  CONSTANTS:
    lc_nums TYPE char14 VALUE '0123456789.,- ',
    lc_tab  TYPE char1 VALUE cl_abap_char_utilities=>horizontal_tab.

  TYPES:
    BEGIN OF ltyp_input_csv,
      bldat         TYPE char120,
      budat         TYPE char120,
      recnr         TYPE char120,
      postingk_line TYPE char120,
      causal        TYPE char120,
      snumdoc       TYPE char120,
      extnumdoc     TYPE char120,
      descragg      TYPE char120,
      saknr         TYPE char120,
      postingk      TYPE char120,
      totamount     TYPE char120,
      paycode       TYPE char120,
      expsap        TYPE char120,
      snumber       TYPE char120,
      protnum       TYPE char120,
      txcode        TYPE char120,
      dmbtr         TYPE char120,
      tax_amount    TYPE char120,
      taxdcind      TYPE char120,
      txdate        TYPE char120,
      txcurr        TYPE char120,
      currdcind     TYPE char120,
      kurst         TYPE char120,
      currdate      TYPE char120,
      totamcurr     TYPE char120,
      amountcurr    TYPE char120,
      ukurs         TYPE char120,
      contcost      TYPE zfi_source_centro,
      contopr       TYPE zfi_source_contopr,
      cost_center   TYPE char120,
      ccdcind       TYPE char120,
      amount        TYPE zfi_source_amount,
    END OF ltyp_input_csv,
    BEGIN OF ltyp_input_csv_nomap,
      postingk_line TYPE char120,
      bukrs         TYPE char120,
      blart         TYPE char120,
      kurst         TYPE char120,
      ukurs         TYPE char120,
      bldat         TYPE char120,
      budat         TYPE char120,
      xmwst         TYPE char120,
      xblnr         TYPE char120,
      bktxt         TYPE char120,
      stgrd         TYPE char120,
      stodt         TYPE char120,
      bschl         TYPE char120,
      saknr         TYPE char120,
      umskz         TYPE char120,
      wrbtr         TYPE char120,
      dmbtr         TYPE char120,
      mwskz         TYPE char120,
      txbhw         TYPE char120,
      fwbas         TYPE char120,
*      mwsts         TYPE char120,
      wmwst         TYPE char120,
      kostl         TYPE char120,
      prctr         TYPE char120,
      aufnr         TYPE char120,
      zlsch         TYPE char120,
      zterm         TYPE char120,
      vbund         TYPE char120,
      sgtxt         TYPE char120,
      zfbdt         TYPE char120,
      empfb         TYPE char120,
      bupla         TYPE char120,
      fwste3        TYPE char120,
      mwskz3        TYPE char120,
      bschl3        TYPE char120,
      fwbas3        TYPE char120,
      hwbas3        TYPE char120,
      valut         TYPE char120,
      zuonr         TYPE char120,
      anbwa         TYPE char120,
      xref1         TYPE char120,
      xref2         TYPE char120,
      bvtyp         TYPE char120,
      lzbkz         TYPE char120,
      txjcd         TYPE char120,
      hbkid         TYPE char120,
      hktid         TYPE char120,
      matnr         TYPE char120,             "+HCOL_EXT STF-589 (material)
      bzdat         TYPE char120,             "+HCOL_EXT STF-1164 (Reference Date 4 Asset)
    END OF ltyp_input_csv_nomap,
    BEGIN OF ltyp_t030k,
      konts TYPE saknr,
    END OF ltyp_t030k.
  .

  DATA:
    lt_rawdata         TYPE truxs_t_text_data,
    ls_rawdata         LIKE LINE OF lt_rawdata,
    lt_input_csv       TYPE STANDARD TABLE OF ltyp_input_csv,
    ls_input_csv       TYPE ltyp_input_csv,
    lt_input_csv_nomap TYPE STANDARD TABLE OF ltyp_input_csv_nomap,
    ls_input_csv_nomap TYPE ltyp_input_csv_nomap,
    lt_t030k           TYPE SORTED TABLE OF ltyp_t030k WITH UNIQUE KEY konts,
    ls_t030k           TYPE ltyp_t030k,
    lv_date_i          TYPE tumls_date,
    lv_date_o          TYPE tumls_date,
    lv_recnumber       TYPE salv_csqt_record_number,
    lv_kurst           TYPE kurst_curr,
    lv_bldat           TYPE dats,
    lv_saknr           TYPE saknr,
    lv_len             TYPE i.


  gv_file = p_filename.
  FREE: gv_ext.
  CALL FUNCTION 'TRINT_FILE_GET_EXTENSION'
    EXPORTING
      filename  = gv_file
      uppercase = 'X'
    IMPORTING
      extension = gv_ext.
  IF gv_ext = 'CSV'.
    p_fcsv  = abap_true.
    FREE: p_ftxt.
  ELSEIF gv_ext = 'TXT'.
    p_ftxt = abap_true.
    FREE: p_fcsv.
  ENDIF.

  p_hedr  = abap_true.


  SELECT DISTINCT konts
     FROM t030k
     INTO TABLE lt_t030k
     ORDER BY konts.


  IF gv_server = 'P'.

    CALL FUNCTION 'GUI_UPLOAD'
      EXPORTING
        filename                = p_filename
      TABLES
        data_tab                = lt_rawdata
      EXCEPTIONS
        file_open_error         = 1
        file_read_error         = 2
        no_batch                = 3
        gui_refuse_filetransfer = 4
        invalid_type            = 5
        no_authority            = 6
        unknown_error           = 7
        bad_data_format         = 8
        header_not_allowed      = 9
        separator_not_allowed   = 10
        header_too_long         = 11
        unknown_dp_error        = 12
        access_denied           = 13
        dp_out_of_memory        = 14
        disk_full               = 15
        dp_timeout              = 16
        OTHERS                  = 17.


  ELSEIF gv_server = 'A'.

    OPEN DATASET p_filename FOR INPUT IN TEXT MODE
                    ENCODING DEFAULT.
    IF sy-subrc IS INITIAL.
      DO.
        READ DATASET p_filename INTO ls_rawdata.
        IF sy-subrc NE 0.
          EXIT.
        ELSE.
          APPEND ls_rawdata TO lt_rawdata.
        ENDIF.
      ENDDO.
      CLOSE DATASET p_filename.
    ENDIF.


    LOOP AT lt_rawdata INTO ls_rawdata.
      lv_len = strlen( ls_rawdata ).
      IF lv_len > 1.
        lv_len = lv_len - 1.
        IF ls_rawdata+lv_len(1) = cl_abap_char_utilities=>cr_lf(1) .
          ls_rawdata = ls_rawdata(lv_len).
          MODIFY lt_rawdata FROM ls_rawdata INDEX sy-tabix.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDIF.


  IF p_map IS NOT INITIAL.
    CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
      EXPORTING
        i_field_seperator    = ';'
        i_line_header        = 'X'
        i_tab_raw_data       = lt_rawdata
      TABLES
        i_tab_converted_data = lt_input_csv
      EXCEPTIONS
        conversion_failed    = 1
        OTHERS               = 2.
  ELSE.
    IF p_fcsv IS NOT INITIAL.
      CALL FUNCTION 'TEXT_CONVERT_CSV_TO_SAP'
        EXPORTING
          i_field_seperator    = ';'
          i_line_header        = p_hedr
          i_tab_raw_data       = lt_rawdata
        TABLES
          i_tab_converted_data = lt_input_csv_nomap
        EXCEPTIONS
          conversion_failed    = 1
          OTHERS               = 2.
    ELSE.
      CALL FUNCTION 'TEXT_CONVERT_TEX_TO_SAP'
        EXPORTING
          i_field_seperator    = lc_tab
          i_line_header        = p_hedr
          i_tab_raw_data       = lt_rawdata
        TABLES
          i_tab_converted_data = lt_input_csv_nomap
        EXCEPTIONS
          OTHERS               = 4.
    ENDIF.
    IF sy-subrc IS NOT INITIAL.
      FREE: lt_input_csv_nomap.
    ENDIF.
  ENDIF.


  IF p_map IS NOT INITIAL.

    LOOP AT lt_input_csv INTO ls_input_csv.
      FREE: gs_input.
*    MOVE-CORRESPONDING ls_input_csv TO gs_input.
**      gs_input-recnumber = ls_input_csv-recnumber.
*      gs_input-bldat = ls_input_csv-bldat.
*      gs_input-budat = ls_input_csv-budat.
      gs_input-recnr = ls_input_csv-recnr.
      IF gs_input-postingk_line CO lc_nums.
        gs_input-postingk_line = ls_input_csv-postingk_line.
      ENDIF.
      gs_input-causal = ls_input_csv-causal.
*      gs_input-snumdoc = ls_input_csv-snumdoc.
      gs_input-extnumdoc = ls_input_csv-extnumdoc.
      gs_input-descragg = ls_input_csv-descragg.
      gs_input-saknr = ls_input_csv-saknr.
      gs_input-postingk = ls_input_csv-postingk.
      gs_input-paycode = ls_input_csv-paycode.
      gs_input-expsap = ls_input_csv-expsap.
      gs_input-snumber = ls_input_csv-snumber.
      gs_input-protnum = ls_input_csv-protnum.
      IF ls_input_csv-txcode CO lc_nums.
        gs_input-txcode = ls_input_csv-txcode.
      ENDIF.
      gs_input-taxdcind = ls_input_csv-taxdcind.
      gs_input-txdate = ls_input_csv-txdate.
      gs_input-txcurr = ls_input_csv-txcurr.
      gs_input-currdcind = ls_input_csv-currdcind.
      gs_input-kurst = ls_input_csv-kurst.
      gs_input-currdate = ls_input_csv-currdate.
      gs_input-ukurs = ls_input_csv-ukurs.
      gs_input-contcost = ls_input_csv-contcost.
      gs_input-contopr = ls_input_csv-contopr.
      gs_input-cost_center = ls_input_csv-cost_center.
      gs_input-ccdcind = ls_input_csv-ccdcind.
      gs_input-amount = ls_input_csv-amount.

      IF ls_input_csv-snumdoc CO lc_nums.
        gs_input-snumdoc = ls_input_csv-snumdoc.
      ENDIF.

      IF ls_input_csv-totamount CO lc_nums.
        IF ls_input_csv-totamount CS '.' AND ls_input_csv-totamount CS ','.
          TRANSLATE ls_input_csv-totamount USING '. '.
          CONDENSE ls_input_csv-totamount.
        ENDIF.
        TRANSLATE ls_input_csv-totamount USING ',.'.
        gs_input-totamount = ls_input_csv-totamount.
      ENDIF.

      IF ls_input_csv-dmbtr CO lc_nums.
        IF ls_input_csv-dmbtr CS '.' AND ls_input_csv-dmbtr CS ','.
          TRANSLATE ls_input_csv-dmbtr USING '. '.
          CONDENSE ls_input_csv-dmbtr.
        ENDIF.
        TRANSLATE ls_input_csv-dmbtr USING ',.'.
        gs_input-dmbtr = ls_input_csv-dmbtr.
      ENDIF.

      IF ls_input_csv-tax_amount CO lc_nums.
        IF ls_input_csv-tax_amount CS '.' AND ls_input_csv-tax_amount CS ','.
          TRANSLATE ls_input_csv-tax_amount USING '. '.
          CONDENSE ls_input_csv-tax_amount.
        ENDIF.
        TRANSLATE ls_input_csv-tax_amount USING ',.'.
        gs_input-tax_amount = ls_input_csv-tax_amount.
      ENDIF.


      IF ls_input_csv-totamount CO lc_nums.
        IF ls_input_csv-totamount CS '.' AND ls_input_csv-totamount CS ','.
          TRANSLATE ls_input_csv-totamount USING '. '.
          CONDENSE ls_input_csv-totamount.
        ENDIF.
        TRANSLATE ls_input_csv-totamount USING ',.'.
        gs_input-totamount = ls_input_csv-totamount.
      ENDIF.

      IF ls_input_csv-amountcurr CO lc_nums.
        IF ls_input_csv-amountcurr CS '.' AND ls_input_csv-amountcurr CS ','.
          TRANSLATE ls_input_csv-amountcurr USING '. '.
          CONDENSE ls_input_csv-amountcurr.
        ENDIF.
        TRANSLATE ls_input_csv-amountcurr USING ',.'.
        gs_input-amountcurr = ls_input_csv-amountcurr.
      ENDIF.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*      lv_date_i = ls_input_csv-bldat.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_i
*          date_format_in      = 'DDMY'
*          to_output_format    = 'X'
*        IMPORTING
*          date_out            = lv_date_o
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: lv_date_o.
*      ENDIF.
**      CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**        EXPORTING
**          date_external            = lv_date_o
***         ACCEPT_INITIAL_DATE      =
**        IMPORTING
**          date_internal            = gs_input-bldat
**        EXCEPTIONS
**          date_external_is_invalid = 1
**          OTHERS                   = 2.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_o
*          date_format_in      = gv_date_fm_in
*          to_output_format    = abap_false
*          to_internal_format  = abap_true
*        IMPORTING
*          date_out            = lv_date_i
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: gs_input-bldat.
*      ELSE.
*        gs_input-bldat = lv_date_i.
*      ENDIF.
*
*      lv_date_i = ls_input_csv-budat.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_i
*          date_format_in      = 'DDMY'
*          to_output_format    = 'X'
**         TO_INTERNAL_FORMAT  = 'X'
*        IMPORTING
*          date_out            = lv_date_o
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: lv_date_o.
*      ENDIF.
**      CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**        EXPORTING
**          date_external            = lv_date_o
***         ACCEPT_INITIAL_DATE      =
**        IMPORTING
**          date_internal            = gs_input-budat
**        EXCEPTIONS
**          date_external_is_invalid = 1
**          OTHERS                   = 2.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_o
*          date_format_in      = gv_date_fm_in
*          to_output_format    = abap_false
*          to_internal_format  = abap_true
*        IMPORTING
*          date_out            = lv_date_i
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: gs_input-budat.
*      ELSE.
*        gs_input-budat = lv_date_i.
*      ENDIF.
*      lv_date_i = ls_input_csv-txdate.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_i
*          date_format_in      = 'DDMY'
*          to_output_format    = 'X'
**         TO_INTERNAL_FORMAT  = 'X'
*        IMPORTING
*          date_out            = lv_date_o
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: lv_date_o.
*      ENDIF.
*
**      CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**        EXPORTING
**          date_external            = lv_date_o
***         ACCEPT_INITIAL_DATE      =
**        IMPORTING
**          date_internal            = gs_input-txdate
**        EXCEPTIONS
**          date_external_is_invalid = 1
**          OTHERS                   = 2.
*      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*        EXPORTING
*          date_in             = lv_date_o
*          date_format_in      = gv_date_fm_in
*          to_output_format    = abap_false
*          to_internal_format  = abap_true
*        IMPORTING
*          date_out            = lv_date_i
*        EXCEPTIONS
*          illegal_date        = 1
*          illegal_date_format = 2
*          no_user_date_format = 3
*          OTHERS              = 4.
*      IF sy-subrc <> 0.
*        FREE: gs_input-txdate.
*      ELSE.
*        gs_input-txdate = lv_date_i.
*      ENDIF.
      PERFORM f_convert_date_ext_to_in USING ls_input_csv-bldat
                                    CHANGING gs_input-bldat.

      PERFORM f_convert_date_ext_to_in USING ls_input_csv-budat
                                    CHANGING gs_input-budat.

      PERFORM f_convert_date_ext_to_in USING ls_input_csv-txdate
                                    CHANGING gs_input-txdate.

*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      APPEND gs_input TO gt_input.
    ENDLOOP.

  ELSE.

    lv_recnumber = 0.
    LOOP AT lt_input_csv_nomap INTO ls_input_csv_nomap.
      FREE: gs_mapped.
      IF ls_input_csv_nomap-postingk_line = '1'.
        lv_recnumber = lv_recnumber + 1.
        lv_kurst = ls_input_csv_nomap-kurst.
      ELSE.
        IF ls_input_csv_nomap-kurst IS INITIAL.
          ls_input_csv_nomap-kurst = lv_kurst.
        ENDIF.
      ENDIF.
*      MOVE-CORRESPONDING ls_input_csv_nomap TO gs_mapped.
      gs_mapped-recnumber = lv_recnumber.
      gs_mapped-postingk_line = ls_input_csv_nomap-postingk_line.
      gs_mapped-bukrs = ls_input_csv_nomap-bukrs.
      gs_mapped-blart = ls_input_csv_nomap-blart.
      gs_mapped-kurst = ls_input_csv_nomap-kurst.
*      gs_mapped-budat = ls_input_csv_nomap-budat.
*      gs_mapped-bldat = ls_input_csv_nomap-bldat.
      gs_mapped-xmwst = ls_input_csv_nomap-xmwst.
      gs_mapped-xblnr = ls_input_csv_nomap-xblnr.
      gs_mapped-bktxt = ls_input_csv_nomap-bktxt.
      gs_mapped-stgrd = ls_input_csv_nomap-stgrd.
*      gs_mapped-stodt = ls_input_csv_nomap-stodt.
      gs_mapped-bschl = ls_input_csv_nomap-bschl.
      gs_mapped-saknr = ls_input_csv_nomap-saknr.
      gs_mapped-umskz = ls_input_csv_nomap-umskz.
      gs_mapped-mwskz = ls_input_csv_nomap-mwskz.
      gs_mapped-kostl = ls_input_csv_nomap-kostl.
      gs_mapped-prctr = ls_input_csv_nomap-prctr.
      gs_mapped-aufnr = ls_input_csv_nomap-aufnr.
      gs_mapped-zlsch = ls_input_csv_nomap-zlsch.
      gs_mapped-zterm = ls_input_csv_nomap-zterm.

      gs_mapped-vbund	 = ls_input_csv_nomap-vbund.
      gs_mapped-sgtxt	 = ls_input_csv_nomap-sgtxt.
*      gs_mapped-zfbdt   = ls_input_csv_nomap-zfbdt.
      gs_mapped-empfb	 = ls_input_csv_nomap-empfb.
      gs_mapped-bupla	 = ls_input_csv_nomap-bupla.

***gs_mapped-fwste3	 = ls_input_csv_nomap-fwste3.
***gs_mapped-mwskz3	 = ls_input_csv_nomap-mwskz3.
***gs_mapped-bschl3	 = ls_input_csv_nomap-bschl3.
***gs_mapped-fwbas3	 = ls_input_csv_nomap-fwbas3.
***gs_mapped-hwbas3	 = ls_input_csv_nomap-hwbas3.
      gs_mapped-valut	 = ls_input_csv_nomap-valut.
      gs_mapped-zuonr	 = ls_input_csv_nomap-zuonr.
      gs_mapped-anbwa	 = ls_input_csv_nomap-anbwa.
      gs_mapped-xref1	 = ls_input_csv_nomap-xref1.
      gs_mapped-xref2	 = ls_input_csv_nomap-xref2.
      gs_mapped-bvtyp	 = ls_input_csv_nomap-bvtyp.
      gs_mapped-lzbkz	 = ls_input_csv_nomap-lzbkz.
      gs_mapped-txjcd	 = ls_input_csv_nomap-txjcd.
      gs_mapped-hbkid	 = ls_input_csv_nomap-hbkid.
      gs_mapped-hktid	 = ls_input_csv_nomap-hktid.
      gs_mapped-matnr  = ls_input_csv_nomap-matnr.                    "+HCOL_EXT STF-589
      PERFORM f_convert_date_ext_to_in USING ls_input_csv_nomap-bzdat "+HCOL_EXT STF-1164
                                       CHANGING gs_mapped-bzdat.      "+HCOL_EXT STF-1164

      IF p_fbb1 IS INITIAL.
        IF ls_input_csv_nomap-wrbtr CO lc_nums.
          IF ls_input_csv_nomap-wrbtr CS '.' AND ls_input_csv_nomap-wrbtr CS ','.
            TRANSLATE ls_input_csv_nomap-wrbtr USING '. '.
            CONDENSE ls_input_csv_nomap-wrbtr.
          ENDIF.
          TRANSLATE ls_input_csv_nomap-wrbtr USING ',.'.
          gs_mapped-wrbtr = ls_input_csv_nomap-wrbtr.
        ENDIF.
      ENDIF.

      IF p_fbb1 IS NOT INITIAL.
        IF ls_input_csv_nomap-dmbtr CO lc_nums.
          IF ls_input_csv_nomap-dmbtr CS '.' AND ls_input_csv_nomap-dmbtr CS ','.
            TRANSLATE ls_input_csv_nomap-dmbtr USING '. '.
            CONDENSE ls_input_csv_nomap-dmbtr.
          ENDIF.
          TRANSLATE ls_input_csv_nomap-dmbtr USING ',.'.
          gs_mapped-wrbtr = ls_input_csv_nomap-dmbtr.
        ENDIF.
      ENDIF.

*      IF ls_input_csv_nomap-dmbtr CO lc_nums.
*        IF ls_input_csv_nomap-dmbtr CS '.' AND ls_input_csv_nomap-dmbtr CS ','.
*          TRANSLATE ls_input_csv_nomap-dmbtr USING '. '.
*          CONDENSE ls_input_csv_nomap-dmbtr.
*        ENDIF.
*        TRANSLATE ls_input_csv_nomap-dmbtr USING ',.'.
*        gs_mapped-fwbas = ls_input_csv_nomap-dmbtr.
*      ENDIF.


      IF ls_input_csv_nomap-fwbas CO lc_nums.
        IF ls_input_csv_nomap-txbhw CS '.' AND ls_input_csv_nomap-fwbas CS ','.
          TRANSLATE ls_input_csv_nomap-fwbas USING '. '.
          CONDENSE ls_input_csv_nomap-fwbas.
        ENDIF.
        TRANSLATE ls_input_csv_nomap-fwbas USING ',.'.
        gs_mapped-fwbas = ls_input_csv_nomap-fwbas.
      ENDIF.

      IF ls_input_csv_nomap-txbhw CO lc_nums.
        IF ls_input_csv_nomap-txbhw CS '.' AND ls_input_csv_nomap-txbhw CS ','.
          TRANSLATE ls_input_csv_nomap-txbhw USING '. '.
          CONDENSE ls_input_csv_nomap-txbhw.
        ENDIF.
        TRANSLATE ls_input_csv_nomap-txbhw USING ',.'.
        gs_mapped-txbhw = ls_input_csv_nomap-txbhw.
      ENDIF.

*     Tax account?
      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = gs_mapped-saknr
        IMPORTING
          output = lv_saknr.

      READ TABLE lt_t030k WITH TABLE KEY konts = lv_saknr
                          TRANSPORTING NO FIELDS.
      IF sy-subrc IS INITIAL.
        IF p_hedr IS INITIAL OR sy-tabix > 1.
          IF p_fbb1 IS INITIAL.
            IF gs_mapped-fwbas IS INITIAL AND gs_mapped-mwskz IS NOT INITIAL.
              IF gs_mapped-txbhw IS INITIAL.
                gs_mapped-fwbas = ls_input_csv_nomap-wrbtr.
              ELSE.
                gs_mapped-fwbas = gs_mapped-txbhw.
              ENDIF.
            ENDIF.
          ENDIF.
          IF p_fbb1 IS NOT INITIAL.
            IF gs_mapped-txbhw IS INITIAL AND gs_mapped-mwskz IS NOT INITIAL.
              gs_mapped-txbhw = ls_input_csv_nomap-dmbtr.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.




      IF gs_mapped-fwbas IS INITIAL AND gs_mapped-txbhw IS NOT INITIAL.
        gs_mapped-fwbas = gs_mapped-txbhw.
        FREE: gs_mapped-txbhw.
      ENDIF.

*      IF ls_input_csv_nomap-mwsts CO lc_nums.
*        IF ls_input_csv_nomap-mwsts CS '.' AND ls_input_csv_nomap-mwsts CS ','.
*          TRANSLATE ls_input_csv_nomap-mwsts USING '. '.
*          CONDENSE ls_input_csv_nomap-mwsts.
*        ENDIF.
*        TRANSLATE ls_input_csv_nomap-mwsts USING ',.'.
*        gs_mapped-mwsts = ls_input_csv_nomap-mwsts.
*      ENDIF.

      IF ls_input_csv_nomap-wmwst CO lc_nums.
        IF ls_input_csv_nomap-wmwst CS '.' AND ls_input_csv_nomap-wmwst CS ','.
          TRANSLATE ls_input_csv_nomap-wmwst USING '. '.
          CONDENSE ls_input_csv_nomap-wmwst.
        ENDIF.
        TRANSLATE ls_input_csv_nomap-wmwst USING ',.'.
        gs_mapped-wmwst = ls_input_csv_nomap-wmwst.
      ENDIF.

      IF ls_input_csv_nomap-bldat IS NOT INITIAL.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*        lv_date_i = ls_input_csv_nomap-bldat.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_i
*            date_format_in      = 'DDMY'
*            to_output_format    = 'X'
*          IMPORTING
*            date_out            = lv_date_o
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: lv_date_o.
*        ENDIF.
**        CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**          EXPORTING
**            date_external            = lv_date_o
***           ACCEPT_INITIAL_DATE      =
**          IMPORTING
**            date_internal            = gs_mapped-bldat
**          EXCEPTIONS
**            date_external_is_invalid = 1
**            OTHERS                   = 2.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_o
*            date_format_in      = gv_date_fm_in
*            to_output_format    = abap_false
*            to_internal_format  = abap_true
*          IMPORTING
*            date_out            = lv_date_i
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: gs_mapped-bldat.
*        ELSE.
*          gs_mapped-bldat = lv_date_i.
*        ENDIF.
        PERFORM f_convert_date_ext_to_in USING ls_input_csv_nomap-bldat
                                         CHANGING gs_mapped-bldat.
*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      ENDIF.
      IF ls_input_csv_nomap-postingk_line = '1'.
        lv_bldat = gs_mapped-bldat.
      ENDIF.

      IF ls_input_csv_nomap-budat IS NOT INITIAL.
**Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*        lv_date_i = ls_input_csv_nomap-budat.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_i
*            date_format_in      = 'DDMY'
*            to_output_format    = 'X'
**           TO_INTERNAL_FORMAT  = 'X'
*          IMPORTING
*            date_out            = lv_date_o
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: lv_date_o.
*        ENDIF.
**        CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**          EXPORTING
**            date_external            = lv_date_o
***           ACCEPT_INITIAL_DATE      =
**          IMPORTING
**            date_internal            = gs_mapped-budat
**          EXCEPTIONS
**            date_external_is_invalid = 1
**            OTHERS                   = 2.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_o
*            date_format_in      = gv_date_fm_in
*            to_output_format    = abap_false
*            to_internal_format  = abap_true
*          IMPORTING
*            date_out            = lv_date_i
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: gs_mapped-budat.
*        ELSE.
*          gs_mapped-budat = lv_date_i.
*        ENDIF.
        PERFORM f_convert_date_ext_to_in USING ls_input_csv_nomap-budat
                                         CHANGING gs_mapped-budat.
**End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      ENDIF.

      IF ls_input_csv_nomap-stodt IS NOT INITIAL.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*        lv_date_i = ls_input_csv_nomap-stodt.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_i
*            date_format_in      = 'DDMY'
*            to_output_format    = 'X'
**           TO_INTERNAL_FORMAT  = 'X'
*          IMPORTING
*            date_out            = lv_date_o
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: lv_date_o.
*        ENDIF.
**        CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**          EXPORTING
**            date_external            = lv_date_o
***           ACCEPT_INITIAL_DATE      =
**          IMPORTING
**            date_internal            = gs_mapped-stodt
**          EXCEPTIONS
**            date_external_is_invalid = 1
**            OTHERS                   = 2.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_o
*            date_format_in      = gv_date_fm_in
*            to_output_format    = abap_false
*            to_internal_format  = abap_true
*          IMPORTING
*            date_out            = lv_date_i
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: gs_mapped-stodt.
*        ELSE.
*          gs_mapped-stodt = lv_date_i.
*        ENDIF.
        PERFORM f_convert_date_ext_to_in USING ls_input_csv_nomap-stodt
                                         CHANGING gs_mapped-stodt.
*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      ENDIF.

      IF ls_input_csv_nomap-zfbdt IS NOT INITIAL.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*        lv_date_i = ls_input_csv_nomap-zfbdt.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_i
*            date_format_in      = 'DDMY'
*            to_output_format    = 'X'
**           TO_INTERNAL_FORMAT  = 'X'
*          IMPORTING
*            date_out            = lv_date_o
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: lv_date_o.
*        ENDIF.
**        CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
**          EXPORTING
**            date_external            = lv_date_o
***           ACCEPT_INITIAL_DATE      =
**          IMPORTING
**            date_internal            = gs_mapped-zfbdt
**          EXCEPTIONS
**            date_external_is_invalid = 1
**            OTHERS                   = 2.
*        CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*          EXPORTING
*            date_in             = lv_date_o
*            date_format_in      = gv_date_fm_in
*            to_output_format    = abap_false
*            to_internal_format  = abap_true
*          IMPORTING
*            date_out            = lv_date_i
*          EXCEPTIONS
*            illegal_date        = 1
*            illegal_date_format = 2
*            no_user_date_format = 3
*            OTHERS              = 4.
*        IF sy-subrc <> 0.
*          FREE: gs_mapped-zfbdt.
*        ELSE.
*          gs_mapped-zfbdt = lv_date_i.
*        ENDIF.
        PERFORM f_convert_date_ext_to_in USING ls_input_csv_nomap-zfbdt
                                         CHANGING gs_mapped-zfbdt.
*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      ENDIF.



*    lv_date_i = ls_input_csv-txdate.
*    CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
*      EXPORTING
*        date_in             = lv_date_i
*        date_format_in      = 'DDMY'
*        to_output_format    = 'X'
**       TO_INTERNAL_FORMAT  = 'X'
*      IMPORTING
*        date_out            = lv_date_o
*      EXCEPTIONS
*        illegal_date        = 1
*        illegal_date_format = 2
*        no_user_date_format = 3
*        OTHERS              = 4.
*    IF sy-subrc <> 0.
*      FREE: lv_date_o.
*    ENDIF.
*    CALL FUNCTION 'CONVERT_DATE_TO_INTERNAL'
*      EXPORTING
*        date_external            = lv_date_o
**       ACCEPT_INITIAL_DATE      =
*      IMPORTING
*        date_internal            = gs_input-txdate
*      EXCEPTIONS
*        date_external_is_invalid = 1
*        OTHERS                   = 2.
*    IF sy-subrc <> 0.
*      FREE: gs_input-txdate.
*    ENDIF.
*gs_mapped-txdate = lv_bldat.
      IF strlen( gs_mapped-bschl ) = 1.
        gs_mapped-bschl = '0' && gs_mapped-bschl.
      ENDIF.

      IF gs_mapped-fwbas IS INITIAL AND gs_mapped-wrbtr IS INITIAL.
        FREE: gs_mapped-mwskz.
      ENDIF.


      CALL FUNCTION 'CONVERSION_EXIT_ALPHA_INPUT'
        EXPORTING
          input  = gs_mapped-saknr
        IMPORTING
          output = gs_mapped-saknr.
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*      Check and update the company code
        PERFORM f_check_n_update_bukrs CHANGING gs_mapped-bukrs.
*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
      APPEND gs_mapped TO gt_mapped.
    ENDLOOP.

  ENDIF.


ENDFORM.


FORM f_map USING p_maptabl TYPE xfeld.

  TYPES:
    BEGIN OF ltyp_cosc_prc.
      INCLUDE STRUCTURE zfi_map_cosc_prc.
  TYPES:
      prctr TYPE prctr,
    END OF ltyp_cosc_prc.

  TYPES:
    BEGIN OF ltyp_numb,
      bukrs         TYPE bukrs,
      budat         TYPE budat,
      gjahr         TYPE gjahr,
      protnum	      TYPE zfi_source_protnum,
      blart_o       TYPE blart,
      blart_p       TYPE char10,
      snumber       TYPE zfi_source_number,
      num_c         TYPE char10,
      num_i         TYPE numc10,
      postingk_line	TYPE zfi_source_postingk_l,
    END OF ltyp_numb,
    BEGIN OF ltyp_numb_no_map,
      bukrs         TYPE bukrs,
      budat         TYPE budat,
      gjahr         TYPE gjahr,
      bktxt	        TYPE bktxt,
      blart_o       TYPE blart,
      blart_p       TYPE char10,
      num_c         TYPE char10,
      num_i         TYPE numc10,
      postingk_line	TYPE zfi_source_postingk_l,
    END OF ltyp_numb_no_map,
    BEGIN OF ltyp_numb_test,
      bukrs   TYPE bukrs,
      budat   TYPE budat,
      gjahr   TYPE gjahr,
      blart_o TYPE blart,
      blart_p TYPE char10,
      num_i   TYPE numc10,
    END OF ltyp_numb_test,
    BEGIN OF ltyp_numb_db_doc,
      bukrs TYPE bukrs,
      gjahr TYPE gjahr,
      blart TYPE blart,
      belnr TYPE belnr_d,
    END OF ltyp_numb_db_doc,
    BEGIN OF ltyp_numb_db,
      bukrs TYPE bukrs,
      budat TYPE budat,
      gjahr TYPE gjahr,
      blart TYPE blart,
      bktxt TYPE bktxt,
      num_c TYPE char10,
      num_i TYPE numc10,
    END OF ltyp_numb_db.


  FIELD-SYMBOLS:
   <lfs_numb>          TYPE ltyp_numb.

  DATA:
    lt_postingk        TYPE STANDARD TABLE OF zfi_map_postingk WITH NON-UNIQUE KEY postingk_line postingk,
    ls_postingk        TYPE zfi_map_postingk,
    lt_dty_vatb        TYPE STANDARD TABLE OF zfi_map_dty_vatb WITH NON-UNIQUE KEY snumber,
    ls_dty_vatb        TYPE zfi_map_dty_vatb,
    lt_customer        TYPE STANDARD TABLE OF zfi_map_customer WITH NON-UNIQUE KEY customer,
    ls_customer        TYPE zfi_map_customer,
    lt_glaccoun        TYPE STANDARD TABLE OF zfi_map_glaccoun WITH NON-UNIQUE KEY account,
    ls_glaccoun        TYPE zfi_map_glaccoun,
    lt_taxcode         TYPE STANDARD TABLE OF zfi_map_taxcode WITH NON-UNIQUE KEY txcode,
    ls_taxcode         TYPE zfi_map_taxcode,
    lt_cosc_prc        TYPE STANDARD TABLE OF ltyp_cosc_prc WITH NON-UNIQUE KEY cost_center,
    ls_cosc_prc        TYPE ltyp_cosc_prc,
    lt_numb            TYPE STANDARD TABLE OF ltyp_numb,
    lt_numb_blart      TYPE STANDARD TABLE OF ltyp_numb,
    ls_numb            TYPE ltyp_numb,
    lt_numb_min        TYPE STANDARD TABLE OF ltyp_numb,
    ls_numb_min        TYPE ltyp_numb,
    lt_numb_no_map     TYPE STANDARD TABLE OF ltyp_numb_no_map,
    ls_numb_no_map     TYPE ltyp_numb_no_map,
    lt_numb_no_map_min TYPE STANDARD TABLE OF ltyp_numb_no_map,
    ls_numb_no_map_min TYPE ltyp_numb_no_map,
    lt_numb_test       TYPE STANDARD TABLE OF ltyp_numb_test,
    ls_numb_test       TYPE ltyp_numb_test,
    lt_numb_db_doc     TYPE STANDARD TABLE OF ltyp_numb_db_doc,
    ls_numb_db_doc     TYPE ltyp_numb_db_doc,
    lt_numb_db         TYPE STANDARD TABLE OF ltyp_numb_db,
    ls_numb_db         TYPE ltyp_numb_db,
    lv_last_num_i      TYPE numc10,
    lv_last_num_dif    TYPE i,
    lv_last_blart_p    TYPE char10,
    lv_postingk_line   TYPE zfi_source_postingk_line,
    lv_recnumber       TYPE salv_csqt_record_number,
    lv_tabix           TYPE sytabix,
    lv_count           TYPE i,
    lv_count_c         TYPE char10,
    lv_tabix_c         TYPE char10,
    lv_percent         TYPE /dvd/eqs_percentage,
    lv_percent_ant     TYPE /dvd/eqs_percentage,
    lv_prog_bar_text   TYPE c LENGTH 40,
    lv_fwbas           TYPE fwbas,
    lv_blart           TYPE blart,
    lv_numc            TYPE char10,
    lv_num_i           TYPE i,
    lv_num_db_i        TYPE i,
    lv_len             TYPE i,
    lv_pos             TYPE i,
    lv_ok              TYPE xfeld.

  DATA: lv_idmc_indic  TYPE xfeld.                 "+HCOL_EXT STF-794


  DATA:
    lt_mapped     TYPE STANDARD TABLE OF zfi_map_mapped,
    ls_doc_header TYPE bapiache09,
    lt_doc_item   TYPE STANDARD TABLE OF bapiacgl09,
    lt_cust_line  TYPE STANDARD TABLE OF bapiacar09,
    lt_supp_line  TYPE STANDARD TABLE OF bapiacap09,
    lt_tax_line   TYPE TABLE OF bapiactx09,
    lt_doc_values TYPE STANDARD TABLE OF bapiaccr09,
    lt_return     TYPE STANDARD TABLE OF bapiret2,
    ls_return     TYPE bapiret2,
    lv_obj_type   TYPE watyp,
    lv_obj_key    TYPE awkey,
    lv_obj_sys    TYPE awsys,
    lv_kurst      TYPE kurst_curr,
    lv_docnum     TYPE belnr.



  FREE: gt_errors, lv_percent_ant.

  IF p_maptabl IS NOT INITIAL.
    SELECT * FROM zfi_map_postingk INTO TABLE lt_postingk.  "#EC CI_NOWHERE
    SELECT * FROM zfi_map_dty_vatb INTO TABLE lt_dty_vatb.  "#EC CI_NOWHERE
    SELECT * FROM zfi_map_customer INTO TABLE lt_customer.  "#EC CI_NOWHERE
    SELECT * FROM zfi_map_glaccoun INTO TABLE lt_glaccoun.  "#EC CI_NOWHERE
    SELECT * FROM zfi_map_taxcode  INTO TABLE lt_taxcode.   "#EC CI_NOWHERE
    SELECT a~cost_center a~kostl b~prctr
      INTO CORRESPONDING FIELDS OF TABLE lt_cosc_prc
      FROM zfi_map_cosc_prc AS a
      JOIN csks AS b
        ON b~kostl = a~kostl
     WHERE b~kokrs = 'CDGC'.

*    SORT gt_input BY bldat budat recnr.

    gt_unique = CORRESPONDING #( gt_input ).

    SORT gt_unique BY bldat budat snumdoc recnr .
    DELETE ADJACENT DUPLICATES FROM gt_unique COMPARING bldat budat snumdoc recnr.

  ELSE.

*    SORT gt_mapped BY recnumber.

    gt_unique = CORRESPONDING #( gt_mapped ).

    DELETE ADJACENT DUPLICATES FROM gt_unique COMPARING recnumber.

  ENDIF.


  DESCRIBE TABLE gt_unique LINES lv_count.
  WRITE lv_count TO lv_count_c LEFT-JUSTIFIED.


  IF p_maptabl IS NOT INITIAL.

*   Verify sequencial numbering and date
    FREE: gv_error_num, gv_error_txt.
    IF p_maptabl IS NOT INITIAL.
      FREE: lt_numb, lt_numb_min .
      lt_numb = CORRESPONDING #( gt_input ) .
      DELETE lt_numb WHERE protnum IS INITIAL.
      LOOP AT lt_numb INTO ls_numb.
        lv_tabix = sy-tabix.
        ls_numb-bukrs = p_bukrs.
        ls_numb-gjahr = ls_numb-budat(4).
        ls_numb-blart_o = ls_numb-protnum(2).
        lv_len = strlen( ls_numb-protnum ).
        lv_pos = 2.
        WHILE lv_pos < lv_len.
          lv_pos = lv_pos + 1.
          IF ls_numb-protnum+lv_pos(1) CO '01234567890'.
            CONCATENATE ls_numb-num_c ls_numb-protnum+lv_pos(1) INTO ls_numb-num_c.
          ENDIF.
        ENDWHILE.
        IF ls_numb-num_c IS NOT INITIAL AND ls_numb-num_c CO '01234567890 '.
          WRITE ls_numb-num_c TO ls_numb-num_i LEFT-JUSTIFIED.
        ENDIF.
        UNPACK ls_numb-num_i TO ls_numb-num_i.
        MODIFY lt_numb FROM ls_numb INDEX lv_tabix.
      ENDLOOP.
*     Update Doc Types based on VAT
      lt_numb_blart = lt_numb.
      LOOP AT lt_numb INTO ls_numb WHERE snumber <> '00'.
        LOOP AT lt_numb_blart ASSIGNING <lfs_numb>
                                  WHERE blart_o = ls_numb-blart_o
                                    AND num_c   = ls_numb-num_c
                                    AND snumber = '00'.
          <lfs_numb>-snumber = ls_numb-snumber.
        ENDLOOP.
      ENDLOOP.
      LOOP AT lt_numb_blart ASSIGNING <lfs_numb>.
        lv_tabix = sy-tabix.
        READ TABLE lt_dty_vatb INTO ls_dty_vatb WITH TABLE KEY snumber = <lfs_numb>-snumber.
        IF sy-subrc IS INITIAL.
          <lfs_numb>-blart_p = <lfs_numb>-blart_o.
          <lfs_numb>-blart_o = ls_dty_vatb-blart.
        ENDIF.
      ENDLOOP.
      lt_numb = lt_numb_blart.
*     Keep only the lowest entries
      lt_numb_min = lt_numb.
      SORT lt_numb_min BY bukrs gjahr blart_o num_i.
      DELETE ADJACENT DUPLICATES FROM lt_numb_min COMPARING bukrs gjahr blart_o.
      lt_numb_test = CORRESPONDING #( lt_numb_min ).
    ELSE.
      FREE: lt_numb_no_map.
      lt_numb_no_map = CORRESPONDING #( gt_mapped ).
      DELETE lt_numb_no_map WHERE bktxt IS INITIAL.
      LOOP AT lt_numb_no_map INTO ls_numb_no_map.
        lv_tabix = sy-tabix.
        ls_numb_no_map-bukrs = ls_numb_no_map-bukrs.
        ls_numb_no_map-gjahr = ls_numb_no_map-budat(4).
        ls_numb_no_map-blart_o = ls_numb_no_map-bktxt(2).
        lv_len = strlen( ls_numb_no_map-bktxt ).
        lv_pos = 2.
        WHILE lv_pos < lv_len.
          lv_pos = lv_pos + 1.
          IF ls_numb_no_map-bktxt+lv_pos(1) CO '01234567890'.
            CONCATENATE ls_numb_no_map-num_c ls_numb_no_map-bktxt+lv_pos(1) INTO ls_numb_no_map-num_c.
          ENDIF.
        ENDWHILE.
        IF ls_numb_no_map-num_c IS NOT INITIAL AND ls_numb_no_map-num_c CO '01234567890 '.
          WRITE ls_numb_no_map-num_c TO ls_numb_no_map-num_i LEFT-JUSTIFIED.
        ENDIF.
        UNPACK ls_numb_no_map-num_i TO ls_numb_no_map-num_i.
        MODIFY lt_numb_no_map FROM ls_numb_no_map INDEX lv_tabix.
      ENDLOOP.
*     Keep only the lowest entries
      lt_numb_no_map_min =  lt_numb_no_map.
      SORT lt_numb_no_map_min BY blart_o num_i.
      DELETE ADJACENT DUPLICATES FROM lt_numb_no_map_min COMPARING blart_o.
      lt_numb_test = CORRESPONDING #( lt_numb_no_map_min ).
    ENDIF.

    LOOP AT lt_numb_test INTO ls_numb_test.
      lv_tabix = sy-tabix.
      READ TABLE lt_dty_vatb WITH KEY blart = ls_numb_test-blart_o TRANSPORTING NO FIELDS.
      IF sy-subrc IS NOT INITIAL.
        DELETE lt_numb INDEX lv_tabix.
      ENDIF.
    ENDLOOP.

    IF lt_numb_test IS NOT INITIAL.
      FREE: lt_numb_db_doc.
      SELECT MAX( belnr ) AS belnr, a~bukrs, a~gjahr, a~blart
         FROM bkpf AS a
         JOIN @lt_numb_test AS b ##ITAB_KEY_IN_SELECT
           ON b~bukrs = a~bukrs
          AND b~gjahr = a~gjahr
          AND b~blart_o = a~blart
*      where a~bktxt like @lv_blart_p
          GROUP BY a~bukrs, a~gjahr, a~blart
        INTO CORRESPONDING FIELDS OF TABLE @lt_numb_db_doc.
      IF lt_numb_db_doc IS NOT INITIAL.
        SELECT bukrs gjahr blart bktxt budat
          INTO CORRESPONDING FIELDS OF TABLE lt_numb_db
          FROM bkpf
           FOR ALL ENTRIES IN lt_numb_db_doc
         WHERE bukrs = lt_numb_db_doc-bukrs
           AND gjahr = lt_numb_db_doc-gjahr
           AND belnr = lt_numb_db_doc-belnr.
      ENDIF.
    ENDIF.

    LOOP AT lt_numb_db INTO ls_numb_db.
      lv_tabix = sy-tabix.
      lv_len = strlen( ls_numb_db-bktxt ).
      lv_pos = 2.
      WHILE lv_pos < lv_len.
        lv_pos = lv_pos + 1.
        IF ls_numb_db-bktxt+lv_pos(1) CO '01234567890'.
          CONCATENATE ls_numb_db-num_c ls_numb_db-bktxt+lv_pos(1) INTO ls_numb_db-num_c.
        ENDIF.
      ENDWHILE.
      IF ls_numb_db-num_c IS NOT INITIAL AND ls_numb_db-num_c CO '01234567890 '.
        WRITE ls_numb_db-num_c TO ls_numb_db-num_i LEFT-JUSTIFIED.
      ENDIF.
      MODIFY lt_numb_db FROM ls_numb_db INDEX lv_tabix.
    ENDLOOP.

    LOOP AT lt_numb_test INTO ls_numb_test.
      READ TABLE lt_numb_db INTO ls_numb_db WITH KEY bukrs = ls_numb_test-bukrs
                                                     gjahr = ls_numb_test-gjahr
                                                     blart = ls_numb_test-blart_o.
      IF sy-subrc IS NOT INITIAL.
        IF ls_numb_test-num_i <> 1.
          WRITE '1' TO gv_error_txt.
          CONCATENATE ls_numb_test-blart_p '/' gv_error_txt INTO gv_error_txt.
          CONCATENATE ls_numb_test-bukrs ls_numb_test-gjahr ls_numb_test-blart_o
                      'next doc. should be'(t11) gv_error_txt
                      INTO gv_error_txt SEPARATED BY space.
          gv_error_num = abap_true.
          EXIT.
        ENDIF.
      ELSE.
        ls_numb_db-num_i = ls_numb_db-num_i + 1.
        lv_num_i = ls_numb_test-num_i.
        lv_num_db_i = ls_numb_db-num_i.
        IF lv_num_i <> lv_num_db_i.
          WRITE lv_num_db_i TO gv_error_txt LEFT-JUSTIFIED.
          SHIFT gv_error_txt LEFT DELETING LEADING '0'.
          CONCATENATE ls_numb_test-blart_p '/' gv_error_txt INTO gv_error_txt.
          CONCATENATE ls_numb_test-bukrs ls_numb_test-gjahr ls_numb_test-blart_o
                      'next doc. should be'(t11) gv_error_txt
                      INTO gv_error_txt SEPARATED BY space.
          gv_error_num = abap_true.
          EXIT.
        ENDIF.
        IF ls_numb_test-budat < ls_numb_db-budat.
          CALL FUNCTION 'CONVERT_DATE_TO_EXTERNAL'
            EXPORTING
              date_internal            = ls_numb_db-budat
            IMPORTING
              date_external            = gv_error_txt
            EXCEPTIONS
              date_internal_is_invalid = 1
              OTHERS                   = 2.
          IF sy-subrc <> 0.
            FREE: gv_error_txt.
          ENDIF.
          SHIFT gv_error_txt LEFT DELETING LEADING space.
          CONCATENATE ls_numb_test-bukrs ls_numb_test-gjahr ls_numb_test-blart_o
                      'dt should be'(t23) gv_error_txt 'or recent'(t24)
                      INTO gv_error_txt SEPARATED BY space.
          gv_error_num = abap_true.
          EXIT.
        ENDIF.
      ENDIF.
    ENDLOOP.


    IF gv_error_num IS INITIAL AND lt_numb_test IS NOT INITIAL.
      FREE: lv_last_blart_p.
*     Verify sequencial inside file
      IF p_maptabl IS NOT INITIAL.
        LOOP AT lt_numb_test INTO ls_numb_test.
          lv_last_num_i = ls_numb_test-num_i.
          LOOP AT lt_numb INTO ls_numb WHERE bukrs   = ls_numb_test-bukrs
                                         AND gjahr   = ls_numb_test-gjahr
                                         AND blart_o = ls_numb_test-blart_o
                                         AND postingk_line  = '1'.
            IF sy-tabix = 1.
*             Skip first
              lv_last_blart_p = ls_numb-blart_p.
              CONTINUE.
            ENDIF.
            lv_last_num_dif = ls_numb-num_i - lv_last_num_i.
            IF ls_numb-blart_p = lv_last_blart_p.
              IF lv_last_num_dif = 1.
                lv_last_num_i = ls_numb-num_i.
              ELSE.
                CONCATENATE ls_numb_test-bukrs ls_numb_test-gjahr ls_numb_test-blart_o
                        'invalid sequence'(t12) ls_numb-protnum
                        INTO gv_error_txt SEPARATED BY space.
                gv_error_num = abap_true.
                EXIT.
              ENDIF.
            ENDIF.
            lv_last_blart_p = ls_numb-blart_p.
          ENDLOOP.
          IF gv_error_num IS NOT INITIAL.
            EXIT.
          ENDIF.
        ENDLOOP.
      ELSE.
        LOOP AT lt_numb_test INTO ls_numb_test.
          lv_last_num_i = ls_numb_test-num_i.
          LOOP AT lt_numb_no_map INTO ls_numb_no_map WHERE bukrs   = ls_numb_test-bukrs
                                                       AND gjahr   = ls_numb_test-gjahr
                                                       AND blart_o = ls_numb_test-blart_o
                                                       AND postingk_line  = '1'.
            IF sy-tabix = 1.
*             Skip first
              lv_last_blart_p = ls_numb-blart_p.
              CONTINUE.
            ENDIF.
            lv_last_num_dif = ls_numb_no_map-num_i - lv_last_num_i.
            IF ls_numb-blart_p = lv_last_blart_p.
              IF lv_last_num_dif = 1.
                lv_last_num_i = ls_numb_no_map-num_i.
              ELSE.
                CONCATENATE ls_numb_test-bukrs ls_numb_test-gjahr ls_numb_test-blart_o
                        'invalid sequence'(t12) ls_numb_no_map-bktxt
                        INTO gv_error_txt SEPARATED BY space.
                gv_error_num = abap_true.
                EXIT.
              ENDIF.
            ENDIF.
            lv_last_blart_p = ls_numb-blart_p.
          ENDLOOP.
          IF gv_error_num IS NOT INITIAL.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.


    IF gv_error_num = abap_true.
      EXIT.
    ENDIF.

  ENDIF.


  IF p_maptabl IS NOT INITIAL.
*Begin of insertion - HCOL_EXT - STF-794
    "Fetch list of customers for whom multiple customer lines are allowed
    PERFORM f_fetch_idmc_except_list.
*End of insertion - HCOL_EXT - STF-794
    LOOP AT gt_unique INTO gs_unique.

      lv_recnumber = sy-tabix.
      FREE: lv_fwbas.

      IF sy-batch IS INITIAL.
        IF lv_count >= 200.
          lv_percent = lv_recnumber / lv_count * 100.
          IF lv_percent - lv_percent_ant > 10.
            lv_percent_ant = lv_percent.
            WRITE sy-tabix TO lv_tabix_c LEFT-JUSTIFIED.
            lv_prog_bar_text = 'Processing...' && lv_tabix_c && '/' && lv_count_c.
            CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
              EXPORTING
                percentage = lv_percent
                text       = lv_prog_bar_text.
          ENDIF.
        ENDIF.
      ENDIF.


      lv_ok = abap_true.

      LOOP AT gt_input INTO gs_input WHERE bldat   = gs_unique-bldat
                                       AND budat   = gs_unique-budat
                                       AND recnr   = gs_unique-recnr
                                       AND snumdoc = gs_unique-snumdoc.
        lv_tabix = sy-tabix.

*       Set IDMC Indicator = X if multiple customer lines are allowed
        PERFORM f_set_idmc_indicator USING gs_input-saknr                 "+HCOL_EXT STF-794
                                  CHANGING lv_idmc_indic.                 "+HCOL_EXT STF-794

        IF gs_input-postingk_line = '0001'
          OR lv_idmc_indic = abap_true.                                   "+HCOL_EXT STF-794
          LOOP AT gt_input INTO gs_input2 WHERE bldat = gs_unique-bldat
                                            AND budat = gs_unique-budat
                                            AND recnr   = gs_unique-recnr
                                            AND snumdoc = gs_unique-snumdoc.

            IF gs_input2-snumber IS NOT INITIAL.
              EXIT.
            ENDIF.
          ENDLOOP.
        ENDIF.

        IF p_maptabl IS NOT INITIAL.
*         POSTINGK
          IF gs_input-postingk_line = '0001'
            OR lv_idmc_indic = abap_true.                                   "+HCOL_EXT STF-794
            lv_postingk_line = '1'.
          ELSE.
            lv_postingk_line = 'O'.
          ENDIF.
          READ TABLE lt_postingk INTO ls_postingk
                       WITH TABLE KEY postingk_line = lv_postingk_line
                                           postingk = gs_input-postingk.
          IF sy-subrc IS NOT INITIAL.
            FREE: lv_ok, gs_errors.
            gs_errors-recnumber = lv_recnumber.
            gs_errors-error_type = '1-MAPPING'.
            MOVE:
              gs_input-bldat TO gs_errors-bldat,
              gs_input-budat TO gs_errors-budat,
              gs_input-recnr TO gs_errors-recnr,
              gs_input-postingk_line TO gs_errors-postingk_line.
            CONCATENATE 'Posting Key' lv_postingk_line gs_input-postingk
                        'missing in ZFI_MAP_POSTINGK'
                        INTO gs_errors-msg_text SEPARATED BY space.
            APPEND gs_errors TO gt_errors.
          ENDIF.

*         DTY_VATB
          READ TABLE lt_dty_vatb INTO ls_dty_vatb
                                 WITH TABLE KEY snumber = gs_input2-snumber.
          IF sy-subrc IS NOT INITIAL.
            FREE: lv_ok, gs_errors.
            gs_errors-recnumber = lv_recnumber.
            gs_errors-error_type = '1-MAPPING'.
            MOVE:
              gs_input-bldat TO gs_errors-bldat,
              gs_input-budat TO gs_errors-budat,
              gs_input-recnr TO gs_errors-recnr,
              gs_input-postingk_line TO gs_errors-postingk_line.
            CONCATENATE 'SNumber' gs_input2-snumber
                        'missing in ZFI_MAP_DTYP_VATBOOK'
                        INTO gs_errors-msg_text SEPARATED BY space.
            APPEND gs_errors TO gt_errors.
          ENDIF.

*         CUSTOMER
          IF gs_input-postingk_line = '0001'
                   OR lv_idmc_indic = abap_true.                                   "+HCOL_EXT STF-794
            IF gs_input-saknr IS NOT INITIAL.
              READ TABLE lt_customer INTO ls_customer
                           WITH TABLE KEY customer = gs_input-saknr.
              IF sy-subrc IS NOT INITIAL.
                FREE: lv_ok, gs_errors.
                gs_errors-recnumber = lv_recnumber.
                gs_errors-error_type = '1-MAPPING'.
                MOVE:
                  gs_input-bldat TO gs_errors-bldat,
                  gs_input-budat TO gs_errors-budat,
                  gs_input-recnr TO gs_errors-recnr,
                  gs_input-postingk_line TO gs_errors-postingk_line.
                CONCATENATE 'Customer' gs_input-saknr
                            'missing in ZFI_MAP_CUSTOMER'
                            INTO gs_errors-msg_text SEPARATED BY space.
                APPEND gs_errors TO gt_errors.
              ENDIF.
            ENDIF.
          ELSE.
*           GLACCOUNT
            IF gs_input-saknr IS NOT INITIAL.
              READ TABLE lt_glaccoun INTO ls_glaccoun
                           WITH TABLE KEY account = gs_input-saknr .
              IF sy-subrc IS NOT INITIAL.
                FREE: lv_ok, gs_errors.
                gs_errors-recnumber = lv_recnumber.
                gs_errors-error_type = '1-MAPPING'.
                MOVE:
                  gs_input-bldat TO gs_errors-bldat,
                  gs_input-budat TO gs_errors-budat,
                  gs_input-recnr TO gs_errors-recnr,
                  gs_input-postingk_line TO gs_errors-postingk_line.
                CONCATENATE 'GL Account' gs_input-saknr
                            'missing in ZFI_MAP_GLACCOUNT'
                            INTO gs_errors-msg_text SEPARATED BY space.
                APPEND gs_errors TO gt_errors.
              ENDIF.
            ENDIF.
          ENDIF.

*         TAXCODE
          IF gs_input-txcode IS NOT INITIAL.
            READ TABLE lt_taxcode INTO ls_taxcode
                         WITH TABLE KEY txcode = gs_input-txcode.
            IF sy-subrc IS NOT INITIAL.
              FREE: lv_ok, gs_errors.
              gs_errors-recnumber = lv_recnumber.
              gs_errors-error_type = '1-MAPPING'.
              MOVE:
                gs_input-bldat TO gs_errors-bldat,
                gs_input-budat TO gs_errors-budat,
                gs_input-recnr TO gs_errors-recnr,
                gs_input-postingk_line TO gs_errors-postingk_line.
              CONCATENATE 'Tax Code' gs_input-txcode
                          'missing in ZFI_MAP_TAXCODE'
                          INTO gs_errors-msg_text SEPARATED BY space.
              APPEND gs_errors TO gt_errors.
            ENDIF.
          ENDIF.

*          COSC_PRC
          IF gs_input-cost_center IS NOT INITIAL.
            READ TABLE lt_cosc_prc INTO ls_cosc_prc
                         WITH TABLE KEY cost_center = gs_input-cost_center.
            IF sy-subrc IS NOT INITIAL.
              FREE: lv_ok, gs_errors.
              gs_errors-recnumber = lv_recnumber.
              gs_errors-error_type = '1-MAPPING'.
              MOVE:
                gs_input-bldat TO gs_errors-bldat,
                gs_input-budat TO gs_errors-budat,
                gs_input-recnr TO gs_errors-recnr,
                gs_input-postingk_line TO gs_errors-postingk_line.
              CONCATENATE 'Cost Center' gs_input-cost_center
                          'missing in ZFI_MAP_COSTC_PRFITC'
                          INTO gs_errors-msg_text SEPARATED BY space.
              APPEND gs_errors TO gt_errors.
            ENDIF.
          ENDIF.

        ENDIF.

        gs_input-recnumber = lv_recnumber.
        MODIFY gt_input FROM gs_input INDEX lv_tabix.

*       Create Mapped entry
        IF gs_input-postingk_line = '0001'.
*         Header Line
          FREE: gs_mapped.
          gs_mapped-recnumber = lv_recnumber.
          gs_mapped-postingk_line = '1'.
          gs_mapped-bukrs = p_bukrs.
          IF p_maptabl IS INITIAL.
            gs_mapped-blart = gs_input2-snumber.
          ELSE.
            gs_mapped-blart = ls_dty_vatb-blart.
          ENDIF.
          gs_mapped-budat = gs_input-budat.
          gs_mapped-bldat = gs_input-bldat.
          IF gs_input-kurst IS INITIAL.
            gs_mapped-kurst = 'EUR'.
          ELSE.
            gs_mapped-kurst = gs_input-kurst.
          ENDIF.
          lv_kurst = gs_mapped-kurst.
*         gs_mapped-XMWST
*         gs_mapped-STGRD
*         gs_mapped-STODT
          gs_mapped-xblnr = gs_input-protnum.
          gs_mapped-bktxt = gs_input-protnum.
*         gs_mapped-UMSKZ
          APPEND gs_mapped TO gt_mapped.

*         First line
          FREE: gs_mapped.
          gs_mapped-recnumber = lv_recnumber.
          gs_mapped-postingk_line = '2'.
          IF p_maptabl IS INITIAL.
            gs_mapped-bschl = gs_input-postingk.
            gs_mapped-saknr = gs_input-saknr.
          ELSE.
            gs_mapped-bschl = ls_postingk-bschl.
            gs_mapped-saknr = ls_customer-kunnr.
          ENDIF.
          gs_mapped-wrbtr = gs_input-totamount.
          IF gs_mapped-wrbtr < 0.
            gs_mapped-wrbtr = gs_mapped-wrbtr * -1.
          ENDIF.
          lv_fwbas = gs_mapped-wrbtr.
          gs_mapped-kurst = lv_kurst.
          APPEND gs_mapped TO gt_mapped.
*Begin of insertion - HCOL_EXT - STF-794 - 17.03.2026
        ELSEIF lv_idmc_indic = abap_true.

*         Other Customer line
          FREE: gs_mapped.
          gs_mapped-recnumber = lv_recnumber.
          gs_mapped-postingk_line = '2'.
          IF p_maptabl IS INITIAL.
            gs_mapped-bschl = gs_input-postingk.
            gs_mapped-saknr = gs_input-saknr.
          ELSE.
            gs_mapped-bschl = ls_postingk-bschl.
            gs_mapped-saknr = ls_customer-kunnr.
          ENDIF.
          gs_mapped-wrbtr = gs_input-totamount.
*          IF gs_mapped-wrbtr < 0.
*            gs_mapped-wrbtr = gs_mapped-wrbtr * -1.
*          ENDIF.
          lv_fwbas = gs_mapped-wrbtr.
          gs_mapped-kurst = lv_kurst.
          APPEND gs_mapped TO gt_mapped.
*End of insertion - HCOL_EXT - STF-794 - 17.03.2026

        ELSE.
*         Other lines
          FREE: gs_mapped.
          gs_mapped-recnumber = lv_recnumber.
          gs_mapped-postingk_line = '2'.
          IF p_maptabl IS INITIAL.
            gs_mapped-bschl = gs_input-postingk.
            gs_mapped-saknr = gs_input-saknr.
          ELSE.
            IF gs_input-postingk IS NOT INITIAL.
              gs_mapped-bschl = ls_postingk-bschl.
            ENDIF.
            IF gs_input-postingk IS NOT INITIAL.
              gs_mapped-saknr = ls_glaccoun-saknr.
            ENDIF.
          ENDIF.
          IF gs_input-txcode IS INITIAL.
            gs_mapped-wrbtr = gs_input-amount.
          ELSE.
            gs_mapped-wrbtr = gs_input-totamount.
          ENDIF.
          IF gs_input-amount = 0 AND gs_input-tax_amount <> 0.
            gs_mapped-wmwst = gs_input-tax_amount.
            FREE: gs_mapped-wrbtr.
          ELSE.
            gs_mapped-wrbtr = gs_input-amount.
          ENDIF.
          IF gs_mapped-wrbtr < 0.
            gs_mapped-wrbtr = gs_mapped-wrbtr * -1.
          ENDIF.
          IF gs_mapped-wmwst < 0.
            gs_mapped-wmwst = gs_mapped-wmwst * -1.
          ENDIF.
          IF gs_mapped-wmwst <> 0.
            gs_mapped-wrbtr = gs_mapped-wrbtr + gs_mapped-wmwst.
          ENDIF.

          IF p_maptabl IS INITIAL.
            gs_mapped-mwskz = gs_input-txcode.
            gs_mapped-kostl = gs_input-cost_center.
            gs_mapped-prctr = gs_input-cost_center.
          ELSE.
            IF gs_input-txcode IS NOT INITIAL.
              gs_mapped-mwskz = ls_taxcode-mwskz.
            ENDIF.
*            IF gs_input-cost_center IS NOT INITIAL.
            CASE ls_glaccoun-category.
              WHEN 'BS' OR 'N'.
*               Nothing
              WHEN '1'.
                gs_mapped-kostl = ls_cosc_prc-kostl.
*                gs_mapped-prctr = ls_cosc_prc-prctr.
              WHEN '11'.
*                gs_mapped-kostl = ls_cosc_prc-kostl.
                gs_mapped-prctr = ls_cosc_prc-prctr.
            ENDCASE.
*            ENDIF.
          ENDIF.


          IF gs_input-txcode IS NOT INITIAL.
            gs_mapped-fwbas = lv_fwbas.
            IF  gs_input-dmbtr IS NOT INITIAL.
              gs_mapped-fwbas = gs_input-dmbtr.
            ENDIF.
          ENDIF.
          gs_mapped-kurst = lv_kurst.

          IF gs_mapped-wrbtr IS NOT INITIAL AND gs_input-tax_amount IS INITIAL.
*            FREE: gs_mapped-mwskz.
            FREE: gs_mapped-fwbas.
          ENDIF.

          IF gs_mapped-mwskz IS INITIAL.
            FREE: gs_mapped-fwbas.
          ENDIF.

          APPEND gs_mapped TO gt_mapped.

        ENDIF.

*        SORT gt_mapped BY recnumber postingk_line.

      ENDLOOP.

*     Update Unique table with individual Record Number
      gs_unique-recnumber = lv_recnumber.
      gs_unique-ok = lv_ok.
      MODIFY gt_unique FROM gs_unique INDEX lv_recnumber.

    ENDLOOP.

    DELETE gt_unique WHERE ok IS INITIAL.
    SORT gt_unique BY recnumber.

  ENDIF.

*Begin of insertion - HCOL_EXT - STF-793 - DS1K908911
* Fetch G/LAccount data in mass ("Post automatically" flag)
  PERFORM f_fill_gt_glaccounts.
*End of insertion - HCOL_EXT - STF-793 - DS1K908911
*Begin of insertion - HCOL_EXT - STF-851 - DS1K909096
* Fetch Payment Term by Vendor/company code
  PERFORM f_fill_gt_lfb1.
* Fetch Terms of Payment(Date Type) by Payment Term
  PERFORM f_fill_gt_t052.
*End of insertion - HCOL_EXT - STF-851 - DS1K909096

  LOOP AT gt_unique INTO gs_unique.

    DATA:
      lv_err_exist TYPE xfeld.

    FREE: lt_mapped.
*Begin of insertion - HCOL_EXT - STF-588 - DS1K906223
*   Track negative amount then raise error flag if any
    PERFORM f_check_negative_amount TABLES gt_mapped
                                     USING p_maptabl
                                           gs_unique
                                  CHANGING gt_errors
                                           lv_err_exist.
    CHECK lv_err_exist IS INITIAL.
*End of insertion - HCOL_EXT - STF-588 - DS1K906223
*Begin of insertion - HCOL_EXT - STF-793 - DS1K908911
*   Check Account "Post automatically" flag
    PERFORM f_check_account_settings TABLES gt_mapped
                                     USING p_maptabl
                                           gs_unique
                                  CHANGING gt_errors
                                           lv_err_exist.
    CHECK lv_err_exist IS INITIAL.
*End of insertion - HCOL_EXT - STF-793 - DS1K908911
*Begin of insertion - HCOL_EXT - STF-851 - DS1K909096
*   Fill Payment Term automatically if relevant
    PERFORM f_payment_term_auto_upd TABLES gt_mapped
                                     USING p_maptabl
                                           gs_unique.

*   Fill Baseline Date automatically if relevant
    PERFORM f_baseline_date_auto_upd TABLES gt_mapped
                                      USING p_maptabl
                                            gs_unique.
*End of insertion - HCOL_EXT - STF-851 - DS1K909096

    LOOP AT gt_mapped INTO gs_mapped WHERE recnumber = gs_unique-recnumber.
      APPEND gs_mapped TO lt_mapped.
    ENDLOOP.

    PERFORM f_prepare_bapi
     TABLES
       lt_mapped
       lt_doc_item
       lt_cust_line
       lt_supp_line
       lt_tax_line
       lt_doc_values
     CHANGING
       ls_doc_header
       lv_obj_type
       lv_obj_key
       lv_obj_sys.


    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
      ID 'ACTVT' FIELD c_act_hinz
      ID 'BUKRS' FIELD ls_doc_header-comp_code.
    IF sy-subrc <> 0.
      FREE: ls_return.
      MESSAGE e083(f5) WITH ls_doc_header-comp_code
                   INTO ls_return-message.
      ls_return-type = 'E'.
      ls_return-id = 'F5'.
      ls_return-number = '083'.
      ls_return-message_v1 = ls_doc_header-comp_code.
      APPEND ls_return TO lt_return.
    ELSE.
      CALL FUNCTION 'BAPI_ACC_DOCUMENT_CHECK'
        EXPORTING
          documentheader    = ls_doc_header
        TABLES
          accountgl         = lt_doc_item
          accountreceivable = lt_cust_line
          accountpayable    = lt_supp_line
          accounttax        = lt_tax_line
          currencyamount    = lt_doc_values
          return            = lt_return.
    ENDIF.

    FREE: lv_err_exist.
    LOOP AT lt_return INTO ls_return WHERE type = 'E'.
      IF ls_return-id(1) <> 'Z'.
        lv_err_exist = abap_true.
        EXIT.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_return INTO ls_return WHERE type = 'E' OR type = 'A'.
      IF lv_err_exist IS NOT INITIAL AND ls_return-id(1) = 'Z'.
        CONTINUE.
      ENDIF.
      FREE: gs_errors.
      gs_errors-recnumber = gs_unique-recnumber.
      gs_errors-error_type = '2-POSTING'.
      IF p_maptabl IS NOT INITIAL.
        MOVE:
          gs_unique-bldat   TO gs_errors-bldat,
          gs_unique-budat   TO gs_errors-budat,
          gs_unique-recnr   TO gs_errors-recnr.
      ELSE.
        MOVE:
          ls_doc_header-doc_date   TO gs_errors-bldat,
          ls_doc_header-pstng_date TO gs_errors-budat,
          ls_doc_header-header_txt TO gs_errors-bktxt,
          ls_doc_header-ref_doc_no TO gs_errors-xblnr.
      ENDIF.
      IF ( ls_return-id = 'RW' AND ls_return-number = '609' ).
*       Ignore message
      ELSE.
        gs_errors-msg_text = ls_return-id && '(' && ls_return-number && ')'.
        CONCATENATE gs_errors-msg_text ls_return-message INTO gs_errors-msg_text SEPARATED BY space.
        READ TABLE gt_errors WITH KEY recnumber     = gs_errors-recnumber
                                      bldat         = gs_errors-bldat
                                      budat         = gs_errors-budat
                                      recnr         = gs_errors-recnr
                                      postingk_line = gs_errors-postingk_line
                                      xblnr         = gs_errors-xblnr
                                      bktxt         = gs_errors-bktxt
                                      error_type    = gs_errors-error_type
                                      msg_text      = gs_errors-msg_text
                             TRANSPORTING NO FIELDS.
        IF sy-subrc IS NOT INITIAL.
          APPEND gs_errors TO gt_errors.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDLOOP.

  IF gt_errors IS NOT INITIAL.
    IF p_maptabl IS NOT INITIAL.
*      SORT gt_errors BY bldat budat recnr postingk_line error_type msg_text.
      SORT gt_errors BY recnumber error_type.
      DELETE ADJACENT DUPLICATES FROM gt_errors COMPARING recnumber bldat budat recnr postingk_line error_type msg_text.
    ELSE.
      SORT gt_errors BY bldat budat xblnr bktxt error_type msg_text.
      DELETE ADJACENT DUPLICATES FROM gt_errors COMPARING recnumber bldat budat xblnr bktxt error_type msg_text.
      SORT gt_errors BY recnumber error_type.
    ENDIF.
  ENDIF.

ENDFORM.


*&---------------------------------------------------------------------*
*& Form f_prepare_bapi
*&---------------------------------------------------------------------*
FORM f_prepare_bapi  TABLES   pt_mapped     STRUCTURE zfi_map_mapped
                              pt_doc_item   STRUCTURE bapiacgl09
                              pt_cust_line  STRUCTURE bapiacar09
                              pt_supp_line  STRUCTURE bapiacap09
                              pt_tax_line   STRUCTURE bapiactx09
                              pt_doc_values STRUCTURE bapiaccr09

                     CHANGING ps_doc_header TYPE bapiache09
                              pv_obj_type   TYPE watyp
                              pv_obj_key    TYPE awkey
                              pv_obj_sys    TYPE awsys.

  TYPES:
    BEGIN OF ltyp_tbsl,
      bschl	TYPE bschl,
      shkzg	TYPE shkzg,
      koart TYPE koart,
    END OF ltyp_tbsl.

  DATA:
    ls_mapped         TYPE zfi_map_mapped,
    ls_doc_item       TYPE bapiacgl09,
    ls_cust_line      TYPE bapiacar09,
    ls_supp_line      TYPE bapiacap09,
    ls_tax_line       TYPE bapiactx09,
    ls_doc_values     TYPE bapiaccr09,
    ls_doc_values_tax TYPE bapiaccr09,
    lt_tbsl           TYPE SORTED TABLE OF ltyp_tbsl WITH UNIQUE KEY bschl,
    ls_tbsl           TYPE ltyp_tbsl,
    lv_mwskz          TYPE mwskz,
    lv_itemno_acc     TYPE posnr_acc,
    lv_max_itemno_acc	TYPE posnr_acc,
    lv_bukrs          TYPE bukrs,
    lv_tax_rate       TYPE fwste,
    lv_tabix          TYPE sy-tabix.


  FREE:
    pt_doc_item, pt_supp_line, pt_cust_line, pt_tax_line, pt_doc_values,
    ps_doc_header, pv_obj_type, pv_obj_key, pv_obj_sys.

  FREE: gt_map_sav.                                     "+HCOL_EXT - HCOL_EXT - STF-854

  SELECT bschl shkzg koart
    INTO CORRESPONDING FIELDS OF TABLE lt_tbsl
    FROM tbsl.

* Header
  READ TABLE pt_mapped INTO ls_mapped WITH KEY postingk_line = '1'.
  IF sy-subrc IS INITIAL.
    IF p_fbv1 IS INITIAL.
      ps_doc_header-bus_act = 'RFBU'.
    ELSE.
      ps_doc_header-bus_act = 'RFBV'.
      ps_doc_header-doc_status = '3'.
    ENDIF.
    ps_doc_header-username = sy-uname.
    ps_doc_header-ref_doc_no = ls_mapped-xblnr.
    ps_doc_header-header_txt = ls_mapped-bktxt.
    ps_doc_header-comp_code = ls_mapped-bukrs.
    ps_doc_header-doc_date = ls_mapped-bldat.
    ps_doc_header-pstng_date = ls_mapped-budat.
    ps_doc_header-doc_type = ls_mapped-blart.
    ps_doc_header-header_txt = ls_mapped-bktxt.
    ps_doc_header-ref_doc_no = ls_mapped-xblnr.
*   Reversal
    ps_doc_header-reason_rev = ls_mapped-stgrd.
    ps_doc_header-planned_rev_date = ls_mapped-stodt.
  ENDIF.

  lv_bukrs = ls_mapped-bukrs.

*Begin of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025
  "NOTE: Account number can be substituted by Asset number in the CSV file itself('SAKNR' field).
*  Following subroutine fetch account number for the existing asset numbers
  PERFORM f_fetch_asset_data TABLES pt_mapped
                             USING  lv_bukrs.
*End of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025

  LOOP AT pt_mapped INTO ls_mapped WHERE mwskz <> ' '.
    lv_mwskz = ls_mapped-mwskz.
    EXIT.
  ENDLOOP.

  FREE: gv_calc_tax.
  lv_itemno_acc = 1.
  LOOP AT pt_mapped INTO ls_mapped WHERE postingk_line = '2'.
    READ TABLE lt_tbsl INTO ls_tbsl WITH TABLE KEY bschl = ls_mapped-bschl.
    IF sy-subrc IS INITIAL.
      lv_itemno_acc = lv_itemno_acc + 1.
*Begin of insertion - HCOL_EXT - STF-854
      "Save the Posting key by acc.Item for later(see class ZCL_IM_BADI_ACC_DOCUMENT, method FILL_ACCIT)
      APPEND VALUE #( posnr = lv_itemno_acc
                      bschl = ls_mapped-bschl ) TO gt_map_sav.
*End of insertion - HCOL_EXT - STF-854
      IF ls_tbsl-koart = 'K'.
*       Supplier
        FREE: ls_supp_line.
        ls_supp_line-itemno_acc = lv_itemno_acc.
        ls_supp_line-vendor_no = ls_mapped-saknr.
        ls_supp_line-pymt_meth = ls_mapped-zlsch.
        ls_supp_line-pmnttrms = ls_mapped-zterm.
        ls_supp_line-alloc_nmbr = ls_mapped-zuonr.
        ls_supp_line-ref_key_1 = ls_mapped-xref1.
        ls_supp_line-ref_key_2 = ls_mapped-xref2.
        ls_supp_line-partner_bk = ls_mapped-bvtyp.
        ls_supp_line-scbank_ind = ls_mapped-lzbkz.
        ls_supp_line-taxjurcode = ls_mapped-txjcd.
        ls_supp_line-bank_id = ls_mapped-hbkid.
        ls_supp_line-housebankacctid = ls_mapped-hktid.
        ls_supp_line-item_text = ls_mapped-sgtxt.         "+HCOL_EXT ACCT-815
        IF ls_mapped-xmwst IS NOT INITIAL.
          ls_supp_line-tax_code = '**'.
          gv_calc_tax  = abap_true.
        ENDIF.
        APPEND ls_supp_line TO pt_supp_line.
        ls_doc_values-itemno_acc = ls_supp_line-itemno_acc.
        ls_doc_values-curr_type = '00'.
        ls_doc_values-currency = ls_mapped-kurst.
        ls_doc_values-amt_doccur = ls_mapped-wrbtr.
*        IF ls_tbsl-shkzg = 'H'.                                        "-HCOL_EXT ACCT-951 STF-588
        IF ls_tbsl-shkzg = 'H' AND ls_doc_values-amt_doccur > 0.        "+HCOL_EXT ACCT-951 STF-588
          ls_doc_values-amt_doccur = ls_doc_values-amt_doccur * - 1.
        ENDIF.
        APPEND ls_doc_values TO pt_doc_values.
      ELSEIF ls_tbsl-koart = 'D'.
*       Customer
        FREE: ls_cust_line.
        ls_cust_line-itemno_acc = lv_itemno_acc.
        ls_cust_line-customer = ls_mapped-saknr.
        ls_cust_line-sp_gl_ind  = ls_mapped-umskz.
        ls_cust_line-pymt_meth = ls_mapped-zlsch.
        ls_cust_line-pmnttrms = ls_mapped-zterm.
        ls_cust_line-bline_date = ls_mapped-zfbdt.
        ls_cust_line-alt_payee = ls_mapped-empfb.
        ls_cust_line-alloc_nmbr = ls_mapped-zuonr.
        ls_cust_line-ref_key_1 = ls_mapped-xref1.
        ls_cust_line-ref_key_2 = ls_mapped-xref2.
        ls_cust_line-partner_bk = ls_mapped-bvtyp.
        ls_cust_line-scbank_ind = ls_mapped-lzbkz.
        ls_cust_line-taxjurcode = ls_mapped-txjcd.
        ls_cust_line-bank_id = ls_mapped-hbkid.
        ls_cust_line-housebankacctid = ls_mapped-hktid.
        ls_cust_line-item_text = ls_mapped-sgtxt.         "+HCOL_EXT ACCT-815
        IF ls_mapped-xmwst IS NOT INITIAL.
          ls_cust_line-tax_code = '**'.
          gv_calc_tax  = abap_true.
        ENDIF.
        APPEND ls_cust_line TO pt_cust_line.
        ls_doc_values-itemno_acc = ls_cust_line-itemno_acc.
        ls_doc_values-curr_type = '00'.
        ls_doc_values-currency = ls_mapped-kurst.
        ls_doc_values-amt_doccur = ls_mapped-wrbtr.
*        IF ls_tbsl-shkzg = 'H'.                                        "-HCOL_EXT ACCT-951 STF-588
        IF ls_tbsl-shkzg = 'H' AND ls_doc_values-amt_doccur > 0.        "+HCOL_EXT ACCT-951 STF-588
          ls_doc_values-amt_doccur = ls_doc_values-amt_doccur * - 1.
        ENDIF.
        APPEND ls_doc_values TO pt_doc_values.
      ELSE.
*       Items
        FREE: ls_doc_item, ls_tax_line, ls_doc_values.
*       IF ls_mapped-mwskz IS INITIAL.
        IF ls_mapped-fwbas IS INITIAL AND ls_mapped-txbhw IS INITIAL.
          ls_doc_item-itemno_acc = lv_itemno_acc.
          ls_doc_item-gl_account = ls_mapped-saknr.
          ls_supp_line-sp_gl_ind  = ls_mapped-umskz.
          ls_doc_item-pstng_date = ls_mapped-budat.
          ls_doc_item-costcenter = ls_mapped-kostl.
          ls_doc_item-profit_ctr = ls_mapped-prctr.
          ls_doc_item-orderid = ls_mapped-aufnr.
          ls_doc_item-tax_code = ls_mapped-mwskz.
          IF p_fbv1 IS NOT INITIAL.
            ls_doc_item-value_date = ps_doc_header-pstng_date.
          ELSE.
            ls_doc_item-value_date = ls_mapped-valut.
          ENDIF.
          ls_doc_item-trade_id = ls_mapped-vbund.
          ls_doc_item-item_text = ls_mapped-sgtxt.
          ls_doc_item-alloc_nmbr = ls_mapped-zuonr.
          ls_doc_item-ref_key_1 = ls_mapped-xref1.
          ls_doc_item-ref_key_2 = ls_mapped-xref2.
          ls_cust_line-partner_bk = ls_mapped-bvtyp.
          ls_doc_item-taxjurcode = ls_mapped-txjcd.
          ls_doc_item-housebankid = ls_mapped-hbkid.
          ls_doc_item-housebankacctid = ls_mapped-hktid.
*Begin of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025
          "NOTE: Account number can be substituted by Asset number in the CSV file itself('SAKNR' field).
          "Following subroutine maps all relevant fields of Asset if any
          PERFORM f_check_n_update_asset_data USING lv_bukrs
                                                    ls_mapped
                                           CHANGING ls_doc_item.
*End of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025
          ls_doc_item-material = ls_mapped-matnr.       "+HCOL_EXT - STF-589 DS1K906346
          ls_doc_item-asval_date = ls_mapped-bzdat.     "+HCOL_EXT - STF-1164 DS2K923009
          APPEND ls_doc_item TO pt_doc_item.
          ls_doc_values-curr_type = '00'.
          ls_doc_values-currency = ls_mapped-kurst.
          ls_doc_values-itemno_acc = ls_doc_item-itemno_acc.
          ls_doc_values-amt_doccur = ls_mapped-wrbtr.
          IF ls_mapped-wmwst <> 0 AND ls_mapped-wrbtr = 0.
            ls_doc_values-amt_doccur = ls_mapped-wmwst.
          ELSE.
            ls_doc_values-amt_doccur = ls_mapped-wrbtr.
          ENDIF.
          IF ls_mapped-wmwst <> 0.
            ls_doc_values-tax_amt = ls_mapped-wmwst.
            ls_doc_values-amt_doccur = ls_doc_values-amt_doccur + ls_doc_values-tax_amt.
          ENDIF.
*         READ TABLE lt_tbsl INTO ls_tbsl WITH TABLE KEY bschl = ls_mapped-bschl.
*          IF ls_tbsl-shkzg = 'H'.                                        "-HCOL_EXT ACCT-951 STF-588
          IF ls_tbsl-shkzg = 'H' AND ls_doc_values-amt_doccur > 0.        "+HCOL_EXT ACCT-951 STF-588
            ls_doc_values-amt_doccur = ls_doc_values-amt_doccur * - 1.
            ls_doc_values-tax_amt = ls_doc_values-tax_amt * -1.
          ENDIF.
          APPEND ls_doc_values TO pt_doc_values.
        ELSE.
          ls_tax_line-itemno_acc = lv_itemno_acc.
          ls_tax_line-gl_account = ls_mapped-saknr.
          ls_tax_line-tax_code = ls_mapped-mwskz.
          ls_tax_line-taxjurcode = ls_mapped-txjcd.
          IF p_nomap IS NOT INITIAL.
            IF ls_mapped-fwbas IS INITIAL AND ls_mapped-txbhw IS INITIAL.
              ls_tax_line-direct_tax = abap_true.
            ELSE.
              IF ls_mapped-fwbas IS NOT INITIAL.
                IF ls_mapped-wmwst <> 0 AND ls_mapped-wrbtr = 0.
                  IF ls_mapped-wmwst <> ls_mapped-fwbas.
                    CLEAR ls_tax_line-direct_tax.
                  ELSE.
                    ls_tax_line-direct_tax = abap_true.
                  ENDIF.
                ELSE.
                  IF ls_mapped-wrbtr <> ls_mapped-fwbas.
                    CLEAR ls_tax_line-direct_tax.
                  ELSE.
                    ls_tax_line-direct_tax = abap_true.
                  ENDIF.
                ENDIF.
              ELSEIF ls_mapped-txbhw IS NOT INITIAL.
                IF ls_mapped-wmwst <> 0 AND ls_mapped-wrbtr = 0.
                  IF ls_mapped-wmwst <> ls_mapped-txbhw.
                    CLEAR ls_tax_line-direct_tax.
                  ELSE.
                    ls_tax_line-direct_tax = abap_true.
                  ENDIF.
                ELSE.
                  IF ls_mapped-wrbtr <> ls_mapped-txbhw.
                    CLEAR ls_tax_line-direct_tax.
                  ELSE.
                    ls_tax_line-direct_tax = abap_true.
                  ENDIF.
                ENDIF.
              ENDIF.
            ENDIF.
          ENDIF.
          APPEND ls_tax_line TO pt_tax_line.
          ls_doc_values-itemno_acc = ls_tax_line-itemno_acc.
          ls_doc_values-curr_type = '00'.
          ls_doc_values-currency = ls_mapped-kurst.
          IF ls_mapped-wmwst <> 0 AND ls_mapped-wrbtr = 0.
            ls_doc_values-amt_doccur = ls_mapped-wmwst.
          ELSE.
            ls_doc_values-amt_doccur = ls_mapped-wrbtr.
          ENDIF.
          IF p_okmap IS INITIAL.
            IF ls_mapped-wmwst <> 0.
              ls_doc_values-tax_amt = ls_mapped-wmwst.
              ls_doc_values-amt_doccur = ls_doc_values-amt_doccur + ls_doc_values-tax_amt.
            ENDIF.
          ENDIF.
          IF p_fbb1 IS INITIAL.
            ls_doc_values-amt_base = ls_mapped-fwbas.
*            ls_doc_values-amt_base_long = ls_mapped-wmwst.
          ENDIF.
          IF p_fbb1 IS NOT INITIAL.
            ls_doc_values-amt_base = ls_mapped-txbhw.
*            ls_doc_values-amt_base_long = ls_mapped-wmwst.
          ENDIF.
*         READ TABLE lt_tbsl INTO ls_tbsl WITH TABLE KEY bschl = ls_mapped-bschl.
*          IF ls_tbsl-shkzg = 'H'.                                        "-HCOL_EXT ACCT-951 STF-588
          IF ls_tbsl-shkzg = 'H' AND ls_doc_values-amt_doccur > 0.        "+HCOL_EXT ACCT-951 STF-588
            ls_doc_values-amt_doccur = ls_doc_values-amt_doccur * - 1.
            ls_doc_values-amt_base = ls_doc_values-amt_base * - 1.
            ls_doc_values-tax_amt = ls_doc_values-tax_amt * -1.
          ENDIF.
*          ls_doc_values-tax_amt = ls_doc_values-amt_doccur.
          APPEND ls_doc_values TO pt_doc_values.
        ENDIF.

      ENDIF.

    ENDIF.

  ENDLOOP.

  IF gv_calc_tax IS NOT INITIAL.
    lv_max_itemno_acc = 0.
    LOOP AT pt_doc_values INTO ls_doc_values.
      IF ls_doc_values-itemno_acc > lv_max_itemno_acc.
        lv_max_itemno_acc  = ls_doc_values-itemno_acc.
      ENDIF.
    ENDLOOP.
    LOOP AT pt_doc_item INTO ls_doc_item.
      READ TABLE pt_doc_values INTO ls_doc_values
                           WITH KEY itemno_acc = ls_doc_item-itemno_acc.
      IF sy-subrc IS INITIAL.
        READ TABLE pt_tax_line INTO ls_tax_line
                           WITH KEY tax_code = ls_doc_item-tax_code.
        IF sy-subrc IS NOT INITIAL.
          lv_max_itemno_acc = lv_max_itemno_acc + 1.
          FREE: ls_tax_line.
          ls_tax_line-itemno_acc = lv_max_itemno_acc.
          SELECT SINGLE konth
            INTO ls_tax_line-gl_account
            FROM t030k
           WHERE ktopl = 'CDPC'
             AND mwskz = ls_doc_item-tax_code.
          ls_tax_line-tax_code = ls_doc_item-tax_code.
          CALL FUNCTION 'RECP_FI_TAX_CALCULATE'
            EXPORTING
              ic_bukrs    = lv_bukrs
              ic_mwskz    = ls_doc_item-tax_code
              ic_waers    = ls_doc_values-currency
            IMPORTING
              ep_tax_rate = lv_tax_rate
            EXCEPTIONS
              not_found   = 1
              OTHERS      = 2.
          IF sy-subrc <> 0.
            lv_tax_rate = 0.
          ENDIF.
          ls_tax_line-tax_rate = lv_tax_rate.
          APPEND ls_tax_line TO pt_tax_line.
        ENDIF.
      ENDIF.
      READ TABLE pt_doc_values INTO ls_doc_values_tax
                           WITH KEY itemno_acc = ls_tax_line-itemno_acc.
      IF sy-subrc IS NOT INITIAL.
        lv_tabix = sy-tabix.
        FREE: ls_doc_values_tax.
        ls_doc_values_tax-itemno_acc = ls_tax_line-itemno_acc.
        ls_doc_values_tax-currency = ls_doc_values-currency.
        ls_doc_values_tax-amt_doccur = ls_doc_values-amt_doccur * lv_tax_rate / 100.
        ls_doc_values_tax-amt_base = ls_doc_values-amt_doccur.
        APPEND ls_doc_values_tax TO pt_doc_values.
      ELSE.
        ls_doc_values_tax-amt_doccur = ls_doc_values_tax-amt_doccur + ls_doc_values-amt_doccur * lv_tax_rate / 100.
        ls_doc_values_tax-amt_base = ls_doc_values_tax-amt_base + ls_doc_values-amt_doccur.
        MODIFY pt_doc_values FROM ls_doc_values INDEX lv_tabix.
      ENDIF.
    ENDLOOP.

  ENDIF.

  gt_doc_values = pt_doc_values[].


ENDFORM.


FORM f_post.

  DATA:
    lt_mapped        TYPE STANDARD TABLE OF zfi_map_mapped,
    ls_doc_header    TYPE bapiache09,
    lt_doc_item      TYPE STANDARD TABLE OF bapiacgl09,
    lt_cust_line     TYPE STANDARD TABLE OF bapiacar09,
    lt_supp_line     TYPE STANDARD TABLE OF bapiacap09,
    lt_tax_line      TYPE TABLE OF bapiactx09,
    lt_doc_values    TYPE STANDARD TABLE OF bapiaccr09,
    lt_return        TYPE STANDARD TABLE OF bapiret2,
    ls_return        TYPE bapiret2,
    lv_obj_type      TYPE watyp,
    lv_obj_key       TYPE awkey,
    lv_obj_sys       TYPE awsys,
    lv_docnum        TYPE belnr,
    lv_ok            TYPE xfeld,
    lv_count         TYPE i,
    lv_count_c       TYPE char10,
    lv_tabix_c       TYPE char10,
    lv_recnumber     TYPE salv_csqt_record_number,
    lv_percent       TYPE /dvd/eqs_percentage,
    lv_percent_ant   TYPE /dvd/eqs_percentage,
    lv_prog_bar_text TYPE c LENGTH 40.



  FREE: gt_log.

  DESCRIBE TABLE gt_unique LINES lv_count.
  WRITE lv_count TO lv_count_c LEFT-JUSTIFIED.

  LOOP AT gt_unique INTO gs_unique.

    lv_recnumber = sy-tabix.

    IF sy-batch IS INITIAL.
      IF lv_count >= 200.
        lv_percent = lv_recnumber / lv_count * 100.
        IF lv_percent - lv_percent_ant > 10.
          lv_percent_ant = lv_percent.
          WRITE sy-tabix TO lv_tabix_c LEFT-JUSTIFIED.
          lv_prog_bar_text = 'Posting...' && lv_tabix_c && '/' && lv_count_c.
          CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
            EXPORTING
              percentage = lv_percent
              text       = lv_prog_bar_text.
        ENDIF.
      ENDIF.
    ENDIF.

    FREE: lt_mapped.
    LOOP AT gt_mapped INTO gs_mapped WHERE recnumber = gs_unique-recnumber.
      APPEND gs_mapped TO lt_mapped.
    ENDLOOP.

    PERFORM f_prepare_bapi
     TABLES
       lt_mapped
       lt_doc_item
       lt_cust_line
       lt_supp_line
       lt_tax_line
       lt_doc_values
     CHANGING
       ls_doc_header
       lv_obj_type
       lv_obj_key
       lv_obj_sys.

    FREE: lt_return.
    lv_ok = abap_true.


    AUTHORITY-CHECK OBJECT 'F_BKPF_BUK'
          ID 'ACTVT' FIELD c_act_hinz
          ID 'BUKRS' FIELD ls_doc_header-comp_code.
    IF sy-subrc <> 0.
      FREE: ls_return.
      MESSAGE e083(f5) WITH ls_doc_header-comp_code
                   INTO ls_return-message.
      ls_return-type = 'E'.
      ls_return-id = 'F5'.
      ls_return-number = '083'.
      ls_return-message_v1 = ls_doc_header-comp_code.
      APPEND ls_return TO lt_return.
    ELSE.

      CALL FUNCTION 'BAPI_ACC_DOCUMENT_POST'
        EXPORTING
          documentheader    = ls_doc_header
        TABLES
          accountgl         = lt_doc_item
          accountreceivable = lt_cust_line
          accountpayable    = lt_supp_line
          accounttax        = lt_tax_line
          currencyamount    = lt_doc_values
          return            = lt_return.
    ENDIF.

    DELETE lt_return WHERE type = 'W'.

    LOOP AT lt_return INTO ls_return WHERE type = 'A'.
      ls_return-type = 'E'.
      MODIFY lt_return FROM ls_return INDEX sy-tabix.
    ENDLOOP.

    LOOP AT lt_return INTO ls_return.
      IF ls_return-type = 'E'.
        FREE: lv_ok.
      ENDIF.

      FREE: gs_log.
      MOVE:
        gs_unique-recnumber TO gs_log-recnumber,
        gs_unique-bldat     TO gs_log-bldat,
        gs_unique-budat     TO gs_log-budat,
        gs_unique-recnr     TO gs_log-recnr,
        ls_return-type      TO gs_log-type,
        ls_return-id        TO gs_log-id,
        ls_return-number    TO gs_log-number,
        ls_return-message   TO gs_log-message.
**Begin of Replacement - HCOL_EXT - ACCT-815 - DS1K905904
*      IF ls_return-type = 'S' AND ls_return-id  = 'RW' AND ls_return-number = '605'.
*        IF sy-langu = 'F'.
*          gs_log-message = gs_log-message(34) && '|' && gs_log-message+40(10) && '|' && gs_log-message+49(4) && '|' && gs_log-message+53(4).
*        ELSEIF sy-langu = 'E'.
*          gs_log-message = gs_log-message(29) && '|' && gs_log-message+36(10) && '|' && gs_log-message+46(4) && '|' && gs_log-message+50(4).
*        ENDIF.
*        TRANSLATE gs_log-message USING '| '.
*      ENDIF.
*      IF ls_return-type = 'S' AND ls_return-id  = 'RW' AND ls_return-number = '638'.
*        IF sy-langu = 'F'.
*          gs_log-message = gs_log-message(40) && '|' && gs_log-message+46(10) && '|' && gs_log-message+55(4) && '|' && gs_log-message+53(4).
*        ELSEIF sy-langu = 'E'.
*          gs_log-message = gs_log-message(29) && '|' && gs_log-message+36(10) && '|' && gs_log-message+46(4) && '|' && gs_log-message+50(4).
*        ENDIF.
*        TRANSLATE gs_log-message USING '| '.
*      ENDIF.
      IF ls_return-type = 'S' AND ls_return-id  = 'RW' AND
        ( ls_return-number = '605' OR ls_return-number = '638' ).

        MESSAGE ID ls_return-id TYPE ls_return-type NUMBER ls_return-number
                WITH ls_return-message_v2(10) ls_return-message_v2+10(4) ls_return-message_v2+14(4)
                INTO gs_log-message.
      ENDIF.
**End of Replacement - HCOL_EXT - ACCT-815 - DS1K905904
      APPEND gs_log TO gt_log.
    ENDLOOP.

    IF lv_ok IS NOT INITIAL.
      CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
        EXPORTING
          wait = abap_true.

    ENDIF.

  ENDLOOP.


  IF sy-batch IS INITIAL.
    SET SCREEN 0.
    PERFORM f_log.
  ENDIF.





ENDFORM.


FORM f_alv_errors USING p_maptabl TYPE xfeld.

  DATA:
    lo_alv        TYPE REF TO cl_salv_table,
    lo_columns    TYPE REF TO cl_salv_columns_table,
    lo_column     TYPE REF TO cl_salv_column_table,
    lo_display    TYPE REF TO cl_salv_display_settings,
    lo_aggrs      TYPE REF TO cl_salv_aggregations,
    lo_functions  TYPE REF TO cl_salv_functions_list,
*    lo_events     TYPE REF TO cl_salv_events_table,
    lo_layout     TYPE REF TO cl_salv_layout,
    ls_layout_key TYPE salv_s_layout_key,
    lo_events     TYPE REF TO cl_salv_events_table,
    lt_cols       TYPE        salv_t_column_ref,
    ls_cols       LIKE LINE OF lt_cols.

  IF lo_alv IS INITIAL.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = lo_alv
          CHANGING
            t_table      = gt_errors ).
      CATCH cx_salv_msg .
    ENDTRY.
  ENDIF.


*  lo_alv->get_columns( )->set_optimize( abap_true ).


  lo_columns = lo_alv->get_columns( ).

*  lo_columns->set_optimize( abap_true ).

  lt_cols    = lo_columns->get( ).
  LOOP AT lt_cols INTO ls_cols.
    IF ls_cols-columnname = 'RECNUMBER'.
      TRY.
          lo_column ?= lo_columns->get_column( ls_cols-columnname ).
          lo_column->set_optimized( abap_false ).
          lo_column->set_output_length( '12' ).
        CATCH cx_salv_not_found.
      ENDTRY.
    ELSE.
      TRY.
          lo_column ?= lo_columns->get_column( ls_cols-columnname ).
          lo_column->set_optimized( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.
    ENDIF.
  ENDLOOP.

  TRY.
      lo_column ?= lo_columns->get_column( 'RECNUMBER' ).
      lo_column->set_optimized( abap_false ).
      gs_color-col = 3.
      gs_color-int = 1.
      CALL METHOD lo_column->set_color
        EXPORTING
          value = gs_color.
      lo_column->set_optimized( abap_false ).
      lo_column->set_output_length( '20' ).
    CATCH cx_salv_not_found.
  ENDTRY.


  TRY.
      lo_column ?= lo_columns->get_column( 'BLDAT' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'BUDAT' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'RECNR' ).
      lo_column->set_visible( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'POSTINGK_LINE' ).
      lo_column->set_visible( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'RECNR' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'POSTINGK_LINE' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
  ENDTRY.

  IF p_maptabl IS NOT INITIAL.

    TRY.
        lo_column ?= lo_columns->get_column( 'RECNR' ).
        lo_column->set_visible( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'POSTINGK_LINE' ).
        lo_column->set_visible( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'XBLNR' ).
        lo_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'BKTXT' ).
        lo_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.


  ELSE.

    TRY.
        lo_column ?= lo_columns->get_column( 'RECNR' ).
        lo_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'POSTINGK_LINE' ).
        lo_column->set_visible( abap_false ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'XBLNR' ).
        lo_column->set_visible( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'BKTXT' ).
        lo_column->set_visible( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'XBLNR' ).
        lo_column->set_key( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

    TRY.
        lo_column ?= lo_columns->get_column( 'BKTXT' ).
        lo_column->set_key( abap_true ).
      CATCH cx_salv_not_found.
    ENDTRY.

  ENDIF.



  lo_alv->get_functions( )->set_all( abap_true ).

  lo_functions = lo_alv->get_functions( ).


  lo_functions->set_group_export( abap_false ).
  lo_functions->set_group_layout( abap_false ).
  lo_functions->set_print_preview( abap_false ).
  lo_functions->set_view_excel( abap_false ).

  lo_display = lo_alv->get_display_settings( ).

  lo_display->set_striped_pattern( cl_salv_display_settings=>true ).

  lo_display->set_list_header( 'Error list' ). "Title

  lo_alv->set_screen_status( report   = 'ZFI_GL_MASSPOSTING'
                             pfstatus = 'STATUS0' ).

  lo_events = lo_alv->get_event( ).
  CREATE OBJECT event_handler.
  SET HANDLER event_handler->on_link_click FOR lo_events.
*  SET HANDLER event_handler->on_added_function FOR lo_events.
  SET HANDLER cl_event_handler=>on_added_function FOR lo_events.

  lo_alv->display( ).


ENDFORM.

FORM f_alv.


  CALL SCREEN 9000.


ENDFORM.



FORM f_log.

  DATA:
    lo_alv        TYPE REF TO cl_salv_table,
    lo_columns    TYPE REF TO cl_salv_columns_table,
    lo_column     TYPE REF TO cl_salv_column_table,
    lo_display    TYPE REF TO cl_salv_display_settings,
    lo_aggrs      TYPE REF TO cl_salv_aggregations,
    lo_functions  TYPE REF TO cl_salv_functions_list,
    lo_events     TYPE REF TO cl_salv_events_table,
    lo_layout     TYPE REF TO cl_salv_layout,
    ls_layout_key TYPE salv_s_layout_key.


  IF lo_alv IS INITIAL.
    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = lo_alv
          CHANGING
            t_table      = gt_log ).
      CATCH cx_salv_msg .
    ENDTRY.
  ENDIF.

  lo_columns = lo_alv->get_columns( ).


  TRY.
      go_column ?= go_columns->get_column( 'RECNUMBER' ).
      gs_color-col = 3.
      gs_color-int = 1.
      CALL METHOD go_column->set_color
        EXPORTING
          value = gs_color.
    CATCH cx_salv_not_found.
    CATCH cx_static_check.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'BLDAT' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
    CATCH cx_static_check.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'BUDAT' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
    CATCH cx_static_check.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'RECNR' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
    CATCH cx_static_check.
  ENDTRY.

  TRY.
      lo_column ?= lo_columns->get_column( 'POSTINGK_LINE' ).
      lo_column->set_key( abap_true ).
    CATCH cx_salv_not_found.
    CATCH cx_static_check.
  ENDTRY.

  lo_alv->get_columns( )->set_optimize( abap_true ).

  lo_alv->get_functions( )->set_all( abap_true ).

  lo_functions = lo_alv->get_functions( ).


  lo_functions->set_group_export( abap_false ).
  lo_functions->set_group_layout( abap_false ).
  lo_functions->set_print_preview( abap_false ).
  lo_functions->set_view_excel( abap_false ).

  lo_display = lo_alv->get_display_settings( ).

  lo_display->set_striped_pattern( cl_salv_display_settings=>true ).

  lo_display->set_list_header( 'Posting Log' ). "Title

*  lo_layout = lo_alv->get_layout( ).
*  ls_layout_key-report = sy-repid.
*  lo_layout->set_key( ls_layout_key ).
*  lo_layout->set_save_restriction( ).

*  lo_alv->set_screen_status( report   = 'ZFI_GL_MASSPOSTING'
*                             pfstatus = 'STATUS0' ).

  lo_alv->display( ).

ENDFORM.                    " F_LOG



FORM f_log_batch .


  FIELD-SYMBOLS:
    <fs_tline> TYPE tline.

  DATA:
    lt_tline   TYPE STANDARD TABLE OF tline,
    lv_lines_i TYPE i,
    lv_lines_c TYPE char8.


  FREE:
    lt_tline, lv_lines_i, lv_lines_c.


  SET BLANK LINES ON.

  CALL FUNCTION 'PRINT_SELECTIONS'
    EXPORTING
      mode      = 'TABLE'
      rname     = sy-cprog
      rvariante = sy-slset
    TABLES
      infotab   = lt_tline.

  LOOP AT lt_tline ASSIGNING <fs_tline>.
    WRITE <fs_tline>-tdline.
  ENDLOOP.

  WRITE sy-uline.


  LOOP AT gt_logtxt INTO gs_logtxt.
    WRITE: / gs_logtxt.
  ENDLOOP.


ENDFORM.                    " F_LOG_BATCH


FORM f_move_file USING pv_path pv_filename pv_ext.

  DATA:
    ls_rawdata TYPE char4096,
    lv_origin  TYPE string,
    lv_destin  TYPE string.

  CONCATENATE pv_path pv_filename INTO lv_origin.
  CONCATENATE pv_path pv_ext INTO lv_destin.
  CONCATENATE lv_destin pv_filename INTO lv_destin SEPARATED BY '/'.

  OPEN DATASET lv_destin FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.


  IF sy-subrc IS INITIAL.
    OPEN DATASET lv_origin FOR INPUT IN TEXT MODE ENCODING DEFAULT."NON-UNICODE.
    IF sy-subrc IS INITIAL.
      DO.
        READ DATASET lv_origin INTO ls_rawdata.
        IF sy-subrc <> 0.
          EXIT.
        ENDIF.
        TRANSFER ls_rawdata TO lv_destin.
      ENDDO.
      DELETE DATASET lv_origin.
    ENDIF.
    CLOSE DATASET lv_destin.
  ENDIF.


ENDFORM.
*Begin of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025
*--------------------------------------------------------------------*
* F_FETCH_ASSET_DATA
*--------------------------------------------------------------------*
* Fetch Asset accounts from DB where asset number = value in 'Account'
* column of CSV file
*--------------------------------------------------------------------*
FORM f_fetch_asset_data TABLES it_input STRUCTURE zfi_map_mapped
                        USING  iv_company_code.


  DATA: lt_asset_account TYPE gtty_asset_acc,
        lt_input         TYPE gtty_asset_acc.

*Clear Asset Account list
  CLEAR: gt_asset_account,
         gt_asset_data.

*  Paste parameters to local variables
  lt_input = VALUE #( FOR wa IN it_input WHERE ( postingk_line = '2' )
                                               ( bukrs = iv_company_code
                                                 anln1 = |{ CONV anln1( wa-saknr ) ALPHA = IN }| ) ).
  SORT lt_input BY bukrs anln1.
  DELETE ADJACENT DUPLICATES FROM lt_input.

  IF lt_input IS NOT INITIAL.

*  Fetch Accounts of Assets if any
    SELECT t~bukrs, a~anln1, b~saknr
       FROM t001 AS t
       INNER JOIN anla AS a
          ON a~bukrs = t~bukrs
       INNER JOIN t095_aci AS b
          ON b~ktopl = t~ktopl
         AND b~ktogr = a~ktogr
       INTO TABLE @gt_asset_account
       FOR ALL ENTRIES IN @lt_input
       WHERE t~bukrs = @lt_input-bukrs
         AND a~anln1 = @lt_input-anln1.

    SORT gt_asset_account BY bukrs anln1 saknr.
    DELETE ADJACENT DUPLICATES FROM gt_asset_account.
  ENDIF.

ENDFORM.
*--------------------------------------------------------------------*
* F_CHECH_N_UPDATE_ASSET_DATA
*--------------------------------------------------------------------*
* Check if "Account" field value(SAKNR) matches to an "Asset number"
* If YES then "Account" field value is replaced by the account number
* of the asset number
*--------------------------------------------------------------------*
FORM f_check_n_update_asset_data USING    iv_company_code TYPE bukrs
                                          is_map_item     TYPE zfi_map_mapped
                                 CHANGING cs_output       TYPE bapiacgl09.

  CONSTANTS: lc_zero       TYPE anln2 VALUE '0000',
             lc_asset_type TYPE koart VALUE 'A'.

  DATA: ls_map_item     TYPE zfi_map_mapped.

  DATA: lv_anln1 TYPE anln1,
        lv_anbwa TYPE anbwa,
        lv_bukrs TYPE bukrs.

*Paste parameters to local variables
  lv_bukrs = iv_company_code.
  lv_anln1 = is_map_item-saknr.
  CONDENSE lv_anln1.
  lv_anln1 = |{ lv_anln1 ALPHA = IN }|.
  lv_anbwa = is_map_item-anbwa.

*Check Account value is an "Asset" number
  READ TABLE gt_asset_account INTO DATA(ls_asset_account)
                              WITH KEY bukrs = lv_bukrs
                                       anln1 = lv_anln1
                                       BINARY SEARCH.
*  If yes then map Asset data to output fields
  IF sy-subrc IS INITIAL.
    cs_output-asset_no    = lv_anln1.                   "Asset Number
    cs_output-sub_number  = lc_zero.                    "Sub Asset Number
    cs_output-acct_type   = lc_asset_type.              "Account Type = Asset
    cs_output-gl_account  = ls_asset_account-saknr.  "Asset Account

**   Extra mapping of 'GT_ASSET_DATA' global table for later:
**   (BADI Impl. ZCL_IM_BADI_ACC_DOCUMENT, method ...~FILL_ACCIT):
    APPEND INITIAL LINE TO gt_asset_data ASSIGNING FIELD-SYMBOL(<lfs_asset_data>).
    <lfs_asset_data>-posnr = cs_output-itemno_acc.   "Acc.Doc.Item Number
    <lfs_asset_data>-bukrs = lv_bukrs.               "Company Code
    <lfs_asset_data>-anln1 = lv_anln1.               "Asset Number
    <lfs_asset_data>-saknr = ls_asset_account-saknr. "Asset Account
    <lfs_asset_data>-anbwa = lv_anbwa.               "Asset Transaction Type
  ENDIF.

ENDFORM.
*End of insertion - HCOL_EXT - ACCT-847 DS1K906034 - 11.04.2025

*Begin of insertion - HCOL_EXT - ACCT-951 STF-588 DS1K906223 - 15.05.2025
*&---------------------------------------------------------------------*
*& Form f_check_negative_amount
*&---------------------------------------------------------------------*
*& ACCT-951 STF-588 - Bugfix for negative amount management in CSV File.
*&---------------------------------------------------------------------*
*&      --> IT_MAPPED     Mapped Data extracted from CSV
*&      --> IV_MAP_FLG    Flag indicator (MAP)
*&      --> IS_UNIQUE     Header data(Current)
*&      <-- CT_ERROR      Global Error table
*&      <-- CV_ERROR      Error Indicator
*&---------------------------------------------------------------------*
FORM f_check_negative_amount  TABLES   it_mapped STRUCTURE zfi_map_mapped
                              USING    iv_map_flg TYPE xfeld
                                       is_unique TYPE gtyp_unique
                              CHANGING ct_error TYPE gtty_errors
                                       cv_error TYPE xfeld.
  DATA ls_error TYPE gtyp_errors.

*Skip check in case of "NPS AR mapping program" choice  "+HCOL - DS1K906388 - STF-589
  CHECK p_okmap IS INITIAL.                             "+HCOL - DS1K906388 - STF-589

*Paste parameters to local variables
  DATA(lt_mapped) = it_mapped[].  "
  DATA(ls_unique) = is_unique.    "Header
  DATA(lv_map_flg) = iv_map_flg.  "Map indicator


  DELETE lt_mapped WHERE recnumber <> ls_unique-recnumber.

* Look for negative amounts
  LOOP AT lt_mapped INTO DATA(ls_mapped) WHERE wrbtr < 0  "Amount (Doc. currency)
                                            OR fwbas < 0  "Tax Base Amount (Doc. Currency)
                                            OR txbhw < 0  "Original Tax Base Amount (Local Currency)
                                            OR mwsts < 0  "Tax Amount (Local Currency)
                                            OR wmwst < 0.	"Tax Amount (Doc. Currency)
*   Raise error flag if found
    cv_error = abap_true.
    EXIT.
  ENDLOOP.
  IF sy-subrc IS INITIAL.
*   Add error to 'GT_ERROR' global table
    READ TABLE lt_mapped INTO ls_mapped
      WITH KEY postingk_line = 1.
    ls_error-error_type = 'E'.
    ls_error-recnumber = ls_unique-recnumber.
    ls_error-error_type = '1-DATA'.
    IF lv_map_flg IS NOT INITIAL.
      ls_error-bldat  = ls_unique-bldat.
      ls_error-budat = ls_unique-budat.
      ls_error-recnr = ls_unique-recnr.
    ELSE.
      ls_error-bldat = ls_mapped-bldat.
      ls_error-budat = ls_mapped-budat.
      ls_error-bktxt = ls_mapped-bktxt.
      ls_error-xblnr = ls_mapped-xblnr.
    ENDIF.
    MESSAGE e073(s1) INTO ls_error-msg_text.
    APPEND ls_error TO gt_errors.
  ENDIF.
ENDFORM.
*End of insertion - HCOL_EXT - ACCT-847 STF-588 DS1K906223 - 15.05.2025
*Begin of insertion - HCOL_EXT - STF-793 - DS1K908911 - 26.01.2026
*&---------------------------------------------------------------------*
*& Form f_fill_gt_glaccounts
*&---------------------------------------------------------------------*
*& Fetch "Indicator: Is Account only Posted to Automatically?" value
*& (SBK1-XINTB) by Company Code & G/L Account number in mass.
*& Then fill global table "GT_GLACCOUNTS" with the data found
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*
FORM f_fill_gt_glaccounts .

*Initialization
  DATA(lt_mapped_header) = gt_mapped[].
  DATA(lt_mapped_items) = gt_mapped[].

* Build header table
  DELETE lt_mapped_header WHERE postingk_line <> 1.
  SORT lt_mapped_header BY recnumber postingk_line.

*  Build items table
  DELETE lt_mapped_items WHERE postingk_line = 1.
  SORT lt_mapped_items BY recnumber postingk_line.


  LOOP AT lt_mapped_header INTO DATA(ls_mapped_h).
    LOOP AT lt_mapped_items INTO DATA(ls_mapped_itm) WHERE recnumber = ls_mapped_h-recnumber.
      APPEND INITIAL LINE TO gt_glaccounts ASSIGNING FIELD-SYMBOL(<lfs_glaccount>).
      <lfs_glaccount>-bukrs = ls_mapped_h-bukrs.
      <lfs_glaccount>-saknr = ls_mapped_itm-saknr.
    ENDLOOP.
  ENDLOOP.
  IF sy-subrc = 0.
    SORT gt_glaccounts BY bukrs saknr.
    DELETE ADJACENT DUPLICATES FROM gt_glaccounts.

*   Fetch "Indicator: Is Account only Posted to Automatically?" value
*   by Company Code & G/L Account number
    SELECT bukrs, saknr, xintb
      FROM skb1
      INTO TABLE @DATA(lt_glaccounts)
      FOR ALL ENTRIES IN @gt_glaccounts
      WHERE bukrs = @gt_glaccounts-bukrs
        AND saknr = @gt_glaccounts-saknr.
    IF sy-subrc = 0.
*       Fill global table "GT_GLACCOUNTS"
      gt_glaccounts = CORRESPONDING #( lt_glaccounts ).
      SORT gt_glaccounts BY bukrs saknr.
    ENDIF.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_check_account_settings
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> GT_MAPPED
*&      --> P_MAPTABL
*&      --> GS_UNIQUE
*&      <-- GT_ERRORS
*&      <-- LV_ERR_EXIST
*&---------------------------------------------------------------------*
FORM f_check_account_settings TABLES   it_mapped STRUCTURE zfi_map_mapped
                              USING    iv_map_flg TYPE xfeld
                                       is_unique TYPE gtyp_unique
                              CHANGING ct_error TYPE gtty_errors
                                       cv_error TYPE xfeld.
  TYPES: BEGIN OF ty_glacc_key,
           bukrs TYPE bukrs,
           saknr TYPE saknr,
         END OF ty_glacc_key.

  DATA: ls_glacc_key TYPE ty_glacc_key,
        ls_error     TYPE gtyp_errors.


**Skip check in case of "NPS AR mapping program" choice
*  CHECK p_okmap IS INITIAL.

*Paste parameters to local variables
  DATA(lt_mapped) = it_mapped[].  "
  DATA(ls_unique) = is_unique.    "Header
  DATA(lv_map_flg) = iv_map_flg.  "Map indicator


  DELETE lt_mapped WHERE recnumber <> ls_unique-recnumber.
  LOOP AT lt_mapped INTO DATA(ls_mapped) WHERE bukrs IS NOT INITIAL
                                            OR saknr IS NOT INITIAL.
    IF ls_mapped-bukrs IS NOT INITIAL.
      ls_glacc_key-bukrs = ls_mapped-bukrs.
    ENDIF.
    IF ls_mapped-saknr IS NOT INITIAL.
      ls_glacc_key-saknr = ls_mapped-saknr.
    ENDIF.

    IF ls_glacc_key-bukrs IS NOT INITIAL AND
      ls_glacc_key-saknr IS NOT INITIAL.

*      G/L account master (company code)
      READ TABLE gt_glaccounts INTO DATA(ls_glaccount)
          WITH KEY bukrs = ls_glacc_key-bukrs
                   saknr = ls_glacc_key-saknr
               BINARY SEARCH.
      IF sy-subrc = 0 AND ls_glaccount-xintb = abap_true.
*       Add error to 'GT_ERROR' global table
*    F5  562 Account & can only be posted to internally in company code &
        READ TABLE lt_mapped INTO ls_mapped
          WITH KEY postingk_line = 1.
        ls_error-error_type = 'E'.
        ls_error-recnumber  = ls_unique-recnumber.
        ls_error-error_type = '1-DATA'.
        IF lv_map_flg IS NOT INITIAL.
          ls_error-bldat = ls_unique-bldat.
          ls_error-budat = ls_unique-budat.
          ls_error-recnr = ls_unique-recnr.
        ELSE.
          ls_error-bldat = ls_mapped-bldat.
          ls_error-budat = ls_mapped-budat.
          ls_error-bktxt = ls_mapped-bktxt.
          ls_error-xblnr = ls_mapped-xblnr.
        ENDIF.
        MESSAGE e562(f5) INTO ls_error-msg_text WITH |{ ls_glacc_key-saknr ALPHA = OUT }|
                                                     |{ ls_glacc_key-bukrs }|.
        APPEND ls_error TO gt_errors.
        "Raise error flag if found
        cv_error = abap_true.
        EXIT.
      ENDIF.
    ENDIF.

  ENDLOOP.

ENDFORM.
*End of insertion - HCOL_EXT - STF-793 - DS1K908911 - 26.01.2026
*Begin of insertion - HCOL_EXT - STF-851 - DS1K909096 - 06.02.2026
*&---------------------------------------------------------------------*
*& Form f_fill_gt_lfb1
*&---------------------------------------------------------------------*
*& Fetch "Payment Term"(LFB1-ZTERM) by Company Code & Vendor number in mass.
*& Then fill global table "GT_LFB1" with the data found
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*
FORM f_fill_gt_lfb1 .
  TYPES: BEGIN OF ty_knb1_key,
           kunnr TYPE kunnr,
           bukrs TYPE bukrs,
           zterm TYPE dzterm,
           guzte TYPE guzte,
         END OF ty_knb1_key.

  DATA: lt_knb1 TYPE STANDARD TABLE OF ty_knb1_key,
        lt_lfb1 TYPE STANDARD TABLE OF gty_lfb1_chk,
        lt_partner TYPE gtty_lfb1_chk.

*Initialization
  DATA(lt_mapped_header) = gt_mapped[].
  DATA(lt_mapped_items) = gt_mapped[].

* Build header table
  DELETE lt_mapped_header WHERE postingk_line <> 1.
  SORT lt_mapped_header BY recnumber postingk_line.

*  Build items table
  DELETE lt_mapped_items WHERE postingk_line = 1.
  SORT lt_mapped_items BY recnumber postingk_line.


  LOOP AT lt_mapped_header INTO DATA(ls_mapped_h).
    LOOP AT lt_mapped_items INTO DATA(ls_mapped_itm) WHERE recnumber = ls_mapped_h-recnumber.
      APPEND INITIAL LINE TO lt_partner ASSIGNING FIELD-SYMBOL(<lfs_lfb1>).
      <lfs_lfb1>-bukrs = ls_mapped_h-bukrs.
      <lfs_lfb1>-lifnr = CONV lifnr( ls_mapped_itm-saknr ).
    ENDLOOP.
  ENDLOOP.
  IF sy-subrc = 0.
    SORT lt_partner BY bukrs lifnr.
    DELETE ADJACENT DUPLICATES FROM lt_partner.

*   Fetch "Payment Term" by Company Code & Vendor Number
    SELECT lifnr, bukrs, zterm, guzte
      FROM lfb1
      INTO TABLE @lt_lfb1
      FOR ALL ENTRIES IN @lt_partner
      WHERE lifnr = @lt_partner-lifnr
        AND bukrs = @lt_partner-bukrs.
    IF sy-subrc <> 0.
*      No Vendor Master (Company Code) found
    ENDIF.

*   Fetch "Payment Term" by Company Code & Customer Number
    SELECT kunnr, bukrs, zterm, guzte
      FROM knb1
      INTO TABLE @lt_knb1
      FOR ALL ENTRIES IN @lt_partner
      WHERE bukrs = @lt_partner-bukrs
        AND kunnr = @lt_partner-lifnr.
    IF sy-subrc <> 0.
*      No Customer Master (Company Code) found
    ENDIF.

*   Fill global table "GT_LFB1" with:
    "Payment Term of Customer
    IF lt_knb1[] IS NOT INITIAL.
      gt_lfb1 =  VALUE #( FOR ls_wa IN lt_knb1 ( lifnr = ls_wa-kunnr
                                                 bukrs = ls_wa-bukrs
                                                 zterm = ls_wa-zterm
                                                 guzte = ls_wa-guzte ) ).
    ENDIF.

     "Payment Term of Vendor
     IF lt_lfb1[] IS NOT INITIAL.
        APPEND LINES OF lt_lfb1 TO gt_lfb1.
     ENDIF.
     SORT gt_lfb1 BY lifnr bukrs.

  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_payment_term_auto_upd
*&---------------------------------------------------------------------*
*& Check Payment Term automatic update
*&---------------------------------------------------------------------*
*&      --> GT_MAPPED
*&      --> P_MAPTABL
*&      --> GS_UNIQUE
*&---------------------------------------------------------------------*
FORM f_payment_term_auto_upd  TABLES it_mapped STRUCTURE zfi_map_mapped
                               USING iv_map_flg TYPE xfeld
                                     is_unique TYPE gtyp_unique.
  TYPES: BEGIN OF ty_lfb1_key,
           lifnr TYPE lifnr,
           bukrs TYPE bukrs,
         END OF ty_lfb1_key.

  DATA: ls_lfb1_key TYPE ty_lfb1_key,
        ls_error     TYPE gtyp_errors.

*Paste parameters to local variables
*  DATA(lt_mapped) = it_mapped[].  "
  DATA(ls_unique) = is_unique.    "Header
  DATA(lv_map_flg) = iv_map_flg.  "Map indicator

  LOOP AT it_mapped ASSIGNING FIELD-SYMBOL(<lfs_mapped>) WHERE  recnumber = ls_unique-recnumber
                                                          AND ( bukrs IS NOT INITIAL OR
                                                                saknr IS NOT INITIAL ).
    IF <lfs_mapped>-bukrs IS NOT INITIAL.
      ls_lfb1_key-bukrs = <lfs_mapped>-bukrs.
    ENDIF.
    IF <lfs_mapped>-saknr IS NOT INITIAL.
      ls_lfb1_key-lifnr = CONV lifnr( <lfs_mapped>-saknr ).
    ENDIF.
    IF ls_lfb1_key-lifnr IS NOT INITIAL AND
       ls_lfb1_key-bukrs IS NOT INITIAL.

*    Get Payment term of Vendor
      READ TABLE gt_lfb1 INTO DATA(ls_lfb1)
          WITH KEY lifnr = ls_lfb1_key-lifnr
                   bukrs = ls_lfb1_key-bukrs
          BINARY SEARCH.
      IF sy-subrc = 0.
*        Map it to the current item
        <lfs_mapped>-zterm = ls_lfb1-zterm.
*        Init
         CLEAR ls_lfb1_key-lifnr.
      ENDIF.
    ENDIF.
  ENDLOOP.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_fill_gt_t052
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_fill_gt_t052 .


  IF gt_lfb1[] IS NOT INITIAL.
    "Remove duplicate or blank Payment Terms
    DATA(lt_lfb1) =  gt_lfb1[].
    SORT lt_lfb1 BY zterm.
    DELETE ADJACENT DUPLICATES FROM lt_lfb1 COMPARING zterm.
    DELETE lt_lfb1 WHERE zterm = space.

    IF lt_lfb1[] IS NOT INITIAL.
      "Fetch Date Type by Payment Term
      SELECT zterm, zdart FROM t052
        INTO TABLE @gt_t052
        FOR ALL ENTRIES IN @gt_lfb1
        WHERE zterm = @gt_lfb1-zterm.
        IF sy-subrc = 0.
          SORT gt_t052 BY zterm.
        ENDIF.
    ENDIF.
  ENDIF.

ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_baseline_date_auto_upd
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*&      --> GT_MAPPED
*&      --> P_MAPTABL
*&      --> GS_UNIQUE
*&---------------------------------------------------------------------*
FORM f_baseline_date_auto_upd  TABLES it_mapped STRUCTURE zfi_map_mapped
                               USING iv_map_flg TYPE xfeld
                                     is_unique TYPE gtyp_unique.
  TYPES: BEGIN OF ty_baseline,
           bldat TYPE bldat,
           budat TYPE budat,
           zterm TYPE dzterm,
         END OF ty_baseline.

  DATA: ls_baseline TYPE ty_baseline,
        ls_error     TYPE gtyp_errors.

*Paste parameters to local variables
*  DATA(lt_mapped) = it_mapped[].  "
  DATA(ls_unique) = is_unique.    "Header
  DATA(lv_map_flg) = iv_map_flg.  "Map indicator

  LOOP AT it_mapped ASSIGNING FIELD-SYMBOL(<lfs_mapped>) WHERE ( bldat IS NOT INITIAL AND
                                                                 budat IS NOT INITIAL )
                                                            OR zterm <> space.
    IF <lfs_mapped>-bldat IS NOT INITIAL AND
       <lfs_mapped>-budat IS NOT INITIAL.
      ls_baseline = CORRESPONDING #( <lfs_mapped> ).
    ENDIF.

    IF <lfs_mapped>-zterm IS NOT INITIAL.
      ls_baseline-zterm = <lfs_mapped>-zterm.
    ENDIF.

    IF ls_baseline-bldat IS NOT INITIAL AND
       ls_baseline-budat IS NOT INITIAL AND
       ls_baseline-zterm IS NOT INITIAL.

      "Get Date Type by Payment term of Vendor
      READ TABLE gt_t052 INTO DATA(ls_t052)
          WITH KEY zterm = ls_baseline-zterm
          BINARY SEARCH.
      IF sy-subrc = 0.
        "Determine the Baseline Date
        CALL FUNCTION 'FI_BASELINEDATE_SET'
          EXPORTING
            i_bldat = ls_baseline-bldat
            i_budat = ls_baseline-budat
            i_cpudt = sy-datlo
            i_zdart = ls_t052-zdart
          IMPORTING
            e_zfbdt = <lfs_mapped>-zfbdt.
        IF sy-subrc <> 0.
*          CLEAR <lfs_mapped>-zfbdt.
        ENDIF.
      ENDIF.
      "Init
      CLEAR ls_baseline-zterm.
    ENDIF.
  ENDLOOP.

ENDFORM.
*End of insertion - HCOL_EXT - STF-851 - DS1K909096 - 06.02.2026
*Begin of insertion - HCOL_EXT - STF-794 - DS1K909481 - 17.03.2026
*--------------------------------------------------------------------*
* Form F_FETCH_IDMC_EXCEPT_LIST
*--------------------------------------------------------------------*
* Fetch list of IT Customers for whom duplicated entries are allowed
*--------------------------------------------------------------------*
FORM f_fetch_idmc_except_list.

    "Get list of Internal Order types in the scope of this specific logic
   SELECT * FROM tvarvc INTO TABLE @DATA(lt_tvarvc)
     WHERE name = @gc_r716_idmc.
   IF sy-subrc IS INITIAL.
     gr_idmc = VALUE #( FOR ls_tvarvc IN lt_tvarvc
                              ( sign   = ls_tvarvc-sign
                                option = ls_tvarvc-opti
                                low    = |{ CONV lifnr( ls_tvarvc-low )  ALPHA = IN }|
                                high   = |{ CONV lifnr( ls_tvarvc-high ) ALPHA = IN }|
                                ) ).

     DELETE gr_idmc WHERE sign = ' ' OR option = ' '.
   ENDIF.
ENDFORM.
*--------------------------------------------------------------------*
* Form F_SET_IDMC_INDICATOR
*--------------------------------------------------------------------*
* Set indicator to X in case multiple customer lines is allowed
*--------------------------------------------------------------------*
FORM f_set_idmc_indicator USING iv_customer TYPE char10
                          CHANGING cv_indic TYPE xfeld.

*Init
  CLEAR cv_indic.

  CHECK gr_idmc[] IS NOT INITIAL AND
        iv_customer IS NOT INITIAL.

  "Paste input parameter to local variable
  DATA(lv_customer) = CONV lifnr( iv_customer ).
  lv_customer = |{ lv_customer ALPHA = IN }|.

  IF lv_customer IN gr_idmc[].
    cv_indic = abap_true.
  ENDIF.

ENDFORM.
*End of insertion - HCOL_EXT - STF-794 - DS1K909481 - 17.03.2026
*Begin of replacement - HCOL_EXT - STF-1164 - DS2K923009
*--------------------------------------------------------------------*
* Form F_CONVERT_DATE_EXT_TO_IN
*--------------------------------------------------------------------*
* Convert Date from External to SAP internal format
*--------------------------------------------------------------------*
FORM f_convert_date_ext_to_in USING iv_date_ext TYPE csequence
                              CHANGING cv_date_in TYPE D.
  DATA: lv_date_i     TYPE tumls_date,
        lv_date_o     TYPE tumls_date.

  CHECK iv_date_ext IS NOT INITIAL.

"Paste parameters to local variables
  lv_date_i = iv_date_ext.
  DATA(lv_date_in) = cv_date_in.


      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
        EXPORTING
          date_in             = lv_date_i
          date_format_in      = 'DDMY'
          to_output_format    = 'X'
        IMPORTING
          date_out            = lv_date_o
        EXCEPTIONS
          illegal_date        = 1
          illegal_date_format = 2
          no_user_date_format = 3
          OTHERS              = 4.
      IF sy-subrc <> 0.
        FREE: lv_date_o.
      ENDIF.

      CALL FUNCTION '/SAPDMC/LSM_DATE_CONVERT'
        EXPORTING
          date_in             = lv_date_o
          date_format_in      = gv_date_fm_in
          to_output_format    = abap_false
          to_internal_format  = abap_true
        IMPORTING
          date_out            = lv_date_i
        EXCEPTIONS
          illegal_date        = 1
          illegal_date_format = 2
          no_user_date_format = 3
          OTHERS              = 4.
      IF sy-subrc <> 0.
        CLEAR lv_date_in.
      ELSE.
        lv_date_in = lv_date_i.
      ENDIF.

*Return of subroutine
    cv_date_in = lv_date_in.

ENDFORM.
*--------------------------------------------------------------------*
* Form F_CHECK_N_UPDATE_BUKRS
*--------------------------------------------------------------------*
* Add leading zero in case company code is a numerical value
*--------------------------------------------------------------------*
FORM f_check_n_update_bukrs CHANGING cv_bukrs TYPE bukrs.

  DATA lv_bukrs TYPE numc4.

  CHECK cv_bukrs IS NOT INITIAL AND cv_bukrs CO ' 0123456789'.

  lv_bukrs = cv_bukrs.
  cv_bukrs = lv_bukrs.

ENDFORM.
*End of replacement - HCOL_EXT - STF-1164 - DS2K923009
