*&----------------------------------------------------------------------
*&  FM            : ZPRINT_DUNNING_NOTICE_SF
*&  Title         : Relance client FI
*&  Author        : Yves Savang (YSAV_EXT)
*&  Creation Date : 19.05.2020
*&----------------------------------------------------------------------
*& Purpose of this function module
*& -----------------------
*&
*&
*&
*&**********************************************************************
************************************************************************
* Revision History
************************************************************************
*&---------------------------------------------------------------------*
*& Author        | Date Changed | Reference / Description
*&---------------------------------------------------------------------*
*& YSAV_EXT      | 19.05.2020   | DCR3196: added custom logic for
*&               |              | language management of SMARTFORMS
*&               |              | Ref.: YSAV2020_05_19
*&---------------------------------------------------------------------*

FUNCTION zprint_dunning_notice_sf.
*"----------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_MAHNV) LIKE  MAHNV STRUCTURE  MAHNV
*"     VALUE(I_F150V) LIKE  F150V STRUCTURE  F150V
*"     VALUE(I_F150D2) LIKE  F150D2 STRUCTURE  F150D2 OPTIONAL
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"     VALUE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     VALUE(I_UPDATE) TYPE  C DEFAULT SPACE
*"     VALUE(I_MOUT) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_OFI) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  TABLES
*"      T_MHND STRUCTURE  MHND
*"      T_FIMSG STRUCTURE  FIMSG OPTIONAL
*"  CHANGING
*"     VALUE(E_COMREQ) LIKE  BOOLE-BOOLE
*"  EXCEPTIONS
*"      PARAM_ERROR
*"      ACCNT_BLOCK
*"----------------------------------------------------------------------
  DATA: langu     LIKE sy-langu,   "Language of the master record
        lang2     LIKE sy-langu,   "Language of the form (second guess)
        incl_item LIKE boole-boole, "include item in dunning letter?
        incl_mhnk LIKE boole-boole,
        i_itcpp   LIKE itcpp,          "Sapscript return structure
        h_msgno   LIKE sy-msgno,
        h_archive_index   LIKE toa_dara,
        h_archive_params  LIKE arc_params.

  DATA:  control_parameters TYPE ssfctrlop,
         mail_appl_obj TYPE swotobjid,
         mail_recipient TYPE swotobjid,
         mail_sender TYPE swotobjid,
         output_options TYPE ssfcompop,
         user_settings TYPE tdbool,
         t_fimsgsf TYPE ty_fimsg, h_fimsgsf LIKE fimsg.
  DATA: document_output_info TYPE ssfcrespd,
        job_output_info TYPE ssfcrescl,
        job_output_options TYPE ssfcresop.

* Datendeklaration
* * (BOR), zum Senden per Fax
  DATA:
        recipient      TYPE swc_object,
        sender         TYPE swc_object,
        recipient_tab  TYPE swc_object OCCURS 0 WITH HEADER LINE,
        folder         TYPE swc_object,
        BEGIN OF sofmfol_key,
            foldertype   LIKE sofm-foltp,
            folderyear   LIKE sofm-folyr,
            foldernumber LIKE sofm-folno,
            type         LIKE sofm-doctp,
            year         LIKE sofm-docyr,
            number       LIKE sofm-docno,
            forwarder    LIKE soub-usrnam,
        END OF sofmfol_key,
        bor_key        LIKE swotobjid-objkey,
        address_string LIKE soxna-fullname,
        ld_send_per_mail LIKE boole-boole.

  i_itcpo-tdprogram = sy-repid.
  CLEAR finaa.                                              "1861624
* init the log tables
  CALL FUNCTION 'FI_MESSAGE_INIT'.

* set the enable flag for the open fi interface
  use_ofi = i_ofi.

* init the print variable Print Structure and archive defaults
  f150d2           = i_f150d2.
  h_archive_index  = space.
  h_archive_params = space.

* init ddic structures for printing and reading
  PERFORM init_print USING i_mhnk i_f150v.

* log the beginning of the dunning print
  IF i_update = 'X'. h_msgno = '458'. ELSE. h_msgno = '459'. ENDIF.
  IF 1 = 0. MESSAGE s458. ENDIF.
  IF 1 = 0. MESSAGE s459. ENDIF.
  IF i_mhnk-koart = 'D'.
    PERFORM log_msg USING h_msgno i_mhnk-koart i_mhnk-kunnr space space.
  ELSE.
    PERFORM log_msg USING h_msgno i_mhnk-koart i_mhnk-lifnr space space.
  ENDIF.

* check the mhnk and mhnd entries if item is to be dunned
  PERFORM check_dunning_data TABLES   t_mhnd
                             USING    i_mhnk
                             CHANGING incl_mhnk.
*  CHECK INCL_MHNK = 'X'.
  IF incl_mhnk EQ space.
    RAISE accnt_block.
  ENDIF.

* read all necessary customizing information
  CALL FUNCTION 'GET_DUNNING_CUSTOMIZING'
    EXPORTING
      i_mhnk            = i_mhnk
    IMPORTING
      e_t001            = t001
      e_t047            = t047
      e_t047a           = t047a
      e_t047b           = t047b
      e_t047c           = t047c
      e_t047d           = t047d
      e_t047e           = t047e
      e_t047i           = t047i
      e_t056z           = t056z
      e_t021m           = t021m
    CHANGING
      c_f150d           = f150d
    EXCEPTIONS
      param_error_t001  = 1
      param_error_t047  = 2
      param_error_t047a = 3
      param_error_t047b = 4
      param_error_t047d = 5
      param_error_t047e = 6
      OTHERS            = 7.
  IF sy-subrc <> 0.
    PERFORM log_symsg.
    RAISE param_error.
  ENDIF.

* read all the necessary data for customers or vendors
  CALL FUNCTION 'GET_DUNNING_DATA_CUST_VEND'
    EXPORTING
      i_t001  = t001
      i_mhnk  = i_mhnk
    IMPORTING
      e_adrs  = adrs
      e_uadrs = *adrs
      e_sadr  = sadr
      e_t001s = t001s
      e_fsabe = fsabe
      e_langu = langu
      e_kna1  = kna1
      e_lfa1  = lfa1
      e_knb1  = knb1
      e_lfb1  = lfb1
      e_knb5  = knb5
      e_lfb5  = lfb5
    TABLES
      t_mhnd  = t_mhnd
    CHANGING
      c_f150d = f150d
    EXCEPTIONS
      OTHERS  = 0.

* sort the mhnd entries by the values in t021m.
  CALL FUNCTION 'SORT_MHND'
    EXPORTING
      i_t021m = t021m
    TABLES
      t_mhnd  = t_mhnd
    EXCEPTIONS
      OTHERS  = 0.
* calculate the due date of the dunning notice regarding holidays
  PERFORM calculate_holidays   USING    i_mhnk t047a t047b
                               CHANGING f150d.
* complete f150d with previus calculated values
  PERFORM complete_f150d       USING    i_mhnk t001
                               CHANGING f150d.
* init the update information
  PERFORM init_account_update  TABLES   updbel
                               USING    i_mhnk t047 knb1 lfb1
                               CHANGING updkto updver.
* Userexit 001 determine output method. This user exit should not be
* used anymore. Use Open FI Process 00001040 to determine output
  PERFORM exit_001_para(sapf150d) USING    kna1 knb1
                                           lfa1 lfb1 i_mhnk t047e
                                  CHANGING finaa.
* Open FI Interface determine output method and save in finaa
  PERFORM ofi_determine_output    USING    kna1 knb1 lfa1 lfb1
                                           i_mhnk i_f150d2 t047e i_ofi
                                           i_update
                                  CHANGING finaa i_itcpo
                                           h_archive_index
                                           h_archive_params.
* determine the output device and test availability
  PERFORM determine_output     USING    i_mhnk
                               CHANGING finaa.
* complete the output information depending on output message
  PERFORM complete_output_info USING    t001 adrs sadr fsabe t047i langu
                                          CHANGING finaa i_itcpo itcfx.
* fill printing/fax/mail-relevant parameters for smartforms call
  PERFORM fill_smartforms_system_param  USING  f150v t047e
                                        finaa
                               CHANGING i_itcpo
                                        control_parameters
                                        mail_sender
                                        mail_recipient
                                        mail_appl_obj
                                        ld_send_per_mail.
  MOVE-CORRESPONDING i_itcpo TO output_options.
  MOVE-CORRESPONDING i_itcpo TO i_itcpp.                    "1823402
  control_parameters-preview = i_itcpo-tdpreview.

* create remittance advice in
  PERFORM create_remadv       TABLES   t_mhnd
                              USING    i_update i_mhnk t047b t047e
                              CHANGING i_mhnk-avsid.

* init the payment form
  PERFORM init_payment_struct USING     finaa t047e
                              CHANGING  paymo paymi.

  LOOP AT t_mhnd.
*   check wether the item should be include in the dunning notice or not
    PERFORM check_item           USING    t047b i_mhnk t_mhnd
                                 CHANGING incl_item.

*   init esr procedure
    PERFORM init_esr_line        CHANGING f150d_esr.
    IF incl_item = 'X' AND ( t_mhnd-mahns > 0 OR t_mhnd-mahnn > 0 ).
      PERFORM add_updbel   TABLES updbel USING t_mhnd.
    ENDIF.
    IF t_mhnd-xzins = 'X' OR i_mhnk-xzins = 'X'.
      t_mhnd-zsbtr = 0.
      t_mhnd-wzsbt = 0.
      MODIFY t_mhnd.
    ENDIF.
  ENDLOOP.

* calculate and write the dunning charges if applicable
  IF i_mhnk-gmvdt IS INITIAL.
    PERFORM calc_dunning_charges   TABLES   sumtab
                                   USING    t001 t047c
                                   CHANGING f150d.
  ENDIF.
* check the currency's and patch saltab and sumtab if applicable
  PERFORM check_currency           TABLES   saltab sumtab
                                   USING    t001
                                   CHANGING f150d.

* fill table sumtab for form fill_payment_struct                "1015305
  LOOP AT t_mhnd.                                           "1015305
    IF t_mhnd-xzalb <> space OR t_mhnd-mansp <> space.      "1015305
      CONTINUE.                                             "1015305
    ENDIF.                                                  "1015305
    CLEAR sumtab.                                           "1015305
    sumtab-waers = t_mhnd-waers.                            "1015305
    sumtab-wrshb = t_mhnd-wrshb.                            "1015305
    sumtab-dmshb = t_mhnd-dmshb.                            "1015305
    sumtab-wzsbt = t_mhnd-wzsbt.                            "1015305
    sumtab-zsbtr = t_mhnd-zsbtr.                            "1015305
    IF t_mhnd-xfael = 'X'.                                  "1015305
      sumtab-ffshb = t_mhnd-wrshb.                          "1015305
      sumtab-fhshb = t_mhnd-dmshb.                          "1015305
    ENDIF.                                                  "1015305
    COLLECT sumtab.                                         "1015305
  ENDLOOP.                                                  "1015305
* fill the amount field only if one currency is in use          "1029991
  READ TABLE sumtab INDEX 1.                                "1029991
  IF sy-tfill = 1.                                          "1029991
    f150d-sufpf = sumtab-ffshb.                             "1029991
  ENDIF.                                                    "1029991

* get all the necessary ESR information if applicable
  IF NOT t047e-zlsch IS INITIAL.                            "1294091
    PERFORM get_esr_information    TABLES   t_mhnd
                                   USING    i_mhnk f150d
                                   CHANGING bnka sadr f150d_esr.
  ENDIF.                                                    "1294091

* fill the structure for payment forms
  PERFORM fill_payment_struct TABLES   t_mhnd sumtab
                              USING    finaa i_f150v f150d t047e
                                       i_mhnk adrs
                              CHANGING paymi paymo.

  IF NOT t047e-zlsch IS INITIAL AND NOT paymo-esrnr IS INITIAL. "1029991
    f150d_esr-mtein =  paymo-esrnr.  f150d_esr-mkodz =  paymo-mkodz.
    f150d_esr-mbetr =  paymo-mbetr.  f150d_esr-mrefn =  paymo-mrefn.
  ENDIF.                                                    "1029991

* get name of dunning form
  DATA   fm_name TYPE rs38l_fnam.
  DATA   formular_name TYPE tdsfname.
  formular_name = t047e-fornr.

  CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
       EXPORTING  formname           = formular_name
*                 variant            = ' '
*                 direct_call        = ' '
       IMPORTING  fm_name            = fm_name
       EXCEPTIONS no_form            = 1
                  no_function_module = 2
                  OTHERS             = 3.
  IF sy-subrc <> 0.
*   error handling
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    EXIT.
  ENDIF.

  DATA sfparam LIKE sfparam.

* put smartforms-interface data in global memory, the form gets it with
* function call.
  gb_sf_testprint = space.
  IF i_mahnv-xmpri = space AND i_update = space.
    gb_sf_testprint = 'X'.
  ENDIF.

  gs_sf_mhnk      = i_mhnk.
  gs_sf_fsabe     = fsabe.
  gs_sf_t047      = t047.
  gs_sf_t047b     = t047b.
  gs_sf_t047c     = t047c.
  gs_sf_t047i     = t047i.
  gs_sf_t056z     = t056z.
  gs_sf_t001      = t001.
  gs_sf_adrs      = adrs.
  gs_sf_uadrs     = *adrs.
  gs_sf_adrnr     = adrnr.
  gs_sf_uadrnr    = uadrnr.
  gs_sf_knb5      = knb5.
  gs_sf_lfb5      = lfb5.
  gt_sf_mhnd[]    = t_mhnd[].
  g_sf_langu      = langu.
  g_sf_lang2      = lang2.
  gs_sf_f150d     = f150d.
  gs_sf_f150d2    = f150d2.
  gs_sf_f150d_esr = f150d_esr.
  gs_sf_paymi     = paymi.
  gs_sf_paymo     = paymo.


* The following statement is equivalent to:  sfparam-content = i_mhnk.
  CLASS cl_abap_container_utilities DEFINITION LOAD.
  CALL METHOD cl_abap_container_utilities=>fill_container_c
    EXPORTING
      im_value               = i_mhnk
    IMPORTING
      ex_container           = sfparam-content
    EXCEPTIONS
      illegal_parameter_type = 1
      OTHERS                 = 2.


*** BEGIN OF YSAV2020_05_19 ++
*  control_parameters-langu       = langu.
  DATA:
    lv_langu TYPE langu,
    lv_langu_iso TYPE t002-laiso.

  CALL FUNCTION 'CONVERT_SAP_LANG_TO_ISO_LANG' "Convert two-digit ISO language -> one-digit SAP language key
    EXPORTING
      input = langu                    "
    IMPORTING
      output = lv_langu_iso                    "
    EXCEPTIONS
      unknown_language = 1.        "

  SELECT SINGLE zoutput1 INTO lv_langu
    FROM zallca015t_01
    WHERE zcode = 'COR008'
          AND zdomain = 'FI'
          AND zdata = 'DUNN_LANGU'
          AND zinput1 = i_mhnk-bukrs
          AND zinput2 = lv_langu_iso.
  IF sy-subrc EQ 0.

    control_parameters-langu = lv_langu.
  ELSE.
    SELECT SINGLE zoutput1 INTO lv_langu
    FROM zallca015t_01
    WHERE zcode = 'COR008'
          AND zdomain = 'FI'
          AND zdata = 'DUNN_LANGU'
          AND zinput1 = i_mhnk-bukrs
          AND zinput2 = '*'.
    IF sy-subrc EQ 0.
      control_parameters-langu = lv_langu.
    ENDIF.
  ENDIF.
*** END OF YSAV2020_05_19 ++

  IF ld_send_per_mail = 'X'.
* do not mail dunning notice out of SF, return in OTF-Format then send
    control_parameters-getotf ='X'.
  ENDIF.

  control_parameters-no_dialog = 'X'.
  CALL FUNCTION fm_name
    EXPORTING
      archive_index        = h_archive_index
      archive_parameters   = h_archive_params
      control_parameters   = control_parameters
      output_options       = output_options
      mail_appl_obj        = mail_appl_obj
      mail_recipient       = mail_recipient
      mail_sender          = mail_sender
      user_settings        = ' '
      is_sfparam           = sfparam
    IMPORTING
      document_output_info = document_output_info
      job_output_info      = job_output_info
      job_output_options   = job_output_options
      e_fimsg              = t_fimsgsf
    EXCEPTIONS
      formatting_error     = 1
      internal_error       = 2
      send_error           = 3
      user_canceled        = 4
      OTHERS               = 5.
  IF sy-subrc <> 0.
*   error handling
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

  IF sy-subrc = 0 AND ld_send_per_mail = 'X'.  " begin note 1397335
    DATA: gt_text_mail LIKE soli OCCURS 3 WITH HEADER LINE,
          gd_text_existing TYPE c,
          lt_hotfdata LIKE itcoo  OCCURS 1 WITH HEADER LINE,
          ld_hanswer  TYPE c,  ld_hformat(10) TYPE c.

* check if text is in SO10 and fill it in gt_text_mail
    PERFORM check_mail_text TABLES gt_text_mail
    USING langu gd_text_existing.
* convert dunning notice:
    LOOP AT job_output_info-otfdata INTO lt_hotfdata.
      APPEND lt_hotfdata.
    ENDLOOP.

    IF NOT i_itcpo-tdpreview IS INITIAL AND sy-batch IS INITIAL.
      i_itcpp-tdnoprint = 'X'.
      CALL FUNCTION 'DISPLAY_OTF'
        EXPORTING
          control = i_itcpp
        IMPORTING
          RESULT  = i_itcpp
        TABLES
          otf     = lt_hotfdata
        EXCEPTIONS
          OTHERS  = 1.

      CALL FUNCTION 'CORRESPONDENCE_POPUP_EMAIL'
        EXPORTING
          i_intad   = finaa-intad
          i_cc      = finaa-intad_cc                        "2201838
          i_bcc     = finaa-intad_bcc                       "2201838
          x_show_cc = 'X'                                   "2201838
        IMPORTING
          e_answer  = ld_hanswer
          e_intad   = finaa-intad
          e_cc      = finaa-intad_cc                        "2201838
          e_bcc     = finaa-intad_bcc                       "2201838
        EXCEPTIONS
          OTHERS    = 1.
    ENDIF.

    IF ld_hanswer = space OR ld_hanswer = 'J'.
      ld_hformat = finaa-textf.
      IF ld_hformat IS INITIAL.
        ld_hformat = 'PDF'.                 "PDF as Default
      ENDIF.
      DATA : lt_solix_dummy TYPE solix_tab, ld_error.
      REFRESH lt_solix_dummy[].
      gd_lifnr_last = i_mhnk-lifnr.  " for error message if mail fails
      gd_kunnr_last = i_mhnk-kunnr.
      PERFORM send_mail_with_attachm TABLES lt_hotfdata
                                            lt_solix_dummy gt_text_mail
                                     USING  ' ' finaa fsabe-usrnam
                                            i_itcpo
                                     CHANGING ld_error.
      IF ld_error = space.
        IF i_itcpo-tdarmod CA '3' AND i_update = 'X'.       "1465759
          CALL FUNCTION 'CONVERT_OTF_AND_ARCHIVE'
            EXPORTING
              arc_p  = h_archive_params
              arc_i  = h_archive_index
            TABLES
              otf    = lt_hotfdata
            EXCEPTIONS
              OTHERS = 1.
          IF sy-subrc <> 0.
            DATA: h_fimsg LIKE fimsg.
*           log the message with the message handler
            h_fimsg-msgid = sy-msgid. h_fimsg-msgty = 'S'.
            h_fimsg-msgno = sy-msgno.
            h_fimsg-msgv1 = sy-msgv1. CONDENSE h_fimsg-msgv1.
            h_fimsg-msgv2 = sy-msgv2. CONDENSE h_fimsg-msgv2.
            h_fimsg-msgv3 = sy-msgv3. CONDENSE h_fimsg-msgv3.
            h_fimsg-msgv4 = sy-msgv4. CONDENSE h_fimsg-msgv4.
            CALL FUNCTION 'FI_MESSAGE_COLLECT'
              EXPORTING
                i_fimsg       = h_fimsg
                i_xappn       = 'X'
              EXCEPTIONS
                msgid_missing = 1
                msgno_missing = 2
                msgty_missing = 3
                OTHERS        = 4.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.   " end note note 1397335

  LOOP AT t_fimsgsf INTO h_fimsgsf.
    CALL FUNCTION 'FI_MESSAGE_COLLECT'
      EXPORTING
        i_fimsg       = h_fimsgsf
        i_xappn       = 'X'
      EXCEPTIONS
        msgid_missing = 1
        msgno_missing = 2
        msgty_missing = 3
        OTHERS        = 4.
  ENDLOOP.

  IF finaa-nacha = '1'.
* print attached payment media:
    CALL FUNCTION 'PAYMENT_MEDIUM_PRINT'
      EXPORTING
        i_paymo          = paymo
        i_itcpo          = itcpo
        i_language       = langu
        i_xopen          = 'X'                              "1463922
        i_archive_index  = h_archive_index                  "1377587
        i_archive_params = h_archive_params                 "1377587
      EXCEPTIONS
        OTHERS           = 0.
  ENDIF.

* update dunning data in master and item recors
  PERFORM update_data TABLES updbel USING i_update i_mhnk updkto updver.

* request a commit work from caller after 10 dunning notices,
* for email direct here after each email                      "923289
  IF updcnt > 10 OR finaa-nacha ='I'.                       "923289
    updcnt   = 0.
    e_comreq = 'X'.
  ENDIF.
  updcnt = updcnt + 1.

* log the apropriate messages
  IF i_mout = 'X'.
    IF NOT sy-batch IS INITIAL.
      CALL FUNCTION 'FI_MESSAGE_PROTOCOL'
        EXCEPTIONS
          no_message = 1
          not_batch  = 2
          OTHERS     = 3.
    ELSE.
      CALL FUNCTION 'FI_MESSAGE_PRINT'
        EXPORTING
          i_xausn = 'X'
          i_comsg = 0
        EXCEPTIONS
          OTHERS  = 0.
    ENDIF.
  ENDIF.
  IF t_fimsg IS REQUESTED.
    CALL FUNCTION 'FI_MESSAGE_GET'
      TABLES
        t_fimsg    = t_fimsg
      EXCEPTIONS
        no_message = 1
        OTHERS     = 2.
  ENDIF.
ENDFUNCTION.

* converted from form open_dunning_form
* fill parameters for smart-form call: printer/fax/net/spool-id
FORM fill_smartforms_system_param USING i_f150v  LIKE f150v
                                i_t047e          LIKE t047e
                                i_finaa          LIKE finaa
                       CHANGING e_itcpo          LIKE itcpo
                                e_control_parameters TYPE ssfctrlop
                    mail_sender TYPE swotobjid
                    mail_recipient TYPE swotobjid
                    mail_appl_obj TYPE swotobjid
                    e_send_per_mail LIKE boole-boole.

  DATA: i_repid LIKE sy-repid.
  CASE i_finaa-nacha.
    WHEN '1'.                          " Print
      i_repid = sy-repid.
* append the current dunning notice to a previous opened print job
      READ TABLE lsttab WITH KEY i_t047e-listn.
      IF sy-subrc = 0 AND
        e_itcpo-tdimmed = ' ' AND                           "2285644
        e_itcpo-tdfinal = ' '.                              "2285644
        e_itcpo-tdnewid = space.
      ELSE.
        e_itcpo-tdnewid = 'X'.
        lsttab-listn = i_t047e-listn.
        APPEND lsttab.
      ENDIF.
      CONCATENATE i_f150v-laufi i_f150v-laufd+2(6)
        INTO e_itcpo-tdsuffix2.
      e_itcpo-tddataset = i_t047e-listn.
      e_control_parameters-device = 'PRINTER'.
    WHEN '2'.                          " Fax
      DATA:     i_fornr LIKE t047e-fornr.
      i_repid = sy-repid.
* always start a new print job for fax
* check if alternate form is to be used via finaa
      IF i_finaa-fornr <> space.
        i_fornr = i_finaa-fornr.
      ELSE.
        i_fornr = i_t047e-fornr.
      ENDIF.
      e_itcpo-tdschedule = i_finaa-tdschedule.
      e_itcpo-tdteleland = i_finaa-tdteleland.
      e_itcpo-tdtelenum  = i_finaa-tdtelenum.
      e_itcpo-tdfaxuser  = i_finaa-tdfaxuser.
      e_itcpo-tddataset  = i_t047e-listn.
      e_itcpo-tdsuffix1  = 'FAX'.
      CONCATENATE i_f150v-laufi i_f150v-laufd+2(6)
        INTO e_itcpo-tdsuffix2.
      e_itcpo-tdnewid    = 'X'.
      e_control_parameters-device    = 'TELEFAX'.
      e_control_parameters-no_dialog = 'X'.
*  PERFORM PRINT_RECEIVER_COVER_SHEET USING I_ARCHIVE_INDEX
*                                           I_FINAA I_LANGU.
      PERFORM create_bor USING 'F' i_finaa
                            CHANGING mail_sender mail_recipient
                                                 mail_appl_obj.

    WHEN 'I'.                          " Netz/ e-mail
      i_repid = sy-repid.
      e_send_per_mail = 'X'.
      e_control_parameters-device = 'PRINTER'.
    WHEN OTHERS.
  ENDCASE.
ENDFORM.                    "fill_smartforms_system_param


*---------------------------------------------------------------------*
*       FORM create_bor                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FAX_OR_MAIL                                                   *
*  -->  I_FINAA                                                       *
*  -->  SENDER_ID                                                     *
*  -->  RECIPIENT_ID                                                  *
*  -->  APPL_OBJECT_ID                                                *
*---------------------------------------------------------------------*
FORM create_bor USING fax_or_mail TYPE c    "F for Fax or U for Internet
                      i_finaa TYPE finaa
                CHANGING   sender_id      TYPE swotobjid
                           recipient_id   TYPE swotobjid
                           appl_object_id TYPE swotobjid.
  DATA:  sender         TYPE swc_object,
         recipient      TYPE swc_object,
         recipient_tab  TYPE swc_object OCCURS 0 WITH HEADER LINE,
         folder         TYPE swc_object,
               BEGIN OF sofmfol_key,
            foldertype   LIKE sofm-foltp,
            folderyear   LIKE sofm-folyr,
            foldernumber LIKE sofm-folno,
            type         LIKE sofm-doctp,
            year         LIKE sofm-docyr,
            number       LIKE sofm-docno,
            forwarder    LIKE soub-usrnam,
        END OF sofmfol_key,
         bor_key        LIKE swotobjid-objkey,
         address_string LIKE soxna-fullname,
         address_fax_or_mail(130).
  TABLES soud.
* Deklaration eines Containers
  swc_container container.

  IF fax_or_mail = 'F'.
    CONCATENATE i_finaa-tdteleland i_finaa-tdtelenum INTO
      address_fax_or_mail.
  ELSEIF fax_or_mail = 'U'.
    address_fax_or_mail = i_finaa-intad.
  ENDIF.
************************************************************************
*                    Sender (BOR-Objekt-ID)                            *
************************************************************************

* Objektreferenz auf ein RECIPIENT-Objekt erzeugen
  swc_create_object sender 'RECIPIENT' space.
* Container leeren
  swc_clear_container container.
* Adresse (aufrufender interner Benutzer)
  swc_set_element container 'AddressString' sy-uname.
* Adreßtyp (interner Benutzer)
  swc_set_element container 'TypeId' 'B'.
* Aufruf der Methode RECIPIENT.FindAddress
  swc_call_method sender 'FindAddress' container.
* Ausgabe der zur Ausnahme gehörigen Fehlermeldung
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno.
  ENDIF.
* Ermittlung der BOR-Objekt-ID
  swc_object_to_persistent sender sender_id.

************************************************************************
*                   Empfänger (BOR-Objekt-ID)                          *
************************************************************************

* Objektreferenz auf ein RECIPIENT-Objekt erzeugen
  swc_create_object recipient 'RECIPIENT' space.
* Container leeren
  swc_clear_container container.
* Importparameter: Adreßtyp (FAX)
  swc_set_element container 'TypeId' fax_or_mail. "U für Mail, F für Fax
* Importparameter: FAX-Nummer
* MOVE: LAND   TO ADDRESS_STRING,
  MOVE    address_fax_or_mail TO address_string.
  swc_set_element container 'AddressString' address_string.
* Aufruf der Methode RECIPIENT.CreateAddress
  swc_call_method recipient 'CreateAddress' container.
* Ausgabe der zur Ausnahme gehörigen Fehlermeldung
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE 'E' NUMBER sy-msgno.
  ENDIF.
* Ermittlung der BOR-Objekt-ID
  swc_object_to_persistent recipient recipient_id.


************************************************************************
*                 Anwendungsobjekt (BOR-Objekt-ID)                     *
************************************************************************

* Dieser Parameter (MAIL_APPL_OBJECT) sollte mit der BOR-Objekt-ID
* des Anwendungsobjekts (z.B. Rechnung, Bestellung), von dem aus
* das Senden initiiert wird, gefüllt werden. Beim Senden wird dieses
* Anwendungsobjekt automatisch mit dem Dokument verknüpft.
* In diesem Beispiel wird als Anwendungsobjekt-ID die BOR-ID des
* Eingangs des Reportaufrufers genommen.

* Lesen der Eingangs-ID des Aufrufers
  SELECT SINGLE * FROM soud WHERE sapnam LIKE sy-uname
      AND deleted = ' '.
  IF sy-subrc NE 0.
* Aufrufer besitzt kein Office => wird angelegt
    CALL FUNCTION 'SO_USER_AUTOMATIC_INSERT'
      EXPORTING
        sapname        = sy-uname
      EXCEPTIONS
        no_insert      = 1
        sap_name_exist = 2
        x_error        = 3
        OTHERS         = 4.
    IF sy-subrc NE 0.
*   Office konnte nicht angelegt werden: Inbox-ID = SPACE
      CLEAR soud.
    ELSE.
* * Neuer Versuch: Lesen der Eingangs-ID des Aufrufers
      SELECT SINGLE * FROM soud WHERE sapnam LIKE sy-uname AND
      deleted = ' '.
    ENDIF.
  ENDIF.

* Anlegen eines Anwendungsobjekts (hier vom Typ SOFMFOL)
  CLEAR sofmfol_key.
  sofmfol_key-type   = 'FOL'.
  sofmfol_key-year   = soud-inbyr.
  sofmfol_key-number = soud-inbno.
  bor_key = sofmfol_key.
  IF NOT bor_key IS INITIAL.
    swc_create_object folder 'SOFMFOL' bor_key.
    IF sy-subrc = 0.
* * Ermittlung der BOR-Objekt-ID
      swc_object_to_persistent folder appl_object_id.
      IF sy-subrc NE 0.
        CLEAR appl_object_id.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR appl_object_id.
  ENDIF.
ENDFORM.                    "create_bor
