/********************************************************************
 * 程序：05_adae.sas
 * 目的：从 SDTM AE + ADSL 派生 ADAE
 * 输入：ae.xpt, adsl.xpt
 * 输出：adae.xpt
 * 平台：SAS OnDemand for Academics
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

/* 读取 AE */
libname src xport "&root/ae.xpt";
proc copy in=src out=work;
run;
libname src clear;

/* 先删除旧数据再重命名 */
proc datasets lib=work nolist;
    delete ae_in / mt=data;
    change ae = ae_in;
run;

/* 读取 ADSL */
libname src xport "&root/adsl.xpt";
proc copy in=src out=work;
run;
libname src clear;

proc datasets lib=work nolist;
    delete adsl_in / mt=data;
    change adsl = adsl_in;
run;

/* 合并 AE + ADSL */
proc sql;
    create table adae as
    select 
        a.*,
        b.TRTSDT,
        b.TRTEDT,
        b.ARM,
        b.ARMCD
    from work.ae_in a
    left join work.adsl_in b
    on a.USUBJID = b.USUBJID;
quit;

/* ADAE 核心派生 */
data work.adae;
    set work.adae;

    if AESTDTC ne "" then AESTDT = input(AESTDTC, IS8601DA.);
    if AEENDTC ne "" then AEENDT = input(AEENDTC, IS8601DA.);

    if AESTDT ne . and TRTSDT ne . then do;
        if AESTDT >= TRTSDT then ASTDY = AESTDT - TRTSDT + 1;
        else                    ASTDY = AESTDT - TRTSDT;
    end;

    if AEENDT ne . and TRTSDT ne . then do;
        if AEENDT >= TRTSDT then AEENDY = AEENDT - TRTSDT + 1;
        else                    AEENDY = AEENDT - TRTSDT;
    end;

    if TRTSDT ne . then do;
        if (AESTDT >= TRTSDT or AESTDT = .) and 
           (AESTDT <= TRTEDT + 30 or TRTEDT = .) then TRTEMFL = "Y";
    end;

    if TRTEMFL = "Y" then ANL01FL = "Y";

    label
        AESTDT  = "Analysis Start Date"
        AEENDT  = "Analysis End Date"
        ASTDY   = "Study Day of Start"
        AEENDY  = "Study Day of End"
        TRTSDT  = "Date of First Exposure to Treatment"
        TRTEDT  = "Date of Last Exposure to Treatment"
        TRTEMFL = "Treatment Emergent Flag"
        ANL01FL = "Analysis Flag 01";

    keep STUDYID DOMAIN USUBJID AESEQ AETERM AEDECOD AEBODSYS
         AESEV AESER
         AESTDTC AEENDTC AESTDT AEENDT ASTDY AEENDY
         TRTSDT TRTEDT TRTEMFL ANL01FL
         ARM ARMCD;
run;

/* 输出 XPT */
libname xptout xport "&root/adae.xpt";
proc copy in=work out=xptout;
    select adae;
run;
libname xptout clear;

/* 验证 */
proc freq data=work.adae;
    tables TRTEMFL * ANL01FL / missing;
    title "ADAE 治疗突发标志验证";
run;

proc print data=work.adae(obs=10);
    var USUBJID AETERM AESTDTC AESTDT ASTDY TRTSDT TRTEMFL;
    title "ADAE 前 10 行";
run;

title;
