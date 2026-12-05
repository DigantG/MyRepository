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
/* sample rows standing in for US Population by State.csv */
data population;
infile datalines dsd;
input States :$2. _2013;
datalines;
CA,38000000
TX,26000000
NY,19500000
FL,19500000
WA,7000000
NV,2800000
;

/*Q7) Are there any particular states that are overrepresented in the dataset? Create an index of*/
/*   share relative to population size (Hint: you will need to source population by state in the US*/
/*   from an external source)*/
/*       a. There are loans from most of the US states in the dataset (in the addr_state*/
/*           variable). You should compare the share of loans by state to the share of the state's*/
/*           population to total US population. Identify if there are any states whose share of*/
/*           loans in this dataset to total loans are much higher than expected based on share of*/
/*           population.*/
/*       b. Data for US state population, for the year 2013 can be found online*/

/*CALCULATE THE TOTAL POPULATION AND STORE IN A DIFFERENT DATASET TO BE USED LATER*/
proc means data=population;
output out = sum_population sum(_2013)=total_population;
run;

/*ATTACH A DUMMY VARIABLE FOR INDEXING TO HELP US MERGE THE DATASETS*/
data sum_population(drop = _FREQ_ _TYPE_);
set sum_population;
index= 1;
run;

data population;
set population;
index=1;
run;

/*INDEXING BASED ON DUMMY VARIABLE OF BOTH THE DATASETS*/
proc sort data=population ;
by index;
run;
proc sort data=sum_population;
by index;
run;

/*MERGE THE DATASETS AND STORE THE REALTIVE SHARE OF POPULATION*/
data population ;
merge population sum_population;
by index;
relative_share_pop = _2013/total_population *100;
run;

/*SORTING THE DATASET TO OBTAIN RELATIVE SHARE OF POPULATION IN DECREASING ORDER*/
proc sort  data=population;
by descending relative_share_pop;
run;

/*COUNT THE NUMBER OF LOANS BY STATE AND OUTPUT TO A NEW DATASET*/
proc freq data=demo;
table addr_state/out = count_loans ;

/*CHANGING VARIABLE NAMES TO INCREASE READABILITY AND FACILITATE MERGE OPERATIONS*/
data count_loans;
set count_loans;
relative_share_loans=percent;
States=addr_state;

/*INDEXING THE DATASETS BY STATES*/
proc sort data=count_loans(drop=percent count addr_state);
by States;
run;

proc sort data=population;
by States;
run;

/*MERGE OPERATION*/
data loan_pop;
merge population count_loans;
by States;
run;

/*CALCULATE RATIO OF LOAN SHARE BY POPULATION SHARE FOR STATES */
data loan_pop;
set loan_pop;
loanbypop= relative_share_loans/relative_share_pop;
run;

/*SORT BY DECREASING VALUE OF RATIO TO OBTRAIN TOP STATES WHO HAVE HIGH LOANS SHARE AND LOW POPULATION SHARE*/
proc sort data=loan_pop;
by descending loanbypop;
run;

/**********************************************************************************************************************/
