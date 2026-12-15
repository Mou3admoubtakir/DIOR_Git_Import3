*-----------------------------------------------------------------------*
* Program Description:DoI Intent Request
* Developer: Felix Verba III
* Creation Date: 2024-06-25
* RICEFW/Ref: R002
* Charm: 3000000454
* TR: DS1K904234
*     DS1K904295
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date: YYYY-MM-DD
* Description:
*----------------------------------------------------------------------*
REPORT zfi_doi_request NO STANDARD PAGE HEADING.


** Includes-------------------------------------------------------------*

*"Data Daclarations
INCLUDE zfi_doi_request_top.
*"Selection Screens
INCLUDE zfi_doi_request_s01.
*"Subroutine/Methods
INCLUDE zfi_doi_request_lcl.


** Initialization------------------------------------------------------*
INITIALIZATION.
  DATA(o_main) = NEW lcl_main( ).    "Class Instance
  o_main->m_initialization( ).


** At Selection Screen-------------------------------------------------*
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_lpath.
*"Browse Local Directoty
  o_main->m_browse_local_directory( ).


AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_upath.
*"Browse Unix Directoty
  o_main->m_browse_unix_directory( ).


AT SELECTION-SCREEN OUTPUT.
*"Modify Screen Fields
  o_main->m_modify_screen( ).
*"Fill F4 Value List
  o_main->m_fill_list_box( ).


AT SELECTION-SCREEN.
*"Validate Supplier
  o_main->m_validate_supplier( ).
*"Validate Declarant
  o_main->m_validate_declarant( ).
*"Validate Company Code
  o_main->m_validate_companycode( ).


** Start of Selection--------------------------------------------------*
START-OF-SELECTION.
*"Validate Required parameters
  o_main->m_validate_required_param( ).
*"Validate Directory
  o_main->m_validate_directory( ).

END-OF-SELECTION.
*"Process data
  o_main->m_process_data( ).
