***************************************************************
* TTE: 6MMD rollout — updated eligibility
* - 3MMD within same trial OR immediately prior trial counts
* - Require >=6 months on ART at trial start
* - Ever-6MMD before trial (including before trial1) -> ineligible
* - No cross joins; memory-efficient loop by trial
* Admin censoring: 31 Dec 2023
***************************************************************



*===============Data processing===========================* 


use "C:\Users\nmutanda\Documents\EMR data March 2024\Malawi_EMR_Start_date_all_facilities.dta" , clear
replace facility ="Area 18 Urban Health Centre" if facility =="Area 18 Health Centre"
replace facility ="Area 25 Urban Health Centre" if facility =="Area 18 Health Centre"
replace facility ="Area 25 Urban Health Centre" if facility =="Area 25 Health Centre"
replace facility ="Chileka Health Centre (Lilongwe)" if facility =="Chileka Health Centre Lilongwe Static Art"
replace facility ="Chileka SDQ Health Centre (Blantyre)" if facility =="Chileka SDA Health Centre (Blantyre)"
replace facility ="Chilipa Health Centre (Mangochi)" if facility =="Chilipa Health Centre Mangochi"
replace facility ="Cobbe Barracks Hospital" if facility =="Cobbe Barracks"
replace facility ="Ekwendeni Hospital" if facility =="Ekwendeni Mission Hospital"
replace facility ="Embangweni Hospital" if facility =="Embangweni Mission Hospital"
replace facility ="Kalemba Health Centre" if facility =="Kalemba Community Hospital"
replace facility ="Kalinde Health Centre (Phalombe)" if facility =="Kalinde Health Centre"
replace facility ="Kawale Urban Health Centre" if facility =="Kawale Health Centre"
replace facility ="Makata Health Centre (Lunzu)" if facility =="Makata Health Centre Lunzu"
replace facility ="Makheta Youth Organization Clinic" if facility =="Makhetha Clinic"
replace facility ="Malembo Health Centre (Mangochi)" if facility =="Malembo Health Centre"
replace facility ="Mangunda Maternity" if facility =="Mangunda Hospital"
replace facility ="Matawale Urban Health Centre" if facility =="Matawale Health Centre"
replace facility ="Mitundu Rural Hospital" if facility =="Mitundu Community Hospital"
replace facility ="Mmambo Health Centre (Zomba)" if facility =="Mmambo Health Centre"
replace facility ="Monkey-Bay Health Centre" if facility =="Monkeybay Community Hospital"
replace facility ="Mpondas Health Centre" if facility =="Mpondasi Health Centre"
replace facility ="Mulibwanji Health Centre (Mangochi)" if facility =="Mulibwanji Hospital"
replace facility ="Mzuzu Urban Health Centre" if facility =="Mzuzu Health Centre"
replace facility ="Namasalima Health Centre (Mulanje)" if facility =="Namasalima Health Centre Mulanje"
replace facility ="Mlambe Hospital" if facility =="Mlambe Mission Hospital"
replace facility ="Ndirande Urban Health Centre" if facility =="Ndirande Health Centre"
replace facility ="Ngabu SDA Health Center" if facility =="Ngabu SDA Health Centre"
replace facility ="Nkhata Bay District Hospital" if facility =="Nkhatabay District Hospital"
replace facility ="Mkhwayi Health Centre" if facility =="Nkhwayi Health Centre (Phalombe)"
replace facility ="Nthondo Health Centre (Lilongwe)" if facility =="Nthondo Health Centre Lilongwe"
replace facility ="Phalombe Health District" if facility =="PhalombećHealthćDistrict"
replace facility ="Phalombe Mission Hospital" if facility =="PhalombećMissionćHospital"
replace facility ="St Gabriels Hospital" if facility =="St Gabriel Mission Hospital"
replace facility ="SUCOMA Health Centre (Illovo)" if facility =="Sucoma Clinic Illovo"
replace facility ="Thondwe Dispensary" if facility =="Thondwe Health Centre"


foreach v of varlist   emrstartdate_final emrstartdate_3m emrstartdate_6m emrstartdate_12m{
gen `v'1= date(`v', "MDY")
format `v'1 %d
order `v'1, after (`v')
drop `v'
rename `v'1 `v'

}



save "C:\Users\nmutanda\Documents\EMR data March 2024\Malawi_EMR_Start_date_all_facilities_clean.dta", replace

use "C:\Users\nmutanda\Documents\EMR data March 2024\Malawi_EMR_Start_date_all_facilities_clean.dta" ,clear
append using  emr_start_impute
save "C:\Users\nmutanda\Documents\EMR data March 2024\Malawi_EMR_Start_date_all_facilities_clean_v2.dta", replace

**Appointment dates
import delimited "C:\Users\nmutanda\Documents\EMR data March 2024\emr_appointments.csv"

replace appointment_date  = "20" + substr(appointment_date , 3, .) if substr(appointment_date , 1, 2) == "00"

foreach v of varlist last_refresh_date visit_date appointment_date{
gen `v'1=date(`v', "YMD")
format `v'1 %d
drop `v'
rename `v'1 `v'
}

save "C:\Users\nmutanda\Documents\EMR data March 2024\emr_appointments.dta", replace



**Deduplications and 
use "C:\Users\nmutanda\Documents\EMR data March 2024\emr_appointments.dta" 
duplicates tag person_id visit_date,gen(dup)
ta dup
bys person_id visit_dat (appointment_date ) : egen appointment_date1 =lastnm(appointment_date )
drop appointment_date dup
rename appointment_date1 appointment_date
duplicates drop
save emr_appointments_dedup.dta, replace  


**Demographics

import delimited "C:\Users\nmutanda\Documents\EMR data March 2024\emr_demographics.csv-2024\emr_demographics.csv"

save  "C:\Users\nmutanda\Documents\EMR data March 2024\emr_demographics.csv-2024\emr_demographics.dta", replace


cd "C:\Users\nmutanda\Documents\EMR data March 2024\Khumbo\Retention TTE"


*Clinic visists
use person_id identifier regimen regimen_drug_combination dispensed_quantities birthdate gender ///
baseline_height_in_cm baseline_weight_in_kg art_start_date date_enrolled hiv_test_date visit_date using "C:\Users\nmutanda\Documents\EMR data March 2024\cdr_chai_clinical_visits.dta"

foreach v of varlist  birthdate art_start_date hiv_test_date visit_date date_enrolled {
gen `v'1=date(`v', "YMD")
format `v'1 %d
drop `v'
rename `v'1 `v'
}


encode gender ,gen(gender1)
drop gender
rename gender1  gender

gen temp=substr(dispensed_quantities,-3,.)

drop dispensed_quantities
renvars birthdate gender baseline_height_in_cm baseline_weight_in_kg art_start_date date_enrolled hiv_test_date visit_date, postfix(_visits)
save cdr_chai_clinical_visits_clean.dta, replace

* Demographics table
use emr_demographics.dta, clear 
drop if identifier==""
drop if gender==""
unique identifier
*1,575,044

keep identifier person_id birthdate gender marital_status current_district baseline_height_in_cm baseline_weight_in_kg art_start_date date_enrolled hiv_test_date who_stage_initial_date who_stage_initial vl_initial_date vl_initial_result initial_art_regimen_date initial_art_regimen pregnant_status_date pregnant_status outcome_date adverse_outcome cause_of_death

*Formatting date
foreach v of varlist   art_start_date vl_initial_date initial_art_regimen_date  pregnant_status_date who_stage_initial_date hiv_test_date outcome_date {
gen `v'1= date(`v', "YMD")
format `v'1 %d
order `v'1, after (`v')
drop `v'
rename `v'1 `v'
}

*Excluding duplicate  entries
duplicates drop 
						   
merge 1:m identifier using cdr_chai_clinical_visits_clean.dta
keep if _merge ==3

save Malawi_EMR_reg_visits, replace




clear all
set more off




*----------------------------*
* 1. Load long-format data
*----------------------------*
use "Malawi_EMR_reg_visits", clear
unique identifier
*** 1229127 ids 40756754 records***
rename visit_date_visits visit_date
keep identifier person_id birthdate gender marital_status current_district current_facility baseline_height_in_cm baseline_weight_in_kg art_start_date date_enrolled hiv_test_date hiv_test_facility pregnant_status_date pregnant_status who_stage_initial_date who_stage_initial vl_initial_date vl_initial_result initial_art_regimen_date initial_art_regimen regimen regimen_drug_combination visit_date temp
*Checking duplicate visit entries 
duplicates tag person_id visit_date , gen(dup)
ta dup

*Dispensed pills and regimen: duplicates >>>>> standardising the record values
gen temp1 = real(temp) 
drop temp 
rename temp1 temp
bys person_id visit_date: egen temp_max = max(temp) 
drop  temp
rename temp_max pills_dispensed

sort person_id visit_date
bys person_id visit_date dup: gen num=_n
gen regimen_comb = regimen_drug_combination + regimen_drug_combination[_n+1] if dup==1 & num[_n+1]==2
sort person_id visit_date regimen_comb
by person_id visit_date : gen regimen_comb2 = regimen_comb[_N]
replace regimen_drug_combination = regimen_comb2 if regimen_comb2 != ""
drop regimen_comb regimen_comb2 num regimen

duplicates drop

drop dup 


duplicates drop person_id visit_date, force


unique identifier
*1223748


***Merge appointment visit data****
merge 1:1 person_id visit_date using emr_appointments_dedup.dta
* 19,760,242   have appointment_dates
*  735,692   missing appointment dates 
drop if _merge==2


*unique identifier
drop if visit_date<date("01Jun2019", "DMY")
unique identifier
*882473

***************************Dispensing interval*******************************

*Difference between visit date and next scheduled visit dates

gen visit_disp_interval=appointment_date-visit_date

*Correcting all appointment date <0 with the pills dispensed  
replace appointment_date =visit_date+ pills_dispensed if visit_disp_interval <0
replace visit_disp_interval=pills_dispensed if visit_disp_interval <0 

*Correcting all appointment date with 14 day with the pills dispensed  
replace appointment_date =visit_date+ pills_dispensed if visit_disp_interval <14
replace visit_disp_interval=pills_dispensed if visit_disp_interval <14

*Correcting all appointment date with extreme  
replace appointment_date =visit_date + pills_dispensed if visit_disp_interval >989 & visit_disp_interval !=.
replace visit_disp_interval=pills_dispensed if visit_disp_interval >989 & visit_disp_interval !=.

*Capturing missing dispensing_interval with pills dispensed_quantities
replace appointment_date =visit_date + pills_dispensed if appointment_date ==. & pills_dispensed!=.
replace visit_disp_interval=pills_dispensed if pills_dispensed !=. & visit_disp_interval==.



***Expected dispensing interval****
label def visit_disp_interval_cat 1 "1 month" 2 "2 months " 3 "3 months" 4 ">=6 months"
gen visit_disp_interval_cat=1 if visit_disp_interval>0 & visit_disp_interval<45
replace visit_disp_interval_cat=2 if visit_disp_interval>=45 & visit_disp_interval<75
replace visit_disp_interval_cat=3 if visit_disp_interval>=75 & visit_disp_interval<105
replace visit_disp_interval_cat=4 if visit_disp_interval>=105 & visit_disp_interval!=.
lab val visit_disp_interval_cat visit_disp_interval_cat




gen byte sixmmd_visit = visit_disp_interval_cat==4


***Date of birth -Formatting***
gen dob = date( birthdate , "YMD")
format dob %td
order dob, after(birthdate)
drop birthdate
rename dob birthdate

gen baseline_bmi=baseline_weight_in_kg/(baseline_height_in_cm/100)^2
bys identifier: egen baseline_bmi1=max(baseline_bmi)
drop baseline_bmi
rename baseline_bmi1 baseline_bmi

br baseline*
replace baseline_bmi =. if baseline_height_in_cm <150
replace baseline_bmi =. if baseline_bmi<12
replace baseline_bmi =. if baseline_bmi==0
replace baseline_bmi =. if baseline_bmi>=66

gen baseline_bmi_cat=1 if baseline_bmi <18.5
replace baseline_bmi_cat=2 if baseline_bmi >=18.5 & baseline_bmi <=24.9
replace baseline_bmi_cat=3 if baseline_bmi >=25 & baseline_bmi <=29.9
replace baseline_bmi_cat=4 if baseline_bmi >=30 & baseline_bmi !=.
replace baseline_bmi_cat=5 if baseline_bmi ==.
lab def baseline_bmi_cat 1 "<18.5" 2 "18.5-24.9" 3 "25-29.9" 4 ">=30" 5 "Missing"
lab val baseline_bmi_cat baseline_bmi_cat




*Facility type
rename current_facility facility
gen  facility_type =2 if strpos(facility, "Hospital")>0
replace facility_type =1 if facility_type==.
labe def facility_type 1 "PHC" 2 "Hospital"
label val facility_type facility_type



egen art_start_date_new= rowmin(art_start_date initial_art_regimen_date)
format art_start_date_new %d

gen year_art_start=year(art_start_date_new)

*Age at ART start categorising

gen age_art_start= floor((art_start_date_new-birthdate)/365.25)
gen age_art_start_cat= 1 if age_art_start<18
replace age_art_start_cat=2 if age_art_start>=17 & age_art_start<35
replace age_art_start_cat=3 if age_art_start>=35 & age_art_start<45
replace age_art_start_cat=4 if age_art_start>=45 & age_art_start<55
replace  age_art_start_cat=5 if age_art_start>=55 & age_art_start!=.
label def age_art_start_cat 1 "<18" 2 "18-34" 3 "35-44"  4 "45-54" 5 "55+"
lab val age_art_start_cat age_art_start_cat




*Gender encoding
gen gender_cat =1 if gender =="M"
replace  gender_cat =2 if gender =="F"

label define gender 1 "Male" 2 "Female"
lab val gender_cat gender

*Year of ART start
gen start_art_year=year(art_start_date_new)
gen start_art_year_cat=1 if start_art_year <2017
replace start_art_year_cat=2 if start_art_year ==2017
replace start_art_year_cat=3 if start_art_year ==2018
replace start_art_year_cat=4 if start_art_year ==2019
lab def start_art_year 1"<2017"  2"2017" 3 "2018" 4 "2019" 
lab val start_art_year_cat start_art_year



* WHO staging  
encode who_stage_initial , gen(who_stage_initial_1)

gen who_stage_initial_2=who_stage_initial_1
replace who_stage_initial_2 =. if who_stage_initial_2 ==1
label val who_stage_initial_2  who_stage_initial_1

gen diff_art_who=art_start_date_new -who_stage_initial_date
gen who_stage_initial_new=who_stage_initial_1

replace who_stage_initial_new =. if diff_art_who<-30 
 /// staging done before ARt start
replace who_stage_initial_new=1 if who_stage_initial_new ==.
label val who_stage_initial_new  who_stage_initial_1



gen  who_stage_recode= 1 if who_stage_initial_new ==2 | who_stage_initial_new ==3
replace who_stage_recode =2 if who_stage_initial_new ==4 | who_stage_initial_new ==5

label def who_stage_recode  1 "WHO stage I/II" 2 "WHO Stage III/IV" , modify
label val who_stage_recode who_stage_recode

*District
drop _merge
merge m:1 identifier using district
keep if _merge==3
encode district , gen(district_1)

***Creating Country region*****
gen region="North" if district =="Chitipa" | district =="Karonga" | district =="Mzimba" | district =="Mzimba North" | district =="Mzimba South" | district =="Nkhata Bay" | district =="Nkhata-bay"  | district =="Rumphi"
replace  region="Central" if district =="Dedza" | district =="Dowa" | district =="Lilongwe" | district =="Kasungu" | district =="Nkhotakota" |district =="Mchinji" | district =="Ntcheu" | district =="Ntchisi" | district =="Salima"
replace  region="South" if district =="Balaka" | district =="Blantyre" | district =="Chikwawa" | district =="Chiradzulu" | district =="Machinga" |district =="Mangochi" | district =="Mulanje" | district =="Nsanje" | district =="Phalombe" | district =="Thyolo" | district =="Zomba"  | district =="Mwanza"
replace  region="South" if facility =="Ndakwera Health Centre",

drop  who_stage_initial who_stage_initial_1 who_stage_initial_2 current_district gender _merge art_start_datecurrent_district _merge art_start_date

rename birthdate dob 





save visits, replace


*******************************************************
* ---------  USER / VARIABLE MAPPING  -----------------
* If your dataset uses different names, change these here.
* Default names assume the same files/vars used previously.
*******************************************************

* Visit-level file (long)
local visfile "visits.dta"

* emr start file (one row per patient)
local emrfile "Malawi_EMR_Start_date_all_facilities_clean_v2.dta"

* Key variables (edit here only if your vars have different names)
local idvar   "identifier"        // patient identifier used across files
local visitdt "visit_date"        // visit date variable (Stata %td)
local disp    "visit_disp_interval"     // dispensing interval in DAYS (if yours is months, change logic)
local dob     "dob"               // date of birth in patientdata
local artdate "art_start_date_new"    // ART start date in patientdata
local emrvar  "emrstartdate_3m"     // facility EMR start date in emrstarts.dta



* 3MMD definition & tolerances (in days)
local d3_low 84
local d3_high 112
* 6MMD definition (in days)
local d6_low 168
local d6_high 196

*******************************************************
* 0. Settings & trial windows
*******************************************************
global ADMIN_CENSOR = td(31dec2023)

local ntrials 4
local t1s = td(01jan2020)
local t1e = td(30jun2020)
local t2s = td(01jul2020)
local t2e = td(31dec2020)
local t3s = td(01jan2021)
local t3e = td(30jun2021)
local t4s = td(01jul2021)
local t4e = td(31dec2021)

local startdates `t1s' `t2s' `t3s' `t4s'
local enddates   `t1e' `t2e' `t3e' `t4e'
local trialids   "2020H1" "2020H2" "2021H1" "2021H2"


tempfile ALLCOHORT FLOWTAB T12 T24 TMPHELPERS PERTRIAL P12 P24

*******************************************************
* PRECOMPUTE HELPERS from visits (one-time, memory-light)
* - elig3mmd_tX flags (3MMD in the trial-specific prior window or within trial window)
* - first6mmd_date  (earliest 6MMD date, if any)  -> used for ever-6MMD exclusion
*******************************************************

use "`visfile'", clear



* create 3MMD and 6MMD flags
gen byte is3mmd = visit_disp_interval_cat==3
gen byte is6mmd = visit_disp_interval_cat==4

* 3MMD windows:
gen byte elig3mmd_t1 = is3mmd & inrange(`visitdt', td(01jul2019), td(31dec2019))
gen byte elig3mmd_t2 = is3mmd & inrange(`visitdt', td(01jan2020), td(30jun2020))
gen byte elig3mmd_t3 = is3mmd & inrange(`visitdt', td(01jul2020), td(31dec2020))
gen byte elig3mmd_t4 = is3mmd & inrange(`visitdt', td(01jan2021), td(30jun2021))


bys identifier (visit_date) : egen first6mmd_date = min(visit_date)  if is6mmd
bys identifier : egen first6mmd_date1 = max(first6mmd_date )
drop first6mmd_date 
rename first6mmd_date1 first6mmd_date
format first6mmd_date %d 

collapse (max) elig3mmd_t1 elig3mmd_t2 elig3mmd_t3 elig3mmd_t4 first6mmd_date, by(`idvar') 
* note: first6mmd_date missing => never had 6MMD
save "`TMPHELPERS'", replace

*******************************************************
* Initialize accumulators
*******************************************************
clear
save `ALLCOHORT', emptyok replace
clear
save `FLOWTAB', emptyok replace

*******************************************************
* MAIN LOOP: build cohort per trial (no cross-join)
*******************************************************
set trace on
forvalues t = 1/`ntrials' {
    local tstart : word `t' of `startdates'
    local tend   : word `t' of `enddates'
    local tid    : word `t' of "`trialids'"
   

    * ----------------------------------------------------
    * Load patient-level core info, EMR start, helpers
    * ----------------------------------------------------
    use "`visfile'", clear
    * ensure id and dates exist
    // expected: `idvar', `artdate', `dob'
    merge m:1 facility using "`emrfile'", keep(master match) nogen
    merge m:1 `idvar' using "`TMPHELPERS'", nogen

    * compute ART duration at trial start (in months)
    gen double artdur_months = (`tstart' - `artdate')/30.44
    gen double age_at_tstart = (`tstart' - `dob')/365.25

    * exclusions evaluated at trial start
	replace `emrvar'=emrstartdate_final if `emrvar' ==. & emrstartdate_final!=.
    gen byte excl_emrstart   = missing(`emrvar')
    gen byte excl_age        = (age_at_tstart < 18)
    gen byte excl_artlt6m    = (artdur_months < 6)
    gen byte excl_artbef_fac = ( `artdate' < `emrvar' ) if !missing(`emrvar')

    * ever-6MMD before trial start: exclude if first6mmd_date < trial_start
    gen byte excl_ever6m = 0
    replace excl_ever6m = 1 if !missing(first6mmd_date) & first6mmd_date < `tstart'

    * elig3mmd_prior — this helper flag is the trial-specific 3MMD indicator
    gen byte elig3mmd_prior = 0
    capture confirm variable elig3mmd_t`t'
    if _rc==0 replace elig3mmd_prior = elig3mmd_t`t'

    * ----------------------------------------------------
    * Pregnancy within trial window (visit-based)
    * collapse to patient-level for this trial
    * ----------------------------------------------------
	
    preserve
        use "`visfile'", clear
        keep `idvar' pregnant_status_date 
        keep if inrange(pregnant_status_date, `tstart', `tend')
		gen preg= 1 if pregnant_status_date!=.
        bys `idvar': egen byte anypreg = max(preg)
        keep `idvar' anypreg
		duplicates drop
        tempfile PREGTMP
        save `PREGTMP', replace
    restore
    merge m:1 `idvar' using `PREGTMP', nogen
    replace anypreg = 0 if missing(anypreg)
    gen byte excl_preg = (anypreg==1)

    * ----------------------------------------------------
    * Identify index_date (first visit in the trial window) and exposure at index
    * (first visit inside [tstart,tend]; exposure = 6MMD at that visit)
    * ----------------------------------------------------
    preserve
        use "`visfile'", clear
        keep `idvar' `visitdt' `disp' sixmmd_visit
        keep if inrange(`visitdt', `tstart', `tend')
        bys `idvar' (`visitdt'): egen index_date=first(`visitdt')
		bys `idvar' : egen index_date1=max(index_date)
		drop index_date
        rename  index_date1 index_date
        gen byte sixmmd_index = 1 if sixmmd_visit
		bys `idvar' sixmmd_index (`visitdt'): egen trial_init_6mmd_date=first(`visitdt')
		bys `idvar' : egen trial_init_6mmd_date1=max(trial_init_6mmd_date)
		drop trial_init_6mmd_date
		rename trial_init_6mmd_date1 trial_init_6mmd_date
		replace index_date=trial_init_6mmd_date if trial_init_6mmd_date!=.
		bys `idvar': egen sixmmd=max(sixmmd_index)
		replace sixmmd=0 if sixmmd==.
        keep `idvar' index_date sixmmd
		duplicates drop
        tempfile INDEXTMP
        save `INDEXTMP', replace
    restore
    merge m:1 `idvar' using `INDEXTMP', nogen
    gen byte has_visit_in_trial = !missing(index_date)

    * ----------------------------------------------------
    * 3MMD stability rule:
    * - eligible if had 3MMD in the same trial window (any 3mmd on/after index_date and <=trial_end)
    *   OR if helper elig3mmd_prior==1 (i.e., 3MMD in the immediately prior window by helper)
    * Because a patient may get 3MMD early in the trial and then switch to 6MMD later in same trial,
    * we must search for any 3MMD within [tstart,tend] and combine with helper flag.
    * ----------------------------------------------------
    preserve
        use "`visfile'", clear
        keep `idvar' `visitdt' `disp'
        keep if inrange(`visitdt', `tstart', `tend')   // visits in trial window
        gen byte trial_is3mmd = 1 if `disp'==3
        bys `idvar': egen byte any3m_in_trial = max(trial_is3mmd)
        keep `idvar' any3m_in_trial
		duplicates drop
        tempfile THIS3M
        save `THIS3M', replace
    restore
    merge m:1 `idvar' using `THIS3M', nogen
    replace any3m_in_trial = 0 if missing(any3m_in_trial)

    * final prior-3MMD flag: within trial OR helper prior window
    gen byte prior3m_ok = (any3m_in_trial==1) | (elig3mmd_prior==1)
    gen byte prior3m_no = 1 if prior3m_ok==.
    * For trial 1, elig3mmd_prior corresponds to Jul–Dec 2019 helper; the OR still holds.

    * ----------------------------------------------------
    * Final eligibility before applying ineligibility rules:
    * Must have a visit in the trial window (index), be >=6 months on ART at tstart,
    * not pregnant during trial, EMR start present, ART start >= EMR start,
    * pass prior3m_ok, and not have ever had 6MMD before this trial.
    * ----------------------------------------------------
	
    gen byte eligible = 1
    replace eligible = 0 if has_visit_in_trial==0
    replace eligible = 0 if excl_emrstart==1 | excl_age==1 | excl_artlt6m==1 | excl_artbef_fac==1 | excl_preg==1
    replace eligible = 0 if prior3m_ok==0
    replace eligible = 0 if excl_ever6m==1
	
	

    * Note: if a person has sixmmd_index==1 here then they are exposed in this trial and will appear
    * as excluded (excl_ever6m==1) in later trials because first6mmd_date < later trial start.

    * ----------------------------------------------------
    * Outcome windows and retention flags (relative to index_date)
    * ----------------------------------------------------
    gen double win12_start = index_date + 365
    gen double win12_end   = min(index_date + 730, $ADMIN_CENSOR)
    gen byte   full12_24   = (!missing(index_date) & ($ADMIN_CENSOR >= index_date + 730))

    gen double win24_start = index_date + 730
    gen double win24_end   = min(index_date + 1095, $ADMIN_CENSOR)
    gen byte   full24_36   = (!missing(index_date) & ($ADMIN_CENSOR >= index_date + 1095))

    * Collapse visits relevant for retention (narrow window to reduce memory)
    preserve
  
        keep `idvar' `visitdt' win12_start win12_end win24_start win24_end
        * keep visits that could fall into 12-36m post-index across trials (broad cut)
        bys `idvar': gen byte hit12 = inrange(`visitdt', win12_start, win12_end) if !missing(win12_start)
        bys `idvar': gen byte hit24 = inrange(`visitdt', win24_start, win24_end) if !missing(win24_start)
        bys `idvar': egen byte retain12_24 = max(hit12)
        bys `idvar': egen byte retain24_36 = max(hit24)
        keep `idvar' retain12_24 retain24_36
		duplicates drop
        tempfile RETTMP
        save `RETTMP', replace
    restore
    merge m:1 `idvar' using `RETTMP', nogen
    replace retain12_24 = 0 if missing(retain12_24)
    replace retain24_36 = . if `t' > 2
    replace retain24_36 = 0 if missing(retain24_36) & `t' <= 2

    * ----------------------------------------------------
    * Tag trial and keep relevant vars
    * ----------------------------------------------------
    gen byte trial_no = `t'
    gen str6  trial_id = "`tid'"

	keep if index_date!=.
    keep `idvar' trial_no trial_id index_date sixmmd eligible ///
         excl_emrstart excl_age excl_artlt6m excl_artbef_fac excl_preg  excl_ever6m ///
         prior3m_ok elig3mmd_prior first6mmd_date full12_24 full24_36 retain12_24 retain24_36 has_visit_in_trial ///
		 dob art_start_date_new who_stage_recode region gender   start_art_year age_art_start facility_type
    duplicates drop 
    tempfile THISTR
    save `THISTR', replace

    * append to ALLCOHORT
    use `ALLCOHORT', clear
    append using `THISTR'
    save `ALLCOHORT', replace



*----------------------------------------------------
* Build flow counts for this trial (mutually exclusive cascade)
* ----------------------------------------------------
use `THISTR', clear

* Assessed base = had an index visit in this trial window
gen byte base = (index_date!=.)

* Start with everyone assessed
gen byte remain = base

* 1) EMR start missing
gen byte drop_emrstart = remain & excl_emrstart
replace remain = remain & !excl_emrstart
* 4) ART start date < EMR start (data issue)
gen byte drop_artbef_fac = remain & excl_artbef_fac
replace remain = remain & !excl_artbef_fac


* 2) Age < 18 at tstart
gen byte drop_age = remain & excl_age
replace remain = remain & !excl_age

* 5) Pregnant within trial window
gen byte drop_preg = remain & excl_preg
replace remain = remain & !excl_preg

* 3) ART duration < 6 months at tstart
gen byte drop_artlt6m = remain & excl_artlt6m
replace remain = remain & !excl_artlt6m

* 7) Ever had 6MMD prior to trial start
gen byte drop_prior6mmd = remain & excl_ever6m
replace remain = remain & !excl_ever6m

* 6) No qualifying 3MMD (prior window OR within trial)
gen byte drop_no3mmd = remain & (prior3m_ok==0)
replace remain = remain & (prior3m_ok==1)


* Whatever remains is eligible
gen byte keep_eligible = remain==1

* Exposed/unexposed among eligible
gen byte keep_exposed   = keep_eligible & sixmmd==1
gen byte keep_unexposed = keep_eligible & (sixmmd==0 | sixmmd==.)

quietly {
    count if base
    local N_assessed = r(N)

    count if drop_emrstart
    local N_emr = r(N)

    count if drop_age
    local N_age = r(N)

    count if drop_artlt6m
    local N_art6 = r(N)

    count if drop_artbef_fac
    local N_artbef = r(N)

    count if drop_preg
    local N_preg = r(N)

    count if drop_no3mmd
    local N_no3 = r(N)

    count if drop_prior6mmd
    local N_prior6 = r(N)

    count if keep_eligible
    local N_elig = r(N)

    count if keep_exposed
    local N_exposed = r(N)

    count if keep_unexposed
    local N_unexp = r(N)
}

* Optional: sanity check — totals must add up to N_assessed
local N_sum = `N_emr' + `N_age' + `N_art6' + `N_artbef' + `N_preg' + `N_no3' + `N_prior6' + `N_elig'
assert `N_sum' == `N_assessed'

* Write one-row record for this trial
clear
set obs 1
gen trial_no = `t'
gen str6 trial_id = "`tid'"
gen assessed       = `N_assessed'
gen excl_emrstart  = `N_emr'
gen excl_age       = `N_age'
gen excl_artlt6m   = `N_art6'
gen excl_artbef_fac= `N_artbef'
gen excl_preg      = `N_preg'
gen excl_no3mmd    = `N_no3'
gen excl_prior6mmd = `N_prior6'
gen eligible_n     = `N_elig'
gen exposed_n      = `N_exposed'
gen unexposed_n    = `N_unexp'
append using `FLOWTAB'
order  trial_no trial_id assessed excl_emrstart excl_artbef_fac excl_age excl_preg ///
excl_artlt6m excl_prior6mmd excl_no3mmd eligible_n exposed_n unexposed_n
save `FLOWTAB', replace
}

use `FLOWTAB'
save FLOWTAB, replace

use `ALLCOHORT', clear

save Allcohort , replace



*******************************************************
* 1) Trial-level retention proportions (12-24m and 24-36m)
*******************************************************


* retention 12-24m by exposure
use "Allcohort.dta", clear


*trial 1   
proportion retain12_24 if eligible==1 & !missing(index_date) *trial_no==1, over(sixmmd)
*trial 2   
proportion retain12_24 if eligible==1 & !missing(index_date) *trial_no==2, over(sixmmd)
*trial 3   
proportion retain12_24 if eligible==1 & !missing(index_date) *trial_no==3, over(sixmmd)
*trial 4  
proportion retain12_24 if eligible==1 & !missing(index_date) *trial_no==4, over(sixmmd)

*Pooled 
proportion retain12_24 if eligible==1 & !missing(index_date) , over(sixmmd)

* retention 12-24m by exposure

*trial 1   
proportion retain24_36 if eligible==1 & !missing(index_date) *trial_no==1, over(sixmmd)
*trial 2   
proportion retain24_36 if eligible==1 & !missing(index_date) *trial_no==2, over(sixmmd)

*pooled
proportion retain24_36 if eligible==1 & !missing(index_date), over(sixmmd)


keep if eligible==1 & !missing(index_date) *trial_no==1
summtab2 , by(retain12_24)  vars(  sixmmd  age_trial gender_cat  dur_on_art_trial_`i'_cat facility_type region  who_stage_recode) type( 2  2 2 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_12_retained_all_rowperc) total replace rowperc catmisstype(missperc)



****Summary table for all trials


use "Allcohort.dta", clear
	
forvalues i =1/4{

*Age at trial enrollment
gen age_trial`i'=floor((index_date-dob) /365.25) if eligible==1 & !missing(index_date) * trial_no==`i'

*Duration on ART at trial enrollment

  recode age_trial`i' (17/34=1 "18-34") (35/44=2 "35-44") (45/54=3 "45-54") (55/max=4 "55+"), gen(age_trial`i'_cat)

    * Duration on ART at trial enrollment
    gen dur_on_art_trial_`i' = floor((index_date - art_start_date_new)/30.4) if eligible==1 & !missing(index_date) & trial_no==`i'

    recode dur_on_art_trial_`i' (-1/13=1 "<=12 months") (14/24=2 "13-24 months") (25/36=3 "25-36 months") ///
                                  (37/48=4 "37-48 months") (49/max=5 ">48 months"), gen(dur_on_art_trial_`i'_cat)



summtab2 if eligible==1 & !missing(index_date) * trial_no==`i', by(retain12_24)  vars(  sixmmd  age_trial`i'_cat gender_cat  dur_on_art_trial_`i'_cat facility_type region  who_stage_recode) type( 2  2 2 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_12_6mmd_trial`i'_rowperc) total replace rowperc catmisstype(missperc)
}
*summtab2 if eligible==1 & !missing(index_date) * trial_no==`i', by(sixmmd)  vars(retain12_24 retain24_36  age_trial`i' age_trial`i'_cat gender_cat  dur_on_art_trial_`i' dur_on_art_trial_`i'_cat facility_type region  who_stage_recode) type(2 2 1 2 2 1 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_12_retention_trial`i'_colperc) total replace colperc catmisstype(missperc)


use "Allcohort.dta", clear
encode region, gen(region1)

forvalues i =1/2{
	
*Age at trial enrollment
gen age_trial`i'=floor((index_date-dob) /365.25) if eligible==1 & !missing(index_date) * trial_no==`i'

*Duration on ART at trial enrollment

  recode age_trial`i' (17/34=1 "18-34") (35/44=2 "35-44") (45/54=3 "45-54") (55/max=4 "55+"), gen(age_trial`i'_cat)

    * Duration on ART at trial enrollment
    gen dur_on_art_trial_`i' = floor((index_date - art_start_date_new)/30.4) if eligible==1 & !missing(index_date) & trial_no==`i'

    recode dur_on_art_trial_`i' (-1/13=1 "<=12 months") (14/24=2 "13-24 months") (25/36=3 "25-36 months") ///
                                  (37/48=4 "37-48 months") (49/max=5 ">48 months"), gen(dur_on_art_trial_`i'_cat)
								  

summtab2 if eligible==1 & !missing(index_date) * trial_no==`i', by(retain24_36)  vars(  sixmmd  age_trial`i'_cat gender_cat  dur_on_art_trial_`i'_cat facility_type region1  who_stage_recode) type(2 2 2 2 2 2 2) pnomiss catfmt(1) medfmt(1) median excel excelname(table_24_6mmd_trial`i'_rowperc) total replace rowperc catmisstype(missperc)


}

***Ever on sixmmd across all trials****

use "Allcohort.dta", clear

*create ever_sixmmd (ever exposed in ANY trial for that person)
keep if eligible==1 & !missing(index_date)
    keep identifier sixmmd index_date dob gender who_stage_recode region facility_type trial_no eligible retain12_24 retain24_36 art_start_date_new
    bys identifier : egen byte ever_sixmmd = max(sixmmd)
    * first index_date per person (earliest across trials)
    bys identifier (index_date): gen first_index = index_date[1]
    bys identifier: egen first_index_min = min(first_index)
    bys identifier: keep if _n==1
    format first_index_min %td
   
   
 *Age at trial enrollment
 gen  double age_first = floor((first_index_min - dob)/365.25)
*Duration on ART at initital trial enrollment

 recode age_first (17/34=1 "18-34") (35/44=2 "35-44") (45/54=3 "45-54") (55/max=4 "55+"), gen(age_first_cat)

  * Duration on ART at initial  trial enrollment
gen dur_on_art = floor(( first_index_min- art_start_date_new)/30.4)

recode dur_on_art (-1/13=1 "<=12 months") (14/24=2 "13-24 months") (25/36=3 "25-36 months") ///
                                  (37/48=4 "37-48 months") (49/max=5 ">48 months"), gen(dur_on_art_cat)

  
  
 *Summary tables for unique patients ever on sixmmd 
	summtab2 , by(retain12_24)  vars(ever_sixmmd age_first age_first_cat gender_cat  dur_on_art dur_on_art_cat facility_type region  who_stage_recode) type(2 1 2 2 1 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_12_retained_all_rowperc1) total replace rowperc catmisstype(missperc)
	
		summtab2 , by(retain24_36)  vars(ever_sixmmd age_first age_first_cat gender_cat  dur_on_art dur_on_art_cat facility_type region  who_stage_recode) type(2 1 2 2 1 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_24_retained_all_rowperc1) total replace rowperc catmisstype(missperc)
		
		
use "Allcohort.dta", clear

*create ever_sixmmd (ever exposed in ANY trial for that person)
keep if eligible==1 & !missing(index_date)
    keep identifier sixmmd index_date dob gender who_stage_recode region facility_type trial_no eligible retain12_24 retain24_36 art_start_date_new
    bys identifier : egen byte ever_sixmmd = max(sixmmd)
    * first index_date per person (earliest across trials)
    bys identifier (index_date): gen first_index = index_date[1]
    bys identifier: egen first_index_min = min(first_index)
   
    format first_index_min %td
   
	
*******************************************************
* 3) Modified Poisson: per-trial and pooled (clustered by patient)
*******************************************************
use ALLCOHORT, clear
keep if eligible==1 & !missing(index_date)

encode region, gen(region1)



*=====================================================================*
*****Regression model / Coefficient plot + table exprotation **********
*=====================================================================*
*Appending  bivariate models in single column
capt prog drop appendmodels
 program appendmodels, eclass
 // using first equation of model
    version 8
  syntax namelist
    tempname b V tmp
     foreach name of local namelist {
           qui est restore `name'
          mat `tmp' = e(b)
           local eq1: coleq `tmp'
         gettoken eq1 : eq1
          mat `tmp' = `tmp'[1,"`eq1':"]
          local cons = colnumb(`tmp',"_cons")
          if `cons'<. & `cons'>1 {
              mat `tmp' = `tmp'[1,1..`cons'-1]
          }
          mat `b' = nullmat(`b') , `tmp'
          mat `tmp' = e(V)
         mat `tmp' = `tmp'["`eq1':","`eq1':"]
         if `cons'<. & `cons'>1 {
              mat `tmp' = `tmp'[1..`cons'-1,1..`cons'-1]
          }
         capt confirm matrix `V'
          if _rc {
              mat `V' = `tmp'
          }
         else {
              mat `V' = ///
             ( `V' , J(rowsof(`V'),colsof(`tmp'),0) ) \ ///
            ( J(rowsof(`tmp'),colsof(`V'),0) , `tmp' )
         }
      }
      local names: colfullnames `b'
     mat coln `V' = `names'
     mat rown `V' = `names'
      eret post `b' `V'
    eret local cmd "whatever"
  end

forvalues i =1/4{

*Age at trial enrollment
gen age_trial`i'=floor((index_date-dob) /365.25) if eligible==1 & !missing(index_date) * trial_no==`i'

*Duration on ART at trial enrollment

  recode age_trial`i' (17/34=1 "18-34") (35/44=2 "35-44") (45/54=3 "45-54") (55/max=4 "55+"), gen(age_trial`i'_cat)

    * Duration on ART at trial enrollment
    gen dur_on_art_trial_`i' = floor((index_date - art_start_date_new)/30.4) if eligible==1 & !missing(index_date) & trial_no==`i'

    recode dur_on_art_trial_`i' (-1/13=1 "<=12 months") (14/24=2 "13-24 months") (25/36=3 "25-36 months") ///
                                  (37/48=4 "37-48 months") (49/max=5 ">48 months"), gen(dur_on_art_trial_`i'_cat) 
}  
  

*Bivariate models
forvalues i= 1/4{
foreach v of varlist  sixmmd age_trial`i'_cat gender_cat   dur_on_art_trial_`i'_cat who_stage_recode  region1{
glm retain12_24 	i.`v' if trial_no==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(robust)


est sto `v'_t`i'

}
}

forvalues i= 1/4{
foreach v of varlist  facility_type {
glm retain12_24 	ib2.`v' if trial_no==`i', family(Poisson) link(identity) cformat(%6.4f) vce(robust)  


est sto `v'_t`i'

}
}


*Appending all bivariate models for each trial
forvalues i =1/4{
appendmodels sixmmd_t`i' age_trial`i'_cat_t`i' gender_cat_t`i'   dur_on_art_trial_`i'_cat_t`i' facility_type_t`i' who_stage_recode_t`i'  region1_t`i'
est sto bivar_models_12mths_trial_`i'
}


*Multivariate models for each trial
forvalues i= 1/4{
glm retain12_24 	i.sixmmd i.age_trial`i'_cat i.gender_cat   i.dur_on_art_trial_`i'_cat ib2.facility_type i.who_stage_recode  i.region1 if trial_no==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(robust)

est sto mvar_model_12mths_trial_`i' 

}


*Table exports 

forvalues i =1/4{
esttab bivar_models_12mths_trial_`i' mvar_model_12mths_trial_`i' using Table_ARD_12mths_trial_`i'.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide
}




* 24 months 


*Bivariate models
forvalues i= 1/2{
foreach v of varlist  sixmmd age_trial`i'_cat gender_cat   dur_on_art_trial_`i'_cat who_stage_recode  region1{
glm retain24_36	i.`v' if trial_no==`i', family(Poisson) link(identity) cformat(%6.4f)  


est sto `v'_t`i'

}
}

forvalues i= 1/2{
foreach v of varlist  facility_type {
glm retain24_36	ib2.`v' if trial_no==`i', family(Poisson) link(identity) cformat(%6.4f)  


est sto `v'_t`i'

}
}


*Appending all bivariate models for each trial
forvalues i =1/2{
appendmodels sixmmd_t`i' age_trial`i'_cat_t`i' gender_cat_t`i'   dur_on_art_trial_`i'_cat_t`i' facility_type_t`i' who_stage_recode_t`i'  region1_t`i'
est sto bivar_models_24mths_trial_`i'
}


*Multivariate models for each trial
forvalues i= 1/2{
glm retain24_36	i.sixmmd i.age_trial`i'_cat i.gender_cat   i.dur_on_art_trial_`i'_cat ib2.facility_type i.who_stage_recode  i.region1 if trial_no==`i',  family(Poisson) link(identity) cformat(%6.4f) vce(robust)
est sto mvar_model_24mths_trial_`i'   


}


*Table exports 

forvalues i =1/2{
esttab bivar_models_24mths_trial_`i' mvar_model_24mths_trial_`i' using Table_ARD_24mths_trial_`i'.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 24 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide
}




										  
								  
*********************
* Pooled Analyses	
									  
*********************		


use ALLCOHORT, clear
keep if eligible==1 & !missing(index_date)

encode region, gen(region1)


    bys identifier : egen byte ever_sixmmd = max(sixmmd)
	bys identifier (index_date): gen sixmmd_index_tag = sixmmd[1]
	bys identifier : egen byte sixmmd_index = max(sixmmd_index_tag)
    * first index_date per person (earliest across trials)
    bys identifier (index_date): gen first_index = index_date[1]
    bys identifier: egen first_index_min = min(first_index)
   
    format first_index_min %td
	
	
   
   
 *Age at trial enrollment
 gen  double age_first = floor((first_index_min - dob)/365.25)
*Duration on ART at initital trial enrollment

 recode age_first (17/34=1 "18-34") (35/44=2 "35-44") (45/54=3 "45-54") (55/max=4 "55+"), gen(age_first_cat)

  * Duration on ART at initial  trial enrollment
gen dur_on_art = floor(( first_index_min- art_start_date_new)/30.4)

recode dur_on_art (-1/13=1 "<=12 months") (14/24=2 "13-24 months") (25/36=3 "25-36 months") ///
                                  (37/48=4 "37-48 months") (49/max=5 ">48 months"), gen(dur_on_art_cat)
								  
								  
								  
	summtab2 , by(retain12_24)  vars(ever_sixmmd age_first age_first_cat gender_cat  dur_on_art dur_on_art_cat facility_type region  who_stage_recode) type(2 1 2 2 1 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_12_retained_all_rowperc1) total replace rowperc catmisstype(missperc)
	
		summtab2 if retain24_36!=., by(retain24_36)  vars(ever_sixmmd age_first age_first_cat gender_cat  dur_on_art dur_on_art_cat facility_type region  who_stage_recode) type(2 1 2 2 1 2 2 2 2  ) pnomiss catfmt(1) medfmt(1) median excel excelname(table_24_retained_all_rowperc1) total replace rowperc catmisstype(missperc)
		
		
		
				  
								  
				  
								  

*********************Pooled 12 months *********************

*Bivariate models

foreach v of varlist  sixmmd age_first_cat gender_cat   dur_on_art_cat who_stage_recode  region1{
glm retain12_24 	i.`v' , family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto `v'

}


foreach v of varlist  facility_type {
glm retain12_24 	ib2.`v' , family(Poisson) link(identity) cformat(%6.4f) vce(cluster identifier)


est sto `v'

}

*Appending all bivariate models for each trial

appendmodels sixmmd age_first_cat gender_cat  dur_on_art_cat facility_type who_stage_recode  region1
est sto bivar_models_12mths_pooled


*Multivariate models for each trial
glm retain12_24 	i.sixmmd i.age_first_cat i.gender_cat   i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 , family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto mvar_model_12mths_pooled 




*Table exports 


esttab bivar_models_12mths_pooled mvar_model_12mths_pooled  using Table_ARD_12mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide



*********************Pooled 24 months *********************

*Bivariate models

foreach v of varlist  sixmmd age_first_cat gender_cat   dur_on_art_cat who_stage_recode  region1{
glm retain24_36	i.`v' i.trial_no, family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto `v'

}


foreach v of varlist  facility_type {
glm retain24_36	ib2.`v' i.trial_no, family(Poisson) link(identity) cformat(%6.4f) vce(cluster identifier)


est sto `v'

}

*Appending all bivariate models for each trial

appendmodels sixmmd age_first_cat gender_cat  dur_on_art_cat facility_type who_stage_recode  region1
est sto bivar_models_24mths_pooled


*Multivariate models for each trial
glm retain24_36	i.sixmmd i.age_first_cat i.gender_cat   i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 i.trial_no, family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto mvar_model_24mths_pooled 




*Table exports 


esttab bivar_models_24mths_pooled mvar_model_24mths_pooled  using Table_ARD_24mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 24 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide



*******************************************************
*Startified analysis 
*******************************************************
*Age 

*12 months retentin 
*bivariate models

forvalues i=1/4{
glm retain12_24  i.sixmmd_index if age_first_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto age_first_cat_`i'

}




*Appending all bivariate models for each trial

appendmodels age_first_cat_1  age_first_cat_2  age_first_cat_3  age_first_cat_4
est sto bivar_models_12mths_pooled

esttab bivar_models_12mths_pooled  using Table_stratified_age_biv_CRD_12mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted  estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide

*Multivariate models for each trial
forvalues i=1/4{
glm retain12_24 	i.sixmmd_index i.gender_cat   i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 if age_first_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)
est sto age_first_cat_`i'
}
appendmodels age_first_cat_1  age_first_cat_2  age_first_cat_3  age_first_cat_4
est sto mvar_model_12mths_pooled 
esttab mvar_model_12mths_pooled  using Table_stratified_age_multi_ARD_12mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide


 *24months retention 

forvalues i=1/4{
glm retain24_36 i.sixmmd_index if age_first_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto age_first_cat_`i'

}




*Appending all bivariate models for each trial

appendmodels age_first_cat_1  age_first_cat_2  age_first_cat_3  age_first_cat_4
est sto bivar_models_24mths_pooled

esttab bivar_models_24mths_pooled  using Table_stratified_age_biv_CRD_24mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted  estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide

*Multivariate models for each trial
forvalues i=1/4{
glm retain24_36 	i.sixmmd_index i.gender_cat   i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 if age_first_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)
est sto age_first_cat_`i'
}
appendmodels age_first_cat_1  age_first_cat_2  age_first_cat_3  age_first_cat_4
est sto mvar_model_24mths_pooled 
esttab mvar_model_24mths_pooled  using Table_stratified_age_multi_ARD_24mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide


 *Sex

*12 months retentin 
*bivariate models

forvalues i=1/2{
glm retain12_24  i.sixmmd_index if gender_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto gender_cat_`i'

}




*Appending all bivariate models for each trial

appendmodels gender_cat_1  gender_cat_2  
est sto bivar_models_12mths_pooled

esttab bivar_models_12mths_pooled  using Table_stratified_sex_biv_CRD_12mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted  estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide

*Multivariate models for each trial
forvalues i=1/2{
glm retain12_24 	i.sixmmd_index i.age_first_cat  i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 if gender_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)
est sto gender_cat_`i'
}
appendmodels gender_cat_1  gender_cat_2  
est sto mvar_model_12mths_pooled 
esttab mvar_model_12mths_pooled  using Table_stratified_sex_multi_ARD_12mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide


 *24months retention 

forvalues i=1/2{
glm retain24_36 i.sixmmd_index if gender_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)

est sto gender_cat_`i'

}




*Appending all bivariate models for each trial

appendmodels gender_cat_1  gender_cat_2 
est sto bivar_models_24mths_pooled

esttab bivar_models_24mths_pooled  using Table_stratified_sex_biv_CRD_24mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted  estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide

*Multivariate models for each trial
forvalues i=1/2{
glm retain24_36 	i.sixmmd_index i.age_first_cat   i.dur_on_art_cat ib2.facility_type i.who_stage_recode  i.region1 if gender_cat==`i', family(Poisson) link(identity) cformat(%6.4f)  vce(cluster identifier)
est sto gender_cat_`i'
}
appendmodels gender_cat_1  gender_cat_2  
est sto mvar_model_24mths_pooled 
esttab mvar_model_24mths_pooled  using Table_stratifiedsex_multi_ARD_24mths_pooled.csv, replace b ci compress noconstant   nostar  label  ///
title(Table 2 Unadjusted and adjusted estimates of 12 months retention in care among eligible HIV patients offered 6MMD tretment model between Oct 2019 and March 2020 in Malawi) ///
mtitles ( "Crude" "Adjusted") wide

 
 
*******************************************************
* END
*******************************************************
