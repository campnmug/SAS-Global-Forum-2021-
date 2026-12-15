
/* modified for SASGF 2021 paper
Title of Paper is Paper 1184-2021
Haste Makes Waste: Don't Ruin Your Reputation with Hasty Regression
*/

/* assign dir directory for ods output  */
%let dir= ;

/* Original Code for SCSUG 2019 paper 
Title of paper is
DO YOU KNOW WHEN YOUR DATA IS LYING TO YOU? 
THE HOW OF REGRESSION ANALYSIS WITH QUANTITATIVE AND QUALITATIVE VARIABLES
Invited paper by Kirk Paul Lafler for SCSUG.
*/

/*Code blocks from version 3 of the paper, May 20, 2021 */

/* Page 8 */
Data Y;	
	/* read Y variable. The @@ allows reading multiple data from the same line */
	input Y @@; 
	datalines;  
	12.35  13.71  16.00  17.94  20.76  21.11  24.63
	27.56  32.88  35.16  39.26  44.28  47.27  51.55
;
run;

Proc means data=Y mean std maxdec=4;
	Title1 'Verify you entered the data correctly by matching proc means results. ';
	Title2 'The correct mean of Y is 28.8900 and the standard deviation of Y is 12.9719'; run; title1;


Data work.trdata;
	/* 	Problem articulation: Explain the trend in variable Y.						*/
	/* 		H0: An intervention that begins in T=8 has no effect on the trend line 	*/
	/* 		H1: An intervention at T=8 changes the trend line 						*/
	/*  Alternative problem: 														*/
	/*		The actual equation is simply nonlinear in variables such as y = T TSQ	*/
	set Y;
	T=_N_; 					/* 1. Create time variable T. */
	TSQ = T*T;				/* 2. Create time-squared value. */
	D=0; if T>=8 then D=1;	/* 3. Create binary variable for the intervention. */
	DT = D*T;				/* 4. Create interaction of D and T. */
run;
%let xref = %str(xaxis values=(1 to 14 by 1); refline 7.5 / axis=x label="<-- Policy change" labelloc=inside labelpos=min ;);
ods graphics on / noborder width=5in;
%let xref = %str(xaxis values=(1 to 14 by 1); refline 7.5 / 
	 axis=x label="<-- Policy change" labelloc=inside labelpos=min ;);

title1 'Model 1: Y follows a Linear Trend.';
title2 'PROC SGPLOT with REG Statement.';
PROC SGPLOT data=trdata ;
	reg x=T y=Y / CLM CLI ;
	&xref;
	run;
	
/* Page 18 */

title1 'Model 2: Y follows a Quadratic Trend.';
title2 'PROC SGPLOT with REG Statement.';
PROC SGPLOT data=trdata ;
	reg x=T y=Y / degree=2 CLM CLI ;
	&xref;
	run;
/* Page 21 */

title1 'Model 4: Structural Break with Linear Trend by Group=D';
title2 'Separate linear regressions before and after policy change';
PROC SGPLOT data=trdata;
	reg x=T y=Y / CLM CLI CLMTRANSPARENCY=.5;
	reg x=T y=Y / CLM CLI CLMTRANSPARENCY=.25 group=D 
				  markerattrs=(symbol=circlefilled color=black size=10px) ;
	&xref;
run;
ods graphics off;
