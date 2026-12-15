FUNCTION z_fi_customer_address_change.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_BUSINESSPARTNER) TYPE  BAPIBUS1006_HEAD-BPARTNER
*"     VALUE(I_ADDRESSGUID) TYPE  BUT020-GUID
*"     VALUE(IS_ADDRESSDATA) TYPE  BAPIBUS1006_ADDRESS
*"     VALUE(IS_ADDRESSDATA_X) TYPE  BAPIBUS1006_ADDRESS_X
*"----------------------------------------------------------------------

*  SET UPDATE TASK LOCAL.

  WAIT UP TO 2 SECONDS.

  CALL FUNCTION 'BAPI_BUPA_ADDRESS_CHANGE'
    EXPORTING
      businesspartner = i_businesspartner
      addressguid     = i_addressguid
      addressdata     = is_addressdata
      addressdata_x   = is_addressdata_x.

  CALL FUNCTION 'BUPA_CENTRAL_CHANGE'
    EXPORTING
      iv_partner = i_businesspartner
      iv_x_save  = abap_true.

  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT'
    EXPORTING
      wait = abap_false.

ENDFUNCTION.
