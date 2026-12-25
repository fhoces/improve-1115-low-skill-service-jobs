# Reads the regressions out of the authors' Stata log: the command, the counts, every coefficient and every error.

read_log <- function(path) {
  L <- sub("\r$", "", readLines(path, warn = FALSE))
  start <- grep("^\\. (reg|regress|ivregress) ", L)
  ends <- c(start[-1] - 1, length(L))
  lapply(seq_along(start), function(i) {
    B <- L[start[i]:ends[i]]
    more <- 1; while (grepl("^> ", B[more + 1])) more <- more + 1
    command <- paste0(sub("^\\. ", "", B[1]), paste0(sub("^> ", "", B[seq_len(more)[-1]]), collapse = ""))
    after <- function(label) sub(".*=\\s*", "", grep(label, B, value = TRUE, fixed = TRUE)[1])
    rules <- grep("^-{13}\\+-+$", B)[1]
    stopat <- grep("^-+$", B); stopat <- stopat[stopat > rules][1]
    rows <- B[(rules + 1):(stopat - 1)]
    part <- strsplit(sub("^\\s*(\\S+)\\s*\\|\\s*", "\\1 ", rows), "\\s+")
    list(line = start[i], command = command, n = after("Number of obs"), r2 = after("R-squared"), rmse = after("Root MSE"),
         clusters = sub(".*adjusted for (\\d+) clusters.*", "\\1", grep("clusters in", B, value = TRUE)[1]),
         name = vapply(part, `[`, "", 1), coef = vapply(part, `[`, "", 2), se = vapply(part, `[`, "", 3))
  })
}

# Summary by year (Table 4, panel B)
read_summary <- function(path) {
  L <- sub("\r$", "", readLines(path, warn = FALSE))
  from <- grep("^\\. by yr, sort: summ", L)[1]
  L <- L[from:(grep("^\\. (reg|regress|ivregress) ", L) |> Filter(f = function(i) i > from) |> min())]
  yr <- sub(".*yr = ", "", grep("^-> yr = ", L, value = TRUE))
  p <- strsplit(trimws(sub(".*\\|", "", grep("^d_shocc1", L, value = TRUE))), "\\s+")
  data.frame(yr = as.integer(yr), mean = vapply(p, `[`, "", 3), sd = vapply(p, `[`, "", 4))
}

# The size of the last printed digit of a number written as text, for example ".1489677" gives 1e-7.
last_digit <- function(txt) {
  base <- sub("e.*", "", txt); e <- ifelse(grepl("e", txt), as.numeric(sub(".*e", "", txt)), 0)
  dec <- ifelse(grepl(".", base, fixed = TRUE), nchar(sub(".*\\.", "", base)), 0)
  10^(e - dec)
}
# Distance between our number and the printed one, in units of the last printed digit. At most 0.5 means: the same digits.
digits_off <- function(ours, txt) abs(ours - as.numeric(txt)) / last_digit(txt)

# Stata shortens long names in the output with a tilde.
same_name <- function(full, short) mapply(function(f, s) {
  p <- strsplit(s, "~", fixed = TRUE)[[1]]
  if (length(p) == 1) f == s else startsWith(f, p[1]) && endsWith(f, p[2])
}, full, short)
