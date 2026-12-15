*&---------------------------------------------------------------------*
*& Report  ZFIU_WC_SUBTSITUT_MANAGEMENT
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  zfiu_alu_substitut_management MESSAGE-ID zficockpit.

************************************************************************
* Global Data                                                          *
************************************************************************
* Includes
*INCLUDE /COCKPIT/LWC_USER_MANAGMNTTOP.
*INCLUDE /cockpit/constants.
INCLUDE:
  /cockpit/constants,
  /cockpit/wc_constants.

TYPE-POOLS truxs.

* Constants
CONSTANTS: c_separator  TYPE c VALUE ';'.

* Tables
DATA: t_subst         TYPE STANDARD TABLE OF /cockpit/twc_ums WITH HEADER LINE,
      t_hrus_d2 TYPE STANDARD TABLE OF hrus_d2 WITH HEADER LINE,
      t_alv           TYPE TABLE OF zsubstitutes,
      t_fieldcat      TYPE lvc_t_fcat,
      t_messages      TYPE bapiret2_t,
      t_user          TYPE STANDARD TABLE OF /cockpit/twc_ump.

* Data declaration
DATA: BEGIN OF x_file_data,
        data  TYPE char50,
      END OF x_file_data,
      t_file_data     LIKE TABLE OF x_file_data,

      BEGIN OF x_result,
        wc_user LIKE /cockpit/twc_ums-wc_user,
        substitute_user LIKE /cockpit/twc_ums-substitute_user,
        valid_from LIKE /cockpit/twc_ums-valid_from,
        valid_to LIKE /cockpit/twc_ums-valid_to,
        active LIKE /cockpit/twc_ums-active,
        delete LIKE /cockpit/twc_ums-active,
      END OF x_result,
      t_result        LIKE TABLE OF x_result.

* Structures
DATA: x_wc_ump        TYPE /cockpit/twc_ump,
      x_layout        TYPE lvc_s_layo,
      x_log           TYPE bal_s_log,
      x_log_handle    TYPE balloghndl.

* Variables
*** Global Data
DATA: g_alv             TYPE REF TO cl_gui_alv_grid,
      g_container       TYPE REF TO cl_gui_custom_container,
      g_error           TYPE xfeld,
      g_text            TYPE char30,
      g_index           TYPE i.

DATA: g_wc_user         LIKE /cockpit/twcs-wc_user,
      g_substitute_user LIKE /cockpit/twcs-wc_user,
      g_valid_from      LIKE /cockpit/twc_ums-valid_from,
      g_valid_to        LIKE /cockpit/twc_ums-valid_to,
      g_active          LIKE /cockpit/twc_ums-active.

DATA w_check TYPE c.

DATA : type_user TYPE /cockpit/twcs-wc_usertype.
DATA : type_user_s TYPE /cockpit/twcs-wc_usertype.

************************************************************************
* Selection Screen                                                     *
************************************************************************
SELECTION-SCREEN: BEGIN OF BLOCK b1 WITH FRAME TITLE text-tb1.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS p_rdbtn1 RADIOBUTTON GROUP grp1
                    DEFAULT 'X'
                    USER-COMMAND choice.
SELECTION-SCREEN COMMENT 3(30) text-s01 FOR FIELD p_rdbtn1.
SELECTION-SCREEN POSITION 45.
PARAMETERS p_rdbtn2 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN COMMENT 48(30) text-s02 FOR FIELD p_rdbtn2.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN: END OF BLOCK b1.

SELECTION-SCREEN: BEGIN OF BLOCK b0 WITH FRAME TITLE text-tb0.
PARAMETERS: p_user  TYPE /cockpit/dwc_user
                    MATCHCODE OBJECT /cockpit/f4_wc_user.

PARAMETERS: p_file  LIKE rcgfiletr-ftfront.
SELECTION-SCREEN: END OF BLOCK b0.

************************************************************************
* Screen Modification                                                  *
************************************************************************
AT SELECTION-SCREEN OUTPUT.

  LOOP AT SCREEN.
    CASE screen-group4.
      WHEN '010'.
        IF p_rdbtn1 IS INITIAL.
          screen-input = 0.
          screen-output = 0.
          screen-invisible = 1.
        ENDIF.
      WHEN '011'.
        IF p_rdbtn2 IS INITIAL.
          screen-input = 0.
          screen-output = 0.
          screen-invisible = 1.
        ENDIF.
    ENDCASE.

    MODIFY SCREEN.
  ENDLOOP.

************************************************************************
* Matchcode                                                            *
************************************************************************
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.

  CALL FUNCTION 'C13Z_FRONTEND_FILENAME_GET'
* EXPORTING
*   I_WINDOW_TITLE             =
*   I_DEFAULT_FILENAME         =
*   I_INITIAL_DIRECTORY        =
   IMPORTING
     e_filename                 = p_file
* TABLES
*   I_FILE_EXTENSION_TAB       =
* EXCEPTIONS
*   INTERNAL_ERROR             = 1
*   OTHERS                     = 2
            .
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

INITIALIZATION.
  DATA lc_wf_admin TYPE c.

  CLEAR lc_wf_admin.
*  CALL FUNCTION 'ZFI_ALU_CHECK_IS_ADMIN'
*    IMPORTING
*      e_wf_admin = lc_wf_admin.
*
*  IF lc_wf_admin = con_false.
*    MESSAGE e063(zfi_cockpit).
*    EXIT.
*  ENDIF.


************************************************************************
* Data selection                                                       *
************************************************************************
START-OF-SELECTION.

* Control only one selection parameter is filled in
  PERFORM f100_sel_param_ctrl CHANGING w_check..

* Check if data exists
  IF p_rdbtn1 IS NOT INITIAL.
** Control if user exists
*    CHECK NOT p_user IS INITIAL.
    IF w_check IS INITIAL.
      PERFORM f110_exist_user_ctrl.
    ENDIF.
  ENDIF.
  IF p_rdbtn2 IS NOT INITIAL.
** BAL Log creation
    IF w_check IS INITIAL.

      PERFORM f000_bal_log_creation.
** Control if file exists
      PERFORM f120_exist_file_ctrl.
    ENDIF.
  ENDIF.

* Data selection
  IF p_rdbtn1 IS NOT INITIAL.
    IF w_check IS INITIAL.
** Get back all current active substitution for user
      PERFORM f200_get_user_activ_subst.
    ENDIF.
  ENDIF.

  IF p_rdbtn2 IS NOT INITIAL.
    IF w_check IS INITIAL.
** Move file data to corresponding table
      PERFORM f210_get_file_data.
    ENDIF.
  ENDIF.

************************************************************************
* Result                                                               *
************************************************************************
END-OF-SELECTION.
* Go to result screen for user mode
  IF p_rdbtn1 IS NOT INITIAL.
    IF w_check IS INITIAL.

      CALL SCREEN '0100'.
    ENDIF.
  ENDIF.

* Create substitution for loading file mode
  IF p_rdbtn2 IS NOT INITIAL.
    IF w_check IS INITIAL.

      PERFORM f600_substitution_create.
** Mangement of messages
      PERFORM f610_bal_log_save.
      PERFORM f620_bal_log_display.
    ENDIF.
  ENDIF.




************************************************************************
* Form                                                                 *
************************************************************************
*&---------------------------------------------------------------------*
*&      Form  F100_SEL_PARAM_CTRL
*&---------------------------------------------------------------------*
*       Selection parameters control
*----------------------------------------------------------------------*
FORM f100_sel_param_ctrl CHANGING w_check.

* We control that only one selection parameter is filled in
*   => P_USER = Substitution of one user in particular
*   => P_FILE = Multiple substitution management
  IF p_rdbtn1 IS NOT INITIAL
    AND p_user IS INITIAL.
    MESSAGE i010. "A WC user must be filled in
    w_check = 'X'.

  ELSEIF p_rdbtn2 IS NOT INITIAL
    AND p_file IS INITIAL.
    w_check = 'X'.

    MESSAGE i011. "A file name must be filled in
  ENDIF.

ENDFORM.                    " F100_SEL_PARAM_CTRL
*&---------------------------------------------------------------------*
*&      Form  F110_EXIST_USER_CTRL
*&---------------------------------------------------------------------*
*       Check if filled in user really exists
*----------------------------------------------------------------------*
FORM f110_exist_user_ctrl .
  DATA : s_usr02 LIKE usr02.

  SELECT SINGLE * FROM /cockpit/twc_ump
    INTO x_wc_ump
    WHERE wc_user = p_user.
  IF sy-subrc <> 0.
    SELECT SINGLE * FROM usr02 INTO s_usr02 WHERE bname = p_user.

    IF sy-subrc NE 0.
      MESSAGE i012 WITH p_user.   "The user & does not exist
      w_check = 'X'.
    ENDIF.

  ENDIF.

ENDFORM.                    " F110_EXIST_USER_CTRL
*&---------------------------------------------------------------------*
*&      Form  F120_EXIST_FILE_CTRL
*&---------------------------------------------------------------------*
*       Check if filled in file reaaly exists and get back data
*----------------------------------------------------------------------*
FORM f120_exist_file_ctrl .

  DATA: l_filename    TYPE string.

  REFRESH t_file_data[].

  MOVE p_file TO l_filename.
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename                = l_filename
      filetype                = 'ASC'
      has_field_separator     = ';'
    TABLES
      data_tab                = t_file_data
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      OTHERS                  = 17.

  IF sy-subrc <> 0.
    MESSAGE e013 INTO g_text. "The filled in file does not exist
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      TABLES
        ct_messages = t_messages.
  ENDIF.

  IF t_file_data[] IS INITIAL.
    MESSAGE e014 INTO g_text. "File is empty. No substitution to create.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      TABLES
        ct_messages = t_messages.
  ENDIF.

ENDFORM.                    " F120_EXIST_FILE_CTRL
*&---------------------------------------------------------------------*
*&      Form  F200_GET_USER_ACTIV_SUBST
*&---------------------------------------------------------------------*
*       For selected user, get back all current active substitution
*----------------------------------------------------------------------*
FORM f200_get_user_activ_subst .
  DATA : type_user_s TYPE /cockpit/twcs-wc_usertype.
  REFRESH: t_subst[].
  PERFORM user_activ_alv CHANGING type_user_s.
  SELECT * FROM /cockpit/twc_ums
    INTO TABLE t_subst
    WHERE wc_user = p_user
      AND wc_user_type = type_user_s
      AND active = con_true.

*  IF sy-subrc NE 0.
    SELECT * FROM hrus_d2
      INTO TABLE t_hrus_d2
      WHERE us_name = p_user
*        AND wc_user_type = type_user_s
        AND active = con_true.
    LOOP AT t_hrus_d2.
      MOVE :
  t_hrus_d2-us_name TO t_subst-wc_user,
t_hrus_d2-rep_name TO t_subst-substitute_user,
'S' TO t_subst-wc_user_type,
'S' TO t_subst-substitute_type,
t_hrus_d2-begda TO t_subst-valid_from,
t_hrus_d2-endda TO t_subst-valid_to,
t_hrus_d2-active TO t_subst-active.
      APPEND t_subst.
    ENDLOOP.

*  ENDIF.


ENDFORM.                    " F200_GET_USER_ACTIV_SUBST
*&---------------------------------------------------------------------*
*&      Form  F210_GET_FILE_DATA
*&---------------------------------------------------------------------*
*       Move file data to workable table
*----------------------------------------------------------------------*
FORM f210_get_file_data .

  DATA: lx_file       LIKE LINE OF t_file_data,
        lx_result     LIKE LINE OF t_result.

  REFRESH t_result[].

  LOOP AT t_file_data INTO lx_file.
    SPLIT lx_file-data AT c_separator INTO:
        lx_result-wc_user
        lx_result-substitute_user
        lx_result-valid_from
        lx_result-valid_to
        lx_result-active
        lx_result-delete.
    APPEND lx_result TO t_result.
  ENDLOOP.

ENDFORM.                    " F210_GET_FILE_DATA
*&---------------------------------------------------------------------*
*&      Module  STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*       PBO for screen 0100
*----------------------------------------------------------------------*
MODULE status_0100 OUTPUT.

  SET PF-STATUS '0100'.

  IF g_alv IS INITIAL.
    PERFORM f500_display_alv.
  ENDIF.

  g_wc_user = p_user.
  g_active = 'X'.

ENDMODULE.                 " STATUS_0100  OUTPUT
*&---------------------------------------------------------------------*
*&      Form  F500_DISPLAY_ALV
*&---------------------------------------------------------------------*
*       ALV display
*----------------------------------------------------------------------*
FORM f500_display_alv .

  DATA: ls_subst    LIKE LINE OF t_subst,
        ls_alv      LIKE LINE OF t_alv.

* Get ALV data
  IF t_alv[] IS INITIAL.
    LOOP AT t_subst INTO ls_subst.
      CLEAR ls_alv.
      MOVE-CORRESPONDING ls_subst TO ls_alv.
      APPEND ls_alv TO t_alv.
    ENDLOOP.
  ENDIF.

  IF g_alv IS INITIAL.
* Create container and handle exceptions
    CREATE OBJECT g_container
      EXPORTING
        container_name              = 'ALV_CONTAINER'
      EXCEPTIONS
        cntl_error                  = 1
        cntl_system_error           = 2
        create_error                = 3
        lifetime_error              = 4
        lifetime_dynpro_dynpro_link = 5.

* Create an instance of alv control
    CREATE OBJECT g_alv
      EXPORTING
        i_parent = g_container.

    PERFORM f501_init_layout_0100.
    PERFORM f502_init_fieldcat_0100.
  ENDIF.

* Display the Grids
  CALL METHOD g_alv->set_table_for_first_display
    EXPORTING
      i_save           = 'A'
      i_structure_name = 'ZSUBSTITUTES'
      is_layout        = x_layout
    CHANGING
      it_fieldcatalog  = t_fieldcat
      it_outtab        = t_alv.

  CALL METHOD cl_gui_alv_grid=>set_focus
    EXPORTING
      control = g_alv.

ENDFORM.                    " F500_DISPLAY_ALV
*&---------------------------------------------------------------------*
*&      Form  F501_INIT_LAYOUT_0100
*&---------------------------------------------------------------------*
*       ALV Layout initialization
*----------------------------------------------------------------------*
FORM f501_init_layout_0100 .

  CLEAR x_layout.

  x_layout-no_rowmark = 'X'.
  x_layout-zebra      = 'X'.
  x_layout-no_toolbar = 'X'.

*  gs_layout-stylefname = 'CELL'.
*  gs_layout-ctab_fname = 'COLR'.

ENDFORM.                    " F501_INIT_LAYOUT_0100
*&---------------------------------------------------------------------*
*&      Form  F502_INIT_FIELDCAT_0100
*&---------------------------------------------------------------------*
*       ALV fieldcat management
*----------------------------------------------------------------------*
FORM f502_init_fieldcat_0100 .


  DATA: lt_fieldcat_tmp TYPE slis_t_fieldcat_alv,
        lx_fieldcat_tmp LIKE LINE OF lt_fieldcat_tmp,
        lx_fieldcat     LIKE LINE OF t_fieldcat.

* Get fieldcat corresponding to ALV structure
  REFRESH: lt_fieldcat_tmp[], t_fieldcat[].
  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_structure_name       = 'ZSUBSTITUTES'
      i_bypassing_buffer     = 'X'
    CHANGING
      ct_fieldcat            = lt_fieldcat_tmp
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

  LOOP AT lt_fieldcat_tmp INTO lx_fieldcat_tmp.
    CLEAR lx_fieldcat.
    MOVE-CORRESPONDING lx_fieldcat_tmp TO lx_fieldcat.

    CASE lx_fieldcat-fieldname.
      WHEN 'DELETE'.
        lx_fieldcat-edit = 'X'.
        lx_fieldcat-checkbox = 'X'.
        lx_fieldcat-outputlen = 3.
      WHEN OTHERS.
    ENDCASE.

    APPEND lx_fieldcat TO t_fieldcat.
  ENDLOOP.

ENDFORM.                    " F502_INIT_FIELDCAT_0100
*&---------------------------------------------------------------------*
*&      Module  EXIT_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE exit_command_0100 INPUT.

  PERFORM f599_refresh_data.
  LEAVE TO SCREEN 0.

ENDMODULE.                 " EXIT_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*&      Form  F599_REFRESH_DATA
*&---------------------------------------------------------------------*
*       Refresh global data
*----------------------------------------------------------------------*
FORM f599_refresh_data .

  CALL METHOD g_alv->free.
  CALL METHOD g_container->free.

  REFRESH:  t_alv[],
            t_subst[],
            t_fieldcat[].

  CLEAR:  x_layout,
          g_alv,
          g_container,
          g_wc_user,
          g_substitute_user,
          g_valid_from,
          g_valid_to,
          g_active.

ENDFORM.                    " F599_REFRESH_DATA
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*       PAI for screen 0100
*----------------------------------------------------------------------*
MODULE user_command_0100 INPUT.

  DATA: l_begda     TYPE char10,
        l_endda     TYPE char10,
        l_valid     TYPE xfeld.

  DATA: ls_alv      LIKE LINE OF t_alv.

  CLEAR g_error.

  CASE sy-ucomm.
    WHEN 'CREATE'.
* Create a new substitution
** Data from screen control
      CLEAR g_error.
** RBE 09072011
      PERFORM user_type_sub CHANGING type_user type_user_s.
      PERFORM f510_creation_data_control.

      CHECK g_error IS INITIAL.
** Create the substitution


      CALL FUNCTION 'ZCOCKPIT_WC_SUBSTITUTE_SET'
        EXPORTING
          i_user            = g_wc_user
*** RBE 09072011
*          i_user_type       = con_internet_user
          i_user_type = type_user
***
          i_subs_user_email = ' '
          i_valid_from      = g_valid_from
          i_valid_to        = g_valid_to
          i_active          = g_active
          i_subs_user       = g_substitute_user
          i_subs_user_type  = type_user_s
        EXCEPTIONS
          error_occured     = 1
          OTHERS            = 2.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        g_error = 'X'.
      ELSE.
        WRITE:  g_valid_from  TO l_begda,
                g_valid_to    TO l_endda.
*** Substitution for & by & from & to & has been activated
        MESSAGE s015 WITH p_user g_substitute_user
                          l_begda l_endda.
      ENDIF.

    WHEN 'DELETE'.
* Get ALV data
      CALL METHOD g_alv->check_changed_data
        IMPORTING
          e_valid = l_valid.

* Delete selected substitution
      LOOP AT t_alv INTO ls_alv
        WHERE delete IS NOT INITIAL.
        PERFORM user_type_del CHANGING type_user type_user_s.
        CALL FUNCTION 'ZCOCKPIT_WC_SUBSTITUTE_SET'
          EXPORTING
            i_user            = p_user
*** RBE 09072011
*            i_user_type       = con_internet_user
            i_user_type = type_user
*** RBE
            i_subs_user_email = ' '
            i_valid_from      = ls_alv-valid_from
            i_valid_to        = ls_alv-valid_to
            i_active          = ' '
            i_delete          = ls_alv-delete
            i_subs_user       = ls_alv-substitute_user
            i_subs_user_type  = type_user_s
          EXCEPTIONS
            error_occured     = 1
            OTHERS            = 2.
        IF sy-subrc <> 0.
          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
          g_error = 'X'.
        ENDIF.

      ENDLOOP.

      IF g_error IS INITIAL.
        MESSAGE s016.     "All selected substitutions are deleted
      ENDIF.

    WHEN 'CANCEL'.
      CLEAR g_error.
  ENDCASE.

  IF g_error IS INITIAL.
    PERFORM f599_refresh_data.
    PERFORM f200_get_user_activ_subst.
*    PERFORM f500_display_alv.

*    LEAVE TO SCREEN 0.
  ENDIF.

ENDMODULE.                 " USER_COMMAND_0100  INPUT
*&---------------------------------------------------------------------*
*&      Form  F510_CREATION_DATA_CONTROL
*&---------------------------------------------------------------------*
*       Control data which will be used for new subsitution creation
*----------------------------------------------------------------------*
FORM f510_creation_data_control .

  DATA: l_wc_user   LIKE /cockpit/twc_ump-wc_user.

  DATA: lx_wc_ump   TYPE /cockpit/twc_ump.

  DATA : ls_usr02 LIKE usr02.

* Check if data are filled in
  IF g_substitute_user IS INITIAL
    OR g_valid_from IS INITIAL.
    MESSAGE e017.   "Substitute user and beg. date are obligatory
    g_error = con_true.
    EXIT.
  ENDIF.

* Check substitute user exist
  MOVE g_substitute_user TO l_wc_user.
  SELECT SINGLE * FROM /cockpit/twc_ump
    INTO lx_wc_ump
    WHERE wc_user = l_wc_user.
  IF sy-subrc <> 0.
    SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = l_wc_user.
    IF sy-subrc NE 0.
      MESSAGE e018 WITH g_substitute_user. "WC User & does not exists
      g_error = con_true.
      EXIT.
    ENDIF.
  ENDIF.

* Check if validity period is OK
  IF g_valid_to LT g_valid_from.
    MESSAGE e019. "Wrong validity period : end date before beg. date
    g_error = 'X'.
    EXIT.
  ELSEIF g_valid_to LT sy-datum.
    MESSAGE e020. "Wrong validity period : Validity period already ended
    g_error = 'X'.
    EXIT.
  ENDIF.

ENDFORM.                    " F510_CREATION_DATA_CONTROL
*&---------------------------------------------------------------------*
*&      Form  F000_BAL_LOG_CREATION
*&---------------------------------------------------------------------*
*       Creation of the message log
*----------------------------------------------------------------------*
FORM f000_bal_log_creation .

  CLEAR: x_log, x_log_handle.
  x_log-object = 'ZFICOCKPIT'.
  x_log-subobject = 'SUBST_CREA'.

  CALL FUNCTION 'BAL_LOG_CREATE'
    EXPORTING
      i_s_log                 = x_log
    IMPORTING
      e_log_handle            = x_log_handle
    EXCEPTIONS
      log_header_inconsistent = 1
      OTHERS                  = 2.
  IF sy-subrc <> 0.
** En cas de problème de log, vrai plantage du programme pour résolution
    MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ENDIF.

*  IF p_test = 'X'.
**    MESSAGE w742(zf) INTO g_text.
*    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
*      TABLES
*        ct_messages = t_messages.
*  ENDIF.

ENDFORM.                    " F000_BAL_LOG_CREATION
*&---------------------------------------------------------------------*
*&      Form  F600_SUBSTITUTION_CREATE
*&---------------------------------------------------------------------*
*       Create all subsitution
*----------------------------------------------------------------------*
FORM f600_substitution_create .

  DATA: BEGIN OF lx_deletion,
        substitute_user LIKE /cockpit/twc_ums-substitute_user,
        valid_from LIKE /cockpit/twc_ums-valid_from,
        valid_to LIKE /cockpit/twc_ums-valid_to,
        END OF lx_deletion,
        lt_deletion     LIKE TABLE OF lx_deletion.

  DATA: lt_result_tmp   LIKE TABLE OF x_result,
        ls_subst        LIKE LINE OF t_subst,
        ls_hrus_d2      LIKE LINE OF t_hrus_d2.

  CLEAR g_error.

  IF t_result[] IS NOT INITIAL.
* Check if user really exists
    REFRESH t_user[].
    SELECT * FROM /cockpit/twc_ump
      INTO TABLE t_user
      FOR ALL ENTRIES IN t_result
      WHERE ( wc_user = t_result-wc_user
            OR wc_user = t_result-substitute_user ).
    SORT t_user BY wc_user.

    READ TABLE t_result WITH KEY delete = con_true
      TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
** There is at least one deletion => data selection to do all possible
** deletion
      lt_result_tmp[] = t_result[].
      DELETE lt_result_tmp WHERE delete = con_false.
      REFRESH: t_subst[].

      IF lt_result_tmp[] IS NOT INITIAL.
        SELECT * FROM /cockpit/twc_ums
          INTO TABLE t_subst
          FOR ALL ENTRIES IN lt_result_tmp
          WHERE wc_user = lt_result_tmp-wc_user
* JBLA - 21/07/2011 - DEB - SUP
*            AND wc_user_type = con_internet_user
* JBLA - 21/07/2011 - FIN - SUP
            AND active = con_true.
      ENDIF.
    ENDIF.
  ENDIF.

* data treatment
  LOOP AT t_result INTO x_result.
    CLEAR g_error.
    g_index = sy-tabix.

** Controls
*** Check if user and subsitute exists
    PERFORM f601_wc_user_control.
    IF x_result-active IS NOT INITIAL
      AND g_error IS INITIAL.
*** Check validity period only for creation
      PERFORM f602_validity_period_ctrl.
    ENDIF.
*** Check if no errors
    CHECK g_error IS INITIAL.

    IF x_result-active IS NOT INITIAL.
** Creation mode
      g_wc_user = x_result-wc_user.
      g_substitute_user = x_result-substitute_user.
      PERFORM user_type_sub CHANGING type_user type_user_s.
*      PERFORM user_type_xresult CHANGING type_user.
      CALL FUNCTION 'ZCOCKPIT_WC_SUBSTITUTE_SET'
        EXPORTING
          i_user            = x_result-wc_user
          i_user_type       = type_user
          i_subs_user_email = ' '
          i_valid_from      = x_result-valid_from
          i_valid_to        = x_result-valid_to
          i_active          = x_result-active
          i_subs_user       = x_result-substitute_user
          i_subs_user_type  = type_user_s
        EXCEPTIONS
          error_occured     = 1
          OTHERS            = 2.
      IF sy-subrc <> 0.
        MESSAGE e021 WITH g_index INTO g_text.
        CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
          TABLES
            ct_messages = t_messages.

        MESSAGE e021 INTO g_text.
        CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
          EXPORTING
            ic_duplicates = con_true
          TABLES
            ct_messages   = t_messages.
      ELSE.
        MESSAGE s015 WITH x_result-wc_user
                          x_result-substitute_user
                          x_result-valid_from
                          x_result-valid_to
                          INTO g_text.
        CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
          TABLES
            ct_messages = t_messages.
      ENDIF.

    ELSEIF x_result-delete IS NOT INITIAL.
** Deletion mode
      REFRESH lt_deletion[].
      IF x_result-substitute_user IS INITIAL.
*** Check if substitute is filled in
***     => If not = Delete all substitutions for WC user
        LOOP AT t_subst INTO ls_subst
          WHERE wc_user = x_result-wc_user.
          CLEAR lx_deletion.
          lx_deletion-substitute_user = ls_subst-substitute_user.
          lx_deletion-valid_from = ls_subst-valid_from.
          lx_deletion-valid_to = ls_subst-valid_to.
          APPEND lx_deletion TO lt_deletion.
        ENDLOOP.

        REFRESH t_hrus_d2.
        SELECT * FROM hrus_d2 INTO TABLE t_hrus_d2
                      WHERE US_NAME = x_result-wc_user.

        IF sy-subrc = 0.

          LOOP AT t_hrus_d2 into ls_hrus_d2.
            CLEAR lx_deletion.
            lx_deletion-substitute_user = ls_hrus_d2-rep_name.
            lx_deletion-valid_from = ls_hrus_d2-begda.
            lx_deletion-valid_to = ls_hrus_d2-endda.
            APPEND lx_deletion TO lt_deletion.

          ENDLOOP.

        ENDIF.



      ELSE.
        IF x_result-valid_from IS INITIAL.
*** Check if beg. validity date is filled in
***       => If not = delete all substitution for WC user and substitute
***          user which is filled in
          LOOP AT t_subst INTO ls_subst
            WHERE wc_user = x_result-wc_user
              AND substitute_user = x_result-substitute_user.
            CLEAR lx_deletion.
            lx_deletion-substitute_user = ls_subst-substitute_user.
            lx_deletion-valid_from = ls_subst-valid_from.
            lx_deletion-valid_to = ls_subst-valid_to.
            APPEND lx_deletion TO lt_deletion.
          ENDLOOP.

        REFRESH t_hrus_d2.
        SELECT * FROM hrus_d2 INTO TABLE t_hrus_d2
                      WHERE us_name = x_result-wc_user
                      AND rep_name = x_result-substitute_user.

        IF sy-subrc = 0.

          LOOP AT t_hrus_d2 into ls_hrus_d2.
            CLEAR lx_deletion.
            lx_deletion-substitute_user = ls_hrus_d2-rep_name.
            lx_deletion-valid_from = ls_hrus_d2-begda.
            lx_deletion-valid_to = ls_hrus_d2-endda.
            APPEND lx_deletion TO lt_deletion.

          ENDLOOP.

        ENDIF.

        ELSE.
          lx_deletion-substitute_user = x_result-substitute_user.
          lx_deletion-valid_from = x_result-valid_from.
          lx_deletion-valid_to = x_result-valid_to.
          APPEND lx_deletion TO lt_deletion.
        ENDIF.
      ENDIF.

*** Delete all selected substitutions
      LOOP AT lt_deletion INTO lx_deletion.

      g_wc_user = x_result-wc_user.
      g_substitute_user = x_result-substitute_user.
      PERFORM user_type_sub CHANGING type_user type_user_s.
        CALL FUNCTION 'ZCOCKPIT_WC_SUBSTITUTE_SET'
          EXPORTING
            i_user            = x_result-wc_user
            i_user_type       = type_user
            i_subs_user_email = ' '
            i_valid_from      = lx_deletion-valid_from
            i_valid_to        = lx_deletion-valid_to
            i_active          = ' '
            i_delete          = x_result-delete
            i_subs_user       = lx_deletion-substitute_user
            i_subs_user_type  = type_user_s
          EXCEPTIONS
            error_occured     = 1
            OTHERS            = 2.
        IF sy-subrc <> 0.
          MESSAGE e021 WITH g_index INTO g_text.
          CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
            TABLES
              ct_messages = t_messages.

          MESSAGE e136(/cockpit/wc) INTO g_text. "Standard error message
          "from /COCKPIT/WC_SUBSTITUTE_SET
          CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
            EXPORTING
              ic_duplicates = con_true
            TABLES
              ct_messages   = t_messages.
        ELSE.
          MESSAGE s015 WITH x_result-wc_user
                            lx_deletion-substitute_user
                            lx_deletion-valid_from
                            lx_deletion-valid_to
                            INTO g_text.
          CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
            TABLES
              ct_messages = t_messages.
        ENDIF.
      ENDLOOP.

    ELSE.
** Neither activation nor deletion => Useless action
      MESSAGE e021 WITH g_index INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        TABLES
          ct_messages = t_messages.

      MESSAGE e021 INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        EXPORTING
          ic_duplicates = con_true
        TABLES
          ct_messages   = t_messages.
    ENDIF.

  ENDLOOP.

ENDFORM.                    " F600_SUBSTITUTION_CREATE
*&---------------------------------------------------------------------*
*&      Form  F601_WC_USER_CONTROL
*&---------------------------------------------------------------------*
*       Control if WC user filled in the external file really exist
*----------------------------------------------------------------------*
FORM f601_wc_user_control.
  TABLES usr02.

* Control WC user
  READ TABLE t_user WITH KEY wc_user = x_result-wc_user
      TRANSPORTING NO FIELDS BINARY SEARCH.
  IF sy-subrc <> 0.

* Control SAP existence
    SELECT SINGLE * FROM usr02
                    WHERE BNAME = x_result-wc_user.

    IF sy-subrc <> 0.

      MESSAGE e021 WITH g_index INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        TABLES
          ct_messages = t_messages.

      MESSAGE e021 WITH x_result-wc_user INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        EXPORTING
          ic_duplicates = con_true
        TABLES
          ct_messages   = t_messages.

      g_error = 'X'.

    ENDIF.

  ENDIF.

* Control WC substitute
  CHECK x_result-substitute_user IS NOT INITIAL.
  READ TABLE t_user WITH KEY wc_user = x_result-substitute_user
      TRANSPORTING NO FIELDS BINARY SEARCH.
  IF sy-subrc <> 0.

* Control SAP existence
    SELECT SINGLE * FROM usr02
                WHERE BNAME = x_result-substitute_user.

    IF sy-subrc <> 0.

      MESSAGE e021 WITH g_index INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        TABLES
          ct_messages = t_messages.

      MESSAGE e021 WITH x_result-substitute_user INTO g_text.
      CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
        EXPORTING
          ic_duplicates = con_true
        TABLES
          ct_messages   = t_messages.

      g_error = 'X'.

    ENDIF.

  ENDIF.

ENDFORM.                    " F601_WC_USER_CONTROL
*&---------------------------------------------------------------------*
*&      Form  F602_VALIDITY_PERIOD_CTRL
*&---------------------------------------------------------------------*
*       Control if validity period filled in the external file is
*       relevant
*----------------------------------------------------------------------*
FORM f602_validity_period_ctrl.

* Control dates format
  IF NOT x_result-valid_to CO '0123456789'
    OR NOT x_result-valid_from CO '0123456789'.
    MESSAGE e021 WITH g_index INTO g_text.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      TABLES
        ct_messages = t_messages.

    MESSAGE e021 INTO g_text. "Wrong date format
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      EXPORTING
        ic_duplicates = con_true
      TABLES
        ct_messages   = t_messages.

    g_error = 'X'.
  ENDIF.

* Compare ending date with starting date
  IF x_result-valid_to LT x_result-valid_from.
    MESSAGE e021 WITH g_index INTO g_text.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      TABLES
        ct_messages = t_messages.

    MESSAGE e021 INTO g_text.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      EXPORTING
        ic_duplicates = con_true
      TABLES
        ct_messages   = t_messages.

    g_error = 'X'.
  ENDIF.

* Check if validity period is relevant
  IF x_result-valid_to LT sy-datum.
    MESSAGE e021 WITH g_index INTO g_text.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      TABLES
        ct_messages = t_messages.

    MESSAGE e021 INTO g_text.
    CALL FUNCTION '/COCKPIT/OBJ_SYSMESSAGE_APPEND'
      EXPORTING
        ic_duplicates = con_true
      TABLES
        ct_messages   = t_messages.

    g_error = 'X'.
  ENDIF.

ENDFORM.                    " F602_VALIDITY_PERIOD_CTRL
*&---------------------------------------------------------------------*
*&      Form  F610_BAL_LOG_SAVE
*&---------------------------------------------------------------------*
*       Save log message
*----------------------------------------------------------------------*
FORM f610_bal_log_save .

  DATA: lx_message    LIKE LINE OF t_messages.

  LOOP AT t_messages INTO lx_message.
    PERFORM f611_add_bal_msg USING lx_message.
  ENDLOOP.

* Message log saving
  CALL FUNCTION 'BAL_DB_SAVE'
    EXPORTING
      i_save_all = 'X'.

ENDFORM.                    " F610_BAL_LOG_SAVE
*&---------------------------------------------------------------------*
*&      Form  F611_ADD_BAL_MSG
*&---------------------------------------------------------------------*
*       Add message in Bal Log
*----------------------------------------------------------------------*
FORM f611_add_bal_msg  USING    px_message TYPE bapiret2.

  DATA: lx_msg    TYPE bal_s_msg.

  lx_msg-msgty     = px_message-type.
  lx_msg-msgid     = px_message-id.
  lx_msg-msgno     = px_message-number.
  lx_msg-msgv1     = px_message-message_v1.
  lx_msg-msgv2     = px_message-message_v2.
  lx_msg-msgv3     = px_message-message_v3.
  lx_msg-msgv4     = px_message-message_v4.
  CASE px_message-type.
    WHEN 'A'.
      lx_msg-probclass = '1'.
    WHEN 'E'.
      lx_msg-probclass = '2'.
    WHEN 'W'.
      lx_msg-probclass = '3'.
    WHEN 'S' OR 'I'.
      lx_msg-probclass = '4'.
    WHEN OTHERS.
      lx_msg-probclass = '4'.
  ENDCASE.

  CALL FUNCTION 'BAL_LOG_MSG_ADD'
    EXPORTING
      i_s_msg = lx_msg.

ENDFORM.                    " F611_ADD_BAL_MSG
*&---------------------------------------------------------------------*
*&      Form  F620_BAL_LOG_DISPLAY
*&---------------------------------------------------------------------*
*       Display messages
*----------------------------------------------------------------------*
FORM f620_bal_log_display .
  CALL FUNCTION 'BAL_DSP_LOG_DISPLAY'.
ENDFORM.                    " F620_BAL_LOG_DISPLAY
*&---------------------------------------------------------------------*
*&      Form  USER_TYPE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_TYPE_USER  text
*----------------------------------------------------------------------*
FORM user_type  CHANGING type_user TYPE /cockpit/twcs-wc_usertype.
  DATA : ls_usr02 LIKE usr02,
  ls_ump LIKE /cockpit/twc_ump.
  CLEAR ls_usr02.
  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = g_wc_user.
  IF sy-subrc = 0.
    type_user = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = g_wc_user.
    IF sy-subrc = 0.
      type_user = 'I'.
    ELSE.

      MESSAGE e026 WITH g_wc_user.
    ENDIF.
  ENDIF.

ENDFORM.                    " USER_TYPE
*&---------------------------------------------------------------------*
*&      Form  USER_TYPE_XRESULT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_TYPE_USER  text
*----------------------------------------------------------------------*
FORM user_type_xresult  CHANGING x_type_user TYPE /cockpit/twcs-wc_usertype.
  DATA : ls_usr02 LIKE usr02,
  ls_ump LIKE /cockpit/twc_ump.
  CLEAR ls_usr02.
  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = g_wc_user.
  IF sy-subrc = 0.
    type_user = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = g_wc_user.
    IF sy-subrc = 0.
      type_user = 'I'.
    ELSE.

      MESSAGE e026 WITH g_wc_user.
    ENDIF.
  ENDIF.

ENDFORM.                    " USER_TYPE_XRESULT
*&---------------------------------------------------------------------*
*&      Form  USER_TYPE_SUB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_TYPE_USER  text
*----------------------------------------------------------------------*
FORM user_type_sub  CHANGING type_user TYPE /cockpit/twcs-wc_usertype
                             type_user_s TYPE /cockpit/twcs-wc_usertype.


  DATA : ls_usr02 LIKE usr02,
  ls_ump LIKE /cockpit/twc_ump.
  CLEAR ls_usr02.
  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = g_substitute_user.
  IF sy-subrc = 0.
    type_user_s = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = g_substitute_user.
    IF sy-subrc = 0.
      type_user_s = 'I'.
    ELSE.
      MESSAGE e026 WITH g_wc_user.
    ENDIF.
  ENDIF.

  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = g_wc_user.
  IF sy-subrc = 0.
    type_user = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = g_wc_user.
    IF sy-subrc = 0.
      type_user = 'I'.
    ELSE.
      MESSAGE e026 WITH g_wc_user.
    ENDIF.


  ENDIF.

ENDFORM.                    " USER_TYPE_SUB
*&---------------------------------------------------------------------*
*&      Form  USER_TYPE_DEL
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_TYPE_USER  text
*----------------------------------------------------------------------*
FORM user_type_del  CHANGING type_user TYPE /cockpit/twcs-wc_usertype
                             type_user_s TYPE /cockpit/twcs-wc_usertype..
  DATA : ls_usr02 LIKE usr02,
  ls_ump LIKE /cockpit/twc_ump.
  CLEAR ls_usr02.
  CLEAR ls_usr02.
  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = ls_alv-substitute_user.
  IF sy-subrc = 0.
    type_user_s = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = ls_alv-substitute_user.
    IF sy-subrc = 0.
      type_user_s = 'I'.
    ELSE.
      MESSAGE e026 WITH g_substitute_user.
    ENDIF.
  ENDIF.

  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = g_wc_user.
  IF sy-subrc = 0.
    type_user = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = g_wc_user.
    IF sy-subrc = 0.
      type_user = 'I'.
    ELSE.
      MESSAGE e026 WITH g_wc_user.
    ENDIF.


  ENDIF.

ENDFORM.                    " USER_TYPE_DEL
*&---------------------------------------------------------------------*
*&      Form  USER_ACTIV_ALV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      <--P_TYPE_USER  text
*----------------------------------------------------------------------*
FORM user_activ_alv  CHANGING type_user_s.
  DATA : ls_usr02 LIKE usr02,
  ls_ump LIKE /cockpit/twc_ump.
  CLEAR ls_usr02.
  CLEAR ls_usr02.
  SELECT SINGLE * FROM usr02 INTO ls_usr02 WHERE bname = p_user.
  IF sy-subrc = 0.
    type_user_s = 'S'.
  ELSE.
    SELECT SINGLE * FROM /cockpit/twc_ump INTO ls_ump WHERE wc_user = p_user.
    IF sy-subrc = 0.
      type_user_s = 'I'.
    ELSE.
      MESSAGE e026 WITH g_substitute_user.
    ENDIF.
  ENDIF.
ENDFORM.                    " USER_ACTIV_ALV
