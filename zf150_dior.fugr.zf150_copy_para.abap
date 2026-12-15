FUNCTION ZF150_COPY_PARA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"--------------------------------------------------------------------
* declaration
  DATA:   h_exit    LIKE boole-boole,
          h_ausdt   LIKE f150v-ausdt,
          h_grdat   LIKE f150v-grdat,
          t_fldtab  LIKE ifldtab OCCURS 10 WITH HEADER LINE,
          diff(8)   TYPE p.

  RANGES: t_bukrs     FOR mhnk-bukrs,
          t_kunnr     FOR mhnk-kunnr,
          t_lifnr     FOR mhnk-lifnr,
          t_kunnr_log FOR mhnk-kunnr,
          t_lifnr_log FOR mhnk-lifnr.



  CALL SCREEN 1004 STARTING AT 10 10.

* check cancel status
  CHECK ok-code-1004 = 'OK'.

* import parameter
  CALL FUNCTION 'F150_IMPORT_PARA'
    EXPORTING
      i_laufd        = f150v-copyd
      i_laufi        = f150v-copyi
    IMPORTING
      e_ausdt        = h_ausdt
      e_grdat        = h_grdat
    TABLES
      t_rng_bukrs    = t_bukrs
      t_rng_cust     = t_kunnr
      t_rng_vend     = t_lifnr
      t_rng_cust_log = t_kunnr_log
      t_rng_vend_log = t_lifnr_log
      t_fldtab       = t_fldtab
    EXCEPTIONS
      no_parameters  = 1
      OTHERS         = 2.
  IF sy-subrc <> 0.
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

* change date if applicable
  IF f150v-xdanp = 'X'.
    diff    =  i_laufd - f150v-copyd.
    h_ausdt =  h_ausdt + diff.
    h_grdat =  h_grdat + diff.
  ENDIF.

* export with new id
  CALL FUNCTION 'F150_EXPORT_PARA'
    EXPORTING
      i_laufd        = i_laufd
      i_laufi        = i_laufi
      i_ausdt        = h_ausdt
      i_grdat        = h_grdat
    TABLES
      t_rng_bukrs    = t_bukrs
      t_rng_cust     = t_kunnr
      t_rng_vend     = t_lifnr
      t_rng_cust_log = t_kunnr_log
      t_rng_vend_log = t_lifnr_log
      t_fldtab       = t_fldtab.

  IF sy-subrc = 0.
* copy Parameters for TR-LO
    DATA ld_function  TYPE funcname.
    CALL FUNCTION 'FUNCTION_EXISTS'
      EXPORTING
        funcname           = 'LOAN_DUNNING_COPY_PARAMETER'
      EXCEPTIONS
        function_not_exist = 1
        OTHERS             = 2.
    IF sy-subrc = 0.
      ld_function = 'LOAN_DUNNING_COPY_PARAMETER'.
      CALL FUNCTION ld_function
        EXPORTING
          i_laufd_source   = f150v-copyd
          i_laufi_source   = f150v-copyi
          i_laufd_target   = i_laufd
          i_laufi_target   = i_laufi
        EXCEPTIONS
          source_not_found = 1
          OTHERS           = 2.
    ENDIF.
  ENDIF.

ENDFUNCTION.
