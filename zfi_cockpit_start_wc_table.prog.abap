*&---------------------------------------------------------------------*
*& Report  ZFI_COCKPIT_START_WC
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  ZFI_COCKPIT_START_WC_TABLE.

DATA: w_number           TYPE tbtcjob-jobcount,
      w_name             TYPE tbtcjob-jobname VALUE 'ZFI_COCKPIT_START_WC',
      w_print_parameters TYPE pri_params.

DATA: wt_ZWORKFLOW        TYPE  TABLE OF ZWORKFLOW ,
      ws_ZWORKFLOW        LIKE  LINE OF wt_ZWORKFLOW .

START-OF-SELECTION.

* sélection de toutes les entrées de la table ZWORKFLOW.

  REFRESH WT_ZWORKFLOW.
  CLEAR WT_ZWORKFLOW.
  SELECT * FROM ZWORKFLOW INTO TABLE WT_ZWORKFLOW.


  IF sy-subrc = 0.

    CLEAR ws_zworkflow.
    LOOP AT wt_zworkflow INTO ws_zworkflow.

      CALL FUNCTION 'JOB_OPEN'
        EXPORTING
          jobname          = w_name
        IMPORTING
          jobcount         = w_number
        EXCEPTIONS
          cant_create_job  = 1
          invalid_job_data = 2
          jobname_missing  = 3
          OTHERS           = 4.

      IF sy-subrc = 0.

        SUBMIT zfi_cockpit_start_wc  WITH p_guid = ws_zworkflow-invoice_guid
                                     WITH p_wf_id  = ws_zworkflow-wf_id
                                     VIA JOB w_name NUMBER w_number
                                     AND RETURN.

        IF sy-subrc = 0.
          CALL FUNCTION 'JOB_CLOSE'
            EXPORTING
              jobcount             = w_number
              jobname              = w_name
              strtimmed            = 'X'
            EXCEPTIONS
              cant_start_immediate = 1
              invalid_startdate    = 2
              jobname_missing      = 3
              job_close_failed     = 4
              job_nosteps          = 5
              job_notex            = 6
              lock_failed          = 7
              OTHERS               = 8.
        ENDIF.

      ENDIF.

* suppression des Workflows traités de la table ZWORKFLOW.
      DELETE ZWORKFLOW FROM WS_ZWORKFLOW.

    ENDLOOP.

  ENDIF.
