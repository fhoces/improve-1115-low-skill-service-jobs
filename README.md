# Improvement of "The Growth of Low-Skill Service Jobs and the Polarization of the US Labor Market" (Autor and Dorn)

American Economic Review 103(5), 2013.

**What was improved, and how it was checked: see the report, [IMPROVEMENT-REPORT.md](IMPROVEMENT-REPORT.md).**

This repository holds one improvement made by the census of quantitative analyses of AI and the US economy. The authors posted their data,
their code and their log, but the code needs Stata. This work translates the 40 regressions of Tables 3, 4, 5 and 6 to R. Every coefficient
and standard error has the digits of the authors' log. Everything is in `improved/`. It holds none of the authors' files.

## Where to get the original materials

- **The paper**: https://doi.org/10.1257/aer.103.5.1553.
- **The authors' data, code and log** (public, no sign-in): https://www.ddorn.net/data/Autor-Dorn-LowSkillServices-FileArchive.zip, listed on
  https://www.ddorn.net/data.htm. Files and checksums: `improved/inputs/SOURCES.tsv`.
- **The journal's replication record**: https://doi.org/10.3886/E112652.

## Running

Download the archive. Put `workfile2012.dta` (folder `dta`) and `czone_analysis.log` (folder `log`) in one folder. Then, from the folder `improved/`:

```
Rscript code/run_all.R <the folder with the two files>
```

R with the package haven. It takes a few seconds. Two checks of the printed R squared say FAIL, as the report explains. They do not change the
exit code. The result of every check is in `improved/out/checks.txt`.
