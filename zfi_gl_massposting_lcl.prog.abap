*&---------------------------------------------------------------------*
*& Include          ZFI_GL_MASSPOSTING_LCL
*&---------------------------------------------------------------------*

CLASS lcl_handle_events DEFINITION.
  PUBLIC SECTION.

    METHODS: on_link_click   FOR EVENT link_click OF
      cl_salv_events_table
      IMPORTING row column.


ENDCLASS.


DATA: event_handler TYPE REF TO lcl_handle_events.


CLASS lcl_handle_events IMPLEMENTATION.

  METHOD on_link_click.

*    DATA:
*      ls_data TYPE gtyp_data.
*
*    IF column = 'BELNR'.
*      READ TABLE gt_data INTO ls_data INDEX row.
*      IF sy-subrc IS INITIAL.
*        SET PARAMETER ID 'BLN'  FIELD ls_data-belnr.
*        SET PARAMETER ID 'BUK'  FIELD ls_data-rbukrs.
*        SET PARAMETER ID 'GJR'  FIELD ls_data-budat(4).
*        CALL TRANSACTION 'FB03' AND SKIP FIRST SCREEN.
*      ENDIF.
*    ENDIF.


  ENDMETHOD.


ENDCLASS.



CLASS cl_event_handler DEFINITION.
  PUBLIC SECTION.
    CLASS-METHODS on_added_function
      FOR EVENT if_salv_events_functions~added_function OF cl_salv_events_table
      IMPORTING e_salv_function.
ENDCLASS.
CLASS cl_event_handler IMPLEMENTATION.
  METHOD on_added_function.
    DATA: lo_grid TYPE REF TO cl_gui_alv_grid.
    IF lo_grid IS INITIAL.
      CALL FUNCTION 'GET_GLOBALS_FROM_SLVC_FULLSCR'
        IMPORTING
          e_grid = lo_grid.
    ENDIF.

    IF sy-ucomm = '&MAP'.
      PERFORM f_alv.
    ENDIF.


  ENDMETHOD.
ENDCLASS.
