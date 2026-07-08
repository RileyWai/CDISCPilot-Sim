/********************************************************************
 * 程序：07_t_ae.sas — Table 2: 不良事件汇总
 * 输入：adae.xpt, adsl.xpt
 * 输出：table-02-ae-summary.rtf
 *   1. 宽表格式：SOC/PT | 安慰剂 (N=xx) | 低剂量 (N=xx) | 高剂量 (N=xx)
 *   2. 发生率 n (%) 格式
 *   3. 严重 AE / 重度 AE 分层
 *   4. Fisher 精确检验 P 值
 *   5. 表格底部注释
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

/* ====== 读取 ADSL ====== */
libname src xport "&root/adsl.xpt";
proc copy in=src out=work;
run;
libname src clear;

data adsl;
    set work.adsl;
    where SAFFL = "Y";
    if ARM = "Placebo"              then trtord = 1;
    else if ARM = "Xanomeline Low Dose"  then trtord = 2;
    else if ARM = "Xanomeline High Dose" then trtord = 3;
    keep USUBJID ARM trtord;
run;

/* 各治疗组例数 */
proc sql noprint;
    select count(*) into :n1 from adsl where trtord = 1;
    select count(*) into :n2 from adsl where trtord = 2;
    select count(*) into :n3 from adsl where trtord = 3;
quit;
%put NOTE: N1=&n1 N2=&n2 N3=&n3;

/* ====== 读取 ADAE（仅 TRTEMFL=Y） ====== */
libname src xport "&root/adae.xpt";
proc copy in=src out=work;
run;
libname src clear;

data adae;
    set work.adae;
    where TRTEMFL = "Y";
    keep USUBJID AEBODSYS AEDECOD AESER AESEV;
run;

/* ====== 构建层级分析数据集 ====== */
/* 每个受试者 × SOC */
proc sql;
    create table soc_subj as
    select distinct a.USUBJID, a.trtord, a.ARM, b.AEBODSYS as soc
    from adsl a
    left join adae b on a.USUBJID = b.USUBJID;
quit;

/* 每个受试者 × PT */
proc sql;
    create table pt_subj as
    select distinct a.USUBJID, a.trtord, a.ARM, b.AEBODSYS as soc, b.AEDECOD as pt
    from adsl a
    left join adae b on a.USUBJID = b.USUBJID;
quit;

/* ====== 整体汇总（基于去重受试者） ====== */

/* Any TEAE — 每个受试者只计一次 */
proc sql;
    create table any_subj as
    select distinct USUBJID, trtord from soc_subj where soc is not missing;
quit;
proc sql;
    create table t_anyteae as
    select "Any TEAE" as label_n length=200, 1 as ord,
           sum(trtord=1) as cnt1, sum(trtord=2) as cnt2, sum(trtord=3) as cnt3
    from any_subj;
quit;
quit;

/* Serious AE */
proc sql;
    create table t_ser_subj as
    select distinct a.USUBJID, a.trtord
    from adsl a inner join adae b
    on a.USUBJID = b.USUBJID and b.AESER = "Y";
quit;
proc sql;
    create table t_ser as
    select "  Serious TEAE" as label_n length=200, 2 as ord,
           sum(trtord=1) as cnt1, sum(trtord=2) as cnt2, sum(trtord=3) as cnt3
    from t_ser_subj;
quit;

/* Severe AE */
proc sql;
    create table t_sev_subj as
    select distinct a.USUBJID, a.trtord
    from adsl a inner join adae b
    on a.USUBJID = b.USUBJID and upcase(b.AESEV) = "SEVERE";
quit;
proc sql;
    create table t_sev as
    select "  Severe TEAE" as label_n length=200, 3 as ord,
           sum(trtord=1) as cnt1, sum(trtord=2) as cnt2, sum(trtord=3) as cnt3
    from t_sev_subj;
quit;

/* SOC 层级 */
proc sql;
    create table t_soc as
    select soc as label_n length=200, 10 as ord,
           sum(trtord=1 and soc is not missing) as cnt1,
           sum(trtord=2 and soc is not missing) as cnt2,
           sum(trtord=3 and soc is not missing) as cnt3
    from soc_subj
    where soc is not missing
    group by soc;
quit;

/* PT 层级 */
proc sql;
    create table t_pt as
    select pt as label_n length=200, 20 as ord,
           soc as soc_nm length=200,
           sum(trtord=1 and pt is not missing) as cnt1,
           sum(trtord=2 and pt is not missing) as cnt2,
           sum(trtord=3 and pt is not missing) as cnt3
    from pt_subj
    where pt is not missing and soc is not missing
    group by soc, pt;
quit;

/* ====== Fisher P 值（仅汇总行和 SOC 层级） ====== */

/* Any TEAE */
data tmp1; set soc_subj; anyfl = (soc ne ""); keep USUBJID trtord anyfl; run;
proc freq data=tmp1 noprint; tables trtord * anyfl / fisher;
    output out=_f1 fisher; run;
data f_all; set _f1; label_n = "Any TEAE"; xpval = xp2_fish; keep label_n xpval; run;

/* Serious TEAE */
data tmp2; merge adsl(in=a) t_ser_subj(in=b); by USUBJID;
    if a; serfl = b; keep USUBJID trtord serfl; run;
proc freq data=tmp2 noprint; tables trtord * serfl / fisher;
    output out=_f2 fisher; run;
data _f2; set _f2; label_n = "  Serious TEAE"; xpval = xp2_fish; keep label_n xpval; run;
data f_all; set f_all _f2; run;

/* Severe TEAE */
data tmp3; merge adsl(in=a) t_sev_subj(in=b); by USUBJID;
    if a; sevfl = b; keep USUBJID trtord sevfl; run;
proc freq data=tmp3 noprint; tables trtord * sevfl / fisher;
    output out=_f3 fisher; run;
data _f3; set _f3; label_n = "  Severe TEAE"; xpval = xp2_fish; keep label_n xpval; run;
data f_all; set f_all _f3; run;

/* SOC 层级 Fisher */
proc sql noprint;
    select distinct soc into :sl1-:sl999 from soc_subj where soc is not missing;
quit;
%let nsoc = &sqlobs;

%macro soc_fisher;
    %do i = 1 %to &nsoc;
        %let s = &&sl&i;
        data _ts; merge adsl soc_subj(in=b where=(soc="&s") keep=USUBJID soc); by USUBJID;
            if b then fl = 1; else fl = 0; keep USUBJID trtord fl; run;
        proc freq data=_ts noprint; tables trtord * fl / fisher;
            output out=_ff fisher; run;
        data _ff; set _ff; length label_n $200;
            label_n = "&s"; xpval = xp2_fish; keep label_n xpval; run;
        proc append base=f_soc data=_ff; run;
    %end;
%mend;
%if &nsoc > 0 %then %do;
    %soc_fisher;
%end;

/* 合并所有 Fisher P 值 */
data f_all2; set f_all f_soc; run;

/* ====== 合并所有统计行 ====== */
data ae_report;
    set t_anyteae t_ser t_sev t_soc t_pt;
    
    pct1 = put(cnt1/&n1*100, 5.1);
    pct2 = put(cnt2/&n2*100, 5.1);
    pct3 = put(cnt3/&n3*100, 5.1);
    
    length col1 col2 col3 $30;
    col1 = cats(put(cnt1,3.), " (", pct1, "%)");
    col2 = cats(put(cnt2,3.), " (", pct2, "%)");
    col3 = cats(put(cnt3,3.), " (", pct3, "%)");
    
    /* 层级标识：1=汇总 2=SOC 3=PT */
    if ord < 10 then do; sec = 1; label_dis = label_n; end;
    else if ord < 20 then do; sec = 2; label_dis = label_n; end;
    else do; sec = 3; label_dis = "  " || strip(label_n); end;
    
    keep label_n label_dis sec ord cnt1-cnt3 col1-col3;
run;

proc sort data=ae_report;
    by ord;
run;

/* 合并 P 值 */
proc sql;
    create table ae_final as
    select a.*, put(b.xpval, pvalue6.4) as pval_fmt
    from ae_report a
    left join f_all2 b on a.label_n = b.label_n
    order by a.ord;
quit;

data ae_final;
    set ae_final;
    if sec = 3 then pval_fmt = "";
    if missing(pval_fmt) then pval_fmt = "";
run;

/* ====== 输出 RTF ====== */
ods rtf file="&root/table-02-ae-summary.rtf";

title1 "CDISCPilot-Sim";
title2 j=l "Table 2: Summary of Treatment-Emergent Adverse Events";
title3 j=l "Safety Population" j=r "Page 1 of 1";

proc report data=ae_final nowd split='|' missing headline;
    column sec label_dis col1 col2 col3 pval_fmt;
    define sec        / order noprint;
    define label_dis  / display "System Organ Class|Preferred Term" width=50;
    define col1       / display "Placebo|(N=&n1)" width=22 style(column)=[asis=on just=center];
    define col2       / display "Low Dose|(N=&n2)" width=22 style(column)=[asis=on just=center];
    define col3       / display "High Dose|(N=&n3)" width=22 style(column)=[asis=on just=center];
    define pval_fmt   / display "P-value^a" width=10 style(column)=[just=center];

    compute label_dis;
        if sec = 1 then call define(_col_, "style", "style=[font_weight=bold]");
        if sec = 2 then call define(_col_, "style", "style=[font_weight=bold font_style=italic]");
    endcomp;

    compute after _page_;
        line " ";
        line "^a Fisher's exact test comparing proportion of subjects across 3 treatment groups.";
        line "TEAE = Treatment-Emergent Adverse Event; defined as any AE with onset date";
        line "      on or after first dose and within 30 days of last dose.";
        line "SOC = System Organ Class; PT = Preferred Term (MedDRA).";
        line "Percentages are based on the number of subjects in the Safety Population per treatment.";
    endcomp;
run;

ods rtf close;
title; footnote;
