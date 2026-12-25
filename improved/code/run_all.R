# Runs Tables 3, 4, 5 and 6 of Autor and Dorn (2013) on the authors' published file and checks every number.
# Use: Rscript code/run_all.R <inputs folder>
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Use: Rscript code/run_all.R <inputs folder>", call. = FALSE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])))
root <- dirname(here)
data_file <- file.path(args[1], "workfile2012.dta"); log_file <- file.path(args[1], "czone_analysis.log")
printed_file <- file.path(root, "test", "printed_tables.tsv")
for (f in c(data_file, log_file, printed_file)) if (!file.exists(f)) stop("Input missing: ", f, call. = FALSE)
if (!requireNamespace("haven", quietly = TRUE)) stop("The R package haven is needed.", call. = FALSE)
for (f in c("estimator.R", "models.R", "read_log.R")) source(file.path(here, f))
out <- file.path(root, "out"); dir.create(out, showWarnings = FALSE)

d <- as.data.frame(haven::zap_labels(haven::read_dta(data_file)))
codes <- sort(unique(d$statefip))
S <- paste0("_Istatefip_", codes[-1])                      # the lowest code is the omitted state
for (i in seq_along(S)) d[[S[i]]] <- as.numeric(d$statefip == codes[i + 1])

rows_of <- function(rule) with(d, eval(parse(text = rule)))
run <- function(m, form = if (m$iv) IV_FORM else "full", ...) {
  x <- unlist(lapply(m$x, function(v) if (v == "S") S else v))
  fit(d, m$y, x, endog = if (m$iv) RSH else character(0), iv = if (m$iv) IV else character(0),
      keep = rows_of(m$sample), form = form, ...)
}
find <- function(t, p, j) Filter(function(m) m$table == t && m$panel == p && m$column == j, models)[[1]]

checks <- character(0); failed <- 0; core_failed <- 0      # core: every check but the comparison of R squared with the printed page
say <- function(ok, what, pair, core = TRUE) {
  if (!isTRUE(ok)) { failed <<- failed + 1; if (core) core_failed <<- core_failed + 1 }
  checks <<- c(checks, sprintf("%s  %s: %s", if (isTRUE(ok)) "PASS" else "FAIL", what, pair))
}

logged <- read_log(log_file)
number <- function(t, p, j) which(vapply(models, function(m) m$table == t && m$panel == p && m$column == j, TRUE))

# 1. The factor of the clustered error, chosen on one regression of each kind that is not the main one.
trial <- NULL
for (case in list(list("regress", 5, "A", 1), list("ivregress", 5, "B", 1))) for (form in c("none", "g", "g_n", "full")) {
  k <- number(case[[2]], case[[3]], case[[4]]); r <- run(models[[k]], form = form)
  trial <- rbind(trial, data.frame(command = case[[1]], factor = form, errors = length(r$se),
                                   same_digits = sum(digits_off(r$se, logged[[k]]$se) <= 0.5 + 1e-6),
                                   error_ours = sprintf("%.7f", r$se[1]), error_log = logged[[k]]$se[1]))
}
write.table(trial, file.path(out, "error_factor_trial.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
best <- function(cmd) { t <- trial[trial$command == cmd, ]; t$factor[which.max(t$same_digits)] }
IV_FORM <- best("ivregress")
say(best("regress") == "full", "factor of the error in regress, Table 5 A column 1", paste("expected full, best", best("regress")))
t1 <- trial[trial$command == "ivregress" & trial$factor == IV_FORM, ]
say(t1$same_digits == t1$errors, "factor of the error in ivregress, Table 5 B column 1",
    sprintf("form %s, %d of %d errors with the digits of the log", IV_FORM, t1$same_digits, t1$errors))

# 2. All 40 regressions against the log.
all <- NULL; per <- NULL; res <- vector("list", length(models))
for (k in seq_along(models)) {
  m <- models[[k]]; g <- logged[[k]]; r <- res[[k]] <- run(m)
  words <- strsplit(sub("^(reg|regress|ivregress) ", "", g$command), "\\s+|(?=[(=)])|(?<=[(=)])", perl = TRUE)[[1]]
  words <- sub("\\[.*", "", words[nzchar(words)])
  cut <- which(words == "")[1]; if (is.na(cut)) cut <- grep("^aw$|timepwt48", words)[1]
  model_words <- sort(words[seq_len(cut - 1)])
  mark <- grep("^_Ist", words, value = TRUE)[1]
  rule <- trimws(sub(".*\\] if (.*), *cluster.*", "\\1", g$command))
  same_command <- identical(model_words, stata_text(m, mark)) && identical(gsub(" ", "", rule), gsub(" ", "", m$sample)) &&
    grepl("[aw=timepwt48]", g$command, fixed = TRUE) && grepl("cluster(statefip)", g$command, fixed = TRUE)
  if (length(g$name) != length(r$names) || !all(same_name(r$names, g$name))) stop("names differ from the log in regression ", k)
  a <- data.frame(table = m$table, panel = m$panel, column = m$column, variable = r$names, coefficient = r$coef, error = r$se,
                  log_coefficient = g$coef, log_error = g$se,
                  units_off_coefficient = digits_off(r$coef, g$coef), units_off_error = digits_off(r$se, g$se))
  all <- rbind(all, a)
  per <- rbind(per, data.frame(table = m$table, panel = m$panel, column = m$column, same_command = same_command, terms = nrow(a),
    n = r$n, n_log = g$n, left_out_for_blanks = r$left_out, clusters = r$clusters, clusters_log = g$clusters,
    r2 = r$r2, r2_log = g$r2, rmse = r$rmse, rmse_log = g$rmse,
    max_units_off_coefficient = max(a$units_off_coefficient), max_units_off_error = max(a$units_off_error)))
}
show <- all
show$coefficient <- sprintf("%.10f", all$coefficient); show$error <- sprintf("%.10f", all$error)
for (v in c("units_off_coefficient", "units_off_error")) show[[v]] <- sprintf("%.2f", all[[v]])
write.table(show, file.path(out, "coefficients_against_log.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
show <- per; for (v in c("r2", "rmse")) show[[v]] <- sprintf("%.8f", per[[v]])
for (v in grep("^max_", names(per), value = TRUE)) show[[v]] <- sprintf("%.2f", per[[v]])
write.table(show, file.path(out, "regressions_against_log.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

tol <- 0.5 + 1e-4       # half a unit of the last printed digit
main <- res[[number(5, "B", 7)]]; main_log <- logged[[number(5, "B", 7)]]
rule <- function(b) sprintf("%.3f", b) == printed_main && sprintf("%.5f", b) == sprintf("%.5f", as.numeric(main_log$coef[1]))

printed <- utils::read.delim(printed_file, colClasses = "character")
printed_main <- with(printed, value[table == "5" & panel == "B" & column == "7" & row == RSH & item == "coefficient"])
say(rule(main$coef[1]), "MAIN NUMBER, Table 5 B column 7, coefficient (rounds to the printed one and equals the log at five digits)",
    sprintf("%.7f against %s in the log and %s printed", main$coef[1], main_log$coef[1], printed_main))
say(digits_off(main$se[1], main_log$se[1]) <= tol, "main number, standard error", sprintf("%.7f against %s", main$se[1], main_log$se[1]))
say(main$n == as.integer(main_log$n), "main number, observations", sprintf("%d against %s", main$n, main_log$n))
say(digits_off(main$r2, main_log$r2) <= tol, "main number, R squared", sprintf("%.4f against %s", main$r2, main_log$r2))
say(all(per$same_command), "the 40 models are the 40 commands repeated in the log", sprintf("%d of %d", sum(per$same_command), nrow(per)))
for (t in 3:6) {
  a <- all[all$table == t, ]; p <- per[per$table == t, ]
  for (v in c("coefficient", "error")) {
    u <- a[[paste0("units_off_", v)]]
    say(all(u <= tol), sprintf("Table %d, every %s has the digits of the log", t, v),
        sprintf("%d of %d (largest distance %.2f units of the last digit)", sum(u <= tol), length(u), max(u)))
  }
  same <- p$n == as.integer(p$n_log) & p$clusters == as.integer(p$clusters_log) & digits_off(p$r2, p$r2_log) <= tol & digits_off(p$rmse, p$rmse_log) <= tol
  say(all(same), sprintf("Table %d, observations, clusters, R squared and root MSE", t), sprintf("%d of %d regressions", sum(same), length(same)))
}

# 3. Mean and standard deviation of the outcome by period (Table 4, panel B).
s <- read_summary(log_file)
growth <- do.call(rbind, lapply(s$yr, function(y) {
  z <- d[d$yr == y, ]; w <- z$timepwt48 * nrow(z) / sum(z$timepwt48); m <- sum(w * z[[SVC]]) / nrow(z)
  data.frame(yr = y, mean = m, sd = sqrt(sum(w * (z[[SVC]] - m)^2) / (nrow(z) - 1)))
}))
ok <- digits_off(growth$mean, s$mean) <= tol & digits_off(growth$sd, s$sd) <= tol
say(all(ok), "Table 4 B, mean and standard deviation by period, against the log", sprintf("%d of %d periods", sum(ok), length(ok)))

# 4. The printed tables.
stars <- function(m, r, i) {
  z <- abs(r$coef[i] / r$se[i]); p <- 2 * if (m$iv) pnorm(-z) else pt(-z, r$clusters - 1)
  c("***", "**", "*", "none")[findInterval(p, c(0, .01, .05, .1), left.open = TRUE)]
}
printed$ours <- mapply(function(t, p, j, row, item, value) {
  j <- as.integer(j); dec <- if (item == "stars") 0 else nchar(sub(".*\\.", "", value))
  if (row == "growth") return(sprintf("%.*f", dec, growth[[item]][j]))
  k <- number(as.integer(t), p, j); r <- res[[k]]; i <- match(row, r$names)
  switch(item, stars = stars(models[[k]], r, i), r2 = sprintf("%.*f", dec, r$r2),
         coefficient = sprintf("%.*f", dec, r$coef[i]), error = sprintf("%.*f", dec, r$se[i]))
}, printed$table, printed$panel, printed$column, printed$row, printed$item, printed$value)
printed$same <- printed$ours == printed$value
write.table(printed, file.path(out, "against_printed_tables.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
kinds <- list(`coefficients, errors, means and deviations` = c("coefficient", "error", "mean", "sd"), stars = "stars", `R squared` = "r2")
for (t in 3:6) for (kind in names(kinds)) {
  q <- printed[printed$table == t & printed$item %in% kinds[[kind]], ]; bad <- q[!q$same, ]
  say(all(q$same), sprintf("Table %d as printed, %s", t, kind), paste0(sprintf("%d of %d the same", sum(q$same), nrow(q)),
      if (nrow(bad)) paste0("; not the same: ", paste(sprintf("%scolumn %s printed %s, ours %s", ifelse(bad$panel == "-", "", paste0("panel ", bad$panel, " ")), bad$column, bad$value, bad$ours), collapse = "; "))),
      core = kind != "R squared")
}

# 5. Tests that must fail the match rule.
wrong <- function(what, b, target, passes) say(!passes, paste("test that must fail:", what), sprintf("%.7f against %s, %s", b, target, if (passes) "it matched, so the check is too weak" else "it does not match, as it should"))
b <- res[[number(5, "A", 7)]]$coef[1]; wrong("least squares in place of 2SLS", b, main_log$coef[1], rule(b))
d$equal <- 1; b <- run(find(5, "B", 7), weight = "equal")$coef[1]; wrong("no weights", b, main_log$coef[1], rule(b))
m <- find(5, "B", 7); m$x <- setdiff(m$x, "l_sh_minw"); b <- run(m)$coef[1]; wrong("the share of low-wage workers left out", b, main_log$coef[1], rule(b))
d$row <- seq_len(nrow(d)); e <- run(find(5, "B", 7), form = "none", cluster = "row")$se[1]
wrong("standard error without clusters", e, main_log$se[1], digits_off(e, main_log$se[1]) <= tol)

# 6. Our Table 5.
t5 <- subset(printed, table == "5")[c("panel", "column", "row", "item", "ours")]
write.table(t5, file.path(out, "table5.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)
writeLines(c(checks, sprintf("%d checks, %d failed", length(checks), failed)), file.path(out, "checks.txt"))
cat(readLines(file.path(out, "checks.txt")), sep = "\n")
# Exit code: 1 if any check fails, except the comparisons of R squared with the printed page, which do not count.
other <- failed - core_failed
if (other) cat(sprintf("Exit code %d. %d failed check(s) on the printed R squared do not count for the exit code.\n", if (core_failed) 1 else 0, other))
quit(status = if (core_failed) 1 else 0)
