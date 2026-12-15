FUNCTION ZF150_UNLOCK_MAHNV.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"--------------------------------------------------------------------

* deque previous locked parameterd
  IF NOT H_LOCK_MAHNV IS INITIAL.
    CALL FUNCTION 'DEQUEUE_EFMAHNV'
         EXPORTING
             LAUFI = H_LOCK_MAHNV-LAUFI
             LAUFD = H_LOCK_MAHNV-LAUFD.
  ENDIF.
  CLEAR H_LOCK_MAHNV.
ENDFUNCTION.
