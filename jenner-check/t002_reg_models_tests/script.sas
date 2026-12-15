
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
ods graphics on;

/* Page 25 */

Title1 'Statistical models';
proc reg data=work.trdata;
		model_1: model Y = T      ;		/* Linear Model     */
		model_2: model Y = T TSQ  ;		/* Quadratic Model  */
		model_3: model Y = T D    ;		/* Hasty model      */
		model_4: model Y = T D DT ;		/* Structural Break */
		title2 'Full Sample, T=1,..., 14';
		run;

/* Page 27 */

title2 'Testing the Quadratic Model against the Linear Model';
proc reg data=trdata;
	model_2:     model Y = T  TSQ;
	Quadratic:   test tsq=0;      
	run;
	title2 'Testing the Structural Break model against the Linear Model';
proc reg data=trdata;
	model_4:		model Y = T  D  DT;
	Structural_break:  test D=DT=0; 
	run;

/* Page 28 */

Title1 'Statistical models';
proc reg data=work.trdata;
		model_5: model Y = T      ;
		model_6: model Y = T TSQ  ;
		title2 'Partial Sample, T=1,...,7 Before';
		where D=0;;
		run;

proc reg data=work.trdata;
		model_7: model Y = T      ;
		model_8: model Y = T TSQ  ;
		title2 'Partial Sample, T=8,...,14 After';
		where D=1;
		run;
