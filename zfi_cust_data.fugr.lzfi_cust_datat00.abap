*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZDIAPASON_TP_EXT................................*
DATA:  BEGIN OF STATUS_ZDIAPASON_TP_EXT              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZDIAPASON_TP_EXT              .
CONTROLS: TCTRL_ZDIAPASON_TP_EXT
            TYPE TABLEVIEW USING SCREEN '0002'.
*...processing: ZPATH...........................................*
DATA:  BEGIN OF STATUS_ZPATH                         .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZPATH                         .
CONTROLS: TCTRL_ZPATH
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZDIAPASON_TP_EXT              .
TABLES: *ZPATH                         .
TABLES: ZDIAPASON_TP_EXT               .
TABLES: ZPATH                          .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
