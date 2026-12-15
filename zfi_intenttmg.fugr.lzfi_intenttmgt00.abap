*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZFI_VENCUST_DB..................................*
DATA:  BEGIN OF STATUS_ZFI_VENCUST_DB                .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_VENCUST_DB                .
CONTROLS: TCTRL_ZFI_VENCUST_DB
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZFI_VENCUST_DB                .
TABLES: ZFI_VENCUST_DB                 .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
