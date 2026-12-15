
   saltab-waers = mhnd-waers.
   saltab-dmshb = mhnd-dmshb.
   saltab-wrshb = mhnd-wrshb.
   COLLECT saltab INTO t_saltab.

   IF incl_item = 'X'.
     CLEAR sumtab.
     sumtab-waers = mhnd-waers.
     sumtab-wrshb = mhnd-wrshb.
     sumtab-dmshb = mhnd-dmshb.
     IF mhnd-xzins = 'X'.
       sumtab-wzsbt = 0.
       sumtab-zsbtr = 0.
     ELSE.
       sumtab-wzsbt = mhnd-wzsbt.
       sumtab-zsbtr = mhnd-zsbtr.
     ENDIF.
     IF mhnd-xfael = 'X'.
       sumtab-ffshb = mhnd-wrshb.
       sumtab-fhshb = mhnd-dmshb.
     ENDIF.
     COLLECT sumtab INTO t_sumtab.
   ENDIF.





























































