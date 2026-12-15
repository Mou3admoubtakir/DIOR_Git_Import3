FUNCTION ZF150_DISPLAY_AUTHORITY.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"--------------------------------------------------------------------
* declaration
  DATA: BEGIN OF AUTHORITY,
          ACTVT     LIKE F150V-ACTVT,
          ACTXT     LIKE F150V-ACTXT,
          ACICO     LIKE F150V-ACICO,
        END OF AUTHORITY.

  DATA: T_AUTHORITY LIKE AUTHORITY OCCURS 10 WITH HEADER LINE.

  DATA: H_DOMVALUE  LIKE DD07L-DOMVALUE_L,
        H_DOMTEXT   LIKE DD07T-DDTEXT.

  DATA: T_FIELDCAT  TYPE SLIS_T_FIELDCAT_ALV WITH HEADER LINE.

* build authority table
  T_AUTHORITY-ACTVT = '02'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '03'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '11'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '12'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '13'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '14'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '21'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '22'. APPEND T_AUTHORITY.
  T_AUTHORITY-ACTVT = '24'. APPEND T_AUTHORITY.

* fill authority table
  LOOP AT T_AUTHORITY.

*   determine value text
    H_DOMVALUE = T_AUTHORITY-ACTVT.
    CALL FUNCTION 'FI_CUST_READ_DOMVALUETEXT'
         EXPORTING
              DOMNAME         = 'DU_ACTVT'
              DOMVALUE        = H_DOMVALUE
         IMPORTING
              DDTEXT          = H_DOMTEXT.
    T_AUTHORITY-ACTXT = H_DOMTEXT.

*   check authority
    IF NOT I_LAUFI IS INITIAL.
      CALL FUNCTION 'F150_CHECK_AUTHORITY'
           EXPORTING
                I_LAUFD       = I_LAUFD
                I_LAUFI       = I_LAUFI
                I_ACTVT       = T_AUTHORITY-ACTVT
           EXCEPTIONS
                NO_AUTHORITY  = 1
                NO_PARAMETERS = 2
                OTHERS        = 3.
    ELSE.
      SY-SUBRC = 2.
    ENDIF.
    CASE SY-SUBRC.
      WHEN 0.
        T_AUTHORITY-ACICO = '@08@'.   "Authority OK (green)
      WHEN 1.
        T_AUTHORITY-ACICO = '@0A@'.   "NO Authority (red)
      WHEN 2.
        T_AUTHORITY-ACICO = '@09@'.   "No Parametesr (yellow)
      WHEN OTHERS.
        T_AUTHORITY-ACICO = '@09@'.   "Unnkown (yellow)
    ENDCASE.

*   modify the authority table
    MODIFY T_AUTHORITY.

  ENDLOOP.

* build the fieldcat
  CLEAR T_FIELDCAT.
  T_FIELDCAT-TABNAME       = 'T_AUTHORITY'.
  T_FIELDCAT-FIELDNAME     = 'ACTVT'.
  T_FIELDCAT-REF_FIELDNAME = 'ACTVT'.
  T_FIELDCAT-REF_TABNAME   = 'F150V'.
  APPEND T_FIELDCAT.

  CLEAR T_FIELDCAT.
  T_FIELDCAT-TABNAME       = 'T_AUTHORITY'.
  T_FIELDCAT-FIELDNAME     = 'ACTXT'.
  T_FIELDCAT-REF_FIELDNAME = 'ACTXT'.
  T_FIELDCAT-REF_TABNAME   = 'F150V'.
  APPEND T_FIELDCAT.

  CLEAR T_FIELDCAT.
  T_FIELDCAT-TABNAME       = 'T_AUTHORITY'.
  T_FIELDCAT-FIELDNAME     = 'ACICO'.
  T_FIELDCAT-REF_FIELDNAME = 'ACICO'.
  T_FIELDCAT-REF_TABNAME   = 'F150V'.
  T_FIELDCAT-ICON          = 'X'.
  APPEND T_FIELDCAT.




* call the listtool
  CALL FUNCTION 'REUSE_ALV_POPUP_TO_SELECT'
       EXPORTING
            I_TITLE                 = TEXT-101
            I_SELECTION             = SPACE
*           I_ZEBRA                 = ' '
            I_SCREEN_START_COLUMN   = 10
            I_SCREEN_START_LINE     = 10
*           I_SCREEN_END_COLUMN     = 0
*           I_SCREEN_END_LINE       = 0
*           I_CHECKBOX_FIELDNAME    =
*           I_LINEMARK_FIELDNAME    =
*           I_SCROLL_TO_SEL_LINE    = 'X'
            I_TABNAME               = 'T_AUTHORITY'
*           I_STRUCTURE_NAME        =
            IT_FIELDCAT             = T_FIELDCAT[]
*           IT_EXCLUDING            =
*           I_CALLBACK_PROGRAM      =
*           I_CALLBACK_USER_COMMAND =
*      IMPORTING
*           ES_SELFIELD             =
*           E_EXIT                  =
       TABLES
            T_OUTTAB                = T_AUTHORITY
       EXCEPTIONS
            PROGRAM_ERROR           = 1
            OTHERS                  = 2.


ENDFUNCTION.
