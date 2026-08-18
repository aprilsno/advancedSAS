*********************************************************************
*  Assignment:    RPTA
*
*  Description:   PROC Report Assignment A
*
*  Name:          Sara O'Brien
*
*  Date:          3/23/23
*-------------------------------------------------------------------
*  Job name:      RPTA_saraob.sas
*
*  Purpose:       Basic PROC REPORT exercises using the CARS2011 data set
*
*  Language:      SAS, VERSION 9.4
*
*  Input:         CARS2011 (mocked here as a small sample with the
*                 same COUNTRY/TYPE/MAKE/MODEL/MPG/reliability shape
*                 as the original bios.cars2011)
*
*  Output:        Listing
*
*  Jenner-check note: the original pulls bios.cars2011 from a course
*  LIBNAME (/home/u49497589/my_shared_file_links/klh52250/BIOS511)
*  and writes ODS PDF to a course-specific path. This bundle mocks
*  cars2011 with a small inline sample covering Germany/Japan/USA
*  and the Hatchback/SUV/Sedan types referenced by the WHERE clauses,
*  and swaps ODS PDF for the default listing. All four PROC REPORT
*  steps, including the COMPUTE blocks, are unmodified.
********************************************************************;

* Mock bios.cars2011: country, type, make, model, baseMSRP, seating,
  reliability, satisfaction, citympg, hwympg, ownercost5years;
data cars2011;
	length country $10 type $10 make $12 model $20;
	input country $ type $ make $ model $ baseMSRP seating reliability satisfaction citympg hwympg ownercost5years;
	datalines;
Germany SUV BMW X5 48000 5 3 2 16 22 3
Germany SUV Porsche Cayenne 56000 5 2 2 15 20 4
Germany Sedan BMW 328i 33000 5 3 3 18 27 3
Germany Sedan Audi A4 32000 5 4 3 20 28 2
Germany Hatchback VW Golf 19000 5 4 4 24 32 2
Japan SUV Toyota RAV4 24000 5 5 4 22 28 1
Japan SUV Honda CRV 23000 5 5 5 22 29 1
Japan Sedan Toyota Camry 22000 5 5 5 25 35 1
Japan Sedan Honda Accord 22500 5 5 4 23 33 2
Japan Hatchback Toyota Corolla 18000 5 5 5 27 34 1
USA SUV Ford Explorer 29000 7 3 3 17 23 3
USA SUV Chevrolet Tahoe 41000 8 2 3 15 21 4
USA Sedan Ford Fusion 22000 5 4 3 22 31 2
USA Sedan Chevrolet Malibu 21000 5 3 3 22 33 3
USA Hatchback Ford Focus 17000 5 3 3 26 36 2
;
run;

* Table 1;

proc report data=cars2011 nowd;
	title 'Table 1. Comparison of Car Characteristics across Various Countries';
	columns country baseMSRP=baseMSRPn ('Mean' baseMSRP seating reliability satisfaction);
	define country / group 'Country/of Origin';
	define baseMSRPn / analysis n 'N'  STYLE=[CELLWIDTH=2cm] center;
	define baseMSRP / analysis mean 'Base Price' format=dollar10.2;
	define seating / analysis mean 'Number/of/Seats' format=3.1 center;
	define reliability / analysis mean 'Reliability/(lower is/better)' format=3.1 center;
	define satisfaction / analysis mean 'Satisfaction/(lower is/better)' format=3.1 center;
	where country in ('Germany', 'Japan', 'USA');
run;

* Table 2;

proc report data=cars2011 nowd;
	title1 'Table 2. Average MPG of Cars from Different Countries';
	title2 ' ';
	title3 '(average MPG = average of city MPG and highway MPG)';
	columns country citympg hwympg avgmpg;
	define country / group 'Country/of Origin';
	define citympg / analysis mean noprint;
	define hwympg / analysis mean noprint;
	define avgmpg / 'Average/MPG' format=4.1 center;
	compute avgmpg;
		avgmpg=(citympg.mean+hwympg.mean)/2;
	endcomp;
	where country in ('Germany', 'Japan', 'USA');
run;

* Table 3;

proc report data=cars2011 nowd;
	title1 'Table 3. Average MPG by Car Type and Country of Origin';
	title2 ' ';
	columns type country citympg hwympg;
	define type / group 'Type of/Car';
	define country / group 'Country/of Origin';
	define citympg / analysis mean 'City/MPG' format=5.1;
	define hwympg / analysis mean 'Highway/MPG' format=5.1;
	break after type / summarize style=[backgroundcolor=ltgray];
	where country in ('Germany', 'Japan', 'USA') and type in ('Hatchback','SUV','Sedan');
run;

* Table 4;
proc report data=cars2011 nowd;
	title1 'Table 4. German SUVs Available in the United States, 2011';
	title2 ' ';
	columns country type make model ('MPG' citympg hwympg) ('Quality' reliability satisfaction ownercost5years);
	define country / noprint;
	define type / noprint;
	define make / group display;
	define model / left;
	define citympg / 'City' center;
	define hwympg / 'Highway' center;
	define reliability / display 'Reliability:/1=more/5=less' center;
	define satisfaction / 'Satisfaction:/1=more/5=less' center;
	define ownercost5years / display 'Maintenance/cost:/1=less/5=more' center;
	compute reliability;
		if reliability = 5 then do;
			call define(_col_,"STYLE","STYLE=[FONT_WEIGHT=Bold]");
		end;
	endcomp;
	compute ownercost5years;
		if ownercost5years = 5 then do;
			call define(_col_,"STYLE","STYLE=[FONT_WEIGHT=Bold]");
		end;
		if not missing(_break_) then c=0;
		if not missing(make) then c+1;
		if mod(c,2) eq 1 then do;
			call define(_row_,"style","style=[background=cxDDDDDD]");
		end;
	endcomp;
	where country='Germany' and type='SUV';
run;
