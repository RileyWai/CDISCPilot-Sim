/********************************************************************
 * 程序：03_make_dm.sas
 * 目的：从"模拟原始受试者数据"生成 SDTM DM 域
 * 输入：dm.xpt
 * 输出：dm_output.xpt
 * 平台：SAS OnDemand for Academics
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

/* 读取 XPT，复制到 WORK */
libname src xport "&root/dm.xpt";
proc copy in=src out=work;
run;
libname src clear;

/* 改名为 dm_raw，避免和后面生成的 dm 冲突 */
proc datasets lib=work nolist;
    delete dm_raw / mt=data;
    change dm = dm_raw;
run;

/* 生成 SDTM DM */
data work.dm;
    set work.dm_raw;
	length USUBJID $30; 
    /* 2.1 Assigned 变量 */
    STUDYID = "CDISCPILOT01";
    DOMAIN  = "DM";
    COUNTRY = "USA";
    AGEU    = "YEARS";

    /*  Derived 变量 */
    /* 唯一受试者 ID：实际项目中由 STUDYID-SITEID-SUBJID 拼接而成。
       本模拟项目中保留原始 TDF 的 USUBJID，确保与 AE 等域匹配。 */
    /* USUBJID 已来自 dm_raw，此处不重新赋值 */
    
    if DTHDTC ne "" then DTHFL = "Y";
    else                 DTHFL = "";
    
    ACTARMCD = ARMCD;
    ACTARM   = ARM;
    
    DMDTC = RFICDTC;
    
    if DMDTC ne "" and RFSTDTC ne "" then do;
        DMDY = input(DMDTC, IS8601DA.) - input(RFSTDTC, IS8601DA.);
        if DMDY >= 0 then DMDY = DMDY + 1;
    end;

    /* 2.3 Label */
    label
        STUDYID  = "Study Identifier"
        DOMAIN   = "Domain Abbreviation"
        USUBJID  = "Unique Subject Identifier"
        SUBJID   = "Subject Identifier for the Study"
        SITEID   = "Study Site Identifier"
        AGE      = "Age"
        AGEU     = "Age Units"
        SEX      = "Sex"
        RACE     = "Race"
        ETHNIC   = "Ethnicity"
        ARMCD    = "Planned Arm Code"
        ARM      = "Description of Planned Arm"
        ACTARMCD = "Actual Arm Code"
        ACTARM   = "Description of Actual Arm"
        COUNTRY  = "Country"
        RFSTDTC  = "Subject Reference Start Date/Time"
        RFENDTC  = "Subject Reference End Date/Time"
        RFXSTDTC = "Date/Time of First Study Treatment"
        RFXENDTC = "Date/Time of Last Study Treatment"
        RFICDTC  = "Date/Time of Informed Consent"
        RFPENDTC = "Date/Time of End of Participation"
        DTHDTC   = "Date/Time of Death"
        DTHFL    = "Subject Death Flag"
        DMDTC    = "Date/Time of Collection"
        DMDY     = "Study Day of Collection";

    keep STUDYID DOMAIN USUBJID SUBJID SITEID
         AGE AGEU SEX RACE ETHNIC
         ARMCD ARM ACTARMCD ACTARM
         COUNTRY
         RFSTDTC RFENDTC RFXSTDTC RFXENDTC
         RFICDTC RFPENDTC
         DTHDTC DTHFL
         DMDTC DMDY;
run;

/* ：输出 XPT */
libname xptout xport "&root/dm_output.xpt";
proc copy in=work out=xptout;
    select dm;
run;
libname xptout clear;

/* 验证 */
libname check xport "&root/dm_output.xpt";
proc copy in=check out=work;
run;
libname check clear;

proc contents data=work.dm order=varnum;
    title "生成后的 DM 域变量验证";
run;

proc print data=work.dm(obs=10);
    title "生成后的 DM 域前 10 行";
run;

title;
