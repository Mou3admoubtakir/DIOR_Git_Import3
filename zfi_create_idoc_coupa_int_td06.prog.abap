*&---------------------------------------------------------------------*
*& Report  ZFI_CREATE_IDOC_COUPA_INT_TD06
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Author        | Date Changed | Reference / Description              *
*&---------------------------------------------------------------------*
*& AMAR_EXT      | 01.02.2017   | Fix special char issues              *
*&               |              | Ref.: MLF010217                      *
*&---------------------------------------------------------------------*
*& ASAL_EXT      | 07.03.2017   | Fix missing items in Header          *
*&               |              | Ref.: ACS070317                      *
*&---------------------------------------------------------------------*
*& SDEL_EXT      | 01.06.2014   | Fix missing items in Header          *
*&               |              | Ref.: DCR2414                        *
*&---------------------------------------------------------------------*
*& AELY_EXT      | 24.07.2018   | Update for VAT code information for  *
*&               |              | wave2 deployment                     *
*&               |              | AELY24072018                         *
*&---------------------------------------------------------------------*
*& AELY_EXT      | 05.09.2018   | Correctif split                      *
*&               |              | wave2 deployment                     *
*&               |              | AELY05092018                         *
*&---------------------------------------------------------------------*
*& RCAN_EXT      | 08.02.2019   | DCR3241 - COUPA ITF new separator |  *
*&               |              | RCA08022019                          *
*&---------------------------------------------------------------------*
*& RCAN_EXT      | 25.04.2019   | DCR3534 - ITF T&E manage CR          *
*&               |              | RCA25042019                          *
*&---------------------------------------------------------------------*
*& RCAN_EXT      | 08.07.2019   | DCR3770 - COUPA ITF T&E filter BBDIOR*
*&               |              | RCA08072019                          *
*&---------------------------------------------------------------------*
*& HCOL_EXT      | 24.03.2025   | EFI302 Populate Budget Holder info   *
*& DS1K905832    |              | in XREF1 field (only lines where XBILK
*&               |              | is empty are updated)                *
*&---------------------------------------------------------------------*
REPORT  zfi_create_idoc_coupa_int_td06.

INCLUDE zfi_create_idoc_coupa_int_top.
INCLUDE zfi_create_idoc_coupa_int_scr.
INCLUDE zfi_create_idoc_coupa_int_f01.

START-OF-SELECTION.
  PERFORM get_data_from_folder.

END-OF-SELECTION.
  PERFORM process_input_file.
  PERFORM generate_idoc.
  PERFORM archive_files.
*Start of Insert RCA25042019
  PERFORM send_email.
*End of Insert RCA25042019
