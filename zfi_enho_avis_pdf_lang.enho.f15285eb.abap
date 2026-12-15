"Name: \PR:RFFOAVIS_FPAYM\FO:ZAHLUNGS_DATEN_LESEN_HLP\SE:END\EI
ENHANCEMENT 0 ZFI_ENHO_AVIS_PDF_LANG.
*&--------------------------------------------------------------------&*
*&                                                                    &*
*&  Project       : DIOR SAP FI/CO PROJECT                            &*
*&  Dev.Ref.      : RICEF-03                                          &*
*&  Title         : Supplier Advice Payment form                      &*
*&  Author        : Juneid Bordie                                     &*
*&  Creation Date : 12/07/2012                                        &*
*&                                                                    &*
*&--------------------------------------------------------------------&*
*& Purpose of this program                                            &*
*& -----------------------                                            &*
*& Set form language depending on company code &                      &*
*& Set decimal notation depending on form language                    &*
*&********************************************************************&*

************************************************************************
* Revision History                                                     *
************************************************************************
*   Date       |  USER | Transport   | Comments                        *
*----------------------------------------------------------------------*
*  12/07/2012  | JBORD | D1EK901939  |Initial Creation                 *
************************************************************************

*Begin of deletion RICEF03 - JBO20120712 -D1EK901939

* Langue anglaise par défaut
*  IF hlp_sprache NE 'F' AND hlp_sprache NE 'I'.
*    hlp_sprache = 'E'.
*  ENDIF.

*end of deletion RICEF03 - JBO20120712 -D1EK901939

*Begin of addition RICEF03 - JBO20120712 -D1EK901939
CONSTANTS:
     gc_company(10)   TYPE c VALUE 'LANG_COMPY',
     gc_supplier(10)  TYPE c VALUE 'LANG_SUPPL',
     gc_decimal(10)   TYPE c VALUE 'DECIMAL_CY',
     gc_lang_en       TYPE spras VALUE 'E',
     gc_x             TYPE c VALUE 'X',
     gc_zcode(6)      TYPE c VALUE 'DEV003',
     gc_zdom(2)       TYPE c VALUE 'FI',
     gc_encn(4)       TYPE c VALUE 'ENCN',
     gc_lang_zh       TYPE spras VALUE '1',
     gc_all(3)        TYPE c VALUE 'ALL'.

DATA :     lt_params  TYPE STANDARD TABLE OF zallca015t_01,
           lst_params TYPE zallca015t_01,
           lv_lang(2) TYPE c.

"get all the parameters from parameter table for this development
"select * is used as all the input and output parameters will be used depending on functionality.
SELECT *
  FROM zallca015t_01
  INTO TABLE lt_params
  WHERE   zcode   = gc_zcode
    AND   zdomain = gc_zdom.
"if there are parameters for this development
IF sy-subrc EQ 0.
  SORT lt_params[] BY zdata zinput1 zinput2 zinput3.
"get the language based on rule 4.2.4 step 1
  READ TABLE lt_params WITH KEY zdata   = gc_company
                                zinput1 = reguh-zbukr
                                zinput2 = gc_all
                                INTO lst_params BINARY SEARCH.
"if there are settings then set language to retrieved language
   IF sy-subrc EQ 0.
      IF  lst_params-zoutput1 EQ gc_encn.
        hlp_sprache = gc_lang_zh.
      ELSE.
        hlp_sprache = lst_params-zoutput1.
      ENDIF.
   ELSE.
    "Convert SPRAS to  Language ISO
      CALL FUNCTION 'CONVERSION_EXIT_ISOLA_OUTPUT'
        EXPORTING
          INPUT         = hlp_sprache
        IMPORTING
          OUTPUT        = lv_lang
              .
"get the language based on rule 4.2.4 step 1
      READ TABLE lt_params WITH KEY ZDATA   = gc_company
                                    zinput1 = reguh-zbukr
                                    zinput2 = lv_lang
                                    INTO lst_params BINARY SEARCH.
      IF sy-subrc EQ 0.
        IF  lst_params-zoutput1 EQ gc_encn.
          hlp_sprache = gc_lang_zh.
        ELSE.
          "Convert from  Language ISO to spras
          CALL FUNCTION 'CONVERSION_EXIT_ISOLA_INPUT'
            EXPORTING
              INPUT                  = lst_params-zoutput1
            IMPORTING
              OUTPUT                 = hlp_sprache
            EXCEPTIONS
              UNKNOWN_LANGUAGE       = 1
             OTHERS                  = 2
                    .
        ENDIF.
"if there are no language present get step 2 of rule 4.2.4.
      ELSE.
        "Convert SPRAS to  Language ISO
        CALL FUNCTION 'CONVERSION_EXIT_ISOLA_OUTPUT'
           EXPORTING
              INPUT         = reguh-zspra
           IMPORTING
              OUTPUT        = lv_lang
                .
        CLEAR lst_params.
        READ TABLE lt_params WITH KEY zdata   = gc_supplier
                                      zinput1 = lv_lang
                                      INTO lst_params BINARY SEARCH.
   "if there is a result insert language retrieved as form language else set it to English (E)
         IF sy-subrc EQ 0.
           IF  lst_params-zoutput1 EQ gc_encn.
             hlp_sprache = gc_lang_zh.
           ELSE.
           "Convert from  Language ISO to spras
             CALL FUNCTION 'CONVERSION_EXIT_ISOLA_INPUT'
                EXPORTING
                  INPUT                  = lst_params-zoutput1
                IMPORTING
                  OUTPUT                 = hlp_sprache
                EXCEPTIONS
                  UNKNOWN_LANGUAGE       = 1
                  OTHERS                 = 2
                     .
             ENDIF.
         ELSE.
           hlp_sprache = gc_lang_en.
         ENDIF.
    ENDIF.
   ENDIF.
  CLEAR: lv_lang,lst_params.
"get format to set the amount field depending on language of company
  READ TABLE lt_params WITH KEY zdata     = gc_decimal
                                zinput1   = reguh-zbukr
                                INTO lst_params BINARY SEARCH.
  IF sy-subrc EQ 0.
    gs_fpayhx-zref10 = gc_x.
  ENDIF.
ENDIF.

CLEAR  lst_params.
REFRESH lt_params.
*end of addition RICEF03 - JBO20120712 -D1EK901939

ENDENHANCEMENT.
