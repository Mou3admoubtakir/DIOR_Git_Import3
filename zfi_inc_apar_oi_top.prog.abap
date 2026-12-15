*&---------------------------------------------------------------------*
*&  Include           ZFICOCOR001_TOP
*&---------------------------------------------------------------------*
TYPE-POOLS: slis , truxs .
TABLES: sscrfields.

DATA: gt_tab   TYPE filetable,
      gv_subrc TYPE i.

DATA: gt_sfile        TYPE STANDARD TABLE OF zcorfi004t_src,
      gt_ofileh       TYPE STANDARD TABLE OF zcorfi004t_targt,
      gt_ofilei       TYPE STANDARD TABLE OF zcorfi004t_targt,
      gt_mappingh     TYPE STANDARD TABLE OF zcorfi004t_map,
      gt_mappingi     TYPE STANDARD TABLE OF zcorfi004t_map,
      gt_convert      TYPE STANDARD TABLE OF zcorfi004t_convt,
      gt_reterr       TYPE STANDARD TABLE OF bapiret2,
      gt_fieldcatalog TYPE slis_t_fieldcat_alv.

DATA: gst_lsmw    TYPE zallca015t_01,
      gst_reterr  TYPE bapiret2.

DATA:
        gt_srcetable  TYPE REF TO data,
        gst_srceline  TYPE REF TO data,
        gt_outtable   TYPE REF TO data,
        gst_outline   TYPE REF TO data,
        gt_fldcat     TYPE lvc_t_fcat,
        gt_outcat     TYPE lvc_t_fcat,
        gst_fldcat    TYPE lvc_s_fcat.

DATA: gv_error  TYPE c,
      gv_first  TYPE c,
      gv_select TYPE string.


FIELD-SYMBOLS: <gt_srcetable>  TYPE STANDARD TABLE,
               <fs_srcetable>  TYPE ANY,
               <gt_outtable>   TYPE STANDARD TABLE,
               <fs_outtable>   TYPE ANY,
               <fs_struct>     TYPE zcorfi004t_src,
               <fs_struct2>    TYPE zcorfi004t_targt,
               <fs_mappingh>   TYPE zcorfi004t_map,
               <fs_mappingi>   TYPE zcorfi004t_map,
               <fs_convt>      TYPE zcorfi004t_convt
               .


CONSTANTS : gc_devid(6)    TYPE c               VALUE 'COR004',
            gc_domain(2)   TYPE c               VALUE 'FI',
            gc_source(8)   TYPE c               VALUE 'S.SOURCE',
            gc_outi(10)    TYPE c               VALUE 'S.OUT.OPEN',
            gc_outh(10)    TYPE c               VALUE 'S.OUT.HEAD',
            gc_map(7)      TYPE c               VALUE 'MAPPING',
            gc_maph(11)    TYPE c               VALUE 'HEADER.MAPP',
            gc_mapi(10)    TYPE c               VALUE 'OPEN_ITEM.',
            gc_x           TYPE c               VALUE 'X',
            gc_direct(6)   TYPE c               VALUE 'DIRECT',
            gc_fm(2)       TYPE c               VALUE 'FM',
            gc_const(8)    TYPE c               VALUE 'CONSTANT',
            gc_lsmw(4)     TYPE c               VALUE 'LSMW',
            gc_locl(3)     TYPE c               VALUE 'OPT',
            gc_yes         TYPE c               VALUE '1',
            gc_no          TYPE c               VALUE '0',
            gc_undscr      TYPE c               VALUE '_',
            gc_dot(4)      TYPE c               VALUE '.csv',
            gc_col(3)      TYPE c               VALUE 'COL',
            gc_run(7)      TYPE c               VALUE 'RUNLSMW',
            gc_message(7)  TYPE c               VALUE 'MESSAGE',
            gc_target      TYPE dfies-fieldname VALUE 'TARGET',
            gc_map_tab(13) TYPE c               VALUE 'MAPPING TABLE',
*            gc_convrt(7)   TYPE c               VALUE 'MAPP', " Deletion - ASD2013101
            gc_convrt(7)   TYPE c               VALUE 'CONVERT', " Addition - ASD20131001
            gc_skip(5)     TYPE c               VALUE 'ZSKIP',
            gc_1           TYPE c               VALUE '1',
            gc_2           TYPE c               VALUE '2',
            gc_h           TYPE c               VALUE 'H',
            gc_0           TYPE c               VALUE '0',
            gc_quan(4)     TYPE c               VALUE 'QUAN',
            gc_curr(4)     TYPE c               VALUE 'CURR',
            gc_numc(4)     TYPE c               VALUE 'NUMC',
            gc_e           TYPE c               VALUE 'E'.
