*--------------------------------------------------------------------------------------------*
* FM Name               : ZFI_IDOC_INPUT_INVOIC
* Object Type           : Include Program
* Title                 : E-invoicing export - Account Payable (AP)
* Source / Middleware   : Edicom / Talend
* Project Description   : Interface AF-2551 E-invoicing export - Account Payable (AP)
* TSD Name              : TSD_SAP_FI_AF-2551_V1.0_E-invoicing Italy – Direct Procurement
* Jira                  : DL-2399
* Charm                 : 3000003457
* Interface ID          : AF-2551
* RICEFW ID             : AF-2551
* TR                    : DS2K923862 - Workbench
* Developer             : ARBA_EXT
* Date                  : 07-12-2026
* Description           : To Validate data coming from Talend
*--------------------------------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Include          ZFI_IDOC_INPUT_INVOIC
*&---------------------------------------------------------------------*

* Constants Declarations
CONSTANTS: lc_51        TYPE edi_status       VALUE '51',
           lc_msgid     TYPE syst_msgid       VALUE 'ZFI',
           lc_e         TYPE char1            VALUE 'E',
           lc_e1edk01   TYPE edilsegtyp       VALUE 'E1EDK01',
           lc_e1edka1   TYPE edilsegtyp       VALUE 'E1EDKA1',
           lc_e1edk02   TYPE edilsegtyp       VALUE 'E1EDK02',
           lc_e1edk04   TYPE edilsegtyp       VALUE 'E1EDK04',
           lc_e1edp01   TYPE edilsegtyp       VALUE 'E1EDP01',
           lc_e1edp02   TYPE edilsegtyp       VALUE 'E1EDP02',
           lc_e1edp04   TYPE edilsegtyp       VALUE 'E1EDP04',
           lc_group     TYPE zparam_group     VALUE 'FI',
           lc_subgroup  TYPE zparam_sub_group VALUE 'U117',
           lc_doctype   TYPE zparam_name      VALUE 'EINV_DOC_TYPE',
           lc_ricefw_id TYPE zricefw_id       VALUE 'AF-2551',
           lc_dwnpmt    TYPE bsart            VALUE 'DPAY',
           lc_qualf_re  TYPE char3            VALUE 'RE',
           lc_qualf_rs  TYPE char3            VALUE 'RS',
           lc_qualf_po  TYPE char3            VALUE '001',
           lc_msgno_66  TYPE msgno            VALUE '066',
           lc_msgno_67  TYPE msgno            VALUE '067',
           lc_msgno_68  TYPE msgno            VALUE '068',
           lc_msgno_69  TYPE msgno            VALUE '069',
           lc_msgno_70  TYPE msgno            VALUE '070',
           lc_zero_val  TYPE char4            VALUE '0.00',
           lc_dot       TYPE char1            VALUE '.',
           lc_initial   TYPE string           VALUE ``,
           lc_all_occ   TYPE i                VALUE 0.

* Types & Data Declarations
TYPES: BEGIN OF lty_po,
         ebeln TYPE ebeln,
       END OF lty_po,

       BEGIN OF lty_poitem,
         ebeln TYPE ebeln,
         ebelp TYPE ebelp,
         meins TYPE meins,
       END OF lty_poitem.

DATA: ls_e1edk01 TYPE e1edk01,                "#EC CI_USAGE_OK[2270199]
      ls_e1edka1 TYPE e1edka1,                "#EC CI_USAGE_OK[2270199]
      ls_e1edk02 TYPE e1edk02,                "#EC CI_USAGE_OK[2270199]
      ls_e1edk04 TYPE e1edk04,                "#EC CI_USAGE_OK[2270199]
      ls_e1edp01 TYPE e1edp01,                "#EC CI_USAGE_OK[2270199]
      ls_e1edp02 TYPE e1edp02,                "#EC CI_USAGE_OK[2270199]
      ls_e1edp04 TYPE e1edp04,                "#EC CI_USAGE_OK[2270199]
      l_bukrs    TYPE bukrs,
      l_lifnr    TYPE lifnr,
      l_compvat  TYPE stceg,
      l_supvat   TYPE stceg,
      l_bsart    TYPE bsart,
      lt_po      TYPE SORTED TABLE OF lty_po WITH UNIQUE KEY ebeln,
      lt_poitem  TYPE HASHED TABLE OF lty_poitem WITH UNIQUE KEY ebeln ebelp.

* Get IDoc Control record
DATA(ls_edidc) = VALUE edidc( idoc_contrl[ 1 ] OPTIONAL ).

*---------------------------------------------------------------------*
* Single Pass for All Header Segments
*---------------------------------------------------------------------*
LOOP AT idoc_data ASSIGNING FIELD-SYMBOL(<lfs_idoc_data>).
  CASE <lfs_idoc_data>-segnam.

    WHEN lc_e1edka1.
      ls_e1edka1 = <lfs_idoc_data>-sdata.

      CASE ls_e1edka1-parvw.
        WHEN lc_qualf_re. " Company Code Validation
          l_compvat = condense( val = |{ ls_e1edka1-land1 }{ ls_e1edka1-partn }| del = ` ` ).
          SELECT SINGLE companycode
            FROM i_companycode
            WHERE companycode     = @lc_subgroup
              AND vatregistration = @l_compvat
            INTO @l_bukrs.
          IF sy-subrc <> 0.
            APPEND VALUE #( docnum = ls_edidc-docnum status = lc_51 msgty = lc_e
                            msgid  = lc_msgid        msgno  = lc_msgno_69 ) TO idoc_status.
            RETURN.
          ENDIF.
          ls_e1edka1-partn      = l_compvat.
          <lfs_idoc_data>-sdata = ls_e1edka1.

        WHEN lc_qualf_rs. " Supplier Validation
          l_supvat = condense( val = |{ ls_e1edka1-land1 }{ ls_e1edka1-partn }| del = ` ` ).
          SELECT SINGLE supplier              ##WARN_OK
            FROM i_supplier
            WHERE vatregistration   = @l_supvat
              AND deletionindicator = @abap_false
            INTO @l_lifnr.
          IF sy-subrc <> 0.
            APPEND VALUE #( docnum = ls_edidc-docnum status = lc_51 msgty = lc_e
                            msgid  = lc_msgid        msgno  = lc_msgno_68 ) TO idoc_status.
            RETURN.
          ENDIF.
          ls_e1edka1-partn      = l_lifnr.
          <lfs_idoc_data>-sdata = ls_e1edka1.
      ENDCASE.

    WHEN lc_e1edk02.
      ls_e1edk02 = <lfs_idoc_data>-sdata.
      IF ls_e1edk02-qualf = lc_qualf_po.
        " Collect unique PO numbers; bulk-validate outside the loop
        INSERT VALUE #( ebeln = |{ condense( val = ls_e1edk02-belnr del = ` ` ) ALPHA = IN }| ) INTO TABLE lt_po.
      ENDIF.

    WHEN lc_e1edk01. " Document Type Validation
      ls_e1edk01 = <lfs_idoc_data>-sdata.
      SELECT SINGLE value_to                   ##WARN_OK
        FROM zmanage_param                              "#EC CI_NOORDER
        WHERE param_group     = @lc_group
          AND param_sub_group = @lc_subgroup
          AND param_name      = @lc_doctype
          AND value_from      = @ls_e1edk01-bsart
          AND activ           = @abap_true
          AND ricefw_id       = @lc_ricefw_id
        INTO @l_bsart.
      IF sy-subrc <> 0.
        APPEND VALUE #( docnum = ls_edidc-docnum status = lc_51 msgty = lc_e
                        msgid  = lc_msgid        msgno  = lc_msgno_66 ) TO idoc_status.
        RETURN.
      " Only case of Down Payment give error.
      ELSEIF l_bsart = lc_dwnpmt.
        APPEND VALUE #( docnum = ls_edidc-docnum status = lc_51 msgty = lc_e
                        msgid  = lc_msgid        msgno  = lc_msgno_67 ) TO idoc_status.
        RETURN.
      ENDIF.
      ls_e1edk01-bsart      = l_bsart.
      <lfs_idoc_data>-sdata = ls_e1edk01.

    WHEN lc_e1edk04.
      ls_e1edk04 = <lfs_idoc_data>-sdata.
      " Remove dot from Tax code with dot
      IF ls_e1edk04-mwskz IS NOT INITIAL AND ls_e1edk04-mwskz <> lc_zero_val AND ls_e1edk04-mwskz CS lc_dot.
        ls_e1edk04-mwskz      = replace( val = ls_e1edk04-mwskz sub = lc_dot with = lc_initial occ = lc_all_occ ).
        <lfs_idoc_data>-sdata = ls_e1edk04.
      ENDIF.

  ENDCASE.
ENDLOOP.

*---------------------------------------------------------------------*
* Bulk PO Header Validation & Item Fetch
*---------------------------------------------------------------------*
IF lt_po IS NOT INITIAL.
  " Validate all collected POs
  SELECT po~ebeln
    FROM @lt_po AS po
    LEFT OUTER JOIN i_purchaseorderapi01 AS ekko
      ON  ekko~purchaseorder = po~ebeln
      AND ekko~companycode   = @l_bukrs
      AND ekko~supplier      = @l_lifnr
    WHERE ekko~purchaseorder IS NULL
    INTO TABLE @DATA(lt_invalid_po).
  IF sy-subrc = 0 AND lt_invalid_po IS NOT INITIAL.
    "Log error for invalid PO Numbers
    idoc_status[] = VALUE #( BASE idoc_status[]
                             FOR ls_invalid_po IN lt_invalid_po
                             ( docnum = ls_edidc-docnum
                               status = lc_51
                               msgty  = lc_e
                               msgid  = lc_msgid
                               msgno  = lc_msgno_70
                               msgv1  = ls_invalid_po-ebeln )
    ).
    RETURN.
  ENDIF.

  " Fetch PO Item Units
  SELECT item~purchaseorder             AS ebeln,
         item~purchaseorderitem         AS ebelp,
         item~purchaseorderquantityunit AS meins
    FROM i_purchaseorderitemapi01 AS item
    INNER JOIN @lt_po AS po
      ON item~purchaseorder = po~ebeln
    INTO TABLE @lt_poitem.
  IF sy-subrc <> 0.
    CLEAR: lt_poitem.
  ENDIF.
ENDIF.

*---------------------------------------------------------------------*
* Single Pass for Item Segments (E1EDP01 & E1EDP04)
*---------------------------------------------------------------------*
LOOP AT idoc_data ASSIGNING <lfs_idoc_data>.
  CASE <lfs_idoc_data>-segnam.

    WHEN lc_e1edp01.
      ls_e1edp01 = <lfs_idoc_data>-sdata.
      ls_e1edp02 = VALUE #( idoc_data[ segnam = lc_e1edp02 psgnum = <lfs_idoc_data>-segnum ]-sdata OPTIONAL ). "#EC CI_STDSEQ

      IF ls_e1edp02 IS NOT INITIAL.
        DATA(l_ebeln) = CONV ebeln( |{ condense( val = ls_e1edp02-belnr del = ` ` ) ALPHA = IN }| ).
        DATA(l_ebelp) = CONV ebelp( |{ condense( val = ls_e1edp02-zeile del = ` ` ) ALPHA = IN }| ).
        "Update PO line Item Unit in Idoc Segment
        ASSIGN lt_poitem[ ebeln = l_ebeln ebelp = l_ebelp ] TO FIELD-SYMBOL(<lfs_poitem>).
        IF sy-subrc = 0 AND <lfs_poitem> IS ASSIGNED.
          ls_e1edp01-menee      = <lfs_poitem>-meins.
          <lfs_idoc_data>-sdata = ls_e1edp01.
        ENDIF.
      ENDIF.

    WHEN lc_e1edp04.
      ls_e1edp04 = <lfs_idoc_data>-sdata.
      " Remove dot from Tax code with dot
      IF ls_e1edp04-mwskz IS NOT INITIAL AND ls_e1edp04-mwskz <> lc_zero_val AND ls_e1edp04-mwskz CS lc_dot.
        ls_e1edp04-mwskz      = replace( val = ls_e1edp04-mwskz sub = lc_dot with = lc_initial occ = lc_all_occ ).
        <lfs_idoc_data>-sdata = ls_e1edp04.
      ENDIF.

  ENDCASE.
ENDLOOP.
