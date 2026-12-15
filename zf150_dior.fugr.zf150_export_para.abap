FUNCTION ZF150_EXPORT_PARA.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_LAUFD) LIKE  F150V-LAUFD
*"     VALUE(I_LAUFI) LIKE  F150V-LAUFI
*"     VALUE(I_AUSDT) LIKE  F150V-AUSDT
*"     VALUE(I_GRDAT) LIKE  F150V-GRDAT
*"  TABLES
*"      T_RNG_BUKRS
*"      T_RNG_CUST
*"      T_RNG_VEND
*"      T_RNG_CUST_LOG OPTIONAL
*"      T_RNG_VEND_LOG OPTIONAL
*"      T_FLDTAB STRUCTURE  IFLDTAB OPTIONAL
*"--------------------------------------------------------------------
* declaration
  DATA: I_F150ID  LIKE F150ID.

* initialization of parameters
  I_F150ID-PROGR = 'F150'.
  I_F150ID-LAUFD = I_LAUFD.
  I_F150ID-LAUFI = I_LAUFI.
  I_F150ID-OBJKT = 'PARM'.
  F150VERSIONPAR = F150VERSIONNEW3.                             "2219910
  F150V-AUSDT = I_AUSDT.
  F150V-GRDAT = I_GRDAT.

  FLDTAB[] = T_FLDTAB[].

* delete unused entrys from fldtab
  DELETE FLDTAB WHERE FLDNA = SPACE.

* export the parameters
  EXPORT F150V-AUSDT F150V-GRDAT
         FLDTAB T_RNG_BUKRS T_RNG_CUST T_RNG_VEND
         T_RNG_CUST_LOG T_RNG_VEND_LOG F150VERSIONPAR
         TO DATABASE RFDT(FB) ID I_F150ID.

* insert mahnv
  CLEAR MAHNV.
  MAHNV-LAUFD = I_LAUFD.
  MAHNV-LAUFI = I_LAUFI.
  INSERT MAHNV.

* check if parameter wa inserted the first time
  IF SY-SUBRC = 0.
    CALL FUNCTION 'F150_JOBS_LOG_ACTION'
         EXPORTING
             I_PROGT  = '1'
             I_LAUFD  = MAHNV-LAUFD
             I_LAUFI  = MAHNV-LAUFI
             I_ACTION = '01'.
  ELSE.
    CALL FUNCTION 'F150_JOBS_LOG_ACTION'
         EXPORTING
             I_PROGT  = '1'
             I_LAUFD  = MAHNV-LAUFD
             I_LAUFI  = MAHNV-LAUFI
             I_ACTION = '02'.
  ENDIF.




ENDFUNCTION.
