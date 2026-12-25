# The 40 regressions of Tables 3, 4, 5 and 6, in the order of the authors' file.
# S stands for the 47 state dummies. The order of the regressors is the order in which Stata prints them.
RSH <- "l_sh_routine33a"
IV  <- c("R33a_50_1980", "R33a_50_1990", "R33a_50_2000")
SVC <- "d_shocc1_service_nc"

models <- list()
add <- function(table, panel, column, y, x, sample, iv = FALSE)
  models[[length(models) + 1]] <<- list(table = table, panel = panel, column = column, y = y, x = x, sample = sample, iv = iv)

# Table 3
add(3, "A", 1, "d_rpc", c(RSH, "S"), "t1==1")
add(3, "A", 2, "d_rpc", c(RSH, "S"), "t2==1")
add(3, "A", 3, "d_rpc", c(RSH, "t2", "S"), "t1==1 | t2==1")
add(3, "B", 1, "d_sh_routine33a",    c(RSH, "t2", "t3", "S"), "yr>=1980")
add(3, "B", 2, "d_sh_routine33a_c",  c(RSH, "t2", "t3", "S"), "yr>=1980")
add(3, "B", 3, "d_sh_routine33a_nc", c(RSH, "t2", "t3", "S"), "yr>=1980")

# Table 4
periods <- c("t50", "t70", "t1", "t2", "t3")
for (j in 1:5) add(4, "A", j, SVC, c(RSH, "S"), paste0(periods[j], "==1"))

# Table 5
levels_x <- list(character(0), "l_relsup_highlow", "l_popfborn_shof_edulow", c("l_shind_manuf", "l_unempl"),
                 c("l_sh_empl_f", "l_shage_65up"), "l_sh_minw")
levels_x[[7]] <- unlist(levels_x)
changes_x <- list(character(0), "d_relsup_highlow", "d_popfborn_shof_edulow", c("d_shind_manuf", "d_unempl"),
                  c("d_sh_empl_f", "d_shage_65up"), "l_sh_minw")      # column 6 keeps the lagged level, as in the authors' file
changes_x[[7]] <- unlist(changes_x)
for (j in 1:7) add(5, "A", j, SVC, c(RSH, levels_x[[j]],  "t2", "t3", "S"), "yr>=1980")
for (j in 1:7) add(5, "B", j, SVC, c(RSH, levels_x[[j]],  "t2", "t3", "S"), "yr>=1980", iv = TRUE)
for (j in 1:7) add(5, "C", j, SVC, c(RSH, changes_x[[j]], "t2", "t3", "S"), "yr>=1980", iv = TRUE)

# Table 6
off <- "l_task_std_offshore"; p90 <- "d_ln90wlsftfy"; hrs <- "d_avgls2080_edu_coll"
one <- function(j, v, iv) add(6, "-", j, SVC, c(if (iv) RSH, v, "S", "t2", "t3"), "yr>=1980", iv = iv)
one(1, off, FALSE); one(2, off, TRUE)
one(3, p90, FALSE); one(4, p90, TRUE)
one(5, hrs, FALSE); one(6, hrs, TRUE); one(7, paste0(hrs, "_m"), TRUE); one(8, paste0(hrs, "_f"), TRUE)

# The same model as a Stata command without spaces, to compare with the command that the authors' log repeats.
stata_text <- function(m, state_mark) {
  x <- ifelse(m$x == "S", state_mark, m$x)
  head <- if (m$iv) c("2sls", m$y, "(", RSH, "=", IV, ")", setdiff(x, RSH)) else c(m$y, x)
  sort(head)
}
