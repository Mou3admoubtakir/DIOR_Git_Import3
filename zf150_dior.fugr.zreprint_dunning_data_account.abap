FUNCTION ZREPRINT_DUNNING_DATA_ACCOUNT.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD OPTIONAL
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI OPTIONAL
*"     VALUE(I_BUKRS) LIKE  T001-BUKRS OPTIONAL
*"     VALUE(I_KUNNR) LIKE  KNB1-KUNNR OPTIONAL
*"     VALUE(I_LIFNR) LIKE  LFB1-LIFNR OPTIONAL
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK OPTIONAL
*"     VALUE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     VALUE(I_OFI) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  TABLES
*"      T_FIMSG STRUCTURE  FIMSG OPTIONAL
*"  EXCEPTIONS
*"      NO_DATA_FOUND
*"--------------------------------------------------------------------
* declaration
  DATA: H_COUNT   LIKE SY-TFILL,
        H_COMREQ  LIKE BOOLE-BOOLE,
        H_RETCODE TYPE C,
        H_MAHNV   LIKE MAHNV,
        H_F150V   LIKE F150V.

  DATA: T_MHNK  LIKE MHNK OCCURS 1  WITH HEADER LINE,
        T_MHND  LIKE MHND OCCURS 10 WITH HEADER LINE,
        TH_MHND LIKE MHND OCCURS 10 WITH HEADER LINE.

  DATA: lt_gsber like mhnd-gsber occurs 1 with header line,     "1557755
        ld_gsber like mhnd-gsber,                               "1557755
        ld_gsber_list(50) type C,                               "1557755
        ld_access_denied(1) type c value space,                 "1557755
        ld_GSBERcheck_active type boolean.                      "1557755


* create temporary mahnv
  IF I_LAUFI = SPACE.
    H_MAHNV-LAUFD = I_LAUFD.
    H_MAHNV-LAUFI = SPACE.
    H_MAHNV-XMPRI = 'X'.
  ELSE.
    SELECT SINGLE * FROM MAHNV INTO H_MAHNV WHERE LAUFD = I_LAUFD
                                            AND   LAUFI = I_LAUFI.
    IF SY-SUBRC <> 0.
      RAISE NO_DATA_FOUND.
    ENDIF.
  ENDIF.

* assign temporary f150v
  H_F150V-LAUFD  = H_MAHNV-LAUFD.
  H_F150V-LAUFI  = H_MAHNV-LAUFI.

* select the mhnk data from kunnr
  IF I_KUNNR <> SPACE AND I_LIFNR = SPACE.
    SELECT * FROM  MHNK INTO TABLE T_MHNK WHERE  LAUFD  = I_LAUFD
                                          AND    LAUFI  = I_LAUFI
                                          AND    BUKRS  = I_BUKRS
                                          AND (  KUNNR  = I_KUNNR
                                          OR     SKNRZE = I_KUNNR ) .
* select the mhnk data from lifnr
  ELSEIF I_LIFNR <> SPACE AND I_KUNNR = SPACE.
    SELECT * FROM  MHNK INTO TABLE T_MHNK WHERE  LAUFD  = I_LAUFD
                                          AND    LAUFI  = I_LAUFI
                                          AND    BUKRS  = I_BUKRS
                                          AND (  LIFNR  = I_LIFNR
                                          OR     SKNRZE = I_LIFNR ) .
* select the mhnk data from kunnr/lifnr
  ELSEIF I_LIFNR <> SPACE AND I_KUNNR <> SPACE.
    SELECT * FROM  MHNK INTO TABLE T_MHNK WHERE  LAUFD  = I_LAUFD
                                          AND    LAUFI  = I_LAUFI
                                          AND    BUKRS  = I_BUKRS
                                          AND    KUNNR  = I_KUNNR
                                          AND    LIFNR  = I_LIFNR.
* select the mhnk data from mhnk
  ELSEIF I_LIFNR = SPACE AND I_KUNNR = SPACE.
     SELECT * FROM  MHNK INTO TABLE T_MHNK
            WHERE  LAUFD       = I_MHNK-LAUFD
            AND    LAUFI       = I_MHNK-LAUFI
            AND    KOART       = I_MHNK-KOART
            AND    BUKRS       = I_MHNK-BUKRS
            AND    KUNNR       = I_MHNK-KUNNR
            AND    LIFNR       = I_MHNK-LIFNR
            AND    CPDKY       = I_MHNK-CPDKY
            AND    SKNRZE      = I_MHNK-SKNRZE
            AND    SMABER      = I_MHNK-SMABER
            AND    SMAHSK      = I_MHNK-SMAHSK.
  ENDIF.

* select the mhnd data
  LOOP AT T_MHNK.
    H_F150V-GRDAT  = T_MHNK-GRDAT.
    H_F150V-AUSDT  = T_MHNK-AUSDT.
    SELECT * FROM  MHND INTO TABLE T_MHND WHERE  LAUFD = T_MHNK-LAUFD
                                          AND    LAUFI = T_MHNK-LAUFI
                                          AND    KOART = T_MHNK-KOART
                                          AND    BUKRS = T_MHNK-BUKRS
                                          AND    KUNNR = T_MHNK-KUNNR
                                          AND    LIFNR = T_MHNK-LIFNR
                                          AND    CPDKY = T_MHNK-CPDKY
                                          AND    SKNRZE = T_MHNK-SKNRZE
                                          AND    SMABER = T_MHNK-SMABER
                                          AND    SMAHSK = T_MHNK-SMAHSK.
  ENDLOOP.

* business area check active?                                   "1557755
  CALL FUNCTION 'FI_ADD_AUTHORITY_CHECK'                        "1557755
    IMPORTING                                                   "1557755
      E_XGSBE       = ld_GSBERcheck_active.                     "1557755

* check the selected values
  DESCRIBE TABLE T_MHNK LINES H_COUNT.
  IF H_COUNT = 0.
    CLEAR T_FIMSG.
    T_FIMSG-MSGID = 'FM'.
    T_FIMSG-MSGTY = 'S'.
    T_FIMSG-MSGNO = '471'.
    T_FIMSG-MSGV1 = I_LAUFD.
    T_FIMSG-MSGV2 = I_BUKRS.
    IF I_KUNNR <> SPACE.
      T_FIMSG-MSGV3 = I_KUNNR.
    ELSE.
      T_FIMSG-MSGV3 = I_LIFNR.
    ENDIF.
    APPEND T_FIMSG.
    RAISE NO_DATA_FOUND.
  ELSE.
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

*    check for authority on t_mhnd-gsber                        "1557755
     IF ld_GSBERcheck_active = 'X'.                             "1557755
        clear ld_access_denied.                                 "1557755
        loop at th_mhnd.                                        "1557755
           ld_gsber = th_mhnd-gsber.                            "1557755
           authority-check object 'F_BKPF_GSB'                  "1557755
              id 'GSBER' field ld_gsber                         "1557755
              id 'ACTVT' field '03'.             "display       "1557755
           if sy-subrc <> 0.                                    "1557755
             ld_access_denied = 'X'.                            "1557755
             lt_gsber = ld_gsber.                               "1557755
             collect lt_gsber.                                  "1557755
           endif.                                               "1557755
        endloop.                                                "1557755
        if ld_access_denied = 'X'.                              "1557755
          loop at lt_gsber.                                     "1557755
            concatenate ld_gsber_list lt_gsber into ld_gsber_list separated by space.
          endloop.                                              "1557755
*         message no authority for GSBER:                       "1557755
          MESSAGE S873 WITH ld_gsber_list.                      "1557755
        endif.                                                  "1557755
     ENDIF.                                                     "1557755

     check ld_access_denied = space.                            "1557755

*    call open fi process 00001020 (analog SAPF150D2)           "1701885
     IF I_ofi = 'X'.                                            "1701885
       CALL FUNCTION 'OPEN_FI_PERFORM_00001020_P'               "1701885
         EXPORTING                                              "1701885
            i_mahnv = h_mahnv                                   "1701885
            i_f150v = h_f150v                                   "1701885
          TABLES                                                "1701885
            t_mhnd  = th_mhnd                                   "1701885
          CHANGING                                              "1701885
            e_mhnk  = t_mhnk.                                   "1701885
     ENDIF.                                                     "1701885

     CALL FUNCTION 'OPEN_FI_PERFORM_00001719_E'
          EXPORTING
               I_MAHNV   = H_MAHNV
               I_F150V   = H_F150V
               I_MHNK    = T_MHNK
               I_ITCPO   = I_ITCPO
               I_UPDATE  = SPACE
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
                I_MAHNV   = H_MAHNV
                I_F150V   = H_F150V
                I_MHNK    = T_MHNK
                I_ITCPO   = I_ITCPO
                I_UPDATE  = SPACE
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
    ENDLOOP.
    perform pdf_close(SAPLF150).

    COMMIT WORK.                                                "929931

  ENDIF.
ENDFUNCTION.
