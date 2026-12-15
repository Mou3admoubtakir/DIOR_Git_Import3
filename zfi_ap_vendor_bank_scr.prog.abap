*&---------------------------------------------------------------------*
*& Include          ZFI_AP_REPORT_BANK_SCR
*&---------------------------------------------------------------------*
TABLES: lfa1, lfb1, lfm1, lfbk, tiban.

SELECTION-SCREEN BEGIN OF BLOCK qsel
  WITH FRAME TITLE TEXT-s01.
  SELECT-OPTIONS: s_lifnr FOR lfa1-lifnr MEMORY ID lif,
                  s_burks FOR lfb1-bukrs MEMORY ID buk,
                  s_ekorg FOR lfm1-ekorg MEMORY ID eko,
                  s_matkl FOR lfm1-zmatkl MEMORY ID mkl,
                  s_clbck FOR lfa1-sperr,   "Central posting block
                  s_ccbck FOR lfb1-sperr.   "Posting block for company code
SELECTION-SCREEN END OF BLOCK qsel.

SELECTION-SCREEN BEGIN OF BLOCK bksel
  WITH FRAME TITLE TEXT-s02.
  SELECT-OPTIONS: s_bkkey FOR lfbk-bankl,       "Bank Key
                  s_bakey FOR lfbk-bankn,       "Bank Account Key
                  s_iban FOR tiban-iban,        "Iban
                  s_vfrom FOR tiban-valid_from.

SELECTION-SCREEN END OF BLOCK bksel.


SELECTION-SCREEN BEGIN OF BLOCK stdsel WITH FRAME TITLE TEXT-s03.
  PARAMETERS p_layout TYPE slis_vari MODIF ID lay.
SELECTION-SCREEN END OF BLOCK stdsel.

*Begin of insertion - HCOL_EXT DS1K907447
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_layout.
  PERFORM f_select_layout.
*End of insertion - HCOL_EXT DS1K907447
