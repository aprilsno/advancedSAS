*********************************************************************
*  Assignment:    REGX
*
*  Description:   An introduction to regular expressions
*
*  Name:          Sara O'Brien
*
*  Date:          3/9/23
*-------------------------------------------------------------------
*  Job name:      REGX_saraob.sas
*
*  Purpose:       Develop regular expressions to find patterns in the
*                 OMRA1 (medication name) variable of the METS omra_669
*                 data set
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         METS data set omra (mocked here as a small sample
*                 of medication-name strings with the same shape as
*                 the original omra_669.OMRA1 column)
*
*  Output:        Listing
*
*  Jenner-check note: the original pulls mets.omra_669 from a course
*  LIBNAME and writes ODS PDF to a course-specific path. This bundle
*  mocks omra_669 with a small inline sample of medication-name
*  strings (chosen to exercise the same regex patterns as the
*  original: ASPIRIN, TRAZODONE-style typos, dosage-in-MG strings,
*  and multi-word entries) and swaps ODS PDF for the default listing.
*  The %regexmacro definition and all PRXPARSE/PRXMATCH logic are
*  unmodified.
********************************************************************;

* Mock mets.omra_669 (BIOS669 METS study data): OMRA1 = medication
  name as free text, matching the value shapes referenced by the
  original assignment's regexes;
data omra_669;
	length omra1 $40;
	input omra1 $40.;
	datalines;
ASPIRIN
ASPRIN
ASPIRIN 325MG DAILY
TRAZODONE
TRAZIDONE 50MG
ROTOREM
LISINOPRIL
METFORMIN 500MG BID
QUININE SULFATE
LOL LOL LOL EXTRA
ATENOLOL
OMEPRAZOLE 20MG
FUROSEMIDE 40MG
PROPRANOLOL
ALBUTEROL INHALER
;
run;

%macro regexmacro(q=, question=, val=);

	%let regex = &val;

	data checkRegEx;
	    set omra_669;
	    retain testRegEx;
	    if _N_=1 then do;
	        testRegEx = prxparse("/&regex/");
	        if missing(testRegEx)then do;
	            putlog 'ERROR: regex is malformed';
	            stop;
	        end;
	    end;

	    if prxmatch(testRegEx, strip(omra1));
	run;

	title1 "Question &q";
	title2 "Medication matches &regex";
	proc print data=checkRegEx;
	    var omra1;
	run;
	title;

%mend;

*1; %regexmacro(q=1, val=ASPIRIN);
*2; %regexmacro(q=2, val=ASPI?RIN);
*4; %regexmacro(q=4, val=RO..REM);
*6; %regexmacro(q=6, val=TRAZ.DONE);
*7; %regexmacro(q=7, val=PRIL$);
*9; %regexmacro(q=9, val=\d.*MG);
*15. Find all medication values that include dosage information in MG whose dosage is >=100;
%regexmacro(q=15. Find all medication values that include dosage information in MG and whose dosage is >=100,
val=%NRSTR(\d{3,}.*MG));
