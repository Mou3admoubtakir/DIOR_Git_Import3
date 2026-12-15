*&---------------------------------------------------------------------*
*& Report  ZFI_COCKPIT_START_WC
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  ZFI_COCKPIT_START_WC.

DATA : w_flag_wf,
       it_messages  LIKE bapiret2 OCCURS 0.

PARAMETERS : p_guid LIKE /cockpit/thdr-invoice_guid,
             p_wf_id TYPE /cockpit/dwc_id.

** Commence par temporiser pour attendre la fin de la création de la dernière version.
WAIT UP TO 5 SECONDS.

** Le processus est lancé X fois
** Il faut s'assurer que le document n'est plus en cours de traitement par la standard COCKPIT
** comme par exemple la création d'une Xième version dans COCKPIT à partir du document comptabilisé dans SAP
DO 10 TIMES.

*   Enqueue document
  CALL FUNCTION 'ENQUEUE_/COCKPIT/LHEADER'
    EXPORTING
      invoice_guid = p_guid
    EXCEPTIONS
      OTHERS       = 1.

  IF sy-subrc NE 0.
    WAIT UP TO 2 SECONDS.  " Temporisation
  ELSE.
    MOVE 'X' TO w_flag_wf.
    CALL FUNCTION 'Z_COCKPIT_START_WEB_CYCLE'
      EXPORTING
        i_guid = p_guid
        i_wkf  = p_wf_id.
    EXIT.
  ENDIF.

ENDDO.

** Si le processus de WF n'a pas fonctionné, un message d'information est historisé sur le doc COCKPIT
IF w_flag_wf NE 'X'.

  CALL FUNCTION '/COCKPIT/OBJ_MESSAGE_APPEND'
    EXPORTING
      i_type         = 'E'
      i_id           = 'ZFICOCKPIT'
      i_number       = '001'
      i_message_v1   = p_wf_id
    TABLES
      c_tab_messages = it_messages.
  " Le processus de déclenchement automatique du Workflow & a échoué !
  IF 1 = 2. MESSAGE e001(ZFICOCKPIT). ENDIF.

  CALL FUNCTION '/COCKPIT/OBJ_HISTORY_POST'
    EXPORTING
      i_guid         = p_guid
      i_process      = '30'  " Lancer Webcycle
    TABLES
      i_tab_bapiret2 = it_messages
    EXCEPTIONS
      no_messages    = 1
      OTHERS         = 2.
ENDIF.
