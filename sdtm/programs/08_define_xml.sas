/********************************************************************
 * 程序：08_define_xml.sas
 * 目的：使用 definexml_v1 宏生成 SDTM Define-XML 2.0
 * 前置：需先上传 definexml_v1.sas、definexml_v1_attributes_for.sas、
 *       define2-0-0.xsl 到 SAS OnDemand programs/ 文件夹
 * 输出：define.xml
 * 平台：SAS OnDemand for Academics
 * 改进：使用管道分隔符（|）输入，避免固定宽度对齐问题
 ********************************************************************/

%let root = /home/u64543503/cdisc_data;

/* 引入 definexml 宏 */
%include "&root/programs/definexml_v1_attributes_for.sas";
%include "&root/programs/definexml_v1.sas";

/* ========================================================
   1. HEADER
   ======================================================== */
DATA header;
    %definexml_v1_attributes_for(header);
    fileoid          = "CDISCPilot-SDTM-defineXML-2.0";
    studyoid         = "CDISCPILOT01";
    studyname        = "CDISC Pilot 01";
    studydescription = "Alzheimer Disease Phase II/III Study of Xanomeline Transdermal Patch";
    protocolname     = "CDISC Pilot 01 Protocol";
    standard         = "SDTM-IG";
    version          = "3.2";
    schemalocation   = "http://www.cdisc.org/ns/odm/v1.3";
    stylesheet       = "define2-0-0.xsl";
    originator       = "CDISCPilot-Sim";
    OUTPUT;
RUN;

/* ========================================================
   2. DATASETS（管道分隔）
   ======================================================== */
DATA datasets;
    %definexml_v1_attributes_for(datasets);
    INFILE DATALINES4 DLM='|' DSD;
    INPUT DOMAIN $ DESCRIPTION $ CLASS $ STRUCTURE $ PURPOSE $ ARCHIVELOCATION $ REPEATING $ ISREFERENCEDATA $ COMMENT $ ORDID;
    DATALINES4;
DM|Demographics|SPECIAL PURPOSE|One record per subject|Tabulation|dm|No|No||1
AE|Adverse Events|EVENTS|One record per AE|Tabulation|ae|Yes|No||2
LBCH|Laboratory Chemistry|FINDINGS|One record per lab test|Tabulation|lbch|Yes|No||3
;;;;
RUN;

/* ========================================================
   3. VARIABLES（管道分隔）
   ======================================================== */
DATA variables;
    %definexml_v1_attributes_for(variables);
    INFILE DATALINES4 DLM='|' DSD;
    INPUT DOMAIN $ VARNUM VARIABLE $ LABEL $ KEYSEQUENCE TYPE $ LENGTH SIGNIFICANTDIGITS ORIGIN $ CRFPAGE $ PREDECESSOR $ DISPLAYFORMAT $ COMPUTATIONMETHODOID $ CODELISTNAME $ MANDATORY $ VALUELISTOID $ COMMENT $;
    DATALINES4;
DM|1|STUDYID|Study Identifier|.|text|12|.|Assigned|||$12.|||Yes||
DM|2|DOMAIN|Domain Abbreviation|.|text|2|.|Assigned|||$2.|||Yes||
DM|3|USUBJID|Unique Subject Identifier|1|text|30|.|Derived|||$30.|||Yes||
DM|4|SUBJID|Subject Identifier|.|text|4|.|CRF|||$4.|||Yes||
DM|5|SITEID|Study Site Identifier|.|text|3|.|CRF|||$3.|||Yes||
DM|6|AGE|Age|.|float|8|.|CRF|||8.|||Yes||
DM|7|AGEU|Age Units|.|text|5|.|Assigned|||$5.|||Yes||
DM|8|SEX|Sex|.|text|1|.|CRF|||$1.||SEX|Yes||
DM|9|RACE|Race|.|text|32|.|CRF|||$32.||RACE|Yes||
DM|10|ETHNIC|Ethnicity|.|text|22|.|CRF|||$22.||ETHNIC|Yes||
DM|11|ARMCD|Planned Arm Code|.|text|8|.|Protocol|||$8.|||Yes||
DM|12|ARM|Description of Planned Arm|.|text|20|.|Protocol|||$20.|||Yes||
DM|13|ACTARMCD|Actual Arm Code|.|text|8|.|Derived|||$8.|||Yes||
DM|14|ACTARM|Description of Actual Arm|.|text|20|.|Derived|||$20.|||Yes||
DM|15|COUNTRY|Country|.|text|3|.|Assigned|||$3.|||Yes||
DM|16|RFSTDTC|Subject Reference Start Date|.|text|10|.|Derived|||$10.|||Yes||
DM|17|RFENDTC|Subject Reference End Date|.|text|10|.|Derived|||$10.|||Yes||
DM|18|DTHDTC|Date of Death|.|text|10|.|Derived|||$10.|||No||
DM|19|DTHFL|Subject Death Flag|.|text|1|.|Derived|||$1.|MT.DER.DTHFL|NY|No||
AE|1|STUDYID|Study Identifier|.|text|12|.|Assigned|||$12.|||Yes||
AE|2|DOMAIN|Domain Abbreviation|.|text|2|.|Assigned|||$2.|||Yes||
AE|3|USUBJID|Unique Subject Identifier|1|text|11|.|Derived|||$11.|||Yes||
AE|4|AESEQ|Sequence Number|.|integer|8|.|Assigned|||8.|||Yes||
AE|5|AETERM|Reported Term|.|text|200|.|CRF|||$200.|||Yes||
AE|6|AEDECOD|Dictionary-Derived Term|.|text|200|.|Derived|||$200.|MT.DER.AEDECOD|MEDDRA|Yes||
AE|7|AEBODSYS|Body System or Organ Class|.|text|200|.|Derived|||$200.|||Yes||
AE|8|AESEV|Severity|.|text|20|.|CRF|||$20.||AESEV|Yes||
AE|9|AESER|Serious Event|.|text|2|.|CRF|||$2.||NY|Yes||
AE|10|AESTDTC|Start Date/Time|.|text|16|.|CRF|||$16.|||Yes||
AE|11|AEENDTC|End Date/Time|.|text|16|.|CRF|||$16.|||No||
LBCH|1|STUDYID|Study Identifier|.|text|12|.|Assigned|||$12.|||Yes||
LBCH|2|DOMAIN|Domain Abbreviation|.|text|2|.|Assigned|||$2.|||Yes||
LBCH|3|USUBJID|Unique Subject Identifier|1|text|11|.|Derived|||$11.|||Yes||
LBCH|4|LBSEQ|Sequence Number|.|integer|8|.|Assigned|||8.|||Yes||
LBCH|5|LBTESTCD|Lab Test Short Name|.|text|8|.|CRF|||$8.|||Yes||
LBCH|6|LBTEST|Lab Test Name|.|text|40|.|CRF|||$40.|||Yes||
LBCH|7|LBCAT|Category for Lab Test|.|text|10|.|Assigned|||$10.|||Yes||
LBCH|8|LBORRES|Result in Original Units|.|text|5|.|CRF|||$5.|||Yes||
LBCH|9|LBORRESU|Original Units|.|text|7|.|CRF|||$7.|||Yes||
LBCH|10|LBSTRESC|Result in Std Format|.|text|8|.|Derived|||$8.|||Yes||
LBCH|11|LBSTRESN|Numeric Result|.|float|8|.|Derived|||8.|||Yes||
LBCH|12|LBSTRESU|Standard Units|.|text|7|.|Assigned|||$7.|||Yes||
LBCH|13|LBNRIND|Reference Range Indicator|.|text|8|.|Derived|||$8.||LBNRIND|Yes||
LBCH|14|LBBLFL|Baseline Flag|.|text|1|.|Derived|||$1.||NY|Yes||
LBCH|15|VISITNUM|Visit Number|.|integer|8|.|Assigned|||8.|||Yes||
LBCH|16|VISIT|Visit Name|.|text|20|.|Assigned|||$20.|||Yes||
LBCH|17|LBDTC|Date/Time of Collection|.|text|16|.|CRF|||$16.|||Yes||
LBCH|18|LBDY|Study Day of Collection|.|float|8|.|Derived|||8.|||No||
;;;;
RUN;

/* ========================================================
   4. CODELISTS（管道分隔）
   ======================================================== */
DATA codes;
    %definexml_v1_attributes_for(codes);
    INFILE DATALINES4 DLM='|' DSD;
    INPUT CODELISTNAME $ CODELISTLABEL $ RANK CODE $ CODEDVALUE $ EXTENDEDVALUE_NY $ TRANSLATED $ TYPE $ CODELISTDICTIONARY $ CODELISTVERSION $ DECODED $ OID_POSTFIX $;
    DATALINES4;
SEX|Sex|1||M|N|Male|text||||
SEX|Sex|2||F|N|Female|text||||
RACE|Race|1||WHITE|N|White|text||||
RACE|Race|2||BLACK|N|Black or African American|text||||
RACE|Race|3||ASIAN|N|Asian|text||||
RACE|Race|4||OTHER|N|Other|text||||
ETHNIC|Ethnicity|1||HISPANIC|N|Hispanic or Latino|text||||
ETHNIC|Ethnicity|2||NOTHISP|N|Not Hispanic or Latino|text||||
NY|Yes/No|1||Y|N|Yes|text||||
NY|Yes/No|2||N|N|No|text||||
AESEV|Severity|1||MILD|N|Mild|text||||
AESEV|Severity|2||MODERATE|N|Moderate|text||||
AESEV|Severity|3||SEVERE|N|Severe|text||||
LBNRIND|Reference Range Indicator|1||LOW|N|Low|text||||
LBNRIND|Reference Range Indicator|2||NORMAL|N|Normal|text||||
LBNRIND|Reference Range Indicator|3||HIGH|N|High|text||||
;;;;
RUN;

/* ========================================================
   5. METHODS（管道分隔）
   ======================================================== */
DATA methods;
    %definexml_v1_attributes_for(methods);
    INFILE DATALINES4 DLM='|' DSD;
    INPUT COMPUTATIONMETHODOID $ COMPUTATIONMETHODNAME $ COMPUTATIONMETHODTYPE $ DESCRIPTION $ PDFLEAF $ PDFPAGE $ PDFDESTINATION $;
    DATALINES4;
MT.DER.DTHFL|Death Flag Derivation|Computation|If DTHDTC is not blank then DTHFL='Y'||||
MT.DER.AEDECOD|MedDRA AE Term Coding|Computation|AE terms are coded using MedDRA dictionary||||
;;;;
RUN;

/* ========================================================
   6. 空数据集
   ======================================================== */
DATA dummy_valuelevel;
    %definexml_v1_attributes_for(valuelevel);
    stop;
RUN;

DATA dummy_comment;
    %definexml_v1_attributes_for(comments);
    stop;
RUN;

DATA dummy_docs;
    %definexml_v1_attributes_for(documents);
    pdfleaf      = "LF.blank";
    pdflink      = "";
    pdftitle     = "Placeholder";
    annotatedcrf = 0;
    OUTPUT;
RUN;

/* ========================================================
   7. 生成 Define-XML
   ======================================================== */
%definexml_v1(
    outfile          = &root/define.xml
  , indat_header     = header
  , indat_datasets   = datasets
  , indat_variables  = variables
  , indat_valuelevel = dummy_valuelevel
  , indat_codes      = codes
  , indat_methods    = methods
  , indat_comment    = dummy_comment
  , indat_documents  = dummy_docs);

%put NOTE: Define-XML written to &root/define.xml;
