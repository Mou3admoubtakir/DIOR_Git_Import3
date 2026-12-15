FUNCTION ZFI_ACCOUNTING_DATE_SHIFT.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(BUKRS) TYPE  BUKRS
*"  CHANGING
*"     REFERENCE(BUDAT) TYPE  BUDAT
*"----------------------------------------------------------------------
*&---------------------------------------------------------------------*
*                        Change History Log
*----------------------------------------------------------------------*
*   Author      | Date        | Description                            *
*----------------------------------------------------------------------*
*  LTAG_EXT     | 10.03.2020  | Initial Creation : DIOR Invoice France *
*               |             | Posting Date Update during MEC         *
*               |             | Ref: #D1EK927059                       *
*======================================================================*
  RANGES : lr_datum   FOR bkpf-bldat.
  DATA: v_setid      TYPE sethier-setid,
        v_setnam(20) TYPE c,
        t_values     TYPE rgsb4 OCCURS 0,
        r_values     TYPE rgsb4,
        r_datum      LIKE LINE OF lr_datum,
        lv_currm     TYPE bkpf-monat,
        lv_curry     TYPE bkpf-gjahr,
        lv_budat     TYPE sy-datum,
        lv_month     TYPE fcmnr,
        lv_year      TYPE gjahr,
        lv_bukrs     TYPE bukrs.

  CONSTANTS: c_dec   TYPE i VALUE '12',
             c_jan   TYPE i VALUE '01'.

      CLEAR: v_setnam,
             v_setid.

      lv_bukrs = bukrs.
*     Get Set name
      CONCATENATE 'Z_DATE_SHIFT_' lv_bukrs INTO v_setnam.
*     Retrieve Set ID using Set name
      CALL FUNCTION 'G_SET_GET_ID_FROM_NAME'
        EXPORTING
          shortname                = v_setnam "Set Name
        IMPORTING
          new_setid                = v_setid  "Set ID
        EXCEPTIONS
          no_set_found             = 1
          no_set_picked_from_popup = 2
          wrong_class              = 3
          wrong_subclass           = 4
          table_field_not_found    = 5
          fields_dont_match        = 6
          set_is_empty             = 7
          formula_in_set           = 8
          set_is_dynamic           = 9
          OTHERS                   = 10.

      IF sy-subrc EQ 0.
*       Retrieve all values maintained in the Set
        CALL FUNCTION 'G_SET_GET_ALL_VALUES'
          EXPORTING
            setnr         = v_setid
          TABLES
            set_values    = t_values
          EXCEPTIONS
            set_not_found = 1
            OTHERS        = 2.

        IF sy-subrc EQ 0.
          LOOP AT t_values INTO r_values.
            IF r_values-from EQ r_values-to.
              MOVE 'I' TO r_datum-sign.
              MOVE 'EQ' TO r_datum-option.
              MOVE r_values-from TO r_datum-low.
              APPEND r_datum TO lr_datum.
            ELSE.
              MOVE 'I' TO r_datum-sign.
              MOVE 'BT' TO r_datum-option.
              MOVE r_values-from TO r_datum-low.
              MOVE r_values-to TO r_datum-high.
              APPEND r_datum TO lr_datum.
            ENDIF.
          ENDLOOP.
          IF sy-datum IN lr_datum. "IN SET values
*           Get current period and year
            CALL FUNCTION 'GET_CURRENT_YEAR'
              EXPORTING
                bukrs = lv_bukrs
                date  = sy-datum
              IMPORTING
                currm = lv_currm
                curry = lv_curry.

            IF lv_currm EQ c_dec.
              lv_month = c_jan.        "move to first period
              lv_year = lv_curry + 1.  "move to next fiscal year
            ELSE.
              lv_month = lv_currm + 1. "move to next period
              lv_year = lv_curry.
            ENDIF.

            CALL FUNCTION 'OIL_MONTH_GET_FIRST_LAST'
             EXPORTING
                i_month           = lv_month
                i_year            = lv_year
*                i_date            = sy-datum
             IMPORTING
*               e_last_day       = lv_budat
                e_first_day       = lv_budat
             EXCEPTIONS
                wrong_date        = 1
                OTHERS            = 2
                      .
            IF sy-subrc EQ 0.
              MOVE lv_budat TO budat. "Accounting posting date
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
ENDFUNCTION.
