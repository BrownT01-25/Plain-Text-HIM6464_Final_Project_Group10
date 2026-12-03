/*************************************************************************/
/* HIM 6464C Final Project                                               */
/* Evidence-Based Quality Improvement Analytics Project                  */
/* Group Members:                                                        */
/* Bryan Rabindranauth                                                   */
/* Ayanna Williams                               */
/* Taylor Brown                                                                     */
/* Research Question:                                                    */
/* How does breast cancer screening completion differ between urban      */
/* and rural patients, and to what extent do age, insurance status,      */
/* and access to care influence screening rates?                         */
/*************************************************************************/

/*************************************************************************/
/* LIBNAME                                                               */
/*************************************************************************/

libname final "/home/u64549488/sasuser.v94";
/*************************************************************************/
/* ODS SETTINGS */
/*************************************************************************/

ods escapechar='^';
ods graphics on;

/*************************************************************************/
/* ODS HTML OUTPUT                                                       */
/*************************************************************************/

ods html path="/home/u64549488/sasuser.v94"
         file="Final_Project.html"
         style=htmlblue;

title;
footnote;

/*************************************************************************/
/* PART 1: RESEARCH QUESTION                                             */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt] Research Question}

How does breast cancer screening completion differ between urban and rural
patients, and to what extent do age, insurance status, and access to care
influence screening rates?

Hypothesis:

Rural patients will be less likely than urban patients to be up-to-date on
breast cancer screening after controlling for age, insurance status,
annual wellness visits, primary care provider assignment,
and screening reminders.
";

/*************************************************************************/
/* PART 2: DATA MANAGEMENT                                               */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt] Data Management}

The dataset was reviewed for completeness and consistency.
Categorical variables were assigned labels and formatted for analysis.
Missing values were evaluated prior to statistical modeling.
";

/*************************************************************************/
/* FORMATS                                                               */
/*************************************************************************/

proc format;

value $ynfmt
    'Yes'='Yes'
    'No' ='No';

value $ru_fmt
    'Urban'='Urban'
    'Rural'='Rural';

run;

/*************************************************************************/
/* TABLE 1: STUDY POPULATION CHARACTERISTICS                             */
/*************************************************************************/

title1 "Table 1. Study Population Characteristics";

proc freq data=final.bc;

tables
    Race_Ethnicity
    Insurance
    Rural_Urban
    Annual_Wellness_Visit
    No_Show_History
    PCP_Assigned
    Reminder_Sent
    Up_To_Date_Screening
    / missing;

run;

/*************************************************************************/
/* AGE SUMMARY                                                           */
/*************************************************************************/

title1 "Age Summary Statistics";

proc means data=final.bc
    mean median std min max n;

var Age;

run;

/*************************************************************************/
/* FIGURE 1                                                              */
/*************************************************************************/

title1 "Figure 1. Breast Cancer Screening Completion";

proc sgplot data=final.bc;

vbar Up_To_Date_Screening /
     datalabel;

xaxis label="Screening Status";

yaxis label="Number of Patients";

run;

/*************************************************************************/
/* FIGURE 2                                                              */
/*************************************************************************/

title1 "Figure 2. Screening Completion by Residence";

proc sgplot data=final.bc;

vbar Rural_Urban /
     group=Up_To_Date_Screening
     groupdisplay=cluster
     datalabel;

xaxis label="Residence";

yaxis label="Number of Patients";

run;

/*************************************************************************/
/* CRUDE LOGISTIC REGRESSION                                             */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt]
Crude Logistic Regression Results}

The crude model evaluates the association between rural versus urban
residence and breast cancer screening completion without adjustment
for other patient characteristics.
";

title1 "Crude Logistic Regression";

proc logistic data=final.bc descending;

class Rural_Urban (ref='Urban')
      / param=ref;

model Up_To_Date_Screening =
      Rural_Urban;

oddsratio Rural_Urban;

run;

/*************************************************************************/
/* ADJUSTED LOGISTIC REGRESSION                                          */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt]
Adjusted Logistic Regression Results}

The adjusted model evaluates the association between residence and
screening completion after controlling for age, insurance status,
annual wellness visits, primary care provider assignment,
and reminder status.
";

title1 "Adjusted Logistic Regression";

proc logistic data=final.bc descending;

class
      Rural_Urban(ref='Urban')
      Insurance(ref='Commercial')
      Annual_Wellness_Visit(ref='No')
      PCP_Assigned(ref='No')
      Reminder_Sent(ref='No')
      / param=ref;

model Up_To_Date_Screening =
      Age
      Rural_Urban
      Insurance
      Annual_Wellness_Visit
      PCP_Assigned
      Reminder_Sent;

run;

/*************************************************************************/
/* INTERPRETATION                                                        */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt]
Interpretation of Findings}

The crude logistic regression analysis showed that rural patients had significantly lower odds of being up-to-date on breast cancer screening compared to urban patients. After adjusting for age, insurance status, annual wellness visits, primary care provider assignment, and reminder status, rural residence remained a significant predictor of lower screening completion. These findings suggest that screening disparities exist between rural and urban patients and are not fully explained by the healthcare access variables included in this analysis.
";

/*************************************************************************/
/* ANALYTICS SUMMARY                                                      */
/*************************************************************************/

ods text="
^{style [fontweight=bold fontsize=14pt]
Analytics Summary}

This analysis identified a meaningful disparity in breast cancer screening completion between rural and urban patients. Rural patients were less likely to be current with recommended screening guidelines, even after adjustment for demographic and access-to-care factors. These findings suggest that additional barriers may affect screening participation among rural populations and support the need for targeted quality improvement efforts aimed at increasing screening access and reducing disparities.
";

/*************************************************************************/
/* CLOSE ODS                                                             */
/*************************************************************************/
ods graphics off;
ods html close;
