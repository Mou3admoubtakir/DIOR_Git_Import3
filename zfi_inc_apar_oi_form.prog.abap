*&---------------------------------------------------------------------*
*&  Include           ZFICOCOR001_FORM
*&---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*&      Form  F_INIT
*&---------------------------------------------------------------------*
*      Initialise all variable, tables before running program
*----------------------------------------------------------------------*
FORM f_init .

  REFRESH:gt_sfile ,
          gt_ofileh  ,
          gt_ofilei  ,
          gt_mappingh ,
          gt_mappingi ,
          gt_reterr  ,
          gt_fieldcatalog ,
          gt_tab .


  CLEAR:
          gst_lsmw    ,
          gst_reterr  ,
          gt_srcetable ,
          gst_srceline  ,
          gt_outtable ,
          gst_outline  ,
          gt_fldcat  ,
          gst_fldcat ,
          gv_error,
          gv_subrc ,
          gv_first.
  UNASSIGN:
          <gt_srcetable>,
          <fs_srcetable>,
          <gt_outtable> ,
          <fs_outtable>,
          <fs_struct>,
          <fs_mappingh>,
          <fs_mappingi>,
          <fs_struct2>,
          <fs_convt>
          .

  gv_select = text-t07.



ENDFORM.                    " F_INIT
*&---------------------------------------------------------------------*
*&      Form  F_MAPPING
*&---------------------------------------------------------------------*
*       Retrieve the Structures and perform mapping
*----------------------------------------------------------------------*
FORM f_mapping .

  DATA : lt_intern    TYPE  kcde_cells OCCURS 0 WITH HEADER LINE.
  DATA : lv_index     TYPE i,
         lv_fldnm     TYPE string,
         lv_error     TYPE c,
         lv_type      TYPE c,
         lv_comp      TYPE i,
         lv_len       TYPE i,
         lv_dec       TYPE i,
         lv_ind       TYPE c,
         lv_count     TYPE i,
         lv_num(30)   TYPE c,
         lv_pos(30)   TYPE c,
         lv_row       TYPE i.
  DATA:  lv_func      TYPE rs38l_fnam,
         lv_sid(30)   TYPE c,
         lv_oid(30)   TYPE c,
         lv_out           TYPE string,
         lv_str           TYPE string,
         lv_file          TYPE localfile,
         lv_target(30)    TYPE c,
         lv_zinput3(30)   TYPE c,
         lv_message       TYPE string.
  DATA: lt_itab           TYPE STANDARD TABLE OF string,
        lt_csv_converted  TYPE  truxs_t_text_data,
        lst_csv_converted TYPE LINE OF truxs_t_text_data.

  DATA dref               TYPE REF TO data.
  FIELD-SYMBOLS : <fs>    TYPE ANY,
                  <fs1>   TYPE ANY,
                  <fs_wa> LIKE LINE OF lt_itab.



  PERFORM f_init.

  IF cb_locl EQ gc_x AND p_outfi IS INITIAL.
    " warning message that file only saved on system
    MESSAGE w016.
    CLEAR cb_locl.
  ENDIF.

  "get the Source file Structure
  SELECT * FROM zcorfi004t_src
  INTO TABLE gt_sfile
  WHERE zcode   EQ  gc_devid
  AND   zdomain EQ  gc_domain
  AND   zdata   EQ  gc_source
  AND   zinput1 EQ  p_cocd
  AND   zinput2 EQ  p_target.
  IF sy-subrc NE 0.
    "error message with no parameters for default source structure.
    MESSAGE e010 WITH text-t03 p_cocd INTO gst_reterr-message.
    APPEND gst_reterr TO gt_reterr.
    CLEAR gst_reterr.
    lv_error = gc_x.

  ELSE.
    SORT   gt_sfile BY zinput3.
    lv_sid = p_cocd.
  ENDIF.
  IF lv_error NE gc_x.

    "loop at the source structure definition to create a catalogue of the fields
    LOOP AT gt_sfile ASSIGNING <fs_struct>.
      IF <fs_struct>-zinput4 EQ gc_skip.
        MOVE lv_count TO lv_ind.
        CONCATENATE <fs_struct>-zinput4 lv_ind INTO <fs_struct>-zinput4.
        lv_count = lv_count + 1.
      ENDIF.

*        MOVE <fs_struct>-zinput3 TO lv_ind.
*
*        CONCATENATE gc_col
*
*                    lv_ind
*
*               INTO lv_fldnm.


      SPLIT <fs_struct>-zinput4 AT space INTO TABLE lt_itab.

      LOOP AT lt_itab ASSIGNING <fs_wa>.

        IF sy-tabix = 1.
          lv_str = <fs_wa>.
        ELSE.
          CONCATENATE lv_str gc_undscr <fs_wa> INTO lv_str.
        ENDIF.

      ENDLOOP.
      IF <fs_struct>-zinput4 CS gc_skip.
        <fs_struct>-zinput4 = gc_skip.
      ENDIF.
      gst_fldcat-fieldname =   lv_str.




*        gst_fldcat-fieldname = lv_fldnm.

      gst_fldcat-datatype = <fs_struct>-zoutput1.

      gst_fldcat-intlen = <fs_struct>-zoutput2.

      gst_fldcat-decimals =  <fs_struct>-zoutput3.


      APPEND gst_fldcat TO gt_fldcat.
      CLEAR: lv_index,gst_fldcat.
*      ENDIF.
    ENDLOOP.
    "create a table with the type definition from Source table defined in parameters
    CALL METHOD cl_alv_table_create=>create_dynamic_table
      EXPORTING
        it_fieldcatalog = gt_fldcat
      IMPORTING
        ep_table        = gt_srcetable.

    ASSIGN gt_srcetable->* TO <gt_srcetable>.

* Create dynamic work area and assign to FS

    CREATE DATA gst_srceline LIKE LINE OF <gt_srcetable>.

    ASSIGN gst_srceline->* TO <fs_srcetable>.

    REFRESH lt_itab.

    SPLIT p_target AT gc_undscr INTO TABLE lt_itab.
    READ TABLE lt_itab INTO lv_target INDEX 1.

    "get the output file structure
    SELECT * FROM zcorfi004t_targt
    INTO TABLE gt_ofileh
    WHERE zcode   EQ  gc_devid
    AND   zdomain EQ  gc_domain
    AND   zdata   EQ  gc_outh
    AND   zinput1 EQ  p_cocd
    AND   zinput2 EQ  lv_target.
    IF sy-subrc NE 0.

      MESSAGE e011 WITH text-t08 p_cocd p_target INTO gst_reterr-message.
      APPEND gst_reterr TO gt_reterr.
      CLEAR gst_reterr.
      lv_error = gc_x.

    ELSE.

      SORT   gt_ofileh BY zinput3.
      lv_oid = p_cocd.
    ENDIF.
    "get the output file structure
    SELECT * FROM zcorfi004t_targt
    INTO TABLE gt_ofilei
    WHERE zcode   EQ  gc_devid
    AND   zdomain EQ  gc_domain
    AND   zdata   EQ  gc_outi
    AND   zinput1 EQ  p_cocd
    AND   zinput2 EQ  lv_target.
    IF sy-subrc NE 0.

      MESSAGE e011 WITH text-t08 p_cocd p_target INTO gst_reterr-message.
      APPEND gst_reterr TO gt_reterr.
      CLEAR gst_reterr.
      lv_error = gc_x.

    ELSE.
      SORT   gt_ofilei BY zinput3.
      lv_oid = p_cocd.
    ENDIF.


    IF lv_error NE gc_x.

      REFRESH  gt_fldcat.
      CLEAR gst_fldcat.
      "loop at the output file structure to create a catalogue of the fields
      LOOP AT gt_ofileh ASSIGNING <fs_struct2>.

*        gst_fldcat-fieldname = <fs_struct2>-zoutput1.




        SPLIT <fs_struct2>-zoutput1 AT space INTO TABLE lt_itab.

        LOOP AT lt_itab ASSIGNING <fs_wa>.

          IF sy-tabix = 1.
            lv_str = <fs_wa>.
          ELSE.
            CONCATENATE lv_str gc_undscr <fs_wa> INTO lv_str.
          ENDIF.

        ENDLOOP.

        gst_fldcat-fieldname =   lv_str.

        IF <fs_struct2>-zoutput2 IS NOT INITIAL .
***********************************************************************
*          TRY.
*              CREATE DATA dref TYPE  (<fs_struct2>-zoutput2).
*            CATCH CX_SY_CREATE_DATA_ERROR.
*              CONCATENATE text-004 <fs_struct2>-zoutput2 text-005 INTO lv_message SEPARATED BY space.
*              MESSAGE lv_message TYPE gc_e.
*          ENDTRY.
***********************************************************************
*
**          CREATE DATA dref TYPE  (<fs_struct2>-zoutput2).
*
*          ASSIGN dref->* TO <fs>.
*
*          DESCRIBE FIELD <fs>  TYPE lv_type COMPONENTS lv_comp
*                               LENGTH lv_len IN BYTE MODE
*                               DECIMALS lv_dec.
*
*          gst_fldcat-inttype = lv_type.
*
*          gst_fldcat-intlen  = lv_len.
*          gst_fldcat-decimals = lv_dec.
*        ELSE.
          gst_fldcat-inttype = <fs_struct2>-zoutput2.

          gst_fldcat-intlen  = <fs_struct2>-zoutput3.
          gst_fldcat-decimals = <fs_struct2>-zoutput4.
        ENDIF.


        APPEND gst_fldcat TO gt_fldcat.

        CLEAR: gst_fldcat,lv_str.
      ENDLOOP.
*      "create a table with type as defined in parameters
*      CALL METHOD cl_alv_table_create=>create_dynamic_table
*        EXPORTING
*          it_fieldcatalog = gt_fldcat
*        IMPORTING
*          ep_table        = gt_outtableh.
*
*      ASSIGN gt_outtableh->* TO <gt_outtableh>.
*
** Create dynamic work area and assign to FS
*
*      CREATE DATA gst_outlineh LIKE LINE OF <gt_outtableh>.
*
*      ASSIGN gst_outlineh->* TO <fs_outtableh>.

*
*      REFRESH  gt_fldcat.
*      CLEAR gst_fldcat.
      "loop at the output file structure to create a catalogue of the fields
      LOOP AT gt_ofilei ASSIGNING <fs_struct2>.

*        gst_fldcat-fieldname = <fs_struct2>-zoutput1.

        SPLIT <fs_struct2>-zoutput1 AT space INTO TABLE lt_itab.

        LOOP AT lt_itab ASSIGNING <fs_wa>.

          IF sy-tabix = 1.
            lv_str = <fs_wa>.
          ELSE.
            CONCATENATE lv_str gc_undscr <fs_wa> INTO lv_str.
          ENDIF.

        ENDLOOP.

        gst_fldcat-fieldname =   lv_str.

        IF <fs_struct2>-zoutput2 IS NOT INITIAL .
***********************************************************************
*          TRY.
*              CREATE DATA dref TYPE  (<fs_struct2>-zoutput2).
*            CATCH CX_SY_CREATE_DATA_ERROR.
*              CONCATENATE text-004 <fs_struct2>-zoutput2 text-005 INTO lv_message SEPARATED BY space.
*              MESSAGE lv_message TYPE gc_e.
*          ENDTRY.
***********************************************************************
**          CREATE DATA dref TYPE  (<fs_struct2>-zoutput2).
*
*          ASSIGN dref->* TO <fs>.
*
*          DESCRIBE FIELD <fs>  TYPE lv_type COMPONENTS lv_comp
*                               LENGTH lv_len IN BYTE MODE
*                               DECIMALS lv_dec.
*
*          gst_fldcat-inttype = lv_type.
*
*          gst_fldcat-intlen  = lv_len.
*          gst_fldcat-decimals = lv_dec.
*        ELSE.
          gst_fldcat-inttype = <fs_struct2>-zoutput2.

          gst_fldcat-intlen  = <fs_struct2>-zoutput3.
          gst_fldcat-decimals = <fs_struct2>-zoutput4.
        ENDIF.


        APPEND gst_fldcat TO gt_fldcat.

        CLEAR: gst_fldcat,lv_str.
      ENDLOOP.

      "create a table with type as defined in parameters
      CALL METHOD cl_alv_table_create=>create_dynamic_table
        EXPORTING
          it_fieldcatalog = gt_fldcat
        IMPORTING
          ep_table        = gt_outtable.

      ASSIGN gt_outtable->* TO <gt_outtable>.

* Create dynamic work area and assign to FS

      CREATE DATA gst_outline LIKE LINE OF <gt_outtable>.

      ASSIGN gst_outline->* TO <fs_outtable>.



    ENDIF.



    IF lv_error NE gc_x.
      IF cb_head EQ gc_x.
        lv_row = 2.
      ELSE.
        lv_row = 1.
      ENDIF.
      "read the input file (ONLY XLS AND CSV with , delimiter)
      CALL FUNCTION 'KCD_EXCEL_OLE_TO_INT_CONVERT'
        EXPORTING
          filename                = p_file
          i_begin_col             = 1
          i_begin_row             = lv_row
          i_end_col               = 256
          i_end_row               = 65536
        TABLES
          intern                  = lt_intern
        EXCEPTIONS
          inconsistent_parameters = 1
          upload_ole              = 2
          OTHERS                  = 3.
      IF sy-subrc <> 0.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
        WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ELSE.
        "run through the table to insert into source table structure
        IF lt_intern[] IS NOT INITIAL AND <gt_srcetable> IS ASSIGNED .

          SORT lt_intern BY row col.
          LOOP AT lt_intern.
            MOVE lt_intern-col TO lv_index.
            MOVE lv_index TO lv_num.
            SHIFT lv_num LEFT DELETING LEADING space.
            READ TABLE gt_sfile ASSIGNING <fs_struct> WITH KEY zinput3 = lv_num BINARY SEARCH.
            IF sy-subrc EQ 0.
              IF <fs_struct>-zinput4 NE gc_skip.

*                lv_count = lv_count + 1.

                ASSIGN COMPONENT lv_index OF STRUCTURE <fs_srcetable> TO <fs>.
                IF <fs_struct>-zoutput1 EQ  gc_quan OR <fs_struct>-zoutput1 EQ gc_curr OR <fs_struct>-zoutput1 EQ gc_numc.
                  REPLACE ',' IN lt_intern-value WITH space.
                  CONDENSE lt_intern-value NO-GAPS.
                ENDIF.
                MOVE lt_intern-value TO <fs>.
              ENDIF.
            ENDIF.
            AT END OF row.
              APPEND  <fs_srcetable> TO <gt_srcetable>.
*              CLEAR lv_count.
            ENDAT.
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDIF.

  ENDIF.

  IF lv_error NE gc_x.

    "Get the mapping
    SELECT * FROM
    zcorfi004t_map
    INTO TABLE gt_mappingh
    WHERE zcode   EQ gc_devid
    AND   zdomain EQ gc_domain
    AND   zdata   EQ gc_maph
    AND   zinput1 EQ p_cocd
    AND   zinput2 EQ  p_target.
    IF sy-subrc NE 0.

      MESSAGE e011 WITH text-t04 p_cocd p_target INTO gst_reterr-message.
      APPEND gst_reterr TO gt_reterr.
      CLEAR gst_reterr.
      lv_error = gc_x.
    ELSE.
      SORT gt_mappingh BY zoutput3.

    ENDIF.



    "Get the mapping
    SELECT * FROM
    zcorfi004t_map
    INTO TABLE gt_mappingi
    WHERE zcode   EQ gc_devid
    AND   zdomain EQ gc_domain
    AND   zdata   EQ gc_mapi
    AND   zinput1 EQ p_cocd
    AND   zinput2 EQ p_target.
    IF sy-subrc NE 0.

      MESSAGE e011 WITH text-t04 p_cocd p_target INTO gst_reterr-message.
      APPEND gst_reterr TO gt_reterr.
      CLEAR gst_reterr.
      lv_error = gc_x.
    ELSE.
      SORT gt_mappingi BY zinput3 zoutput3.

    ENDIF.

    SELECT * FROM
    zcorfi004t_convt
    INTO TABLE gt_convert
    WHERE zcode   EQ gc_devid
    AND   zdomain EQ gc_domain
    AND   zdata   EQ gc_convrt
    AND   zinput1 EQ p_cocd
    AND   zinput2 EQ p_target.
*    AND   zoutput1 EQ gc_x. - Deletion - ASD20131001
    IF sy-subrc EQ 0.
      SORT gt_convert BY zinput3.
    ENDIF.


  ENDIF.
  IF lv_error NE gc_x.
    "run through the source table
    LOOP AT <gt_srcetable> ASSIGNING <fs_srcetable>.
      CLEAR <fs_outtable>.
      "run throught each column of the source file
      LOOP AT gt_sfile ASSIGNING <fs_struct>.
        lv_zinput3 = <fs_struct>-zinput3.
        SHIFT lv_zinput3 LEFT DELETING LEADING '0'.
        "check mapping rule
*        READ TABLE gt_mappingh ASSIGNING <fs_mappingh> WITH KEY zoutput3 = lv_zinput3 BINARY SEARCH.
*        IF sy-subrc EQ 0.
        LOOP AT gt_mappingh ASSIGNING <fs_mappingh> WHERE zoutput3 = lv_zinput3 .
          MOVE <fs_mappingh>-zinput4 TO lv_index.
          ASSIGN COMPONENT lv_index OF STRUCTURE <fs_outtable> TO <fs>.
          IF <fs> IS ASSIGNED.
            "check mapping either DIRECT or FM
            IF <fs_mappingh>-zoutput1 EQ gc_direct.
              "if direct, then simply move the components
              MOVE lv_zinput3 TO lv_index.
              ASSIGN COMPONENT lv_index OF STRUCTURE <fs_srcetable> TO <fs1>.
              IF <fs1> IS ASSIGNED.
                <fs> = <fs1>.
              ENDIF.
              "if FM is used for mapping
            ELSEIF <fs_mappingh>-zoutput1 EQ gc_fm.

              lv_func = <fs_mappingh>-zoutput2.

              "Check if FM used in mapping exists.
              CALL FUNCTION 'FUNCTION_EXISTS'
                EXPORTING
                  funcname           = lv_func
                EXCEPTIONS
                  function_not_exist = 1
                  OTHERS             = 2.
              IF sy-subrc <> 0.
                " error function module does not exist
                MESSAGE e017 WITH lv_func INTO gst_reterr-message.
                APPEND gst_reterr TO gt_reterr.
                CLEAR gst_reterr.
                lv_error = gc_x.
              ELSE.
                "call function module and set the field value in FM
                CALL FUNCTION lv_func
                  EXPORTING
                    source_id      = lv_sid
                    output_id      = lv_oid
                    target         = p_target
                    s_line         = <fs_srcetable>
                    line           = gc_h
                    sfield         = <fs_mappingh>-zoutput3
                  IMPORTING
                    error          = gst_reterr
                  CHANGING
                    value          = <fs>
                  EXCEPTIONS
                    control_failed = 1
                    not_defined    = 2
                    error          = 3
                    OTHERS         = 4.
                IF sy-subrc <> 0.

                  APPEND gst_reterr TO gt_reterr.
                  CLEAR gst_reterr.
                  lv_error = gc_x.
                ENDIF.

              ENDIF.

              CLEAR lv_func.

            ELSEIF <fs_mappingh>-zoutput1 EQ gc_map_tab.
              "perform logic to get mapping table
              MOVE lv_zinput3 TO lv_index.
              ASSIGN COMPONENT lv_index OF STRUCTURE <fs_srcetable> TO <fs1>.
              IF <fs1> IS ASSIGNED.
                TRANSLATE <fs1> TO UPPER CASE.
                READ TABLE gt_convert ASSIGNING <fs_convt> WITH KEY zinput3 = <fs1> BINARY SEARCH.
                IF sy-subrc EQ 0.
                  <fs> = <fs_convt>-zoutput2.
                ENDIF.
              ENDIF.

            ENDIF.
          ENDIF.
        ENDLOOP.
*       ENDIF.

      ENDLOOP.
      "check if the mapping is a constant value
      LOOP AT gt_mappingh ASSIGNING <fs_mappingh> WHERE zoutput3 IS INITIAL.
        MOVE <fs_mappingh>-zinput4 TO lv_index.
        ASSIGN COMPONENT lv_index OF STRUCTURE <fs_outtable> TO <fs>.
        IF <fs> IS ASSIGNED.
          "insert constant value in target field.
          IF <fs_mappingh>-zoutput1 EQ gc_const.
            MOVE <fs_mappingh>-zoutput2 TO <fs>.

          ELSEIF   <fs_mappingh>-zoutput1 EQ gc_fm.

            lv_func = <fs_mappingh>-zoutput2.

            "Check if FM used in mapping exists.
            CALL FUNCTION 'FUNCTION_EXISTS'
              EXPORTING
                funcname           = lv_func
              EXCEPTIONS
                function_not_exist = 1
                OTHERS             = 2.
            IF sy-subrc <> 0.
              " error function module does not exist
              MESSAGE e017 WITH lv_func INTO gst_reterr-message.
              APPEND gst_reterr TO gt_reterr.
              CLEAR gst_reterr.
              lv_error = gc_x.
            ELSE.
              "call function module and set the field value in FM
              CALL FUNCTION lv_func
                EXPORTING
                  source_id      = lv_sid
                  output_id      = lv_oid
                  target         = p_target
                  s_line         = <fs_srcetable>
                  line           = gc_h
                  sfield         = gc_0
                IMPORTING
                  error          = gst_reterr
                CHANGING
                  value          = <fs>
                EXCEPTIONS
                  control_failed = 1
                  not_defined    = 2
                  error          = 3
                  OTHERS         = 4.
              IF sy-subrc <> 0.

                APPEND gst_reterr TO gt_reterr.
                CLEAR gst_reterr.
                lv_error = gc_x.
              ENDIF.

            ENDIF.

            CLEAR lv_func.

          ENDIF.

        ENDIF.
      ENDLOOP.
      "inser the line into the output table
      APPEND <fs_outtable> TO <gt_outtable>.

      DO 2 TIMES.
        CLEAR <fs_outtable>.
        MOVE sy-index TO lv_pos.
        SHIFT lv_pos LEFT DELETING LEADING space.
        "run throught each column of the source file
        LOOP AT gt_sfile ASSIGNING <fs_struct>.
          lv_zinput3 = <fs_struct>-zinput3.
          SHIFT lv_zinput3 LEFT DELETING LEADING '0'.
          "check mapping rule
*          READ TABLE gt_mappingi ASSIGNING <fs_mappingi> WITH KEY zinput3 = lv_pos zoutput3 = lv_zinput3 BINARY SEARCH.
*          IF sy-subrc EQ 0.
          LOOP AT gt_mappingi ASSIGNING <fs_mappingi> WHERE zinput3 = lv_pos AND zoutput3 = lv_zinput3.
            MOVE <fs_mappingi>-zinput4 TO lv_index.
            ASSIGN COMPONENT lv_index OF STRUCTURE <fs_outtable> TO <fs>.
            IF <fs> IS ASSIGNED.
              "check mapping either DIRECT or FM
              IF <fs_mappingi>-zoutput1 EQ gc_direct.
                "if direct, then simply move the components
                MOVE lv_zinput3 TO lv_index.
                ASSIGN COMPONENT lv_index OF STRUCTURE <fs_srcetable> TO <fs1>.
                IF <fs1> IS ASSIGNED.
                  <fs> = <fs1>.
                ENDIF.
                "if FM is used for mapping
              ELSEIF <fs_mappingi>-zoutput1 EQ gc_fm.

                lv_func = <fs_mappingi>-zoutput2.

                "Check if FM used in mapping exists.
                CALL FUNCTION 'FUNCTION_EXISTS'
                  EXPORTING
                    funcname           = lv_func
                  EXCEPTIONS
                    function_not_exist = 1
                    OTHERS             = 2.
                IF sy-subrc <> 0.
                  " error function module does not exist
                  MESSAGE e017 WITH lv_func INTO gst_reterr-message.
                  APPEND gst_reterr TO gt_reterr.
                  CLEAR gst_reterr.
                  lv_error = gc_x.
                ELSE.
                  "call function module and set the field value in FM
                  CALL FUNCTION lv_func
                    EXPORTING
                      source_id      = lv_sid
                      output_id      = lv_oid
                      target         = p_target
                      s_line         = <fs_srcetable>
                      line           = lv_pos
                      sfield         = <fs_mappingi>-zoutput3
                    IMPORTING
                      error          = gst_reterr
                    CHANGING
                      value          = <fs>
                    EXCEPTIONS
                      control_failed = 1
                      not_defined    = 2
                      error          = 3
                      OTHERS         = 4.
                  IF sy-subrc <> 0.

                    APPEND gst_reterr TO gt_reterr.
                    CLEAR gst_reterr.
                    lv_error = gc_x.
                  ENDIF.

                ENDIF.

                CLEAR lv_func.

              ELSEIF <fs_mappingi>-zoutput1 EQ gc_map_tab.
                "perform logic to get mapping table
                MOVE lv_zinput3 TO lv_index.
                ASSIGN COMPONENT lv_index OF STRUCTURE <fs_srcetable> TO <fs1>.
                IF <fs1> IS ASSIGNED.
                  TRANSLATE <fs1> TO UPPER CASE.
                  READ TABLE gt_convert ASSIGNING <fs_convt> WITH KEY zinput3 = <fs1> BINARY SEARCH.
                  IF sy-subrc EQ 0.
                    <fs> = <fs_convt>-zoutput2.
                  ENDIF.
                ENDIF.




              ENDIF.
            ENDIF.

*          ENDIF.
          ENDLOOP.
        ENDLOOP.
        "check if the mapping is a constant value
        LOOP AT gt_mappingi ASSIGNING <fs_mappingi> WHERE zinput3 = lv_pos AND zoutput3 IS INITIAL.
          MOVE <fs_mappingi>-zinput4 TO lv_index.
          ASSIGN COMPONENT lv_index OF STRUCTURE <fs_outtable> TO <fs>.
          IF <fs> IS ASSIGNED.
            "insert constant value in target field.
            IF <fs_mappingi>-zoutput1 EQ gc_const.
              MOVE <fs_mappingi>-zoutput2 TO <fs>.

            ELSEIF   <fs_mappingi>-zoutput1 EQ gc_fm.

              lv_func = <fs_mappingi>-zoutput2.

              "Check if FM used in mapping exists.
              CALL FUNCTION 'FUNCTION_EXISTS'
                EXPORTING
                  funcname           = lv_func
                EXCEPTIONS
                  function_not_exist = 1
                  OTHERS             = 2.
              IF sy-subrc <> 0.
                " error function module does not exist
                MESSAGE e017 WITH lv_func INTO gst_reterr-message.
                APPEND gst_reterr TO gt_reterr.
                CLEAR gst_reterr.
                lv_error = gc_x.
              ELSE.
                "call function module and set the field value in FM
                CALL FUNCTION lv_func
                  EXPORTING
                    source_id      = lv_sid
                    output_id      = lv_oid
                    target         = p_target
                    s_line         = <fs_srcetable>
                    line           = lv_pos
                    sfield         = gc_0
                  IMPORTING
                    error          = gst_reterr
                  CHANGING
                    value          = <fs>
                  EXCEPTIONS
                    control_failed = 1
                    not_defined    = 2
                    error          = 3
                    OTHERS         = 4.
                IF sy-subrc <> 0.

                  APPEND gst_reterr TO gt_reterr.
                  CLEAR gst_reterr.
                  lv_error = gc_x.
                ENDIF.

              ENDIF.

              CLEAR lv_func.

            ENDIF.

          ENDIF.
        ENDLOOP.
        "inser the line into the output table
        APPEND <fs_outtable> TO <gt_outtable>.



      ENDDO.


    ENDLOOP.



  ENDIF.



  "if there is an error create ALV.
  IF lv_error EQ gc_x.
    "error message log handling
    gv_error = lv_error.
    PERFORM f_error_log.
    gv_first = gc_x.

  ELSE.
    "if there were no errors
    gv_first = gc_x.
    "convert the Output table into CSV format
    CALL FUNCTION 'SAP_CONVERT_TO_CSV_FORMAT'
      TABLES
        i_tab_sap_data       = <gt_outtable>
      CHANGING
        i_tab_converted_data = lt_csv_converted
      EXCEPTIONS
        conversion_failed    = 1
        OTHERS               = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.

      "check if file is to be saved locally or on system
      IF  cb_locl EQ gc_x."if locally

        lv_out = p_outfi.
        "write table to file path
        CALL FUNCTION 'GUI_DOWNLOAD'
          EXPORTING
            filename                = lv_out
            codepage                = '4110'
          TABLES
            data_tab                = lt_csv_converted
          EXCEPTIONS
            file_write_error        = 1
            no_batch                = 2
            gui_refuse_filetransfer = 3
            invalid_type            = 4
            no_authority            = 5
            unknown_error           = 6
            header_not_allowed      = 7
            separator_not_allowed   = 8
            filesize_not_allowed    = 9
            header_too_long         = 10
            dp_error_create         = 11
            dp_error_send           = 12
            dp_error_write          = 13
            unknown_dp_error        = 14
            access_denied           = 15
            dp_out_of_memory        = 16
            disk_full               = 17
            dp_timeout              = 18
            file_not_found          = 19
            dataprovider_exception  = 20
            control_flush_error     = 21
            OTHERS                  = 22.
        IF sy-subrc <> 0.
          MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                  WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
        ELSE.
          "send success message
          MESSAGE s015.
        ENDIF.
      ELSE."if file to be saved on system

        "get the logical path
        CALL FUNCTION 'FILE_GET_NAME'
          EXPORTING
            logical_filename = 'Z_COR004'
            operating_system = sy-opsys
          IMPORTING
            file_name        = lv_file
          EXCEPTIONS
            file_not_found   = 1
            OTHERS           = 2.
        IF sy-subrc EQ 0.
          "append the structure name to the file path
          CONCATENATE lv_file
                      p_cocd
                      gc_undscr
                      p_target
                      gc_undscr
                      sy-datum
                      gc_undscr
                      sy-uzeit
                      gc_dot INTO lv_file.
          "open file
          OPEN DATASET lv_file FOR OUTPUT IN TEXT MODE ENCODING DEFAULT.
          IF sy-subrc EQ 0.

            "send content of output table to output file
            LOOP AT lt_csv_converted INTO lst_csv_converted.
              TRANSFER lst_csv_converted TO lv_file.
            ENDLOOP.
          ENDIF.
          CLOSE DATASET lv_file.
          "send success message
          MESSAGE s015.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.



ENDFORM.                    " F_MAPPING
*&---------------------------------------------------------------------*
*&      Form  F_RUN_LSMW
*&---------------------------------------------------------------------*
*      Retrieve lsmw to be used and call it.
*----------------------------------------------------------------------*
FORM f_run_lsmw.

  TYPES :
    BEGIN OF lxs_mem,
      project TYPE /sapdmc/lsscreen-project,
      subproj TYPE /sapdmc/lsscreen-subproj,
      object TYPE /sapdmc/lsscreen-object,
    END OF   lxs_mem.
  DATA   /sapdmc/lsmemory  TYPE lxs_mem.
  DATA lv_error TYPE c.

  CLEAR  /sapdmc/lsmemory .
  "if this is the first time the program is run (Mapping not performed before)
  IF gv_first IS INITIAL.
    "build field catalog for error messages
    PERFORM f_build_fieldcatalog.
    " output warning message about not running mapping first.
    MESSAGE w013 .
    gv_first  = gc_x.
  ENDIF.


  IF gv_error EQ gc_x.
    "display warning that there were errors during mapping.
    MESSAGE w014.
  ENDIF.

  "get the LSMW for the company and target from parameter table
  SELECT * FROM zallca015t_01 UP TO 1 ROWS
  INTO gst_lsmw
        WHERE zcode   EQ gc_devid
        AND   zdomain EQ gc_domain
        AND   zdata   EQ gc_lsmw
        AND   zinput1 EQ p_cocd
        AND   zinput2 EQ p_target.
  ENDSELECT.
  IF sy-subrc NE 0.

    " error
    lv_error = gc_x.

  ENDIF.


  IF lv_error EQ gc_x.
    "if there is not parameters found
    MESSAGE e012 WITH p_cocd p_target INTO gst_reterr-message .
    APPEND gst_reterr TO gt_reterr.
    CLEAR gst_reterr.
    "display error log
    PERFORM f_display_alv_report.
  ELSE.
    "do processing to call lsmw

    /sapdmc/lsmemory-project = gst_lsmw-zoutput1.
    /sapdmc/lsmemory-subproj = gst_lsmw-zoutput2.
    /sapdmc/lsmemory-object =  gst_lsmw-zoutput3.

    EXPORT /sapdmc/lsmemory TO MEMORY.
    CALL TRANSACTION 'LSMW' AND SKIP FIRST SCREEN.
  ENDIF.



ENDFORM.                    " F_RUN_LSMW
*&---------------------------------------------------------------------*
*&      Form  F_GET_SH
*&---------------------------------------------------------------------*
*       Create Search help on field P_Target
*----------------------------------------------------------------------*
FORM f_get_sh .

  TYPES :
          BEGIN OF gxs_data,
             target TYPE fpmgb_target,
          END OF   gxs_data.

  DATA: lt_data TYPE STANDARD TABLE OF gxs_data,
        lt_return TYPE STANDARD TABLE OF ddshretval,
        lst_return TYPE ddshretval.
  "get all the possible targets that can be used for this dev
  SELECT zinput2
  FROM zcorfi004t_targt
  INTO TABLE lt_data
  WHERE zcode = gc_devid
  AND zdomain = gc_domain
  AND zdata   = gc_outh.
  IF sy-subrc EQ 0.
    "remove duplicates and empty cells
    DELETE lt_data WHERE target IS INITIAL.
    SORT lt_data by target.
    DELETE ADJACENT DUPLICATES FROM lt_data.
  ENDIF.
  IF lt_data IS NOT INITIAL.
    "create search help for the values for target

    CALL FUNCTION 'F4IF_INT_TABLE_VALUE_REQUEST'
      EXPORTING
        retfield        = gc_target
        window_title    = text-t05
        value_org       = 'S'
      TABLES
        value_tab       = lt_data[]
        return_tab      = lt_return[]
      EXCEPTIONS
        parameter_error = 1
        no_values_found = 2
        OTHERS          = 3.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ELSE.
      "insert the selected value to parameter
      READ TABLE lt_return INDEX 1 INTO lst_return .
      p_target = lst_return-fieldval.
    ENDIF.
  ENDIF.

ENDFORM.                    " F_GET_SH
*&---------------------------------------------------------------------*
*&      Form  F_ERROR_LOG
*&---------------------------------------------------------------------*
*       Create and display error log
*----------------------------------------------------------------------*
FORM f_error_log .
  PERFORM f_build_fieldcatalog.
  PERFORM f_display_alv_report.
ENDFORM.                    " F_ERROR_LOG
*&---------------------------------------------------------------------*
*&      Form  BUILD_FIELDCATALOG
*&---------------------------------------------------------------------*
*       Build field catalogue for error log
*----------------------------------------------------------------------*
FORM f_build_fieldcatalog .
  DATA :  lst_fieldcatalog TYPE LINE OF  slis_t_fieldcat_alv.

  lst_fieldcatalog-fieldname   = gc_message.
  lst_fieldcatalog-seltext_m   = text-t06.
  lst_fieldcatalog-col_pos     = 0.
  APPEND lst_fieldcatalog TO gt_fieldcatalog.
  CLEAR lst_fieldcatalog.
ENDFORM.                    " F_BUILD_FIELDCATALOG
*&---------------------------------------------------------------------*
*&      Form  DISPLAY_ALV_REPORT
*&---------------------------------------------------------------------*
*       Display error log
*----------------------------------------------------------------------*
FORM f_display_alv_report .
  SORT gt_reterr BY message.
  DELETE ADJACENT DUPLICATES FROM gt_reterr COMPARING message.

  IF gt_reterr IS NOT INITIAL AND gt_fieldcatalog IS NOT INITIAL.

    CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
      EXPORTING
        i_callback_program = sy-repid
        it_fieldcat        = gt_fieldcatalog
      TABLES
        t_outtab           = gt_reterr
      EXCEPTIONS
        program_error      = 1
        OTHERS             = 2.
    IF sy-subrc <> 0.
      MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
              WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
    ENDIF.

  ENDIF.

ENDFORM.                    "F_DISPLAY_ALV_REPORT
