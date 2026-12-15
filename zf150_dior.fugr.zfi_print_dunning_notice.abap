
FUNCTION ZFI_PRINT_DUNNING_NOTICE.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_MAHNV) LIKE  MAHNV STRUCTURE  MAHNV
*"     VALUE(I_F150V) LIKE  F150V STRUCTURE  F150V
*"     VALUE(I_MHNK) LIKE  MHNK STRUCTURE  MHNK
*"     VALUE(I_ITCPO) LIKE  ITCPO STRUCTURE  ITCPO
*"     VALUE(I_UPDATE) TYPE  C DEFAULT SPACE
*"     VALUE(I_MOUT) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_OFI) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  TABLES
*"      T_MHND STRUCTURE  MHND
*"      T_FIMSG STRUCTURE  FIMSG
*"  CHANGING
*"     VALUE(E_COMREQ) LIKE  BOOLE-BOOLE
*"     VALUE(E_RETCODE) TYPE  C
*"--------------------------------------------------------------------

*--------------help fields for sapf150d2
DATA:           MSGID          LIKE SY-MSGID,     "message buffer
                MSGNO          LIKE SY-MSGNO,
                MSGV1          LIKE SY-MSGV1,
                MSGV2          LIKE SY-MSGV2,
                MSGV3          LIKE SY-MSGV3,
                MSGV4          LIKE SY-MSGV4.

    CALL FUNCTION 'PRINT_DUNNING_NOTICE'
         EXPORTING
              I_MAHNV     = I_MAHNV
              I_F150V     = I_F150V
              I_MHNK      = I_MHNK
              I_ITCPO     = I_ITCPO
              I_UPDATE    = I_UPDATE
              I_MOUT      = I_MOUT
              I_OFI       = I_OFI
         TABLES
              T_MHND      = T_MHND
              T_FIMSG     = T_FIMSG
         CHANGING
              E_COMREQ    = E_COMREQ
         EXCEPTIONS
              PARAM_ERROR = 1
              accnt_block = 2
              MAILING_FAILED = 3                                "1872445
              others         = 4.


  E_RETCODE = SY-SUBRC.

* count all successful print operations or issue error messages
  IF SY-SUBRC = 0.
    IF I_MOUT = 'X'.
      IF FINAA-NACHA = '1' or FINAA-NACHA = ' '.                "2082433
       MESSAGE S506 WITH I_MHNK-KOART I_MHNK-KUNNR I_MHNK-LIFNR."2082433
      ELSEIF FINAA-NACHA = '2'.                                 "2082433
       MESSAGE S507 WITH I_MHNK-KOART I_MHNK-KUNNR I_MHNK-LIFNR."2082433
      ELSEIF FINAA-NACHA = 'I'.                                 "2082433
       MESSAGE S508 WITH I_MHNK-KOART I_MHNK-KUNNR I_MHNK-LIFNR."2082433
      ENDIF.                                                    "2082433
    ELSE.
      IF FINAA-NACHA = '1' or FINAA-NACHA = ' '.                "2082433
         msgno = '506'.                                         "2082433
      ELSEIF FINAA-NACHA = '2'.                                 "2082433
         msgno = '507'.                                         "2082433
      ELSEIF FINAA-NACHA = 'I'.                                 "2082433
         msgno = '508'.                                         "2082433
      ENDIF.                                                    "2082433
      CLEAR T_FIMSG.
      T_FIMSG-MSGID = 'FM'.
      T_FIMSG-MSGNO = msgno.                                    "2082433
      T_FIMSG-MSGV1 = I_MHNK-KOART.
      T_FIMSG-MSGV2 = I_MHNK-KUNNR.
      T_FIMSG-MSGV3 = I_MHNK-LIFNR.
      T_FIMSG-MSGV4 = SPACE.
      APPEND T_FIMSG.
    ENDIF.
  ELSEif sy-subrc = 1 or sy-subrc = 3.                          "1872445
    MSGID = SY-MSGID.
    MSGNO = SY-MSGNO.
    MSGV1 = SY-MSGV1.
    MSGV2 = SY-MSGV2.
    MSGV3 = SY-MSGV3.
    MSGV4 = SY-MSGV4.
    IF I_MOUT = 'X'.
      MESSAGE S501 WITH I_MHNK-KOART I_MHNK-KUNNR I_MHNK-LIFNR.
      IF NOT ( MSGID = 'F0' AND MSGNO = '750' ).                "1872445
        MESSAGE ID   MSGID TYPE 'S' NUMBER MSGNO
                WITH MSGV1 MSGV2 MSGV3 MSGV4.                   "1872445
      ENDIF.
      MESSAGE S799.
    ELSE.
     CLEAR T_FIMSG.
     T_FIMSG-MSGID = 'FM'.
     T_FIMSG-MSGNO = '501'.
     T_FIMSG-MSGV1 = I_MHNK-KOART.
     T_FIMSG-MSGV2 = I_MHNK-KUNNR.
     T_FIMSG-MSGV3 = I_MHNK-LIFNR.
     T_FIMSG-MSGV4 = SPACE.
     APPEND T_FIMSG.
     CLEAR T_FIMSG.
     T_FIMSG-MSGID = MSGID.
     T_FIMSG-MSGNO = MSGNO.
     T_FIMSG-MSGV1 = MSGV1.
     T_FIMSG-MSGV2 = MSGV2.
     T_FIMSG-MSGV3 = MSGV3.
     T_FIMSG-MSGV4 = MSGV4.
     APPEND T_FIMSG.
    ENDIF.
  ENDIF.
ENDFUNCTION.
