
FUNCTION ZEXPORT_DUNNING_PARAMETERS.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_AUSDT) LIKE  F150V-AUSDT
*"     VALUE(I_GRDAT) LIKE  F150V-GRDAT
*"     VALUE(I_OVERR) LIKE  BOOLE-BOOLE DEFAULT SPACE
*"     VALUE(I_TRACE) LIKE  BOOLE-BOOLE DEFAULT 'X'
*"  TABLES
*"      T_BUKRS STRUCTURE  IBKRTAB
*"      T_DEBI STRUCTURE  IPRMTAB
*"      T_KRED STRUCTURE  IPRMTAB
*"      T_FLDTAB STRUCTURE  IFLDTAB OPTIONAL
*"  EXCEPTIONS
*"      ERROR_MAHNV
*"      NO_BUKRS
*"      NO_ACCOUNTS
*"      INVALID_INTERVAL
*"--------------------------------------------------------------------
* declaration
  DATA: I_F150ID  LIKE F150ID,
        I_MINC    LIKE F150V-KUNNR,
        I_MAXC    LIKE F150V-KUNNR,
        I_MINV    LIKE F150V-KUNNR,
        I_MAXV    LIKE F150V-KUNNR,
        I_FIRST   LIKE BOOLE-BOOLE,
        I_NO_CUST LIKE BOOLE-BOOLE,
        I_NO_VEND LIKE BOOLE-BOOLE.

* initialization of parameters
  I_F150ID-PROGR = 'F150'.
  I_F150ID-LAUFD = I_LAUFD.
  I_F150ID-LAUFI = I_LAUFI.
  I_F150ID-OBJKT = 'PARM'.
  F150VERSIONPAR = F150VERSIONNEW.
  F150V-AUSDT = I_AUSDT.
  F150V-GRDAT = I_GRDAT.

* refresh the local tables
  REFRESH BUKTAB.
  REFRESH BKLTAB.
  REFRESH FLDTAB.
  REFRESH JOBTAB.
  REFRESH SLDTAB.
  REFRESH SLKTAB.
  REFRESH TRDTAB.
  REFRESH TRKTAB.

* check if mahnv entry already exist
  PERFORM CHECK_MAHNV USING I_LAUFD I_LAUFI I_OVERR.

* move company codes in the internal tables
  PERFORM CREATE_BUKTAB TABLES T_BUKRS BUKTAB BKLTAB.

* move customers in the internal tables
  PERFORM CREATE_SLDTAB TABLES   T_DEBI SLDTAB
                        CHANGING I_MINC I_MAXC I_NO_CUST.

* move vendors in the internal tables
  PERFORM CREATE_SLKTAB TABLES   T_KRED SLKTAB
                        CHANGING I_MINV I_MAXV I_NO_VEND.

* generate error if no accounts are in the tables
  IF I_NO_CUST = 'X' AND I_NO_VEND = 'X'.
    MESSAGE S413 RAISING NO_ACCOUNTS.
  ENDIF.

* generate trace ranges
  IF I_TRACE = 'X'.
    PERFORM CREATE_TRACE TABLES TRDTAB TRKTAB
                         USING  I_MINC I_MAXC
                                I_MINV I_MAXV.
  ENDIF.

* export the parameters
  EXPORT F150V-AUSDT F150V-GRDAT
         BUKTAB BKLTAB FLDTAB JOBTAB SLDTAB SLKTAB TRDTAB TRKTAB
         F150VERSIONPAR
         TO DATABASE RFDT(FB) ID I_F150ID.

* insert mahnv
  CLEAR MAHNV.
  MAHNV-LAUFD = I_LAUFD.
  MAHNV-LAUFI = I_LAUFI.
  INSERT MAHNV.

ENDFUNCTION.
*&---------------------------------------------------------------------*
*&      Form  CREATE_SLDTAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_DEBI  text                                               *
*      -->P_SLDTAB  text                                               *
*----------------------------------------------------------------------*
FORM CREATE_SLDTAB TABLES   T_PRM    STRUCTURE IPRMTAB
                            T_SLDTAB STRUCTURE SLDTAB
                   CHANGING E_MINC   LIKE F150V-KUNNR
                            E_MAXC   LIKE F150V-KUNNR
                            E_ERROR  LIKE BOOLE-BOOLE.
* declaration
  DATA: H_KONTO LIKE IPRMTAB-VONKT,
        H_FIRST LIKE BOOLE-BOOLE VALUE 'X'.

* sort the internal table
  SORT T_PRM BY VONKT.

  E_ERROR = SPACE.
  LOOP AT T_PRM.
*   normalize t_debi enry
    IF T_PRM-VONKT > T_PRM-BISKT AND
       T_PRM-BISKT <> '*' AND T_PRM-VONKT <> '*'.
      H_KONTO      = T_PRM-BISKT.
      T_PRM-BISKT  = T_PRM-VONKT.
      T_PRM-VONKT  = H_KONTO.
    ENDIF.
*   set biskt if empty
    IF T_PRM-VONKT <> SPACE AND T_PRM-BISKT = SPACE.
      T_PRM-BISKT = T_PRM-VONKT.
    ENDIF.
*   delete empry entries from t_debi
    IF T_PRM-VONKT = SPACE AND T_PRM-BISKT = SPACE.
      DELETE T_PRM.
    ELSE.
*     add entry to sldtab and check intervals
      PERFORM ADD_SLDTAB TABLES   T_SLDTAB
                         USING    T_PRM H_FIRST
                         CHANGING E_MINC E_MAXC.
    ENDIF.
    H_FIRST = SPACE.
  ENDLOOP.
  IF SY-SUBRC <> 0.
    E_ERROR = 'X'.
  ENDIF.
ENDFORM.                    " CREATE_SLDTAB
*&---------------------------------------------------------------------*
*&      Form  CREATE_SLKTAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_DEBI  text                                               *
*      -->P_SLDTAB  text                                               *
*----------------------------------------------------------------------*
FORM CREATE_SLKTAB TABLES   T_PRM    STRUCTURE IPRMTAB
                            T_SLKTAB STRUCTURE SLKTAB
                   CHANGING E_MINV   LIKE F150V-KUNNR
                            E_MAXV   LIKE F150V-KUNNR
                            E_ERROR  LIKE BOOLE-BOOLE.
* declaration
  DATA: H_KONTO LIKE IPRMTAB-VONKT,
        H_FIRST LIKE BOOLE-BOOLE VALUE 'X'.

* sort the internal table
  SORT T_PRM BY VONKT.

  E_ERROR = SPACE.
  LOOP AT T_PRM.
*   normalize t_debi enry
    IF T_PRM-VONKT > T_PRM-BISKT AND
       T_PRM-BISKT <> '*' AND T_PRM-VONKT <> '*'.
      H_KONTO      = T_PRM-BISKT.
      T_PRM-BISKT  = T_PRM-VONKT.
      T_PRM-VONKT  = H_KONTO.
    ENDIF.
*   set biskt if empty
    IF T_PRM-VONKT <> SPACE AND T_PRM-BISKT = SPACE.
      T_PRM-BISKT = T_PRM-VONKT.
    ENDIF.
*   delete empry entries from t_debi
    IF T_PRM-VONKT = SPACE AND T_PRM-BISKT = SPACE.
      DELETE T_PRM.
    ELSE.
*     add entry to sldtab and check intervals
      PERFORM ADD_SLKTAB TABLES   T_SLKTAB
                         USING    T_PRM H_FIRST
                         CHANGING E_MINV E_MAXV.
    ENDIF.
  ENDLOOP.
  IF SY-SUBRC <> 0.
    E_ERROR = 'X'.
  ENDIF.
ENDFORM.                    " CREATE_SLDTAB

*&---------------------------------------------------------------------*
*&      Form  ADD_SLDTAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_SLDTAB  text                                             *
*      -->P_T_DEBI  text                                               *
*      <--P_E_ERROR  text                                              *
*----------------------------------------------------------------------*
FORM ADD_SLDTAB TABLES   T_SLDTAB STRUCTURE SLDTAB
                USING    I_PRM    LIKE IPRMTAB
                         I_FIRST  LIKE BOOLE-BOOLE
                CHANGING E_MIN    LIKE F150V-KUNNR
                         E_MAX    LIKE F150V-KUNNR.

* declaration
  DATA: H_APPEND  LIKE BOOLE-BOOLE,
        H_CHANGES LIKE BOOLE-BOOLE.

  H_APPEND  = 'X'.

* check the intervals
  LOOP AT T_SLDTAB.
    IF I_PRM-VONKT BETWEEN T_SLDTAB-VONKT AND T_SLDTAB-BISKT.
*     if new intervall is greater modify the old intervall
      IF I_PRM-BISKT > T_SLDTAB-BISKT.
        T_SLDTAB-BISKT = I_PRM-BISKT.
        H_APPEND = SPACE.
      ENDIF.
    ELSEIF I_PRM-BISKT BETWEEN T_SLDTAB-VONKT AND T_SLDTAB-BISKT.
*     if new interval
      IF I_PRM-VONKT < T_SLDTAB-VONKT.
        T_SLDTAB-VONKT = I_PRM-VONKT.
        H_APPEND = SPACE.
      ENDIF.
    ELSEIF I_PRM-VONKT < T_SLDTAB-VONKT AND
           I_PRM-BISKT > T_SLDTAB-BISKT.
      MOVE-CORRESPONDING I_PRM TO T_SLDTAB.
      H_APPEND = SPACE.
    ENDIF.
    IF H_APPEND = SPACE.
      MODIFY SLDTAB.
      EXIT.
    ENDIF.
  ENDLOOP.
* append the new interval if applicable
  IF H_APPEND = 'X'.
    MOVE-CORRESPONDING I_PRM TO T_SLDTAB.
    APPEND T_SLDTAB.
  ENDIF.
* save min and max values for log processing
  IF E_MIN > T_SLDTAB-VONKT OR I_FIRST = 'X'.
    E_MIN = T_SLDTAB-VONKT.
  ENDIF.
  IF E_MAX < T_SLDTAB-BISKT.
    E_MAX = T_SLDTAB-BISKT.
  ENDIF.
ENDFORM.                    " ADD_SLDTAB
*&---------------------------------------------------------------------*
*&      Form  ADD_SLKTAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_SLDTAB  text                                             *
*      -->P_T_DEBI  text                                               *
*      <--P_E_ERROR  text                                              *
*----------------------------------------------------------------------*
FORM ADD_SLKTAB TABLES   T_SLKTAB STRUCTURE SLKTAB
                USING    I_PRM    LIKE IPRMTAB
                         I_FIRST  LIKE BOOLE-BOOLE
                CHANGING E_MIN    LIKE F150V-KUNNR
                         E_MAX    LIKE F150V-KUNNR.

* declaration
  DATA: H_APPEND  LIKE BOOLE-BOOLE,
        H_CHANGES LIKE BOOLE-BOOLE.

  H_APPEND  = 'X'.

* check the intervals
  LOOP AT T_SLKTAB.
    IF I_PRM-VONKT BETWEEN T_SLKTAB-VONKT AND T_SLKTAB-BISKT.
*     if new intervall is greater modify the old intervall
      IF I_PRM-BISKT > T_SLKTAB-BISKT.
        T_SLKTAB-BISKT = I_PRM-BISKT.
        H_APPEND = SPACE.
      ENDIF.
    ELSEIF I_PRM-BISKT BETWEEN T_SLKTAB-VONKT AND T_SLKTAB-BISKT.
*     if new interval
      IF I_PRM-VONKT < T_SLKTAB-VONKT.
        T_SLKTAB-VONKT = I_PRM-VONKT.
        H_APPEND = SPACE.
      ENDIF.
    ELSEIF I_PRM-VONKT < T_SLKTAB-VONKT AND
           I_PRM-BISKT > T_SLKTAB-BISKT.
      MOVE-CORRESPONDING I_PRM TO T_SLKTAB.
      H_APPEND = SPACE.
    ENDIF.
    IF H_APPEND = SPACE.
      MODIFY SLKTAB.
      EXIT.
    ENDIF.
  ENDLOOP.
* appen the new interval if applicable
  IF H_APPEND = 'X'.
    MOVE-CORRESPONDING I_PRM TO T_SLKTAB.
    APPEND T_SLKTAB.
  ENDIF.
* save min and max values for log processing
  IF E_MIN > T_SLKTAB-VONKT OR I_FIRST = 'X'.
    E_MIN = T_SLKTAB-VONKT.
  ENDIF.
  IF E_MAX < T_SLKTAB-BISKT.
    E_MAX = T_SLKTAB-BISKT.
  ENDIF.

ENDFORM.                    " ADD_SLDTAB
*&---------------------------------------------------------------------*
*&      Form  CREATE_BUKTAB
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_T_BUKRS  text                                              *
*      -->P_BUKTAB  text                                               *
*----------------------------------------------------------------------*
FORM CREATE_BUKTAB TABLES   T_BUKRS  STRUCTURE IBKRTAB
                            T_BUKTAB STRUCTURE BUKTAB
                            T_BKLTAB STRUCTURE BKLTAB.
  LOOP AT T_BUKRS.
    T_BUKTAB-BUKRS = T_BUKRS-BUKRS.
    T_BUKTAB-INDEX = SY-TABIX.
    T_BKLTAB-BUKLS = T_BUKRS-BUKRS.
    READ TABLE T_BUKTAB WITH KEY BUKRS = T_BUKRS-BUKRS.
    IF SY-SUBRC <> 0.
      APPEND T_BUKTAB.
      APPEND T_BKLTAB.
    ENDIF.
  ENDLOOP.
  IF SY-SUBRC <> 0.
    MESSAGE S412 RAISING NO_BUKRS.
  ENDIF.
ENDFORM.                    " CREATE_BUKTAB
*&---------------------------------------------------------------------*
*&      Form  CHECK_MAHNV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_I_LAUFD  text                                              *
*      -->P_I_LAUFI  text                                              *
*----------------------------------------------------------------------*
FORM CHECK_MAHNV USING    I_LAUFD LIKE F150V-LAUFD
                          I_LAUFI LIKE F150V-LAUFI
                          I_OVERR LIKE BOOLE-BOOLE.

  SELECT SINGLE * FROM  MAHNV WHERE LAUFD = I_LAUFD
                              AND   LAUFI = I_LAUFI.
  IF SY-SUBRC = 0.
    IF MAHNV-XMSEL <> SPACE OR MAHNV-XMPRI <> SPACE OR I_OVERR = SPACE.
      MESSAGE E411 WITH I_LAUFD I_LAUFI RAISING ERROR_MAHNV.
    ENDIF.
  ENDIF.

ENDFORM.                    " CHECK_MAHNV

*&---------------------------------------------------------------------*
*&      Form  CREATE_TRACE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_TRDTAB  text                                               *
*      -->P_TRKTAB  text                                               *
*      -->P_I_MINC  text                                               *
*      -->P_I_MAXC  text                                               *
*      -->P_I_MINV  text                                               *
*      -->P_I_MAXV  text                                               *
*----------------------------------------------------------------------*
FORM CREATE_TRACE TABLES   T_TRDTAB STRUCTURE TRDTAB
                           T_TRKTAB STRUCTURE TRKTAB
                  USING    I_MINC   LIKE F150V-KUNNR
                           I_MAXC   LIKE F150V-KUNNR
                           I_MINV   LIKE F150V-KUNNR
                           I_MAXV   LIKE F150V-KUNNR.

  IF I_MINC <> SPACE OR I_MAXC <> SPACE.
    CLEAR T_TRDTAB.
    T_TRDTAB-VONKT = I_MINC.
    T_TRDTAB-BISKT = I_MAXC.
    APPEND T_TRDTAB.
  ENDIF.
  IF I_MINV <> SPACE OR I_MAXV <> SPACE.
    CLEAR T_TRKTAB.
    T_TRKTAB-VONKT = I_MINC.
    T_TRKTAB-BISKT = I_MAXC.
    APPEND T_TRKTAB.
  ENDIF.
ENDFORM.                    " CREATE_TRACE
