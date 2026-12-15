*---------------------------------------------------------------------*
*    view related data declarations
*---------------------------------------------------------------------*
*...processing: ZFI_DET_TVA.....................................*
DATA:  BEGIN OF STATUS_ZFI_DET_TVA                   .   "state vector
         INCLUDE STRUCTURE VIMSTATUS.
DATA:  END OF STATUS_ZFI_DET_TVA                   .
CONTROLS: TCTRL_ZFI_DET_TVA
            TYPE TABLEVIEW USING SCREEN '0001'.
*.........table declarations:.................................*
TABLES: *ZFI_DET_TVA                   .
TABLES: ZFI_DET_TVA                    .

* general table data declarations..............
  INCLUDE LSVIMTDT                                .
