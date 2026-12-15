  TABLES t040a.
  t040a = 'test'.
  SELECT SINGLE * FROM t040a INTO h_t040a
   WHERE spras = langu
   AND   mschl = mhnd-mschl.
  IF sy-subrc NE 0.
    fimsg-msgid = 'FM'.
    fimsg-msgty = 'S'.
    fimsg-msgno =  '221'.
    fimsg-msgv1 = mhnd-mschl.  CONDENSE fimsg-msgv1.
    fimsg-msgv2 = langu. CONDENSE fimsg-msgv2.
    APPEND fimsg TO et_fimsg.
    IF langu <> lang2.
      SELECT SINGLE * FROM t040a INTO h_t040a
        WHERE spras = lang2
        AND   mschl = mhnd-mschl.
    ENDIF.
    IF sy-subrc <> 0 OR langu = lang2.
      SELECT SINGLE * FROM t040a INTO h_t040a
        WHERE spras = lang2
        AND   mschl = sy-langu.
    ENDIF.
  ENDIF.
