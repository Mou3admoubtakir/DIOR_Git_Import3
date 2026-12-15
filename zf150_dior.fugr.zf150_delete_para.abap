FUNCTION ZF150_DELETE_PARA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_CONFIRM) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  EXPORTING
*"     VALUE(E_DELETED) LIKE  BOOLE-BOOLE
*"  TABLES
*"      T_RNG_BUKRS OPTIONAL
*"      T_RNG_CUST OPTIONAL
*"      T_RNG_VEND OPTIONAL
*"      T_RNG_CUST_LOG OPTIONAL
*"      T_RNG_VEND_LOG OPTIONAL
*"      T_FLDTAB STRUCTURE  IFLDTAB OPTIONAL
*"  EXCEPTIONS
*"      NO_PARAMETERS
*"      DELETE_NOT_POSSIBLE
*"--------------------------------------------------------------------
* declaration
  DATA: H_F150ID LIKE F150ID,
        H_MAHNV  LIKE MAHNV,
        H_XNEW   LIKE BOOLE-BOOLE,
        H_ANSW   TYPE C.

* reread mahnv
  CALL FUNCTION 'F150_READ_MAHNV'
       EXPORTING
            I_LAUFD         = I_LAUFD
            I_LAUFI         = I_LAUFI
            I_XREAD_DEFAULT = SPACE
       CHANGING
            C_MAHNV         = H_MAHNV
            C_XNEW          = H_XNEW
       EXCEPTIONS
            NO_IDENT        = 1
            NO_PARAM        = 2
            OTHERS          = 3.
  IF SY-SUBRC <> 0.
    MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
            WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4
            RAISING NO_PARAMETERS.
  ENDIF.

* lock the parameters
  CALL FUNCTION 'F150_LOCK_MAHNV'
       EXPORTING
            I_LAUFD     = I_LAUFD
            I_LAUFI     = I_LAUFI.

* check authorities
  CALL FUNCTION 'F150_CHECK_AUTHORITY'
       EXPORTING
            I_LAUFD       = I_LAUFD
            I_LAUFI       = I_LAUFI
            I_ACTVT       = '02'.

* check if selection has been executed
  IF MAHNV-XMSEL NE SPACE.
    MESSAGE E137(F0) RAISING DELETE_NOT_POSSIBLE.
  ENDIF.

* ask if parameters should be deleted
  IF I_CONFIRM = 'X'.
*   ask for confirmation
    CALL FUNCTION 'POPUP_TO_CONFIRM_STEP'
      EXPORTING
          TITEL         = 'Parameter löschen'(010)
          TEXTLINE1     = 'Sollen die Parameter komplett'(011)
          TEXTLINE2     = 'gelöscht werden ?'(012)
          DEFAULTOPTION = 'J'
      IMPORTING
          ANSWER        = H_ANSW.
*    check result
    CHECK H_ANSW = 'J'.
    e_deleted = 'X'.
  ENDIF.

* delete parameters from rfdt
  H_F150ID-PROGR = 'F150'.
  H_F150ID-LAUFD = I_LAUFD.
  H_F150ID-LAUFI = I_LAUFI.
  H_F150ID-OBJKT = PARM.


  SY-SUBRC   = 0.
  RFDT-SRTF2 = 0.

  WHILE SY-SUBRC = 0.
    SELECT SINGLE FOR UPDATE * FROM RFDT WHERE RELID = 'FB'
                                         AND   SRTFD = H_F150ID
                                         AND   SRTF2 = RFDT-SRTF2.
    IF SY-SUBRC = 0.
      DELETE  RFDT.
      RFDT-SRTF2 = RFDT-SRTF2 + 1.
    ENDIF.
  ENDWHILE.

* refresh the interal tables anf fields
  REFRESH T_RNG_BUKRS.
  REFRESH T_RNG_CUST.
  REFRESH T_RNG_VEND.
  REFRESH T_RNG_CUST_LOG.
  REFRESH T_RNG_VEND_LOG.
  REFRESH T_FLDTAB.

* delete the parameters
  DELETE FROM MAHNV WHERE LAUFD = I_LAUFD
                    AND   LAUFI = I_LAUFI.

* delete the action log
  CALL FUNCTION 'F150_JOBS_DELETE_ACTION'
       EXPORTING
            I_PROGT  = '1'
            I_LAUFD = I_LAUFD
            I_LAUFI = I_LAUFI.

* log sucess
  MESSAGE S102(F0).

ENDFUNCTION.
