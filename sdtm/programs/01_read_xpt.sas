/********************************************************************
 * 程序：01_read_xpt.sas
 * 目的：读取已上传的 SDTM XPT 文件，查看数据结构
 * 平台：SAS OnDemand for Academics
 * 使用宏循环，仅输出变量清单（抑制 proc contents 冗余表）
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;
%let doms = dm ae lbch;

%macro load_and_view(doms=);
    %local i domain n;
    %let n = %sysfunc(countw(&doms));

    /* 批量导入 XPT → WORK */
    %do i = 1 %to &n;
        %let domain = %scan(&doms, &i);
        libname src xport "&root/&domain..xpt";
        proc copy in=src out=work;
        run;
        libname src clear;
    %end;

    /* 变量清单（ods select 只输出 Variables 表） */
    %do i = 1 %to &n;
        %let domain = %scan(&doms, &i);

        ods select Variables;
        proc contents data=work.&domain order=varnum;
            title "%upcase(&domain) 域变量清单";
        run;
        ods select all;   /* 重置，否则影响后续 proc */
    %end;

    /* 查看前 5 行（改 output 数据集避免 reopen） */
    %do i = 1 %to &n;
        %let domain = %scan(&doms, &i);

        title "%upcase(&domain) 前 5 行";
        proc print data=work.&domain(obs=5);
        run;
    %end;
%mend;

%load_and_view(doms=&doms);

title;
