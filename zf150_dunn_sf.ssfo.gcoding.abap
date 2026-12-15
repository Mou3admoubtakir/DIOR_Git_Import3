CALL FUNCTION 'ZGET_SF_DUNN_DATA'
  EXPORTING
    is_sfparam          = is_sfparam
  IMPORTING
    es_mhnk             = mhnk
    es_t001             = t001
    es_knb5             = knb5
    es_lfb5             = lfb5
    es_t047             = t047
    es_t047c            = t047c
    es_t047i            = t047i
    es_t056z            = t056z
    es_f150d            = f150d
    es_fsabe            = fsabe
    es_adrnr            = adrnr
    es_uadrnr           = uadrnr
    es_adrs             = adrs
    es_uadrs            = uadrs
    es_t047b            = t047b
    eb_testprint        = testprint
    e_langu             = langu
    e_lang2             = lang2
    es_f150d_esr        = f150d_esr
    es_paymi            = paymi
    es_paymo            = paymo
  TABLES
    t_mhnd              = th_mhnd
  EXCEPTIONS
    no_parameters_found = 1
    OTHERS              = 2.
IF sy-subrc <> 0.
  sy-msgid = 'FM'.
  sy-msgty = 'E'.
  sy-msgno = 461.
  RAISE others.
ENDIF.
h_t040a-text1 = space.
show_interest = space.
LOOP AT th_mhnd INTO mhnd WHERE xzins = ' '.
  show_interest = 'X'.
  EXIT.
ENDLOOP.
