/********************************************************************
 * 程序：04_adsl.sas
 * 目的：从 SDTM DM 派生 ADSL
 * 输入：dm_output.xpt
 * 输出：adsl.xpt
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

libname src xport "&root/dm_output.xpt";
proc copy in=src out=work;
run;
libname src clear;

/* 先删除旧数据再重命名 */
proc datasets lib=work nolist;
    delete dm_in / mt=data;
    change dm = dm_in;
run;

data adsl;
    set work.dm_in;

    TRTSDT = input(RFSTDTC, IS8601DA.);
    TRTEDT = input(RFENDTC, IS8601DA.);

    if TRTSDT ne . then SAFFL = "Y";
    else                SAFFL = "N";

    if TRTSDT ne . then FASFL = "Y";
    else                FASFL = "N";

    label
        STUDYID  = "Study Identifier"
        USUBJID  = "Unique Subject Identifier"
        SUBJID   = "Subject Identifier for the Study"
        SITEID   = "Study Site Identifier"
        AGE      = "Age (yr)"
        AGEU     = "Age Units"
        SEX      = "Sex"
        RACE     = "Race"
        ETHNIC   = "Ethnicity"
        ARMCD    = "Planned Arm Code"
        ARM      = "Description of Planned Arm"
        ACTARMCD = "Actual Arm Code"
        ACTARM   = "Description of Actual Arm"
        COUNTRY  = "Country"
        TRTSDT   = "Date of First Exposure to Treatment"
        TRTEDT   = "Date of Last Exposure to Treatment"
        SAFFL    = "Safety Population Flag"
        FASFL    = "Full Analysis Set Flag";

    keep STUDYID USUBJID SUBJID SITEID
         AGE AGEU SEX RACE ETHNIC
         ARMCD ARM ACTARMCD ACTARM
         COUNTRY
         TRTSDT TRTEDT SAFFL FASFL;
run;

libname xptout xport "&root/adsl.xpt";
proc copy in=work out=xptout;
    select adsl;
run;
libname xptout clear;

libname check xport "&root/adsl.xpt";
proc copy in=check out=work;
run;
libname check clear;

proc contents data=work.adsl order=varnum;
    title "ADSL 变量验证";
run;

proc freq data=work.adsl;
    tables ARM * SAFFL ARM * FASFL;
    title "ADSL 人群分布验证";
run;

title;
