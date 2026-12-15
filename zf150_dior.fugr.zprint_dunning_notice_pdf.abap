FUNCTION ZPRINT_DUNNING_NOTICE_PDF.
*"--------------------------------------------------------------------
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
*"--------------------------------------------------------------------
*----------------------------------------------------------------------*
* PDF Form CONVERSION FOR : PRINT_DUNNING_NOTICE_PDF                   *
* Author                  : Kishore MVR (C5056320)                     *
* Date                     : 30/08/2004                                 *
* Program description     : Modified Function Module for printing the  *
*                           Dunning forms                              *
* Form Name               : F150_DUNN_SF                               *
*----------------------------------------------------------------------*
  DATA: langu     LIKE sy-langu,   "Language of the master record
        lang2     LIKE sy-langu,   "Language of the form (second guess)
        incl_item LIKE boole-boole, "include item in dunning letter?
        incl_mhnk LIKE boole-boole,
        i_itcpp   LIKE itcpp,          "Sapscript return structure
        h_msgno   LIKE sy-msgno,
        h_archive_index   LIKE toa_dara,
        h_archive_params  LIKE arc_params.

  Data: Fp_docparams type Sfpdocparams.                         "1460038
*************** Start of PDF Conversion, Date:19/07/2004, I029678
* Declarations.
  Data: lv_form_name       type fpname,
        lv_fm_name         type funcname,
        ls_fp_outputparams type sfpoutputparams,
        lp_cx_root         type ref to cx_root,
        lv_error_mssg      type string.
  statics ls_fp_outputparams_last type sfpoutputparams.
  STATICS first_call TYPE BOOLEAN VALUE 'X'.                    "2285644

  Data: lv_show_interest   type tdbool,
        lv_incl_item       type boole_d,
        lv_smschl_before   type mschl_mhnd,
        lth_mhnd type FIN_F150_DUNN_SF_T_MHND_PDF with header line, "1674958
        LS_SUMTAB          like sumtab,
        LT_SUMTAB          like sumtab occurs 0,
        LT_SALTAB          like FIN_F150_DUNN_SALTAB_PDF occurs 0,
        LS_SALTAB          like FIN_F150_DUNN_SALTAB_PDF,
        lv_recnt           like sy-tabix,
        lv_recs            type boole_d.

  Data: ls_t040a type t040a,
        ls_bkpf  type bkpf,
        ls_bseg  type bseg,
        ls_bsec  type bsec.
*************** End of PDF Conversion, Date:19/07/2004, I029678
  Data: Ld_answer      type c,                                  "1460038
        Lb_send        type c,                                  "1460038
        Lb_archive     type c,                                  "1554240
        Ld_device      type Tddevice,                           "1460038
        Lt_mail_recip  type table of Somlreci1,                 "1460038
        Lt_fax_recip   type table of Somlreci1,                 "1460038
        Ls_dkadr       type Dkadr,                              "1460038
        Ld_sender      type So_rec_ext,                         "1460038
        Ld_sender_type type So_adr_typ,                         "1460038
        Ls_message     type Balmt,                              "1460038
        Lt_messages    type standard table of Balmt,            "1460038
        Ls_formoutput  type Fpformoutput.                       "1460038

  i_itcpo-tdprogram = sy-repid.
  CLEAR finaa.                                                  "1861624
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
* fill printing/fax/mail-relevant parameters for pdf call       "1460038
  Perform Fill_pdf_system_param tables Lt_mail_recip            "1460038
                                       Lt_fax_recip             "1460038
                                using  F150v T047e              "1460038
                                changing Finaa I_itcpo Ld_sender"1460038
                                         Ld_sender_type.        "1460038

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
    IF incl_item = 'X'.
      PERFORM add_updbel   TABLES updbel USING t_mhnd.
    ENDIF.
    IF t_mhnd-xzins = 'X' OR i_mhnk-xzins = 'X'.                "1890184
      t_mhnd-zsbtr = 0.                                         "1890184
      t_mhnd-wzsbt = 0.                                         "1890184
      modify t_mhnd.                                            "1890184
    ENDIF.                                                      "1890184
  ENDLOOP.

* calculate and write the dunning charges if applicable
  IF i_mhnk-gmvdt IS INITIAL.
    PERFORM calc_dunning_charges   TABLES   sumtab
                                   USING    t001 t047c
                                   CHANGING f150d.
************ Start of PDF Conversion : Insert : Date:19/07/2004, I029678
    IF NOT SUMTAB-WAERS IS INITIAL.                             "1296772
      COLLECT SUMTAB into LT_SUMTAB.
    ENDIF.                                                      "1296772
************ End   of PDF Conversion : Insert : Date:19/07/2004, I029678

  ENDIF.
* check the currency's and patch saltab and sumtab if applicable
  PERFORM check_currency           TABLES   saltab sumtab
                                   USING    t001
                                   CHANGING f150d.

* get name of dunning form

************ Start of PDF Conversion : Insert: Date:19/07/2004, I029678

* Move the form name to the function Module
  lv_form_name = t047e-fornr.

************ End   of PDF Conversion : Insert: Date:19/07/2004, I029678

************ Start of PDF Conversion : Insert: Date:19/07/2004, I029678
  Try.
* The function module name is retrieved by passing the PDF Form name
      CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
        EXPORTING
          I_NAME     = lv_form_name
        IMPORTING
          E_FUNCNAME = lv_fm_name.
    catch cx_root into lp_cx_root.
      lv_error_mssg = lp_cx_root->GET_TEXT( ).
      message e845 with lv_error_mssg.
  Endtry.

*  DATA sfparam LIKE sfparam.
*************** End   of PDF Conversion, Insert Date:19/07/2004, I029678

* put smartforms-interface data in global memory, the form gets it with
* function call.
  gb_sf_testprint = space.
  if i_mahnv-xmpri = space and i_update = space.
    gb_sf_testprint = 'X'.
  endif.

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

  Perform Fill_outputparams tables   Lt_mail_recip Lt_fax_recip "1460038
                            using    Finaa-Nacha I_itcpo        "1460038
                            changing Ls_fp_outputparams         "1460038
                                     Ld_device Lb_send          "1460038
                                     Lb_archive.                "1554240
  lv_show_interest = space.
  ls_t040a-text1 = space.
  read table t_mhnd with key xzins = space.
  if sy-subrc eq 0.
    lv_show_interest = 'X'.
  else.
    lv_show_interest = space.
  endif.
  loop at t_mhnd.

*   check wether the item should be include in the dunning notice or not
    PERFORM check_item           USING    t047b i_mhnk t_mhnd   "1449122
                                 CHANGING incl_item.            "1449122

***collect data into saltab and sumtab
    LS_SALTAB-WAERS = T_MHND-WAERS.
    LS_SALTAB-DMSHB = T_MHND-DMSHB.
    LS_SALTAB-WRSHB = T_MHND-WRSHB.
    COLLECT LS_SALTAB into LT_SALTAB.
    IF INCL_ITEM = 'X'.
      CLEAR SUMTAB.
      SUMTAB-WAERS = T_MHND-WAERS.
      SUMTAB-WRSHB = T_MHND-WRSHB.
      SUMTAB-DMSHB = T_MHND-DMSHB.
      if t_mhnd-xzins = 'X'.                                    "1633098
        SUMTAB-WZSBT = 0.
        SUMTAB-ZSBTR = 0.
      else.
        SUMTAB-WZSBT = T_MHND-WZSBT.
        SUMTAB-ZSBTR = T_MHND-ZSBTR.
      endif.
      IF T_MHND-XFAEL = 'X'.                                    "1296772
        SUMTAB-FFSHB = T_MHND-WRSHB.
        SUMTAB-FHSHB = T_MHND-DMSHB.
      ENDIF.
      COLLECT SUMTAB into LT_SUMTAB.
    endif.
    if incl_item eq 'X'.                                        "1449122
      select single * from bkpf into ls_bkpf where
        bukrs eq t_mhnd-bukrs and
        gjahr eq t_mhnd-gjahr and
        belnr eq t_mhnd-belnr.
      select single * from bseg into ls_bseg where
        bukrs eq t_mhnd-bukrs and
        gjahr eq t_mhnd-gjahr and
        belnr eq t_mhnd-belnr and
        buzei eq t_mhnd-buzei.
      if ls_bseg-xcpdd ne space.
        select single * from bsec into ls_bsec where
          bukrs eq t_mhnd-bukrs and
          gjahr eq t_mhnd-gjahr and
          belnr eq t_mhnd-belnr and
          buzei eq t_mhnd-buzei.
      endif.
      if ls_bseg-sgtxt(1) ne '*'.
        ls_bseg-sgtxt = space.
      else.
        shift ls_bseg-sgtxt left by 1 places.
      endif.
      lth_mhnd-sgtxt = ls_bseg-sgtxt.
      if t_mhnd-smschl   ne lv_smschl_before and
         lv_smschl_before ne space.
        move ls_t040a-text1 to lth_mhnd-text_e.
      endif.
      if t_mhnd-smschl ne lv_smschl_before and
         t_mhnd-smschl ne space.
        select single * from t040a into ls_t040a
          where spras eq langu and
                mschl eq t_mhnd-mschl.
        if sy-subrc ne 0.
          if langu ne lang2.
            select single * from t040a into ls_t040a
              where spras eq lang2 and
                    mschl eq t_mhnd-mschl.
          endif.
          if sy-subrc ne 0 or langu eq lang2.
            select single * from t040a into ls_t040a
              where spras eq lang2 and
                    mschl eq sy-langu.
          endif.
        endif.
        move ls_t040a-text1 to lth_mhnd-text_s.
      endif.
      lv_smschl_before = t_mhnd-smschl.
      move-corresponding t_mhnd to lth_mhnd.
      append lth_mhnd. clear lth_mhnd.
    endif.
  endloop.

  read table LT_SUMTAB into LS_SUMTAB index 1.

  f150d-waerf = LS_SUMTAB-waers.
  f150d-supoh = LS_SUMTAB-dmshb.
  f150d-supof = LS_SUMTAB-wrshb.
  f150d-sufph = LS_SUMTAB-fhshb.
  f150d-sufpf = LS_SUMTAB-ffshb.
  f150d-sufzh = LS_SUMTAB-fhshb + LS_SUMTAB-zsbtr.
  f150d-sufzf = LS_SUMTAB-ffshb + LS_SUMTAB-wzsbt.
  f150d-suozh = LS_SUMTAB-dmshb + LS_SUMTAB-zsbtr.
  f150d-suozf = LS_SUMTAB-wrshb + LS_SUMTAB-wzsbt.
  f150d-suzsh = LS_SUMTAB-zsbtr.
  f150d-suzsf = LS_SUMTAB-wzsbt.
* CLEAR : LT_SUMTAB, LS_SUMTAB.                                 "1296772

* get all the necessary ESR information if applicable
  if not t047e-zlsch is initial.                                "1294091
    PERFORM get_esr_information    TABLES   t_mhnd
                                   USING    i_mhnk f150d
                                   CHANGING bnka sadr f150d_esr.
  endif.                                                        "1294091
* fill the structure for payment forms
  PERFORM fill_payment_struct TABLES   t_mhnd lt_sumtab         "1817938
                              USING    finaa i_f150v f150d t047e
                                       i_mhnk adrs
                              CHANGING paymi paymo.
  f150d_esr-mtein =  paymo-esrnr.  f150d_esr-mkodz =  paymo-mkodz.
  f150d_esr-mbetr =  paymo-mbetr.  f150d_esr-mrefn =  paymo-mrefn.


  Describe table LT_SALTAB lines lv_recnt.
  if lv_Recnt > 1.
    LV_RECS = 'X'.
  endif.

  if mhnk-saldo = 0.
    MOVE : T001-WAERS TO MHNK-WAERS,
           MHNK-SALHW TO MHNK-SALDO.
  endif.

  if first_call = 'X'.                                          "2285644
     ls_fp_outputparams-reqnew = 'X'.                           "2285644
     first_call = ' '.                                          "2285644
  endif.                                                        "2285644

  if ls_fp_outputparams <> ls_fp_outputparams_last or
     ls_fp_outputparams-REQNEW = 'X' OR                         "2285644
     ls_fp_outputparams-REQIMM = 'X' or                         "2285644
     gd_pdf_is_open = space.
*   save old value
    ls_fp_outputparams_last = ls_fp_outputparams.
    Perform Pdf_close.                                          "1460038
    CALL FUNCTION 'FP_JOB_OPEN'
      CHANGING
        IE_OUTPUTPARAMS = ls_fp_outputparams
      EXCEPTIONS
        CANCEL          = 1
        USAGE_ERROR     = 2
        SYSTEM_ERROR    = 3
        INTERNAL_ERROR  = 4
        OTHERS          = 5.
    IF SY-SUBRC <> 0.
      MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
              WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    else.
      gd_pdf_is_open = 'X'.
    ENDIF.

  endif.
  if i_mhnk-koart = 'D'.
    fp_docparams-COUNTRY = kna1-land1.
    Move-corresponding Kna1 to Ls_dkadr.                        "1460038
    Move Kna1-Kunnr to Ls_dkadr-Konto.                          "1460038
    Move-corresponding Knb1 to Ls_dkadr.                        "1460038
  Else.
    Fp_docparams-Country = Lfa1-Land1.
    Move-corresponding Lfa1 to Ls_dkadr.                        "1460038
    Move Lfa1-Lifnr to Ls_dkadr-Konto.                          "1460038
    Move-corresponding Lfb1 to Ls_dkadr.                        "1460038
  endif.
  fp_docparams-langu = langu.
  fp_docparams-REPLANGU1 = sy-langu.
  Move T001-Land1 to Ls_dkadr-Inlnd.                            "1460038

  if gs_sf_adrnr = space.
   call function 'ADDRESS_INTO_PRINTFORM'
       exporting
            adrswa_in  = gs_sf_adrs
       importing
            adrswa_out = gs_sf_adrs
       exceptions
            others     = 04.
   endif.

  IF i_itcpo-tdarmod <> '1'.
    REFRESH fp_docparams-daratab.
    APPEND h_archive_index TO fp_docparams-daratab.
  ENDIF.

* begin 2382614
  DATA lv_form_name_new LIKE lv_form_name.
  lv_form_name_new = lv_form_name.
  PERFORM change_pdf_locale USING    i_mhnk i_f150v
                            CHANGING fp_docparams-country fp_docparams-langu
                                            lv_form_name_new.
  IF lv_form_name_new <> lv_form_name.
    TRY.
      CALL FUNCTION 'FP_FUNCTION_MODULE_NAME'
      EXPORTING
        I_NAME     = lv_form_name_new
      IMPORTING
        E_FUNCNAME = lv_fm_name.
    CATCH cx_root INTO lp_cx_root.
      lv_error_mssg = lp_cx_root->GET_TEXT( ).
      MESSAGE e845 WITH lv_error_mssg.
    ENDTRY.
  ENDIF.
* end 2382614


  CALL FUNCTION LV_FM_NAME                       " '/1BCDWB/SM00000012'
    EXPORTING
      /1bcdwb/docparams        = fp_docparams
      TH_MHND                  = lth_mhnd[]
      TESTPRINT                = gb_sf_testprint
      SHOW_INTEREST            = lv_show_interest
      T047                     = T047                           "1336134
      T047C                    = T047C                          "1336134
      MHNK                     = i_mhnk
      F150D                    = f150d
      F150D2                   = f150d2
      T056Z                    = t056z
      T047I                    = t047i
      ADRNR                    = gs_sf_adrnr
      UADRS                    = gs_sf_uadrs
      ADRS                     = gs_sf_adrs
      FSABE                    = fsabe
      UADRNR                   = gs_sf_uadrnr
      INCL_ITEM                = 'X'                            "1449122
      h_f150d                  = f150d
      RECS                     = LV_RECS
      WAERS                    = T001-WAERS
      paymi                    = paymi
      paymo                    = paymo
      f150d_esr                = f150d_esr
      T_SUMTAB                 = LT_SUMTAB                      "1296772
      T_SALTAB                 = LT_SALTAB                      "1574710
      T001                     = T001                           "1674958
   importing                                                    "1460038
      /1bcdwb/Formoutput       = Ls_formoutput                  "1460038
   EXCEPTIONS
     USAGE_ERROR              = 1
     SYSTEM_ERROR             = 2
     INTERNAL_ERROR           = 3
     OTHERS                   = 4
            .
  IF SY-SUBRC <> 0.
    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.
* begin of note 1460038                                         "1460038
  If I_itcpo-Tdpreview = 'X'.
     Case Ld_device.
     When 'PRINTER'.
        Perform Pdf_close.
     When 'MAIL'
     or   'TELEFAX'.
        Perform Preview tables Lt_mail_recip Lt_fax_recip
                        using Finaa Ls_formoutput
                        changing Ld_answer.
        If Ld_answer = 'J'
        or Ld_answer = space
        or Ld_answer = '1'.
           Call function 'FI_SEND_PDF'
           exporting Ib_send         = Lb_send
                     Ib_archive      = Lb_archive               "1554240
                     Id_device       = Ld_device
                     Is_pdf          = Ls_formoutput
                     Id_t001_adrnr   = T001-Adrnr
                     Id_sender       = Ld_sender
                     Id_sender_type  = Ld_sender_type
                     Is_fsabe        = Fsabe
                     Is_receiver     = Ls_dkadr
                     Is_outputparams = Ls_fp_outputparams
                     Id_langu        = Fp_docparams-Langu
                     Id_mail_text    = Finaa-Mail_body_text
                     Id_fax_cover    = Finaa-Formc
                     Is_t047i        = T047i
                     IB_OUTBOX       = Finaa-Mail_outbox_link   "1945475
                     ID_PRIORITY     = Finaa-Mail_importance    "1945475
                     ID_SENSITIVITY  = Finaa-Mail_sensitivity   "1945475
                     Id_mail_status  = Finaa-Mail_status_attr   "1745753
           importing Es_error        = Ls_message
           tables It_mail_receivers  = Lt_mail_recip
                  It_fax_receivers   = Lt_fax_recip
                  It_dara            = Fp_docparams-Daratab     "1554240
           exceptions Too_many_receivers         = 1
                      Document_not_sent          = 2
                      Document_type_not_exist    = 3
                      Operation_no_authorization = 4
                      Invalid_device             = 7
                      Archive_error              = 8.
           Case sy-subrc.
           When 1.
              Message e499(msint) into Ls_message.
           When 2.
              Message e023(so) into Ls_message.
           When 3.
              Message e627(so) into Ls_message.
           When 4.
              Message e015(so) into Ls_message.
           When 7.
              Message e288(f5) into Ls_message.
           When 8.                                              "1554240
              Message id sy-msgid type sy-msgty number sy-msgno "1554240
              with sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4          "1554240
              into Ls_message.                                  "1554240
           Endcase.
        Endif.
     Endcase.
  Else.
     Call function 'FI_SEND_PDF_IN_BUNDLE'
     exporting Ib_send         = Lb_send
               Ib_archive      = Lb_archive                     "1554240
               Id_device       = Ld_device
               Id_t001_adrnr   = T001-Adrnr
               Id_sender       = Ld_sender
               Id_sender_type  = Ld_sender_type
               Is_fsabe        = Fsabe
               Is_receiver     = Ls_dkadr
               Is_outputparams = Ls_fp_outputparams
               Id_langu        = Fp_docparams-Langu
               Id_mail_text    = Finaa-Mail_body_text
               Id_fax_cover    = Finaa-Formc
               Is_t047i        = T047i
               IB_OUTBOX       = Finaa-Mail_outbox_link         "1945475
               ID_PRIORITY     = Finaa-Mail_importance          "1945475
               ID_SENSITIVITY  = Finaa-Mail_sensitivity         "1945475
               Id_mail_status  = Finaa-Mail_status_attr         "1745753
     importing Es_error        = Ls_message
     tables It_mail_receivers  = Lt_mail_recip
            It_fax_receivers   = Lt_fax_recip
            It_dara            = Fp_docparams-Daratab           "1554240
            Et_messages        = Lt_messages.
  Endif.
  If not Ls_message is initial.
     Move-corresponding Ls_message to T_fimsg.
     Append T_fimsg.
  Endif.
  Loop at Lt_messages into Ls_message.
     Move-corresponding Ls_message to T_fimsg.
     Append T_fimsg.
  Endloop.
* end of note 1460038                                           "1460038

* update dunning data in master and item recors
  PERFORM update_data TABLES updbel USING i_update i_mhnk updkto updver.

* request a commit work from caller after 10 dunning notices
  IF updcnt > 10.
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

form pdf_close.
  if gd_pdf_is_open = 'X'.
      CALL FUNCTION 'FP_JOB_CLOSE'
        EXCEPTIONS
          USAGE_ERROR    = 1
          SYSTEM_ERROR   = 2
          INTERNAL_ERROR = 3
          OTHERS         = 4.
      IF SY-SUBRC <> 0.
        MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
             WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
      ENDIF.
      clear gd_pdf_is_open.
      Call function 'FI_SEND_PDF_IN_BUNDLE'                     "1460038
      exporting Ib_send  = 'Y'.                                 "1460038
  endif.
endform.
************ Start of PDF Conversion : Insert : Date:19/07/2004, I029678
*---------------------------------------------------------------------*
*       FORM fill_outputparams                                        *
*---------------------------------------------------------------------*
Form Fill_outputparams                                          "1460038
tables   It_mail_recip   structure Somlreci1                    "1460038
         It_fax_recip    structure Somlreci1                    "1460038
using    Id_nacha        like Finaa-Nacha                       "1460038
         Is_itcpo        type Itcpo
changing Xs_outputparams type Sfpoutputparams
         Xd_device       type Tddevice                          "1460038
         Xb_send         type c                                 "1460038
         Xb_archive      type c.                                "1554240

  Constants  : lc_Charx type c value 'X'.
  Data       : Lb_bundling.

  Case Id_nacha.                                                "1460038
  When '1'.                                                     "1460038
     Xs_outputparams-Device  = 'PRINTER'.                       "1460038
  When '2'.                                                     "1460038
     Xs_outputparams-Device  = 'TELEFAX'.                       "1460038
  When 'I'.                                                     "1460038
     Xs_outputparams-Device  = 'MAIL'.                          "1460038
  When others.                                                  "1460038
     Xs_outputparams-Device  = space.                           "1460038
  Endcase.                                                      "1460038
  Xs_outputparams-Nodialog   = Lc_charx.
  Xs_outputparams-Preview    = space.                           "1460038
  xs_outputparams-dest       = is_itcpo-TDDEST.
  xs_outputparams-REQNEW     = is_itcpo-TDNEWID.                "2139311
  xs_outputparams-REQIMM     = is_itcpo-TDIMMED.
  xs_outputparams-REQDEL     = is_itcpo-TDDELETE.
  xs_outputparams-REQFINAL   = is_itcpo-TDFINAL.
  xs_outputparams-SENDDATE   = is_itcpo-TDSENDDATE.
  xs_outputparams-SENDTIME   = is_itcpo-TDSENDTIME.
  xs_outputparams-SCHEDULE   = is_itcpo-TDSCHEDULE.
  xs_outputparams-COPIES     = is_itcpo-TDCOPIES.
  xs_outputparams-DATASET    = is_itcpo-TDDATASET.
  xs_outputparams-SUFFIX1    = is_itcpo-TDSUFFIX1.
  xs_outputparams-SUFFIX2    = is_itcpo-TDSUFFIX2.
  xs_outputparams-COVTITLE   = is_itcpo-TDCOVTITLE.
  xs_outputparams-COVER      = is_itcpo-TDCOVER.
  xs_outputparams-RECEIVER   = is_itcpo-TDRECEIVER.
  xs_outputparams-DIVISION   = is_itcpo-TDDIVISION.
  xs_outputparams-LIFETIME   = is_itcpo-TDLIFETIME.
  xs_outputparams-AUTHORITY  = is_itcpo-TDAUTORITY.
  xs_outputparams-RQPOSNAME  = is_itcpo-RQPOSNAME.
  xs_outputparams-ARCMODE    = is_itcpo-TDARMOD.
  xs_outputparams-NOARMCH    = is_itcpo-TDNOARMCH.
  xs_outputparams-TITLE      = is_itcpo-TDTITLE.
  xs_outputparams-NOPREVIEW  = is_itcpo-TDNOPREV.
  xs_outputparams-NOPRINT    = is_itcpo-TDNOPRINT.
  If Is_itcpo-Tdpreview = space.                                "1460038
     Lb_bundling = 'X'.                                         "1460038
  Endif.                                                        "1460038
  CALL FUNCTION 'FI_CHECK_FAX_MAIL_OPTIONS'                     "1460038
  exporting Ib_bundling = Lb_bundling                           "1460038
  importing Ed_device   = Xd_device                             "1460038
            Eb_send     = Xb_send                               "1460038
            Eb_archive  = Xb_archive                            "1554240
  tables It_mail_recip  = It_mail_recip                         "1460038
         It_fax_recip   = It_fax_recip                          "1460038
  changing Cs_params    = Xs_outputparams.                      "1460038
  If Xs_outputparams-Device = 'PRINTER'.                        "1460038
     Xs_outputparams-Preview = Is_itcpo-Tdpreview.              "1460038
  Endif.                                                        "1460038
endform.                    "fill_outputparams
*-----------------------------------------------------------------------
Form Fill_pdf_system_param                          "new by note 1460038
tables Ct_mail_recip structure Somlreci1
       Ct_fax_recip  structure Somlreci1
using Is_f150v like F150v
      Is_t047e like T047e
changing Cs_finaa       like Finaa
         Cs_itcpo       like Itcpo
         Cd_sender      type So_rec_ext
         Cd_sender_type type So_adr_typ.

   Data: Ld_faxnr type Tlfxs.

   Ld_faxnr = Cs_finaa-Tdtelenum.
   Call function 'FI_GET_FAX_MAIL_RECEIVERS'
   exporting Id_faxnr   = Ld_faxnr
             Id_land1   = Cs_finaa-Tdteleland
             Id_mailadr = Cs_finaa-Intad
             mail_cc    = Cs_finaa-Intad_cc                     "2023318
             mail_bcc   = Cs_finaa-Intad_bcc                    "2023318
   tables Ct_mail_recip = Ct_mail_recip
          Ct_fax_recip  = Ct_fax_recip
   exceptions No_data   = 1.
   If sy-subrc <> 0.
      Cs_finaa-Nacha = '1'.
   Endif.
   Concatenate Is_f150v-Laufi Is_f150v-Laufd+2(6)
   into Cs_itcpo-Tdsuffix2.
   Cs_itcpo-Tddataset = Is_t047e-Listn.
   Case Cs_finaa-Nacha.
   When '1'.                          " Print
*     append the current dunning notice to a previous opened print job
      READ TABLE lsttab WITH KEY is_t047e-listn.                "2139311
      IF sy-subrc = 0 and                             "2139311 "2285644
         cs_itcpo-tdimmed = ' ' and                            "2285644
         cs_itcpo-TDFINAL = ' '.                               "2285644
        cs_itcpo-tdnewid = space.                               "2139311
      ELSE.                                                     "2139311
        cs_itcpo-tdnewid = 'X'.                                 "2139311
        lsttab-listn = is_t047e-listn.                          "2139311
        APPEND lsttab.                                          "2139311
      ENDIF.                                                    "2139311
   When '2'.                          " Fax
      Cs_itcpo-Tdschedule = Cs_finaa-Tdschedule.
      Cs_itcpo-Tdteleland = Cs_finaa-Tdteleland.
      Cs_itcpo-Tdtelenum  = Cs_finaa-Tdtelenum.
      Cs_itcpo-Tdfaxuser  = Cs_finaa-Tdfaxuser.
      Cs_itcpo-Tdsuffix1  = 'FAX'.
      Cd_sender = Finaa-Tdfaxuser.
      Cd_sender_type = space.
   When 'I'.                          " Mail
      Cd_sender = Finaa-Mail_send_addr.
      Cd_sender_type = 'U'.
      If Cd_sender is initial.
         Cd_sender = Finaa-Intuser.
         Cd_sender_type = 'B'.
      Endif.
   Endcase.
Endform.                                                        "1460038

*-----------------------------------------------------------------------
Form Preview tables Ct_mail_recip structure Somlreci1           "1460038
                    Ct_fax_recip  structure Somlreci1
             using Is_finaa      type Finaa
                   Is_formoutput type Fpformoutput
             changing Cd_answer  type c.

   Data: Ld_pdf    type Fpcontent,
         Ld_intad  type Intad.

   Ld_pdf = Is_formoutput-Pdf.
   Call function 'EFG_DISPLAY_PDF'
   exporting I_pdf = Ld_pdf.
   Case Is_finaa-Nacha.
   When '2'.
      Call function 'POPUP_TO_CONFIRM'
      exporting
*         TITLEBAR                    = ' '
                Text_question         = text-326
                Default_button        = '2'
                Display_cancel_button = space
      importing Answer                = Cd_answer.
   When 'I'.
      Call function 'CORRESPONDENCE_POPUP_EMAIL'
      exporting
        I_intad  = Is_finaa-Intad
        i_cc     = Is_finaa-intad_cc                            "2201838
        i_bcc    = Is_finaa-intad_bcc                           "2201838
        x_show_cc = 'X'                                         "2201838
      importing
        E_answer = Cd_answer
        E_intad  = Ld_intad
        e_cc     = Is_finaa-intad_cc                            "2201838
        e_bcc    = Is_finaa-intad_bcc                           "2201838
      EXCEPTIONS
        OTHERS   = 1.
      If Ld_intad <> Is_finaa-Intad.
         Refresh Ct_mail_recip.
         Call function 'FI_GET_FAX_MAIL_RECEIVERS'
         exporting Id_faxnr   = space
                   Id_land1   = Is_finaa-Tdteleland
                   Id_mailadr = Ld_intad
         tables Ct_mail_recip = Ct_mail_recip
                Ct_fax_recip  = Ct_fax_recip
         exceptions No_data   = 1.
         If sy-subrc <> 0.
            Cd_answer = 'N'.
         Endif.
      Endif.
   Endcase.
Endform.                                                        "1460038
*-----------------------------------------------------------------------

* begin 2382614
form change_pdf_locale using i_mhnk like mhnk
                             i_f150V like f150V
                       changing country language form_name .
* implement via implicit enhancement

endform.
* end 2382614
