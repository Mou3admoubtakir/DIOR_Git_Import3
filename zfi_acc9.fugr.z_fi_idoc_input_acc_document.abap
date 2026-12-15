FUNCTION z_fi_idoc_input_acc_document.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(INPUT_METHOD) LIKE  BDWFAP_PAR-INPUTMETHD
*"     VALUE(MASS_PROCESSING) LIKE  BDWFAP_PAR-MASS_PROC
*"  EXPORTING
*"     VALUE(WORKFLOW_RESULT) LIKE  BDWF_PARAM-RESULT
*"     VALUE(APPLICATION_VARIABLE) LIKE  BDWF_PARAM-APPL_VAR
*"     VALUE(IN_UPDATE_TASK) LIKE  BDWFAP_PAR-UPDATETASK
*"     VALUE(CALL_TRANSACTION_DONE) LIKE  BDWFAP_PAR-CALLTRANS
*"  TABLES
*"      IDOC_CONTRL STRUCTURE  EDIDC
*"      IDOC_DATA STRUCTURE  EDIDD
*"      IDOC_STATUS STRUCTURE  BDIDOCSTAT
*"      RETURN_VARIABLES STRUCTURE  BDWFRETVAR
*"      SERIALIZATION_INFO STRUCTURE  BDI_SER
*"  EXCEPTIONS
*"      WRONG_FUNCTION_CALLED
*"----------------------------------------------------------------------
* Program Desc:  IDOC Accounting Document
* Developer:     HTUL_EXT
* Creation Date: 2025-28-04
* RICEFW/Ref:    I_145B_Intercompany FI Credit/Debit Memos
* Charm:         3000001372
* TR:            DS2K910557
*----------------------------------------------------------------------*
* Revision History
* Charm:
* TR:
* Developer:
* Date:
* Description:
*----------------------------------------------------------------------*
  "Declarations
  TYPES: BEGIN OF lty_cocode,
           bukrs TYPE bukrs,
           land1 TYPE land1,
         END OF lty_cocode
         .

  DATA:
    ls_e1bpache09 TYPE e1bpache09,
    ls_e1bpacgl09 TYPE e1bpacgl09,
    ls_komk       TYPE komk,
    ls_komp       TYPE komp,
    ls_vake       TYPE vakekond,
    lr_segnam     TYPE RANGE OF tvarvc-low,
    lt_cocode     TYPE STANDARD TABLE OF lty_cocode.
  .

  CONSTANTS:
    lc_msg_typ     TYPE edidc-mestyp VALUE 'ACC_DOCUMENT',
    lc_e1bpache09  TYPE edidd-segnam VALUE 'E1BPACHE09',
    lc_e1bpacgl09  TYPE edidd-segnam VALUE 'E1BPACGL09',
    lc_145b        TYPE rvari_vnam   VALUE 'ZFI_I145B%',
    lc_kweve       TYPE rvari_vnam   VALUE 'ZFI_I145B_KWEVE',
    lc_kappl       TYPE rvari_vnam   VALUE 'ZFI_I145B_KAPPL',
    lc_kschl       TYPE rvari_vnam   VALUE 'ZFI_I145B_KSCHL',
    lc_taxil       TYPE rvari_vnam   VALUE 'ZFI_I145B_TAXIL',
    lc_taxir       TYPE rvari_vnam   VALUE 'ZFI_I145B_TAXIR',
    lc_bukrs_nam   TYPE rvari_vnam   VALUE 'ZFI_I145B_LAND_*',
    lc_acc_doc_seg TYPE tvarvc-low   VALUE 'ZFI_ACC_DOC_SEGNAM'
    .

  CLEAR:
    lr_segnam,
    ls_komk,
    ls_komp,
    ls_vake,
    lt_cocode
    .

  IF idoc_contrl-mestyp = lc_msg_typ.
    "Check TVARVC to Access Phase Sequence and default/constant values
    SELECT name, sign, opti, low
      FROM tvarvc
      INTO TABLE @DATA(lt_tvarvc)
     WHERE name = @lc_acc_doc_seg
        OR name LIKE @lc_145b
      ORDER BY PRIMARY KEY.
    IF sy-subrc EQ 0.
      lr_segnam = VALUE #( BASE lr_segnam
                            FOR ls_segnam IN lt_tvarvc WHERE ( name CP lc_acc_doc_seg )
                                                             ( sign   = ls_segnam-sign
                                                               option = ls_segnam-opti
                                                               low    = ls_segnam-low ) ).

      "Segment E1BPACHE09 - Read header
      ASSIGN idoc_data[ segnam = lc_e1bpache09 ] TO FIELD-SYMBOL(<lfs_idoc_e1bpache09>).
      IF <lfs_idoc_e1bpache09> IS ASSIGNED AND <lfs_idoc_e1bpache09> IS NOT INITIAL.

        CLEAR ls_e1bpache09.

        ls_e1bpache09 = <lfs_idoc_e1bpache09>-sdata.
        DATA(lv_bukrs) = ls_e1bpache09-comp_code.
        DATA(lv_prsdt) = CONV prsdt( ls_e1bpache09-pstng_date ).

        "Check if Company Code is existing in TVARVC
        lt_cocode = VALUE #( BASE lt_cocode FOR ls_cocode IN lt_tvarvc WHERE ( name CP lc_bukrs_nam )
                                                                             ( bukrs  = ls_cocode-name+15
                                                                               land1  = ls_cocode-low ) ).

        IF line_exists( lt_cocode[ bukrs = lv_bukrs ] ).
          "Get country
          DATA(lv_land1) = VALUE #( lt_cocode[ bukrs = lv_bukrs ]-land1 OPTIONAL ).
        ELSE.
          "Retrieve Country in T001 if not exists in TVARVC table
          SELECT SINGLE land1
            FROM t001
            INTO @lv_land1
            WHERE bukrs = @lv_bukrs.
          IF sy-subrc <> 0.
            CLEAR lv_land1.
          ENDIF.
        ENDIF.

        IF lv_land1 IS NOT INITIAL.
          "Set parameters for FM
          DATA(lv_kweve) = VALUE kvewe( lt_tvarvc[ name = lc_kweve ]-low OPTIONAL ).
          DATA(lv_kappl) = VALUE kappl( lt_tvarvc[ name = lc_kappl ]-low OPTIONAL ).
          DATA(lv_kschl) = VALUE kschl( lt_tvarvc[ name = lc_kschl ]-low OPTIONAL ).
          DATA(lv_taxil) = VALUE taxil( lt_tvarvc[ name = lc_taxil ]-low OPTIONAL ).
          DATA(lv_taxir) = VALUE taxir( lt_tvarvc[ name = lc_taxir ]-low OPTIONAL ).

          "Communication Header for Pricing
          ls_komk = VALUE #( land1 = lv_land1
                             prsdt = lv_prsdt ).

          "Communication Item for Pricing
          ls_komp = VALUE #( taxil = lv_taxil
                             taxir = lv_taxir
                             ).

          "Retrieve Tax code
          CALL FUNCTION 'CONDITION_RECORD_READ'
            EXPORTING
              pi_kvewe        = lv_kweve
              pi_kappl        = lv_kappl
              pi_kschl        = lv_kschl
              pi_i_komk       = ls_komk
              pi_i_komp       = ls_komp
            IMPORTING
              pe_i_vake       = ls_vake
            EXCEPTIONS
              no_record_found = 1
              OTHERS          = 2.
          IF sy-subrc <> 0.
            CLEAR ls_vake.
          ENDIF.

          "Start modification of IDOC segment value for tax derivation
          LOOP AT idoc_data ASSIGNING FIELD-SYMBOL(<lfs_idoc_data1>).
            IF line_exists( lr_segnam[ low = <lfs_idoc_data1>-segnam ] ).
              CASE <lfs_idoc_data1>-segnam.
                WHEN lc_e1bpacgl09.
                  "Read data
                  CLEAR ls_e1bpacgl09.
                  ls_e1bpacgl09 = <lfs_idoc_data1>-sdata.

                  "Pass tax code
                  ls_e1bpacgl09-tax_code = ls_vake-mwsk1.
                  <lfs_idoc_data1>-sdata = ls_e1bpacgl09.
              ENDCASE.
            ENDIF.
          ENDLOOP.

        ENDIF.
      ENDIF.
    ENDIF.

    " Process Accounting Document
    CALL FUNCTION 'IDOC_INPUT_ACC_DOCUMENT'
      EXPORTING
        input_method          = input_method
        mass_processing       = mass_processing
      TABLES
        idoc_contrl           = idoc_contrl
        idoc_data             = idoc_data
        idoc_status           = idoc_status
        return_variables      = return_variables
        serialization_info    = serialization_info
      EXCEPTIONS
        wrong_function_called = 1
        OTHERS                = 2.
    IF sy-subrc <> 0.
      "Implement suitable error handling here
    ENDIF.
  ENDIF.
ENDFUNCTION.                                             "#EC CI_VALPAR
