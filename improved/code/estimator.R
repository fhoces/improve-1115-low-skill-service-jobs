# Weighted least squares and two-stage least squares with errors clustered by state.
# One function for the two commands of the authors' Stata file (regress and ivregress 2sls).

# Factor by which the clustered variance is multiplied. n rows, k coefficients, g clusters.
cluster_factor <- function(form, n, k, g) switch(form,
  none       = 1,
  g          = g / (g - 1),
  g_n        = g / (g - 1) * (n - 1) / n,
  full       = g / (g - 1) * (n - 1) / (n - k),
  stop("unknown form of the factor: ", form))

# d: data; y: outcome; x: regressors in order (the constant is added last, as Stata prints it);
# endog: the regressors that are instrumented; iv: excluded instruments;
# keep: logical vector of the sample; form: see cluster_factor.
fit <- function(d, y, x, endog = character(0), iv = character(0), keep, form,
                weight = "timepwt48", cluster = "statefip") {
  use <- c(y, x, iv, weight, cluster)
  absent <- setdiff(use, c(names(d), NA))
  if (length(absent)) stop("variables not in the data file: ", paste(absent, collapse = ", "))
  s <- d[keep, use]
  whole <- stats::complete.cases(s)          # Stata leaves out rows with a blank in any variable of the command
  s <- s[whole, ]
  n <- nrow(s)
  w <- s[[weight]] * n / sum(s[[weight]])    # analytic weights are scaled to sum to n
  Y <- s[[y]]
  X <- cbind(as.matrix(s[x]), `_cons` = 1)
  Z <- cbind(as.matrix(s[c(setdiff(x, endog), iv)]), `_cons` = 1)
  r <- sqrt(w)
  qx <- qr(X * r, tol = 1e-10); qz <- qr(Z * r, tol = 1e-10)
  if (qx$rank < ncol(X)) stop("regressors are collinear in the model of ", y)
  Xhat <- if (length(endog)) qr.fitted(qz, X * r) else X * r    # first stage: fitted values
  A <- solve(crossprod(Xhat))
  b <- drop(A %*% crossprod(Xhat, Y * r))
  e <- drop(Y - X %*% b)                     # residuals use the actual regressors, not the fitted ones
  score <- rowsum(Xhat * r * e, s[[cluster]])
  g <- nrow(score); k <- ncol(X)
  V <- A %*% crossprod(score) %*% A * cluster_factor(form, n, k, g)
  rss <- sum(w * e^2); tss <- sum(w * (Y - sum(w * Y) / n)^2)
  list(coef = b, se = sqrt(diag(V)), names = colnames(X), n = n, left_out = sum(!whole), clusters = g, k = k,
       r2 = 1 - rss / tss, rmse = sqrt(rss / if (length(endog)) n else n - k))
}
