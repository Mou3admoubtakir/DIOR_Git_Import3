FUNCTION ZSORT_MHND.
*"--------------------------------------------------------------------
*"*"Interface locale :
*"  IMPORTING
*"     VALUE(I_T021M) LIKE  T021M STRUCTURE  T021M
*"  TABLES
*"      T_MHND STRUCTURE  MHND
*"--------------------------------------------------------------------
* declaration
  DATA: TH_MHND LIKE TTH_MHND OCCURS 20 WITH HEADER LINE.

* assign the new sort fields
  IF H_T021M <> I_T021M.
    H_T021M = I_T021M.
    PERFORM ASSIGN_SORT_FIELDS_MHND USING I_T021M.
  ENDIF.

* fill the internal structure
  TH_MHND[] = T_MHND[].

* fill the sort fields
  LOOP AT TH_MHND.
    MOVE-CORRESPONDING TH_MHND TO MHND.
    if <p1> is assigned.
      TH_MHND-ISORT1 = <P1>.
    endif.
    if <p2> is assigned.
      TH_MHND-ISORT2 = <P2>.
    endif.
    if <p3> is assigned.
      TH_MHND-ISORT3 = <P3>.
    endif.
    if <p4> is assigned.
      TH_MHND-ISORT4 = <P4>.
    endif.
    if <p5> is assigned.
      TH_MHND-ISORT5 = <P5>.
    endif.
    MODIFY TH_MHND.
  ENDLOOP.

* sort the help table
  IF I_T021M-SABST = SPACE.
    SORT TH_MHND STABLE BY ISORT1 ISORT2 ISORT3 ISORT4 ISORT5.
  ELSE.
    SORT TH_MHND STABLE DESCENDING BY ISORT1 ISORT2 ISORT3 ISORT4
         ISORT5.
  ENDIF.

* reassign the sorted structure
  T_MHND[]  = TH_MHND[].


ENDFUNCTION.
