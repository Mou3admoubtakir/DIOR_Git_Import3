"Name: \PR:RFFOAVIS_FPAYM\FO:AVIS_SCHREIBEN\SE:END\EI
ENHANCEMENT 0 ZFI_ENHO_AVIS_PDF_COUPA.

*Begin of insertion - HCOL_EXT - DS1K907673 - STF-713
*Date: 28.10.2025
*RICEFW: PAP_I_1005
*Description: Integrate Invoice payment notice in Coupa
  CALL FUNCTION 'ZFI_POST_PYMNT_ADV_PDF_2_COUPA' IN UPDATE TASK
    EXPORTING
      is_reguh          = reguh
      iv_nacha          = finaa-nacha
      it_regup          = tab_regup[]
      it_advice         = lt_advice[]
.
*End of insertion - HCOL_EXT - DS1K907673 - STF-713

ENDENHANCEMENT.
