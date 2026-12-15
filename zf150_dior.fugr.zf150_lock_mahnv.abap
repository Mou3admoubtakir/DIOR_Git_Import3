FUNCTION ZF150_LOCK_MAHNV.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"  EXCEPTIONS
*"      LOCK_FAILED
*"--------------------------------------------------------------------

* check if parameters are to be locked
  IF H_LOCK_MAHNV-LAUFD <> I_LAUFD OR H_LOCK_MAHNV-LAUFI <> I_LAUFI .
*   deque previous locked parameterd
    CALL FUNCTION 'F150_UNLOCK_MAHNV'.

*   try to lock the control record
    CALL FUNCTION 'ENQUEUE_EFMAHNV'
         EXPORTING
              LAUFI          = I_LAUFI
              LAUFD          = I_LAUFD
         EXCEPTIONS
              FOREIGN_LOCK   = 4
              SYSTEM_FAILURE = 8.

*   raise exeption if necessary
    CASE SY-SUBRC.
      WHEN 4.
        data user like sy-uname. user = sy-msgv1.
        MESSAGE E148(F0) WITH I_LAUFD I_LAUFI user
                                              RAISING LOCK_FAILED.
      WHEN 8.
        MESSAGE E149(F0) RAISING LOCK_FAILED.
    ENDCASE.
    H_LOCK_MAHNV-LAUFD = I_LAUFD.
    H_LOCK_MAHNV-LAUFI = I_LAUFI.
  ENDIF.

ENDFUNCTION.
