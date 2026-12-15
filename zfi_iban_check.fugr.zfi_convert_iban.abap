FUNCTION zfi_convert_iban.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     VALUE(I_IBAN) TYPE  IBAN
*"  EXPORTING
*"     VALUE(E_BANK_ACCOUNT) TYPE  BANKN35
*"     VALUE(E_BANK_CONTROL_KEY) LIKE  KNBK_BF-BKONT
*"     VALUE(E_BANK_COUNTRY) LIKE  KNBK_BF-BANKS
*"     VALUE(E_BANK_NUMBER) LIKE  BNKA-BNKLZ
*"     VALUE(E_SWIFT) LIKE  BNKA-SWIFT
*"     VALUE(ET_MESSAGES) TYPE  BAPIRETTAB
*"  EXCEPTIONS
*"      NO_CONVERSION
*"      NOT_FOUND
*"----------------------------------------------------------------------
  DATA: ls_message TYPE bapiret2,
        ls_bnka    TYPE bnka.

  DEFINE set_message.
    CLEAR ls_message.
    ls_message-type       = &1.
    ls_message-id         = &2.
    ls_message-number     = &3.
    ls_message-message_v1 = &4.
    ls_message-message_v2 = &5.
    ls_message-message_v3 = &6.
    ls_message-message_v4 = &7.
    MESSAGE ID &2 TYPE &1 NUMBER &3 WITH &4 &5 &6 &7    ##MG_MISSING
      INTO ls_message-message.
    ls_message-parameter  = &8.
    ls_message-system     = sy-sysid.
    APPEND ls_message TO et_messages.
    IF ls_message-type = 'E'.
      RETURN.
    ENDIF.
  END-OF-DEFINITION.




  CALL FUNCTION 'CONVERT_IBAN_2_BANK_ACCOUNT'
    EXPORTING
      i_iban             = i_iban
    IMPORTING
      e_bank_account     = e_bank_account
      e_bank_control_key = e_bank_control_key
      e_bank_country     = e_bank_country
      e_bank_number      = e_bank_number
    EXCEPTIONS
      no_conversion      = 1
      OTHERS             = 2.
  IF sy-subrc <> 0.
    set_message sy-msgty sy-msgid sy-msgno
                sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 'I_IBAN'.
  ENDIF.

  CALL FUNCTION 'READ_BANK_ADDRESS'
    EXPORTING
      bank_country = e_bank_country              " Bank Country
      bank_number  = e_bank_number            " Bank Number
    IMPORTING
      bnka_wa      = ls_bnka           " G/L Account Number
    EXCEPTIONS
      not_found    = 1                " Bank Address Not Found
      OTHERS       = 2.
  IF sy-subrc <> 0.
*   MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*     WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.

  CHECK NOT ls_bnka-swift IS INITIAL.
  e_swift = ls_bnka-swift.

ENDFUNCTION.
