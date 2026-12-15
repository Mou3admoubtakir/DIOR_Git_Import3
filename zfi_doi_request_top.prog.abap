*&---------------------------------------------------------------------*
*& Include          ZFI_DOI_REQUEST_TOP
*-----------------------------------------------------------------------*
* Program Description: Include program for Data daclarations
* Developer: Felix Verba III
* Creation Date: 2024-06-25
* RICEFW/Ref: R002
* Charm: 3000000454
* TR: DS1K904234
*----------------------------------------------------------------------*
* Revision History-----------------------------------------------------*
* Charm:
* TR:
* Developer:
* Date: YYYY-MM-DD
* Description:
*&---------------------------------------------------------------------*

TYPE-POOLS: vrm.


*TABLES: XXXX. "Description
* Tables - Custom Tables-----------------------------------------------*
TABLES:
  t001,
  lfb1,
  bkpf.


*TABLES: /N/XXXXXXXXXX. "Description
* Views----------------------------------------------------------------*
*TABLES: XXXXXXXXXX. "Description

* Structures-----------------------------------------------------------*
*TABLES: XXXXXXXXXX. "Description
* Constants------------------------------------------------------------*
CONSTANTS:
  c_filler_a  TYPE char01     VALUE 'A',
  c_rectyp_a  TYPE char01     VALUE 'A',
  c_rectyp_b  TYPE char01     VALUE 'B',
  c_rectyp_z  TYPE char01     VALUE 'Z',
  c_error     TYPE char01     VALUE 'E',
  c_unix      TYPE char03     VALUE 'UNX',
  c_local     TYPE char03     VALUE 'LOC',
  c_01        TYPE char02     VALUE '01',
  c_10        TYPE char02     VALUE '10',
  c_supptyp   TYPE vrm_id     VALUE 'P_SUPTYP',
  c_pgendr    TYPE vrm_id     VALUE 'P_GENDR',
  c_tgendr    TYPE vrm_id     VALUE 'P_TGENDR',
  c_mgendr    TYPE char01     VALUE 'M',
  c_fgendr    TYPE char01     VALUE 'F',
  c_separator TYPE char01     VALUE ';',
  c_filetyp   TYPE char10     VALUE 'ASC',
  c_pmod      TYPE char08     VALUE '0000001',
  c_mftxcode  TYPE char11     VALUE '09417760155',
  c_gender_m  TYPE char01     VALUE 'M',
  c_gender_f  TYPE char01     VALUE 'F',
  c_eur       TYPE char03     VALUE 'EUR',
  c_folder    TYPE string     VALUE 'C:\',
  c_person    TYPE bu_type    VALUE '1',
  c_scoped    TYPE char05     VALUE 'IVI15',
  c_taxtype_1 TYPE bptaxtype  VALUE 'IT0',
  c_ext       TYPE char04     VALUE '.txt',
  c_bslash    TYPE char01    VALUE '/',
  c_slash     TYPE char01      VALUE '\',
  c_taxtype_2 TYPE bptaxtype  VALUE 'IT1'.   "Filler Character


* Types----------------------------------------------------------------*
TYPES:
  t_numc11 TYPE n LENGTH 11,
  t_numc17 TYPE n LENGTH 17.

TYPES:
*" Structure for Record B
  BEGIN OF ty_brecord,
    rectyp       TYPE c,
    txcode(16)   TYPE c,
    pmod         TYPE num8,
    fillusr(3)   TYPE c,
    bfill1(25)   TYPE c,
    fillusr2(20) TYPE c,
    mftxcode(16) TYPE c,
    sdecl        TYPE c,
    telpro1      TYPE t_numc17,
    telpro2      TYPE num6,
    tlname(24)   TYPE c,
    tfname(20)   TYPE c,
    tdenom(60)   TYPE c,
    tvat         TYPE t_numc11,
    nmunc(40)    TYPE c,
    nprov(2)     TYPE c,
    ndob         TYPE datum,
    nsex         TYPE c,
    fcode(16)    TYPE c,
    tcode        TYPE t_numc11,
    ccode        TYPE num2,
    slname(24)   TYPE c,
    sfname(20)   TYPE c,
    ssex         TYPE c,
    sdob         TYPE datum,
    smunc(40)    TYPE c,
    sprov(2)     TYPE c,
    tel(12)      TYPE c,
    email(100)   TYPE c,
    bbox         TYPE c,
    ibox         TYPE c,
    year         TYPE gjahr,
    tamt(16)     TYPE c,
    aamt(16)     TYPE c,
    bfill2(8)    TYPE c,
    bfill3(8)    TYPE c,
    pdesc(100)   TYPE c,
    bfill4(16)   TYPE c,
    bfill5(4)    TYPE c,
    custom       TYPE c,
    adfcode(16)  TYPE c,
    advat        TYPE t_numc11,
    adlname(24)  TYPE c,
    adfname(20)  TYPE c,
    adfdenom(60) TYPE c,
    adsex        TYPE c,
    signd        TYPE c,
    ptype        TYPE num1,
    avtbox       TYPE c,
    exp          TYPE c,
    ics          TYPE c,
    dsm          TYPE c,
    aso          TYPE c,
    ext          TYPE c,
    bfill6(30)   TYPE c,
    bfill7(30)   TYPE c,
    itcode(16)   TYPE c,
    doc          TYPE datum,
    isign        TYPE c,
    bfill8(3)    TYPE c,
    bfill9(925)  TYPE c,
    bfillser(20) TYPE c,
    bfill10(7)   TYPE c,
    bfill11(3)   TYPE c,
    bfill12(5)   TYPE c,
    bfill13      TYPE c,
    bfill14      TYPE c,
    bfill15      TYPE c,
    bfill16      TYPE c,
    bfill17      TYPE c,
    bfill18      TYPE c,
    bfill19(13)  TYPE c,
    fillcont1    TYPE c,
    fillcont2(2) TYPE c,
  END OF ty_brecord,

*" Structure for Record A
  BEGIN OF ty_arecord,
    rectyp       TYPE c,
    afill1(14)   TYPE c,
    scope(5)     TYPE c,
    stype(2)     TYPE c,
    taxnum(16)   TYPE c,
    afill2(483)  TYPE c,
    fillcon1     TYPE num4,
    fillcon2     TYPE num4,
    fillusr(100) TYPE c,
    afill3(1068) TYPE c,
    fillser(200) TYPE c,
    fillcont1    TYPE c,
    fillcont2    TYPE char02,
  END OF ty_arecord,

*" Structure for Record Z
  BEGIN OF ty_zrecord,
    rectyp       TYPE c,
    zfill1(14)   TYPE c,
    totrecb      TYPE num9,
    zfill2(9)    TYPE c,
    zfill3(1864) TYPE c,
    fillcont1    TYPE c,
    fillcont2    TYPE char02,
  END OF ty_zrecord,

  BEGIN OF ty_taxcode,
    partner TYPE bu_partner,
    taxnum  TYPE bptaxnum,
  END OF ty_taxcode,

  BEGIN OF ty_amount,
    partner_number TYPE bu_partner,
    zsuppcust_num  TYPE zfi_suppcust,
    zsequence      TYPE zfi_sequence,
    zintent_num    TYPE zfi_intentnum,
    zamount        TYPE zfi_amount,
    zvalid_from    TYPE zfi_validfr,
    zvalid_to      TYPE zfi_intdate,
  END OF ty_amount,

  BEGIN OF ty_bp_name,
    partner    TYPE bu_partner,
    type       TYPE bu_type,
    name_last  TYPE bu_namep_l,
    name_first TYPE bu_namep_f,
    xsexf      TYPE bu_xsexf,
    xsexm      TYPE bu_xsexm,
  END OF ty_bp_name,

  BEGIN OF ty_bp,
    supplier        TYPE lifnr,
    businesspartner TYPE bu_partner,
  END OF ty_bp,

  BEGIN OF ty_text,
    data(4096) TYPE c,
  END OF ty_text.

*"Range
TYPES:
  rng_lifnr  TYPE RANGE OF lifnr.


* Internal Tables------------------------------------------------------*
* Define Standard Tables
DATA:
  t_taxcode TYPE STANDARD TABLE OF ty_taxcode.

DATA:
  r_lifnr TYPE rng_lifnr.

* Variables------------------------------------------------------------*
DATA:
  gw_arecord TYPE ty_arecord.

DATA:
  gv_path TYPE string.

DATA: name  TYPE vrm_id,
      list  TYPE vrm_values,
      value LIKE LINE OF list.
