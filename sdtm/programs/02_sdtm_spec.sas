/********************************************************************
 * 程序：02_sdtm_spec.sas
 * 目的：从 XPT 提取变量元数据，导出为 CSV 用于制作 Specification
 * 输入：dm.xpt, ae.xpt, lbch.xpt（通过 &doms 列表配置）
 * 输出：spec_dm.csv, spec_ae.csv, spec_lbch.csv
 * 1. 宏循环批量处理，增删域只需改 &doms 一行
 * 2. 校验 XPT 是否存在，避免空文件报错
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;
%let doms = dm ae lbch;   /* 需要提取的域，空格分隔，增删即可 */

/* 宏：提取单个域的变量清单 */
%macro extract_spec(domain=);
    /* 校验：XPT 文件是否存在 */
    %if %sysfunc(fileexist("&root/&domain..xpt")) = 0 %then %do;
        %put WARNING: XPT file not found: &root/&domain..xpt -- skipped;
        %return;
    %end;

    libname src xport "&root/&domain..xpt";
    proc copy in=src out=work;
    run;
    libname src clear;

    proc sql;
        create table spec_&domain as
        select 
            "&domain"      as Dataset   length=8,
            name            as Variable  length=32,
            label           as Label     length=200,
            type            as Type      length=4,
            length          as Len,
            format                       length=32,
            ""              as Origin    length=10,
            ""              as Mapping   length=200
        from dictionary.columns
        where libname='WORK' and memname=upcase("&domain")
        order by varnum;
    quit;

    proc export data=spec_&domain
        outfile="&root/spec_&domain..csv"
        dbms=csv replace;
    run;

    proc print data=spec_&domain noobs;
        title "&domain 域变量清单";
    run;
%mend;

/* 主程序：循环遍历域列表 */
%macro process_all(doms=);
    %local i domain n;
    %let n = %sysfunc(countw(&doms));

    %do i = 1 %to &n;
        %let domain = %scan(&doms, &i);
        %extract_spec(domain=&domain);
    %end;
%mend;

%process_all(doms=&doms);

title;
