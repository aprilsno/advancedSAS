*********************************************************************
*  Assignment:    MTDA
*
*  Description:   Metadata Assignment A
*
*  Name:          Sara O'Brien
*
*  Date:          4/11/23
*-------------------------------------------------------------------
*  Job name:      MTDA_saraob.sas
*
*  Purpose:       Familiarize with metadata in SAS
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         Cars2011 (mocked here with the same MAKE/RELIABILITY/
*                 SEATING shape as bios511.cars2011 -- cars2012 is left
*                 undefined on purpose, since Question 1 tests EXIST()
*                 against a dataset that isn't there)
*
*  Output:        Listing
*
*  Jenner-check note: the original pulls bios511.cars2011 from a
*  course LIBNAME (/home/u49497589/my_shared_file_links/klh52250/
*  BIOS511) and writes ODS PDF to a course-specific path -- this
*  bundle mocks cars2011 as a WORK table with the same columns and
*  swaps ODS PDF for the default listing. All four macros
*  (%dsexists, %carsnum, %carlabel, %carlabel2) and their metadata-
*  function calls (OPEN/ATTRN/VARTYPE/VARNUM/VARLABEL/CLOSE) are
*  unmodified.
********************************************************************;

* Mock bios511.cars2011: make, reliability, seating (subset of columns
  needed by this assignment's four macros);
data cars2011;
	length make $12;
	input make $ reliability seating;
	datalines;
BMW 3 5
Porsche 2 5
Audi 4 5
Volkswagen 4 5
Toyota 5 5
Honda 5 5
Ford 3 7
Chevrolet 2 8
;
run;

* Question 1;

%macro dsexists(ds=);
	%IF %SYSFUNC(EXIST(&ds))=1 %THEN %DO;
		DATA _null_;
		dsid=OPEN("&ds");
	 	numobs=ATTRN(dsid,'NOBS');
	 	rc=CLOSE(dsid);
	 	CALL SYMPUTX("numobs",numobs);
 		RUN;
 		%PUT Data set &ds exists and has &numobs observations.;
	%END;

	%ELSE %DO;
		DATA _null_;
		PUT "Data set &ds does not exist.";
		RUN;
	%END;
%mend;

%dsexists(ds=cars2011);
%dsexists(ds=cars2012);

* Question 2;

%macro carsnum(var=);

PROC SQL noprint;
		select COUNT(DISTINCT &var) into :count
		from cars2011;
quit;

data cars;
	set cars2011;
	type = vtype(&var);
	CALL SYMPUTX("type",type);
run;

	%if &type = C %then %do;
		data _null;
		PUT "&var is a character variable.";
		run;
	%end;

	%else %do;
		%if &count > 6 %then %do;
			proc means data = cars2011;
				var &var;
			run;
		%end;

		%else %if &count <= 6 %then %do;
			proc freq data = cars2011;
				tables &var / missing;
			run;
		%end;
	%end;

%mend;

ods noptitle;
%carsnum(var=make);
%carsnum(var=reliability);
%carsnum(var=seating);

* Question 3;

%macro carlabel(var=);

data _null_;
	dsid=open('cars2011');
	vartype=vartype(dsid,varnum(dsid,"&var"));
	if vartype = 'C' then vartype = 'Character';
	else if vartype = 'N' then vartype = 'Numeric';
	call symputx('vartype',vartype);
	varlabel=varlabel(dsid,varnum(dsid,"&var"));
	call symputx('varlabel',varlabel);
	rc = CLOSE(dsid);
run;

%PUT &vartype variable &var is labeled &varlabel;

%mend;

%carlabel(var=make);
%carlabel(var=reliability);

* Question 4;

%macro carlabel2(var=);

data _null_;
	dsid=open('cars2011');
	vartype=vartype(dsid,varnum(dsid,"&var"));
	if vartype = 'C' then vartype = 'Character';
	else if vartype = 'N' then vartype = 'Numeric';
	call symputx('vartype',vartype);
	varlabel=varlabel(dsid,varnum(dsid,"&var"));
	call symputx('varlabel',varlabel);

	file print;
	sentence = "&vartype variable &var is labeled &varlabel";
	PUT sentence;

	rc = CLOSE(dsid);

	%let var=;
	%let vartype=;
	%let varlabel=;
run;

%mend;

%carlabel2(var=make);
%carlabel2(var=reliability);
