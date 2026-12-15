FUNCTION ZGET_SF_DUNN_DATA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     REFERENCE(IS_SFPARAM) LIKE  SFPARAM STRUCTURE  SFPARAM
*"  EXPORTING
*"     VALUE(ES_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"     VALUE(ES_T001) TYPE  T001
*"     VALUE(ES_KNB5) LIKE  KNB5 STRUCTURE  KNB5
*"     VALUE(ES_LFB5) LIKE  LFB5 STRUCTURE  LFB5
*"     VALUE(ES_T047) LIKE  T047 STRUCTURE  T047
*"     VALUE(ES_T047C) LIKE  T047C STRUCTURE  T047C
*"     VALUE(ES_T047I) LIKE  T047I STRUCTURE  T047I
*"     VALUE(ES_T056Z) LIKE  T056Z STRUCTURE  T056Z
*"     VALUE(ES_F150D) LIKE  F150D STRUCTURE  F150D
*"     VALUE(ES_FSABE) LIKE  FSABE STRUCTURE  FSABE
*"     VALUE(ES_ADRNR) LIKE  KNA1-ADRNR
*"     VALUE(ES_UADRNR) LIKE  KNA1-ADRNR
*"     VALUE(ES_ADRS) LIKE  ADRS STRUCTURE  ADRS
*"     VALUE(ES_UADRS) LIKE  ADRS STRUCTURE  ADRS
*"     VALUE(ES_T047B) LIKE  T047B STRUCTURE  T047B
*"     VALUE(EB_TESTPRINT) TYPE  BOOLE-BOOLE
*"     VALUE(E_LANGU) LIKE  SY-LANGU
*"     VALUE(E_LANG2) LIKE  SY-LANGU
*"     VALUE(ES_F150D_ESR) LIKE  F150D_ESR STRUCTURE  F150D_ESR
*"     VALUE(ES_PAYMI) LIKE  PAYMI STRUCTURE  PAYMI
*"     VALUE(ES_PAYMO) LIKE  PAYMO STRUCTURE  PAYMO
*"     VALUE(ES_F150D2) LIKE  F150D2 STRUCTURE  F150D2
*"  TABLES
*"      T_MHND STRUCTURE  MHND
*"  EXCEPTIONS
*"      NO_PARAMETERS_FOUND
*"--------------------------------------------------------------------
* declaration
  DATA:  laufd LIKE mhnk-laufd,
        laufi LIKE mhnk-laufi.
  DATA: h_mhnk LIKE mhnk.

* The following statement is equivalent to: h_mhnk = is_sfparam-content.
  class CL_ABAP_CONTAINER_UTILITIES definition load.

  call method  CL_ABAP_CONTAINER_UTILITIES=>READ_CONTAINER_C
    exporting IM_CONTAINER            = is_sfparam-content
    importing EX_VALUE                = h_mhnk
    exceptions ILLEGAL_PARAMETER_TYPE = 1
               others                 = 2.

  if h_mhnk-laufd = '        '.                            "1810418
    clear h_mhnk-laufd.                                    "1810418
  endif.                                                   "1810418

  IF h_mhnk-laufd <> gs_sf_mhnk-laufd OR
     h_mhnk-laufi <> gs_sf_mhnk-laufi.

    RAISE no_parameters_found.
* in case of of correspondence database is implemented:
* loop in database for parameters, key of database is in sfparam.
  ELSE.
    es_mhnk   = gs_sf_mhnk.
    es_fsabe  = gs_sf_fsabe.
    es_t047   = gs_sf_t047.
    es_t047b  = gs_sf_t047b.
    es_t047c  = gs_sf_t047c.
    es_t047i  = gs_sf_t047i.
    es_t056z  = gs_sf_t056z.
    es_t001   = gs_sf_t001.
    es_adrs   = gs_sf_adrs.
    es_uadrs  = gs_sf_uadrs.
    es_adrnr  = gs_sf_adrnr.
    es_uadrnr = gs_sf_uadrnr.
    es_knb5   = gs_sf_knb5.
    es_lfb5   = gs_sf_lfb5.
    t_mhnd[]  = gt_sf_mhnd[].
    eb_testprint = gb_sf_testprint.
    e_langu      = g_sf_langu.
    e_lang2      = g_sf_lang2.
    es_f150d     = gs_sf_f150d.
    es_f150d2    = gs_sf_f150d2.
    es_f150d_esr = gs_sf_f150d_esr.
    es_paymo     = gs_sf_paymo.
    es_paymi     = gs_sf_paymi.
  ENDIF.
ENDFUNCTION.
