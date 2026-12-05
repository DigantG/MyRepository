/* sample rows standing in for Loandetails.xlsx (36 MONTHS, 60 MONTHS, DEMO sheets) */
data months_36;
infile datalines dsd;
input id loan_amnt funded_amnt int_rate grade :$2. sub_grade :$3. loan_status :$22. is_inc_v installment accept_d :date9. issue_d :date9.;
format accept_d issue_d date9.;
datalines;
1001,10000,10000,10.5,B,B2,Fully Paid,1,325.2,02JAN2013,10JAN2013
1002,5000,4800,13.1,C,C1,Default,0,168.9,05JAN2013,12JAN2013
1003,12000,12000,7.9,A,A4,Fully Paid,1,375.6,07JAN2013,15JAN2013
1004,8000,7500,15.3,D,D2,Late (31-120 days),0,278.4,09JAN2013,20JAN2013
1005,20000,20000,11.4,B,B4,Current,1,658.1,11JAN2013,22JAN2013
1006,3500,3500,9.2,A,A5,Fully Paid,1,112.0,14JAN2013,25JAN2013
1007,15000,14000,16.0,E,E1,Default,0,520.7,16JAN2013,28JAN2013
1008,6000,6000,12.2,C,C2,Fully Paid,1,199.3,18JAN2013,30JAN2013
;
data months_60;
infile datalines dsd;
input id loan_amnt funded_amnt int_rate grade :$2. sub_grade :$3. loan_status :$22. is_inc_v installment accept_d :date9. issue_d :date9.;
format accept_d issue_d date9.;
datalines;
2001,25000,25000,14.2,C,C3,Current,1,585.4,03JAN2013,14JAN2013
2002,30000,28000,17.8,E,E4,Default,0,760.2,06JAN2013,18JAN2013
2003,18000,18000,12.9,B,B5,Fully Paid,1,408.8,08JAN2013,19JAN2013
2004,22000,21000,15.6,D,D1,Late (31-120 days),0,529.9,10JAN2013,24JAN2013
2005,9000,9000,10.1,B,B1,Fully Paid,1,191.5,12JAN2013,26JAN2013
2006,35000,35000,13.5,C,C2,Current,1,801.0,15JAN2013,29JAN2013
;
data demo;
infile datalines dsd;
input id annual_inc home_ownership :$8. emp_length :$10. purpose :$20. addr_state :$2.;
datalines;
1001,38000,RENT,2 years,debt_consolidation,CA
1002,45000,MORTGAGE,5 years,credit_card,TX
1003,91000,OWN,10+ years,debt_consolidation,NY
1004,30000,RENT,1 year,small_business,CA
1005,130000,MORTGAGE,8 years,home_improvement,FL
1006,52000,RENT,3 years,debt_consolidation,TX
1007,170000,OWN,10+ years,credit_card,WA
1008,41000,RENT,4 years,car,NY
2001,88000,MORTGAGE,6 years,debt_consolidation,CA
2002,76000,RENT,2 years,small_business,FL
2003,125000,OWN,9 years,debt_consolidation,TX
2004,60000,RENT,< 1 year,credit_card,NY
2005,47000,MORTGAGE,7 years,car,WA
2006,210000,MORTGAGE,10+ years,home_improvement,CA
9999,55000,RENT,3 years,other,NV
;

/*Q9) What is the average interest rate by grade and sub-grade*/

/*VERTICAL STACKING*/
data all_loans;
set months_36 months_60;
run;

/*INDEXING DATASET BY GRADE AND SUB_GRADE*/
proc sort data=all_loans;
by grade sub_grade;
run;

/*AVERAGE INTEREST BY GRADE*/
proc tabulate data=all_loans;
var int_rate;
class grade ;
table grade,int_rate*mean ;
run;

/*AVERAGE INTEREST BY SUB_GRADE*/
proc tabulate data=all_loans;
var int_rate;
class sub_grade grade;
table grade*sub_grade, int_rate*mean ;
run;

/***********************************************************************************************************/

/*10. What is the average time between loan acceptance date and loan issuance date?*/

/*VERTICAL STACKING*/
data all_loans;
set months_36 months_60;
run;

/*ADD A VARIABLE WHICH CALCULATES THE DIFFERENCE BETWEEN DATES IN DAYS*/
data all_loans;
set all_loans;
intcks= intck('day',accept_d,issue_d);
run;

/*STORE MEAN OF DIFFERENCE BETWEEN DATES IN DAYS IN A DIFFERENT DATASET */
proc means data=all_loans;
output out= mean_date_diff
mean(intcks) = mean_datediff;
run;

/*******************************************************************************************************************/

/*11. Are there any customers that loan data is available for but not demographic data? How*/
/*    many? Similarly any customers that demo data is available for but not loan data? Please*/
/*    store these observations in a separate dataset*/

/*VERTICAL STACKING*/
data all_loans;
set months_36 months_60;
run;

/*INDEXING BOTH THE DATASETS USING THE id VARIABLE */
proc sort data=all_loans;
by id;
run;
proc sort data=demo;
by id;
run;

/*CHECK IF ANY CUSTOMERS WHO ARE PRESENT IN LOANS DATA BUT NOT IN DEMO DATA*/
data loans_notdemo;
merge all_loans(in=a) demo(in=d);
by id;
if a and not d;
run;

/*CHECK IF ANY CUSTOMERS WHO ARE PRESENT IN DEMO DATA BUT NOT IN LOANS DATA*/
data demo_notloans;
merge all_loans(in=a) demo(in=d);
by id;
if d and not a;
run;
/****************************************************************************************************************/

