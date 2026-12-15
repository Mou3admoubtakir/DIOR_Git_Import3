*&---------------------------------------------------------------------*
*& Include          ZFI_1023_ANAPLAN_SALES_SCR
*&---------------------------------------------------------------------*
TABLES:  vbrk, mara.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.

  SELECT-OPTIONS: s_date  FOR vbrk-fkdat  NO-EXTENSION,
                  s_bukrs FOR vbrk-bukrs  NO INTERVALS,
                  s_fkart FOR vbrk-fkart  NO INTERVALS,
                  s_mtart FOR mara-mtart  NO INTERVALS,
                  s_vbeln FOR vbrk-vbeln.

*  PARAMETERS    : p_path        LIKE  filename-fileintern   DEFAULT 'ZANAPLAN_SALES_MIDDLE_EAST'  OBLIGATORY.
*\\svge4-S4HROS001\PROD\ANAPLAN\MIDDLE_EAST\SALES
SELECTION-SCREEN END OF BLOCK b1.

  SELECTION-SCREEN: BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
    PARAMETERS: p_path TYPE zmm_fileextern OBLIGATORY.
    PARAMETERS: p_psrv RADIOBUTTON GROUP rb DEFAULT 'X',
                p_asrv RADIOBUTTON GROUP rb.
  SELECTION-SCREEN: END OF BLOCK b2.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_path.

  PERFORM f_server_type CHANGING gv_server.
  IF gv_server = 'P'.
    PERFORM f_pc_explorer CHANGING p_path.
  ELSEIF gv_server = 'A'.
    PERFORM f_rosap_explorer CHANGING p_path.
  ENDIF.
