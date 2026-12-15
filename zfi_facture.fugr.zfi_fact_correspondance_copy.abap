FUNCTION ZFI_FACT_CORRESPONDANCE_COPY.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_BKDF) LIKE  BKDF STRUCTURE  BKDF
*"     VALUE(I_UF05A) LIKE  UF05A STRUCTURE  UF05A
*"     VALUE(I_XVBUP) LIKE  OFIWA-XVBUP DEFAULT 'X'
*"  TABLES
*"      T_AUSZ1 STRUCTURE  AUSZ1 OPTIONAL
*"      T_AUSZ2 STRUCTURE  AUSZ2 OPTIONAL
*"      T_AUSZ3 STRUCTURE  AUSZ_CLR OPTIONAL
*"      T_BKP1 STRUCTURE  BKP1
*"      T_BKPF STRUCTURE  BKPF
*"      T_BSEC STRUCTURE  BSEC
*"      T_BSED STRUCTURE  BSED
*"      T_BSEG STRUCTURE  BSEG
*"      T_BSET STRUCTURE  BSET
*"      T_BSEU STRUCTURE  BSEU
*"--------------------------------------------------------------------

  DATA: ls_bkpf TYPE bkpf,
        ls_bseg TYPE bseg.

  DATA lv_konto TYPE konto_f05a.

  IF t_bkpf[] IS NOT INITIAL AND t_bseg[] IS NOT INITIAL.

    READ TABLE t_bkpf INTO ls_bkpf INDEX 1.
    READ TABLE t_bseg INTO ls_bseg INDEX 1.

    MOVE ls_bseg-kunnr TO lv_konto.

    CALL FUNCTION 'CORRESPONDENCE_REQUEST'
      EXPORTING
       i_account               = lv_konto
       i_account_type          = ls_bseg-koart
       i_company_code          = ls_bkpf-bukrs
*   I_DBUPDATE              = ' '
       i_document              = '*'
       i_message               = 'X'
       i_overwrite_acc         = 'X'
*   I_OVERWRITE_DOC         = ' '
       i_process               = 'BER'
       i_year                  = ls_bkpf-gjahr
       i_event                 = 'SAP19'
* IMPORTING
*   E_BKORM                 =
*   E_TEXT                  =
     EXCEPTIONS
       no_event_found          = 1
       no_event_selected       = 2
       others                  = 3.
    IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
    ENDIF.
  ENDIF.

ENDFUNCTION.
