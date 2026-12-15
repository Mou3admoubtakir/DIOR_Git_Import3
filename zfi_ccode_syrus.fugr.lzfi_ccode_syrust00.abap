*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZTFI_CCODE_SYRUS................................*
DATA:  BEGIN OF STATUS_ZTFI_CCODE_SYRUS              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZTFI_CCODE_SYRUS              .
CONTROLS: TCTRL_ZTFI_CCODE_SYRUS
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZTFI_CCODE_SYRUS              .
TABLES: ZTFI_CCODE_SYRUS               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
