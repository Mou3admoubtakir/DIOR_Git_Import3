FUNCTION ZEDIT_DUNNING_DATA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"     VALUE(I_XDISPLAY) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_TABLEROW) TYPE  SY-TABIX DEFAULT 0
*"  EXPORTING
*"     VALUE(E_XCHANGE) LIKE  BOOLE-BOOLE
*"  TABLES
*"      T_MHNK STRUCTURE  MHNK
*"      T_MHND STRUCTURE  MHND
*"--------------------------------------------------------------------

* init the FB vars
  edi_mhnk   = i_mhnk.
  edd_mhnk[] = t_mhnk[].
  edd_mhnd[] = t_mhnd[].
  chk_mhnk[] = t_mhnk[].
  chk_mhnd[] = t_mhnd[].
  edd_disp   = i_xdisplay.

  e_xchange  = space.

  IF gd_exit_active = 'X'.
    CALL FUNCTION 'OPEN_FI_PERFORM_00001770_E'
      EXPORTING
        i_tablerow = i_tablerow
      TABLES
        t_edd_mhnk = edd_mhnk[]
        t_edd_mhnd = edd_mhnd[]
        t_chk_mhnk = chk_mhnk[]
        t_chk_mhnd = chk_mhnd[]
      CHANGING
        edd_disp   = edd_disp.
  ENDIF.

* check if editing is possible for this mhnk
  IF edd_disp <> 'X'.
*   check if editing is possible for this mhnk (change mode only
    PERFORM check_edit USING i_mhnk.
  ENDIF.
  REFRESH CONTROL 'TC_MHND' FROM SCREEN 1003.
  REFRESH CONTROL 'TC_MHNK' FROM SCREEN 1003.
* call edit screen
  IF i_tablerow <> 0.
    tc_mhnd-top_line = i_tablerow.
  ENDIF.
  CALL SCREEN 1003 STARTING AT  3 06.

* save the changes (in change mode and on request only->unsave!!)
  IF ok-code-1003 = 'OK' AND edd_disp <> 'X'.
*   check for changes
    IF t_mhnk[] <> edd_mhnk[] OR t_mhnd[] <> edd_mhnd[].
*     set the internal tables
      t_mhnd[]   = edd_mhnd[].
      t_mhnk[]   = edd_mhnk[].

      e_xchange = 'X'.
    ENDIF.
  ENDIF.

ENDFUNCTION.
