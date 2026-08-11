
library(pwr)

f2_to_eta2 <- function(f2) f2 / (1 + f2)



cat("-- Achieved power for the per-group / pooled correlations --\n")
for (n in c(9, 18, 27)) {
  p53 <- pwr.r.test(n = n, r = .53, sig.level = .05)$power
  p44 <- pwr.r.test(n = n, r = .44, sig.level = .05)$power
  cat(sprintf("n = %2d : power at r=.53 = %.3f | power at r=.44 = %.3f\n", n, p53, p44))
}

# convert Bidelman's r to the partial eta2 / f2 scale used by the
# combined mixed model, for a like-for-like comparison
eta2_r53 <- .53^2
eta2_r44 <- .44^2
f2_r53 <- eta2_r53 / (1 - eta2_r53)
f2_r44 <- eta2_r44 / (1 - eta2_r44)




