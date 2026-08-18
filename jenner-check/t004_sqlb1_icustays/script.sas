*********************************************************************
*  Assignment:    SQLB
*
*  Description:   Second set of SQL problems using MIMIC datasets
*
*  Name:          Sara O'Brien
*
*  Date:          1/24/23
*-------------------------------------------------------------------
*  Job name:      SQLB1_saraob.sas
*
*  Purpose:       Produce a report with number of ICU stays per ppt
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         MIMIC data set icustays (mocked here as a small,
*                 fully synthetic sample with the same SUBJECT_ID/
*                 ICUSTAY_ID/LOS shape as the original -- no real
*                 patient-level data is used anywhere in this bundle)
*
*  Output:        Listing
*
*  Jenner-check note: the original pulls mimic.icustays from a course
*  LIBNAME and writes ODS PDF to a course-specific path. This bundle
*  substitutes a small, synthetic icustays table with the same
*  columns and swaps ODS PDF for the default listing. Both PROC SQL
*  queries (including the GROUP BY / HAVING logic) are unmodified.
********************************************************************;

* Synthetic mock of mimic.icustays -- fabricated rows, not real MIMIC
  patient records;
data icustays;
	input subject_id icustay_id los;
	datalines;
10001 20001 3.2
10001 20002 1.5
10002 20003 8.7
10003 20004 2.1
10003 20005 4.4
10003 20006 6.0
10004 20007 0.9
10005 20008 12.3
10005 20009 5.6
10006 20010 2.8
10007 20011 15.4
10007 20012 3.3
10008 20013 1.1
10009 20014 22.7
10010 20015 4.9
;
run;

* Run proc sql;
proc sql;
	title '1a. Number of ICU stays and total number of days spent in ICU per subject';
	select subject_id, count(distinct icustay_id) as NumICUStays label='Number of ICU stays',
		sum(LOS) as TotalICUDays label='Total number of days in ICU'
	from icustays
	group by subject_id
	order by NumICUStays desc;

	title1 '1b. Number of ICU stays and total number of days spent in ICU per subject';
	title2 'for subjects with >2 stays or >20 total days';
	select subject_id, count(distinct icustay_id) as NumICUStays label='Number of ICU stays',
		sum(LOS) as TotalICUDays label='Total number of days in ICU'
	from icustays
	group by subject_id
	having NumICUStays>2 or TotalICUDays>20
	order by NumICUStays desc;

quit;
