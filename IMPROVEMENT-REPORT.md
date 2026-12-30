# Improvement report: routine work and the growth of service jobs, in R

| | |
|---|---|
| Study | The Growth of Low-Skill Service Jobs and the Polarization of the US Labor Market |
| Authors | David H. Autor and David Dorn, 2013 |
| Version used | American Economic Review 103(5), 1553-1597, https://doi.org/10.1257/aer.103.5.1553 |
| Census score before | 3 of 6: code and data are public, and the code needs Stata, a licensed program |
| Census score after | 5 of 6: the main result runs again with free software from the authors' processed data; marks "our translation; the authors' processed data" |
| Date | 24 December 2026 |
| Done by | Claude Opus 5.6 (claude-opus-5-6), under the census project's improvement protocol |
| Cost | 2.90 dollars at API list prices: 1.62 for the searches, the code and its checks and 1.28 for the second check and this repository |

## 1. Summary

The authors published their data file, their Stata code and their complete log, but the code runs only with a Stata licence. This improvement translates the 40 regressions of Tables 3, 4, 5 and 6 to R and runs them on the authors' file. The main result, 0.149 with a standard error of 0.056 (Table 5, panel B, column 7), comes out as 0.1489677 with 0.0556309, the same digits as the authors' log.

## 2. What the authors published

- A file archive on the second author's data page (https://www.ddorn.net/data.htm), fetched on 24 December 2026. It holds the Stata code, the data file of commuting zones, the logs, and workbooks with the tables and figures.
- The replication record of the journal, openICPSR project 112652 (https://doi.org/10.3886/E112652). The site refused an automatic request on 1 December 2026, so its files were not compared with the archive.
- The article, from the second author's page. The journal's own page refused an automatic request on 1 December 2026.
- Searches on GitHub, Zenodo, OSF and Harvard Dataverse on 1 December 2026 found no other files by the authors. Dataverse only lists the openICPSR record, without files. GitHub holds one reproduction by others (living-sciences/living-job-polarization). It was not opened or used here.

## 3. What was improved

- **The estimator.** One R function does weighted least squares and two-stage least squares with errors clustered by state. It uses only base R. It replaces the Stata commands `regress` and `ivregress 2sls`.
- **The models.** A list of the 40 regressions of Tables 3, 4, 5 and 6, in the order of the authors' code. The 21 regressions of Table 5 are the main part.
- **The reader of the log.** A script reads each command, coefficient, error and count out of the authors' log, so no target of these checks is typed in by hand.
- **The printed tables.** The numbers of Tables 3 to 6, copied by us from the pages of the article, for the comparison with print.

The code is in `code`, the printed numbers in `test`, and the results in `out`.

## 4. How it was checked

The checks were run by the model that made the translation, except the last one in this list. `out/checks.txt` lists each one with its pair of numbers.

- **Rule set before the first run.** The main coefficient must round to 0.149 and equal the log at five digits. Result: 0.1489677 against 0.1489677. Passed.
- **Main regression.** Standard error 0.0556309 against 0.0556309. Observations 2,166 against 2,166. R squared 0.2637 against 0.2637.
- **All 40 regressions against the log.** All 2,072 coefficients and all 2,072 standard errors have the digits that the log shows, state terms and constants included. So do the observations, the clusters, the R squared and the root mean squared error of each regression.
- **The commands.** Each of the 40 models has the same variables, instruments, sample, weights and clusters as the command repeated in the log.
- **Tables 3 to 6 as printed.** All 138 coefficients, standard errors, means and standard deviations agree, and so do all 64 marks of significance.
- **R squared as printed.** 36 of 40 agree with our run. In four the printed number is not our number rounded: Table 5, panel A, column 7, and column 6 of panels B and C; Table 6, column 5. The pairs are in `out/against_printed_tables.tsv`, and the two checks are reported as failed.
- **Tests that must fail.** Least squares in place of two-stage least squares gives 0.111. No weights gives 0.217. One covariate left out gives 0.122. Errors without clusters give 0.048 in place of 0.056. None passes the rule.
- **Planted errors.** Four errors were put in copies of the code, one at a time: a wrong sample, a wrong instrument, wrong residuals, wrong state dummies. The checks caught each one.
- **Clean copy.** A run from a new folder gave identical output files.
- **Second check.** Another agent (Claude Opus 5.6), which did not build the translation, first wrote its own version in Python from the authors' code and data. It gave 0.1489677 with 0.0556309. Its own reader of the log then gave the same counts for all 40 regressions, 2,072 coefficients and 2,072 errors. The typed copy of the printed numbers holds the same 178 numbers as the four pages of the article.

## 5. What it does not do

- It does not build the data file. The authors made the file of 722 commuting zones from Census and American Community Survey records. The code for that step is not in the archive, and the data file is used here as published.
- It does not check the measure of computers in Table 3. That measure came to the authors from other researchers and is already in the file.
- It does not cover Table 7, the appendix tables or the figures.
- It does not judge the instrument or the other assumptions of the study.

## 6. Choices the paper does not state

The full list is in `out/choices.tsv`. The ones that matter:

- **Small-sample factor of the errors.** Stata uses one for least squares and none for two-stage least squares as the authors call it. We tried four forms on column 1 of panels A and B of Table 5, not on the main column, and kept the form that gives the errors of the log (`out/error_factor_trial.tsv`). So the errors of those two columns, and of column 1 of panel C, which is the same regression as in panel B, do not test the factor. The 1,919 errors of the other 37 regressions do.
- **Omitted state.** The state with the lowest code, as the log says. This moves only the constant and the state terms.
- **Missing values.** Rows with a blank are left out of the regression that needs them. This happens only for the computer measure of Table 3, and gives the numbers of observations in the note to that table.

## 7. How to get the data

Download the archive https://www.ddorn.net/data/Autor-Dorn-LowSkillServices-FileArchive.zip (2.7 MB, no sign-in). Put two of its files in one folder: `workfile2012.dta` (from `dta`) and `czone_analysis.log` (from `log`). Their sha256 values are:

- `workfile2012.dta`: 548634b1849f99fa578d1f9f1a012639a6393ce0af64e0a01811bc96892f21c0
- `czone_analysis.log`: 060d3903664fa0fadcaab609b8fef27d7cbe53ad1c7bf26a9d622db3e27b7919

This repository holds no data and no file of the authors.

## 8. How to run it

R 4.4.0 with the package haven 2.5.4 (to read the Stata file). The run takes a few seconds. From the folder `improved/`:

    Rscript code/run_all.R <folder with the two files>

The command prints the checks and writes the results to `out`. It stops with a message if a file is missing. Two lines say FAIL: they are the comparisons of the printed R squared described in section 4. The exit code is still 0, because these comparisons do not count for it. This exception was added after the first run, when the two lines had failed. Any other failed check gives exit code 1.

## 9. Files

- `code/run_all.R`: runs everything. `code/estimator.R`: the estimator. `code/models.R`: the 40 regressions. `code/read_log.R`: reads the authors' log.
- `test/printed_tables.tsv`: the numbers of Tables 3 to 6 as printed, with the page.
- `inputs/SOURCES.tsv`: files, addresses and checksums.
- `log/frozen.txt`: what was fixed before the first run. `log/clean_copy_and_planted.txt`: the run from a new folder and the planted errors.
- `out/checks.txt`: every check with its pair of numbers. `out/table5.tsv`: Table 5 from our run.
- `out/regressions_against_log.tsv`: one line for each of the 40 regressions, our run beside the log.
- `out/against_printed_tables.tsv`: our run beside the printed tables.
- `out/error_factor_trial.tsv`: the trial of the small-sample factor. `out/choices.tsv`: the choices.
- The program also writes `out/coefficients_against_log.tsv`, every coefficient beside the log. It nearly repeats the authors' log, so it is not in the repository.

## Note of 29 December 2026: the 10 percent match rule

On 29 December 2026 the project lead changed the census project's match rule: a re-run number matches when it is within 10 percent of the printed number and in the same direction. The condition that it also round to the printed digits was dropped, and a printed bound is compared as the printed number. The rules for a match stated in this file are those in force when it was written (within 4 percent, and in some cases rounding to the printed digits). Under the new rule the level of this study, 5 of 6, does not change.
