*********************************************************************
*  Assignment:    SQLA
*
*  Description:   First set of SQL problems using MIMIC datasets
*
*  Name:          Sara O'Brien
*
*  Date:          1/19/23
*-------------------------------------------------------------------
*  Job name:      SQLA1_saraob.sas
*
*  Purpose:       Run basic queries on patients data set using proc sql
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         MIMIC data set patients (mocked here as a small,
*                 fully synthetic sample with the same SUBJECT_ID/
*                 GENDER/DOB/DOD shape as the original -- no real
*                 patient-level data is used anywhere in this bundle)
*
*  Output:        Listing
*
*  Jenner-check note: the original pulls mimic.patients from a course
*  LIBNAME (~/my_shared_file_links/klh52250/MIMIC) and writes ODS PDF
*  to a course-specific path. This bundle substitutes a small,
*  synthetic patients table with the same columns and swaps ODS PDF
*  for the default listing. All eight PROC SQL queries are unmodified.
********************************************************************;

* Synthetic mock of mimic.patients -- fabricated rows, not real MIMIC
  patient records;
data patients;
	length gender $1;
	format dob dod date9.;
	input subject_id gender $ dob :date9. dod :date9.;
	datalines;
10001 F 14MAR1921 02JUN2001
10002 M 22JUL1935 .
10003 F 09JAN1948 17NOV2019
10004 M 30OCT1929 05AUG1998
10005 F 11FEB1952 .
10006 M 03MAY1940 21DEC2015
10007 F 19SEP1933 08MAR2010
10008 M 27JUN1960 .
10009 F 05APR1925 12OCT1999
10010 M 16DEC1945 30JUL2018
;
run;

* Create formats;
proc format;
	value $gender
		'M' = 'Male'
		'F' = 'Female';
run;

* Run proc sql step;
proc sql number;

	* a;
	title '1a. All rows and columns in patients data set';
	select *
		from patients;

	* b;
	title '1b. Subject ID, gender, DOB, and DOD for all patients';
	select subject_id, gender, dob, dod
		from patients;

	* c;
	title '1c. Subject ID, gender (w/ format), DOB, and DOD for all patients';
	select subject_id, gender format=$gender., dob, dod
		from patients;

	* d;
	title '1d. Subject ID, gender (w/ format), DOB, DOD, and age at death for all patients';
	select subject_id, gender format=$gender., dob, dod,
			int((DOD-DOB)/365.25) as AgeAtDeath label 'Age at death'
		from patients;

	* e;
	title '1e. Subject ID, gender (w/ format), DOB, DOD, and age at death for patients <120 years old at death';
	select subject_id, gender format=$gender., dob, dod,
			int((DOD-DOB)/365.25) as AgeAtDeath label 'Age at death'
		from patients
		where CALCULATED AgeAtDeath<120;

	* f;
	title '1f. Subject ID, gender (w/ format), and age at death for male patients <120 years old at death';
	select subject_id, gender format=$gender.,
			int((DOD-DOB)/365.25) as AgeAtDeath label 'Age at death'
		from patients
		where CALCULATED AgeAtDeath<120 and gender='M';

	* g;
	title '1g. Ordered list of subject ID, gender (w/ format), and age at death for male patients <120 years old at death by descending age';
	select subject_id, gender format=$gender.,
			int((DOD-DOB)/365.25) as AgeAtDeath label 'Age at death'
		from patients
		where CALCULATED AgeAtDeath<120 and gender='M'
		order by AgeAtDeath desc;

	* h;
	create table HIGH_AGE as
		select subject_id, gender format=$gender.,
			int((DOD-DOB)/365.25) as AgeAtDeath label 'Age at death'
		from patients
		where 80<= CALCULATED AgeAtDeath <120
		order by subject_id;

quit;

title '1h. Subject ID, gender (formatted), and age at death >=80 and <120 by subject ID';
proc print data=high_age label;
run;
