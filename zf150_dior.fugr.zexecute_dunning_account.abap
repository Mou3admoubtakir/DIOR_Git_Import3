FUNCTION ZEXECUTE_DUNNING_ACCOUNT.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_GRDAT) LIKE  F150V-GRDAT
*"     VALUE(I_AUSDT) LIKE  F150V-AUSDT
*"     VALUE(I_BUKRS) LIKE  T001-BUKRS
*"     VALUE(I_KUNNR) LIKE  KNA1-KUNNR
*"     VALUE(I_LIFNR) LIKE  LFA1-LIFNR
*"     VALUE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     VALUE(I_UPDATE) LIKE  BOOLE-BOOLE
*"     VALUE(I_SONLY) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_OFI) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"     VALUE(I_XMPRI) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"     VALUE(I_XICCD) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG
*"--------------------------------------------------------------------
* declaration
  DATA:  I_MAHNV   LIKE MAHNV,
         I_F150V   LIKE F150V,
         H_COMREQ  LIKE BOOLE-BOOLE,
         H_RETCODE TYPE C,
         H_IACCTAB LIKE IACCTAB,
         H_DUNN_IT LIKE BOOLE-BOOLE,
         H_BUKRS   LIKE MHND-BUKRS,
         H_ERROR   LIKE SY-SUBRC,
         H_RCERROR LIKE BOOLE-BOOLE.

  DATA:  T_MHNK   LIKE MHNK    OCCURS 2  WITH HEADER LINE,
         T_MHND   LIKE MHND    OCCURS 10 WITH HEADER LINE,
         T_FIMSGL LIKE FIMSG   OCCURS 10 WITH HEADER LINE,
         TH_MHND  LIKE MHND    OCCURS 10 WITH HEADER LINE,
         T_BUKRS  LIKE IBKRTAB OCCURS 10 WITH HEADER LINE.

* create temporary mahnv
  I_MAHNV-LAUFD = I_LAUFD.
  I_MAHNV-LAUFI = SPACE.
  I_MAHNV-XMPRI = I_XMPRI.

* assign temporary f150v
  I_F150V-LAUFD  = I_MAHNV-LAUFD.
  I_F150V-LAUFI  = I_MAHNV-LAUFI.
  I_F150V-GRDAT  = I_GRDAT.
  I_F150V-AUSDT  = I_AUSDT.

* test if account is locked by a dunning run
  CLEAR H_IACCTAB.
  H_IACCTAB-BUKRS = I_BUKRS.
  H_IACCTAB-KUNNR = I_KUNNR.
  H_IACCTAB-LIFNR = I_LIFNR.
  H_IACCTAB-TRACE = SPACE.
  H_DUNN_IT       = 'X'.
  CALL FUNCTION 'CHECK_MAHNS'
       EXPORTING
            I_LAUFD   = I_F150V-LAUFD
            I_LAUFI   = I_F150V-LAUFI
            I_IACCTAB = H_IACCTAB
       TABLES
            T_FIMSG   = T_FIMSG
       CHANGING
            C_DUNN_IT = H_DUNN_IT
       EXCEPTIONS
            OTHERS    = 0.
  CHECK H_DUNN_IT = 'X'.

* determine inter cc dunning
  IF I_XICCD = 'X'.
    CALL FUNCTION 'GET_DUNNING_ICCD_LEADING_CC'
         EXPORTING
              I_BUKRS = I_BUKRS
         IMPORTING
              E_BUKRS = H_BUKRS
         EXCEPTIONS
              OTHERS  = 1.
    IF I_BUKRS <> H_BUKRS.
      MESSAGE E421 WITH I_BUKRS H_BUKRS.
    ENDIF.

    CALL FUNCTION 'GET_DUNNING_ICCD_CC'
         EXPORTING
              I_BUKRS     = I_BUKRS
         TABLES
              T_ICCDBUKRS = T_BUKRS
         EXCEPTIONS
              OTHERS      = 1.
  ENDIF.

* generate the data
  CALL FUNCTION 'GENERATE_DUNNING_DATA'
       EXPORTING
            I_LAUFD               = I_F150V-LAUFD
            I_LAUFI               = I_F150V-LAUFI
            I_BUKRS               = I_BUKRS
            I_GRDAT               = I_F150V-GRDAT
            I_AUSDT               = I_F150V-AUSDT
            I_TRACE               = 'X'
            I_MOUT                = SPACE
            I_OFI                 = I_OFI
       TABLES
            T_MHNK                = T_MHNK
            T_MHND                = T_MHND
*           T_FLDTAB              =
            T_ICCDBUKRS           = T_BUKRS
            T_FIMSG               = T_FIMSG
       CHANGING
            C_KUNNR               = I_KUNNR
            C_LIFNR               = I_LIFNR
       EXCEPTIONS
            CUSTOMER_WO_PROCEDURE = 1
            CUSTOMER_NOT_FOUND    = 2
            CUSTOMIZING_ERROR     = 3
            PARAMETER_ERROR       = 4
            OTHERS                = 5.
  H_ERROR = SY-SUBRC.
* recheck the lock in case of cust/vendor clearing
  IF I_KUNNR <> SPACE AND I_LIFNR <> SPACE.
    CLEAR H_IACCTAB.
    H_IACCTAB-BUKRS = I_BUKRS.
    H_IACCTAB-KUNNR = I_KUNNR.
    H_IACCTAB-LIFNR = I_LIFNR.
    H_IACCTAB-TRACE = SPACE.
    CALL FUNCTION 'CHECK_MAHNS'
         EXPORTING
              I_LAUFD   = I_F150V-LAUFD
              I_LAUFI   = I_F150V-LAUFI
              I_IACCTAB = H_IACCTAB
         TABLES
              T_FIMSG   = T_FIMSGL
         CHANGING
              C_DUNN_IT = H_DUNN_IT
         EXCEPTIONS
              OTHERS    = 0.
         IF H_DUNN_IT = SPACE.
*          delete the log and create new log
           REFRESH T_FIMSG.
           T_FIMSG[] = T_FIMSGL[].
         ENDIF.
  ENDIF.
  IF H_ERROR <> 0.
    CLEAR T_FIMSG.
    T_FIMSG-MSGID = SY-MSGID.
    T_FIMSG-MSGTY = SY-MSGTY.
    T_FIMSG-MSGNO = SY-MSGNO.
    T_FIMSG-MSGV1 = SY-MSGV1.
    T_FIMSG-MSGV2 = SY-MSGV2.
    T_FIMSG-MSGV3 = SY-MSGV3.
    T_FIMSG-MSGV4 = SY-MSGV4.
    APPEND T_FIMSG.
  ELSE.
    I_MAHNV-XMSEL = 'F'.
    IF I_SONLY = SPACE AND H_DUNN_IT = 'X'.
*     log the beginning of the print run
      IF 1 = 0. MESSAGE S797. ENDIF.
      CLEAR T_FIMSG.
      T_FIMSG-MSGID = 'FM'.
      T_FIMSG-MSGTY = 'S'.
      T_FIMSG-MSGNO = '797'.
      APPEND T_FIMSG.

      sort t_mhnk ascending.  " needed for correct update of knb5
                              " ( dunning per dunning level )
      LOOP AT T_MHNK.
        REFRESH TH_MHND.
        LOOP AT T_MHND INTO TH_MHND
                       WHERE  LAUFD       = T_MHNK-LAUFD
                       AND    LAUFI       = T_MHNK-LAUFI
                       AND    KOART       = T_MHNK-KOART
                       AND    BUKRS       = T_MHNK-BUKRS
                       AND    KUNNR       = T_MHNK-KUNNR
                       AND    LIFNR       = T_MHNK-LIFNR
                       AND    CPDKY       = T_MHNK-CPDKY
                       AND    SKNRZE      = T_MHNK-SKNRZE
                       AND    SMABER      = T_MHNK-SMABER
                       AND    SMAHSK      = T_MHNK-SMAHSK.
          APPEND TH_MHND.
        ENDLOOP.

*      call open fi process 00001020 (analog SAPF150D2)         "1701885
       IF I_ofi = 'X'.                                          "1701885
         CALL FUNCTION 'OPEN_FI_PERFORM_00001020_P'             "1701885
           EXPORTING                                            "1701885
              i_mahnv = i_mahnv                                 "1701885
              i_f150v = i_f150v                                 "1701885
            TABLES                                              "1701885
              t_mhnd  = th_mhnd                                 "1701885
            CHANGING                                            "1701885
              e_mhnk  = t_mhnk.                                 "1701885
       ENDIF.                                                   "1701885

*      Do not print items with dunning level 0
       if t_mhnk-mahns = 0 and t_mhnk-gmvdt is initial. continue. endif.
       CALL FUNCTION 'OPEN_FI_PERFORM_00001719_E'
            EXPORTING
                 I_MAHNV   = I_MAHNV
                 I_F150V   = I_F150V
                 I_MHNK    = T_MHNK
                 I_ITCPO   = I_ITCPO
                 I_UPDATE  = I_UPDATE
                 I_MOUT    = SPACE
                 I_OFI     = I_OFI
            TABLES
                 T_MHND    = TH_MHND
                 T_FIMSG   = T_FIMSG
            CHANGING
                 E_COMREQ  = H_COMREQ
                 E_RETCODE = H_RETCODE
            EXCEPTIONS
                 OTHERS    = 0.
        CALL FUNCTION 'OPEN_FI_PERFORM_00001720_E'
             EXPORTING
                  I_MAHNV   = I_MAHNV
                  I_F150V   = I_F150V
                  I_MHNK    = T_MHNK
                  I_ITCPO   = I_ITCPO
                  I_UPDATE  = I_UPDATE
                  I_MOUT    = SPACE
                  I_OFI     = I_OFI
             TABLES
                  T_MHND    = TH_MHND
                  T_FIMSG   = T_FIMSG
             CHANGING
                  E_COMREQ  = H_COMREQ
                  E_RETCODE = H_RETCODE
             EXCEPTIONS
                  OTHERS    = 0.
*       H_RETCODE = 1 = PARAM_ERROR = Error while reading dunning customizing
*       H_RETCODE = 2 = ACCNT_BLOCK = last executed MHNK won't be dunned
        IF  H_RETCODE = '2'.                                    "1089855
            CONTINUE.                                           "1089855
        ENDIF.                                                  "1089855
        IF  H_RETCODE <> '0'
        AND H_RETCODE <> SPACE.
          H_RCERROR = 'X'.
          ROLLBACK WORK.
          EXIT.
        ENDIF.
        T_MHNK-PRNDT = SY-DATUM.
        MODIFY T_MHNK TRANSPORTING PRNDT.
      ENDLOOP.
      perform pdf_close(SAPLF150).

*     insert data to mhnk/mhnd and allow a reprint of dunning
      IF  I_UPDATE = 'X'
      AND H_RCERROR IS INITIAL.
        INSERT MHNK FROM TABLE T_MHNK.
        INSERT MHND FROM TABLE T_MHND.
      ENDIF.


    ENDIF.
  ENDIF.

* release accounts from lock table
  DELETE FROM MAHNS WHERE LAUFD = I_F150V-LAUFD
                    AND   LAUFI = I_F150V-LAUFI.

  COMMIT WORK.
ENDFUNCTION.
