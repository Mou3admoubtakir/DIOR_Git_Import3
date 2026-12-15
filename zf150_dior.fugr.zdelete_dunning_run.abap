FUNCTION ZDELETE_DUNNING_RUN.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(DATE) LIKE  F150V-LAUFD
*"     VALUE(IDENTIFICATION) LIKE  F150V-LAUFI
*"  EXCEPTIONS
*"      ERROR
*"--------------------------------------------------------------------


*------- Mahndaten

*------- Mahnkopfsaetze loeschen
  DELETE FROM MHNK
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
  COMMIT WORK.

*------- Mahneinzelposten im Cluster loeschen
* DELETE FROM RFMHN                 "int. Problem Nr. 269558/1995
  DELETE FROM MHND
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
  COMMIT WORK.

*------- Ausnahmen, Application Logs und Jobs löschen
  PERFORM delete_mhnex USING DATE IDENTIFICATION.               "2078681

*------- Mahnsperren loeschen
  DELETE FROM MAHNS
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.

*------- Loeschen Jobs
  JOBNAME-PROGN = 'F150'.
  JOBNAME-LAUFD = DATE.
  JOBNAME-LAUFI = IDENTIFICATION.
  JOBNAME-TYPE  = 'S'.                 " Selektion
  JOBNAME-FILL1 = '-'.
  JOBNAME-FILL2 = '-'.
  JOBNAME-FILL3 = '-'.
  JOBSEL-JOBNAME     = JOBNAME.
  JOBSEL-USERNAME    = '*'.
  JOBSEL-FROM_DATE = SPACE.
  JOBSEL-TO_DATE   = '99991231'.
  JOBSEL-FROM_TIME = SPACE.
  JOBSEL-TO_TIME   = '240000'.
  JOBSEL-WITH_PRED  = 'X'.                                      "928462
  JOBSEL-EVENTID    = '*'.                                      "928462
  JOBSEL-PRELIM     = 'X'.
  JOBSEL-SCHEDUL    = 'X'.
  JOBSEL-READY      = 'X'.
  JOBSEL-RUNNING    = 'X'.
  JOBSEL-FINISHED   = 'X'.
  JOBSEL-ABORTED    = 'X'.
  REFRESH JOBTAB1.
  CALL FUNCTION 'BP_JOB_SELECT'
       EXPORTING
            JOBSELECT_DIALOG    = 'N'
            JOBSEL_PARAM_IN     = JOBSEL
*            IMPORTING
*                 JOBSEL_PARAM_OUT    =
       TABLES
            JOBSELECT_JOBLIST   = JOBTAB1
       EXCEPTIONS
            INVALID_DIALOG_TYPE = 1
            JOBNAME_MISSING     = 2
            NO_JOBS_FOUND       = 3
            SELECTION_CANCELED  = 4
            USERNAME_MISSING    = 5
            OTHERS              = 6.
  LOOP AT JOBTAB1.
    check jobtab1-authckman = sy-mandt.
    CALL FUNCTION 'BP_JOB_DELETE'
         EXPORTING
*                   FORCEDMODE               = ' '
              JOBCOUNT                 = JOBTAB1-JOBCOUNT
              JOBNAME                  = JOBTAB1-JOBNAME
         EXCEPTIONS
              OTHERS                   = 18.
  ENDLOOP.

  JOBNAME-TYPE  = 'D'.                 " Druck
  JOBSEL-JOBNAME     = JOBNAME.
  REFRESH JOBTAB1.
  CALL FUNCTION 'BP_JOB_SELECT'
       EXPORTING
            JOBSELECT_DIALOG    = 'N'
            JOBSEL_PARAM_IN     = JOBSEL
*            IMPORTING
*                 JOBSEL_PARAM_OUT    =
       TABLES
            JOBSELECT_JOBLIST   = JOBTAB1
       EXCEPTIONS
            INVALID_DIALOG_TYPE = 1
            JOBNAME_MISSING     = 2
            NO_JOBS_FOUND       = 3
            SELECTION_CANCELED  = 4
            USERNAME_MISSING    = 5
            OTHERS              = 6.
  LOOP AT JOBTAB1.
    check jobtab1-authckman = sy-mandt.
    CALL FUNCTION 'BP_JOB_DELETE'
         EXPORTING
*                   FORCEDMODE               = ' '
              JOBCOUNT                 = JOBTAB1-JOBCOUNT
              JOBNAME                  = JOBTAB1-JOBNAME
         EXCEPTIONS
              OTHERS                   = 18.
  ENDLOOP.

  JOBNAME-TYPE  = 'P'.                 " Probedruck
  JOBSEL-JOBNAME     = JOBNAME.
  REFRESH JOBTAB1.
  CALL FUNCTION 'BP_JOB_SELECT'
       EXPORTING
            JOBSELECT_DIALOG    = 'N'
            JOBSEL_PARAM_IN     = JOBSEL
*            IMPORTING
*                 JOBSEL_PARAM_OUT    =
       TABLES
            JOBSELECT_JOBLIST   = JOBTAB1
       EXCEPTIONS
            INVALID_DIALOG_TYPE = 1
            JOBNAME_MISSING     = 2
            NO_JOBS_FOUND       = 3
            SELECTION_CANCELED  = 4
            USERNAME_MISSING    = 5
            OTHERS              = 6.
  LOOP AT JOBTAB1.
    check jobtab1-authckman = sy-mandt.
    CALL FUNCTION 'BP_JOB_DELETE'
         EXPORTING
*                   FORCEDMODE               = ' '
              JOBCOUNT                 = JOBTAB1-JOBCOUNT
              JOBNAME                  = JOBTAB1-JOBNAME
         EXCEPTIONS
              OTHERS                   = 18.
  ENDLOOP.

*------- Aenderungsprotokoll
  F150ID-LAUFD = DATE.
  F150ID-LAUFI = IDENTIFICATION.
  F150ID-OBJKT = AEND.
  SY-SUBRC   = 0.
  INDX-SRTF2 = 0.
  WHILE SY-SUBRC = 0.
    SELECT SINGLE FOR UPDATE * FROM INDX
      WHERE RELID = 'MS'
      AND   SRTFD = F150ID
      AND   SRTF2 = INDX-SRTF2.
    IF SY-SUBRC = 0.
      DELETE  INDX.
      INDX-SRTF2 = INDX-SRTF2 + 1.
    ENDIF.
  ENDWHILE.
*------- Aenderungsprotokoll neu -------------------------------------
  DELETE FROM MHNKA
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
  DELETE FROM MHNKO
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
  DELETE FROM MHNDO
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
*------- Fehler pruefen ----------------------------------------------*
  SELECT * FROM MHNK
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
    MESSAGE E304 WITH DATE IDENTIFICATION
      RAISING ERROR.
  ENDSELECT.

  SELECT * FROM MHND
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
    MESSAGE E304 WITH DATE IDENTIFICATION
      RAISING ERROR.
  ENDSELECT.

  SELECT * FROM MAHNS
    WHERE LAUFD = DATE
    AND   LAUFI = IDENTIFICATION.
    MESSAGE E304 WITH DATE IDENTIFICATION
      RAISING ERROR.
  ENDSELECT.

*------- Update Verwaltungssatz
  MAHNV-MANDT = SY-MANDT.
  MAHNV-LAUFD = DATE.
  MAHNV-LAUFI = IDENTIFICATION.
  MAHNV-XMSEL = SPACE.
  MAHNV-XMUPD = SPACE.
  MAHNV-XMPRI = SPACE.
  UPDATE MAHNV.

  COMMIT WORK.

ENDFUNCTION.
