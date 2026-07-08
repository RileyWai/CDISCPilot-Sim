/********************************************************************
 * 程序：06_t_dm.sas — Table 1: 人口学与基线特征
 * 输入：adsl.xpt
 * 输出：table-01-demographics.rtf
 * 组间比较 P 值（ANOVA / Chi-square）
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

libname src xport "&root/adsl.xpt";
proc copy in=src out=work;
run;
libname src clear;

/* 治疗组排序变量 */
data adsl2;
    set work.adsl;
    where SAFFL = "Y";           /* 安全人群 */
    if ARM = "Placebo"              then trtord = 1;
    else if ARM = "Xanomeline Low Dose"  then trtord = 2;
    else if ARM = "Xanomeline High Dose" then trtord = 3;
run;

/* 各治疗组例数 */
proc sql noprint;
    select count(distinct USUBJID) into :n1 trimmed
    from adsl2 where trtord = 1;
    select count(distinct USUBJID) into :n2 trimmed
    from adsl2 where trtord = 2;
    select count(distinct USUBJID) into :n3 trimmed
    from adsl2 where trtord = 3;
    select count(distinct USUBJID) into :nt trimmed
    from adsl2;
quit;

ods rtf file="&root/table-01-demographics.rtf";

title1 "CDISCPilot-Sim";
title2 "Table 1: Demographic and Baseline Characteristics";
title3 "Safety Population";

/* ============================================================
   Part A: 连续变量 — 年龄（ANOVA P 值）
   ============================================================ */
proc anova data=adsl2;
    class trtord;
    model AGE = trtord;
    ods output ModelANOVA = anova_p(keep=ProbF rename=(ProbF=p_age));
run;

data _null_;
    set anova_p;
    call symputx('p_age', put(p_age, pvalue6.4));
run;

proc means data=adsl2 n mean std min max;
    class trtord;
    var AGE;
    title4 "Age (years)";
    footnote1 "P-value from one-way ANOVA = &p_age";
run;

/* ============================================================
   Part B: 分类变量 — 性别（Chi-square P 值）
   ============================================================ */
proc freq data=adsl2;
    tables trtord * SEX / chisq;
    ods output ChiSq = chisex(where=(statistic="卡方"));
run;

data _null_;
    set chisex;
    call symputx('p_sex', put(prob, pvalue6.4));
run;

proc freq data=adsl2;
    tables trtord * SEX / nocol nopercent;
    title4 "Sex";
    footnote1 "P-value from Chi-square test = &p_sex";
run;

/* ============================================================
   Part C: 分类变量 — 种族（Chi-square P 值）
   ============================================================ */
proc freq data=adsl2;
    tables trtord * RACE / chisq fisher;
    ods output ChiSq = chirac(where=(statistic="卡方"));
run;

data _null_;
    set chirac;
    call symputx('p_race', put(prob, pvalue6.4));
run;

proc freq data=adsl2;
    tables trtord * RACE / nocol nopercent;
    title4 "Race";
    footnote1 "P-value from Chi-square test = &p_race";
run;

/* ============================================================
   汇总脚注
   ============================================================ */
title4;
footnote1 "Note: N(Placebo) = &n1, N(Low Dose) = &n2, N(High Dose) = &n3, Total N = &nt";
footnote2 "P-values: Age by one-way ANOVA; Sex and Race by Chi-square test";

ods rtf close;
title;
footnote;
