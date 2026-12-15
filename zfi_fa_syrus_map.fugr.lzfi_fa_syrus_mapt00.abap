*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZFI_FA_SYRUS_MAP................................*
DATA:  BEGIN OF STATUS_ZFI_FA_SYRUS_MAP              .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_FA_SYRUS_MAP              .
CONTROLS: TCTRL_ZFI_FA_SYRUS_MAP
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZFI_FA_SYRUS_MAP              .
TABLES: ZFI_FA_SYRUS_MAP               .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
