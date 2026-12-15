
CLEAR sumtab.
h_f150d = f150d.
IF f150d-mhngf NE 0.
  h_f150d-waerf = t047c-waers.
  h_f150d-waerh = t001-waers.

  sumtab-waers = f150d-waerf.
  sumtab-wrshb = f150d-mhngf.
  sumtab-ffshb = f150d-mhngf.
  IF f150d-waerf = f150d-waerh.
    sumtab-dmshb = f150d-mhngh.
    sumtab-fhshb = f150d-mhngf.
  ELSE.
    sumtab-dmshb = f150d-mhngh.
    sumtab-fhshb = f150d-mhngh.
  ENDIF.
  COLLECT sumtab INTO t_sumtab.
ENDIF.
