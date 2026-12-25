# The improvement

The report is [../IMPROVEMENT-REPORT.md](../IMPROVEMENT-REPORT.md).

- `code/run_all.R`: the one command, `Rscript code/run_all.R <inputs folder>`. `code/estimator.R`: weighted least squares and two-stage least
  squares with errors clustered by state. `code/models.R`: the 40 regressions. `code/read_log.R`: reads the authors' log.
- `test/printed_tables.tsv`: the numbers of Tables 3 to 6 as printed.
- `inputs/SOURCES.tsv`: the files to download, with addresses and checksums.
- `log/`: what was fixed before the first run, and the planted errors.
- `out/`: the checks, the choices, Table 5 from our run, and the comparisons with the log and with print. The program also writes
  `out/coefficients_against_log.tsv`, which is not kept here.
