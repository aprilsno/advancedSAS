*********************************************************************
*  Assignment:    REFA
*
*  Description:   First collection of SAS refresher problems using
*                 METS study data
*
*  Name:          Sara O'Brien
*
*  Date:          1/11/23
*-------------------------------------------------------------------
*  Job name:      REFA1_saraob.sas
*
*  Purpose:       Produce a display for evaluating whether treatment
*                 groups are fairly balanced across the METS sites.
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         METS data set dr_669 (mocked here as a small sample
*                 with the same PSITE/TRT shape as the original, in
*                 place of the course's shared-drive LIBNAME)
*
*  Output:        Listing
*
*  Jenner-check note: the original script pulls mets.dr_669 from a
*  course LIBNAME (~/my_shared_file_links/klh52250/METS) and writes
*  to ODS PDF under a course-specific /home/u49497589 path. Neither
*  is reachable outside the class environment, so this bundle mocks
*  dr_669 with a small inline sample and swaps ODS PDF for the
*  default listing. The PROC REPORT step itself is unmodified.
********************************************************************;

* Mock mets.dr_669 (BIOS669 METS study data): PSITE (clinical site)
  and TRT (treatment arm, A=Metformin / B=Placebo);
data dr_669;
	length psite $8 trt $1;
	input psite $ trt $;
	datalines;
Site1 A
Site1 A
Site1 B
Site1 B
Site1 B
Site2 A
Site2 A
Site2 A
Site2 B
Site3 A
Site3 B
Site3 B
Site3 B
Site4 A
Site4 A
Site4 B
;
run;

* Format treatment variable to define values;
proc format;
   value $trt 'A' = 'Metformin'
              'B' = 'Placebo';
run;

* Run a simple proc report to show number in each trt group at each site;
title1 'Number of participants in each treatment group across clinical sites';
proc report data=dr_669;
	column psite trt ;
	format trt $trt.;
	define trt / 'Treatment Group' across;
	define psite / 'Clinical Site' group;
run;
