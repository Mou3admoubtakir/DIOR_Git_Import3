************************************************************************
* IDENTIFICATION   : ZFI_INTEGRATION_CC_AMEX                           *
* DESCRIPTION      : Integration CC AMEX dans SAP                      *
*                                                                      *
*----------------------------------------------------------------------*
* PROJET WEBPRO :                               TÂCHE : D1EK911923     *
* N° DEMANDE    : DCR 1144                                             *
* AUTEUR        : Mark Louie Falcotelo                                 *
* DATE          : 10.02.2017                                           *
* FREQUENCE     : Daily                                                *
*                                                                      *
************************************************************************
* MODIFIE  !    PAR       !           DESCRIPTION                      *
************************************************************************
*10.02.2017! MFALCOTELO   ! Initial creation                           *
************************************************************************
*12.11.2018! KHESDIN      ! KHES121118 - DCR2629                       *
*          Fixed interruption of treatment when the file is wrong      *
*          & Move CCAMEX_xxxx files to Err folder without notification *
*----------------------------------------------------------------------*

REPORT  zfi_integration_cc_amex NO STANDARD PAGE HEADING LINE-SIZE 255.

*----------------------------------------------------------------------*
* INCLUDES                                                             *
*----------------------------------------------------------------------*
INCLUDE zfi_integration_cc_amex_top.
INCLUDE zfi_integration_cc_amex_sel.
INCLUDE zfi_integration_cc_amex_for.

*----------------------------------------------------------------------*
*  INITIALIZATION                                                      *
*----------------------------------------------------------------------*
INITIALIZATION.

*----------------------------------------------------------------------*
*  START OF SELECTION                                                  *
*----------------------------------------------------------------------*
START-OF-SELECTION.

  SELECT * from t001 INTO TABLE t_t001.

  PERFORM get_input_files.
  IF v_msg IS NOT INITIAL.
    EXIT.
  ENDIF.

*** START OF TO BE DELETED
*** transfer files from Arch and Err into In folder
*  PERFORM transfer_files_to_in_folder.
*  EXIT. "end delete
*** END OF TO BE DELETED

  PERFORM get_archived_files.
  PERFORM get_error_files.

  PERFORM process_files.

*----------------------------------------------------------------------*
*  END OF SELECTION                                                    *
*----------------------------------------------------------------------*
END-OF-SELECTION.

  PERFORM get_email_recipients.

  PERFORM filter_files_email CHANGING t_error_list          "KHES121118+
                                      t_error_b4_batch      "KHES121118+
                                      t_error_batch.        "KHES121118+

  IF t_error_list[] IS NOT INITIAL.
    PERFORM error_email_duplicate_file.
  ENDIF.

*  IF t_error_b4_batch[] IS NOT INITIAL.
*    PERFORM error_email_before_batch.
*  ENDIF.

*Begin of insertion - KHES121118
  IF t_error_b4_batch[] IS NOT INITIAL.
    PERFORM error_email_before_batch.
  ENDIF.
*End of insertion - KHES121118

  IF t_error_batch[] IS NOT INITIAL.
    PERFORM error_email_batch_input.
  ENDIF.

  IF t_log[] IS INITIAL AND t_error[] IS INITIAL.
*   pas de fichier à traiter
*    MESSAGE s208(00) WITH text-007.
*    EXIT.
  ELSE.
* Display report log
    PERFORM log_report.
  ENDIF.
