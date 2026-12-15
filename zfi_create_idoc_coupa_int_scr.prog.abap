*&---------------------------------------------------------------------*
*&  Include           ZFI_CREATE_IDOC_COUPA_INT_SCR
*&---------------------------------------------------------------------*
* Author : JCHA_EXT
* Date   : 15/12/2022
* Spec   : S/4HANA Code Remediation
*        : update path type to rlgrap-filename
*----------------------------------------------------------------------


SELECTION-SCREEN BEGIN OF BLOCK blk1 WITH FRAME TITLE text-001.

*** BEGIN OF CHANGE JCHA_EXT 15/12/2022 DS1K900004
*PARAMETERS: p_path(512) TYPE c  DEFAULT '\\SV-DC-ROSAP001\DEV\DIOR_ORDER\INTERFACE\INT_TD_06\IN\', "'salfile-longname
*            p_arch(512) TYPE c DEFAULT '\\SV-DC-ROSAP001\DEV\DIOR_ORDER\INTERFACE\INT_TD_06\ARCHIVE\',
PARAMETERS: p_path TYPE rlgrap-filename  DEFAULT '/mnt/svge4-s4hros401/DEV/DIOR_ORDER/INTERFACE/INT_TD_06/IN/', "'salfile-longname
            p_arch TYPE rlgrap-filename  DEFAULT '/mnt/svge4-s4hros401/DEV/DIOR_ORDER/INTERFACE/INT_TD_06/ARCHIVE/',
*** END OF CHANGE JCHA_EXT 15/12/2022 DS1K900004
            p_click AS CHECKBOX DEFAULT 'X'.
SELECTION-SCREEN END OF BLOCK blk1.
