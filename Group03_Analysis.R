# ==============================================================================
# SDS 207 Final Project: Bayesian Comparison of ISTDP vs. Waitlist Control
# File: Group03_Analysis.R
# ==============================================================================

set.seed(207)

# ==============================================================================
# 1. LOAD DATA, TOP-CODE OUTLIERS, AND COMPUTE SUMMARY STATISTICS
# ==============================================================================

df <- read.csv("treatments.csv")

sum(df$PANAS_NA>50, na.rm = TRUE)
# Top-code PANAS-NA scores above the 50-point scale ceiling down to 50
df$PANAS_NA <- pmin(df$PANAS_NA, 50)

# Separate Baseline and Post-treatment rows
base_df <- subset(df, Time == "Baseline")
post_df <- subset(df, Time == "Post-treatment")

# Merge Baseline and Post-treatment by participant ID
wide_df <- merge(base_df[, c("id", "Tx_condition", "Dropout", "PANAS_NA")],
                 post_df[, c("id", "PANAS_NA")],
                 by = "id",
                 suffixes = c("_Baseline", "_Post"))

# Keep complete cases (n = 75) and compute individual change score (Post - Base)
comp_df <- subset(wide_df, !is.na(PANAS_NA_Post))
comp_df$change <- comp_df$PANAS_NA_Post - comp_df$PANAS_NA_Baseline

# Split change scores into Waitlist Control (C) and ISTDP (T)
y_C <- comp_df$change[comp_df$Tx_condition == "Control"]
y_T <- comp_df$change[comp_df$Tx_condition == "ISTDP"]

# Sample sizes, sample means, SDs, and plug-in sampling variances (SE^2 = s^2 / n)
n_C    <- length(y_C)
ybar_C <- mean(y_C)
s_C    <- sd(y_C)
se_C   <- s_C / sqrt(n_C)
var_C  <- se_C^2

n_T    <- length(y_T)
ybar_T <- mean(y_T)
s_T    <- sd(y_T)
se_T   <- s_T / sqrt(n_T)
var_T  <- se_T^2

cat("=== Complete-Case Summary Statistics ===\n")
cat(sprintf("Waitlist Control (C): n = %d, ybar = %.3f, s = %.3f, SE = %.3f, SE^2 = %.3f\n",
            n_C, ybar_C, s_C, se_C, var_C))
cat(sprintf("ISTDP Treatment  (T): n = %d, ybar = %.3f, s = %.3f, SE = %.3f, SE^2 = %.3f\n\n",
            n_T, ybar_T, s_T, se_T, var_T))

base <- subset(df, Time == "Baseline")
sd(base$PANAS_NA)

# ==============================================================================
# 2. EXPLORATORY DATA ANALYSIS (EDA) PLOTS
# ==============================================================================

# Helper for 90% t-confidence intervals in EDA
ci90 <- function(x) {
  x <- x[!is.na(x)]
  m <- mean(x)
  se <- sd(x) / sqrt(length(x))
  t_val <- qt(0.95, df = length(x) - 1)
  c(mean = m, low = m - t_val * se, high = m + t_val * se)
}

# --- EDA Figure 1: Baseline vs. Post-treatment Trajectory (Completers) ---
c_base <- ci90(comp_df$PANAS_NA_Baseline[comp_df$Tx_condition == "Control"])
c_post <- ci90(comp_df$PANAS_NA_Post[comp_df$Tx_condition == "Control"])
t_base <- ci90(comp_df$PANAS_NA_Baseline[comp_df$Tx_condition == "ISTDP"])
t_post <- ci90(comp_df$PANAS_NA_Post[comp_df$Tx_condition == "ISTDP"])

plot(NA, xlim = c(0.6, 2.4), ylim = c(10, 50), xaxt = "n",
     xlab = "Assessment Time Point",
     ylab = "PANAS-NA Score (10-50 Scale)",
     main = "EDA Figure 1: PANAS-NA Trajectory (Completers)")
grid(nx = NA, ny = NULL, col = "gray88", lty = "dotted")
axis(1, at = c(1, 2), labels = c("Baseline", "Post-treatment"))

# Control line + 90% CI
lines(c(0.96, 1.96), c(c_base["mean"], c_post["mean"]), col = "gray35", lwd = 2, lty = 2)
arrows(c(0.96, 1.96), c(c_base["low"], c_post["low"]),
       c(0.96, 1.96), c(c_base["high"], c_post["high"]),
       angle = 90, code = 3, length = 0.08, col = "gray35", lwd = 1.8)
points(c(0.96, 1.96), c(c_base["mean"], c_post["mean"]), pch = 17, cex = 1.3, col = "gray35")

# ISTDP line + 90% CI
lines(c(1.04, 2.04), c(t_base["mean"], t_post["mean"]), col = "steelblue4", lwd = 2.2, lty = 1)
arrows(c(1.04, 2.04), c(t_base["low"], t_post["low"]),
       c(1.04, 2.04), c(t_base["high"], t_post["high"]),
       angle = 90, code = 3, length = 0.08, col = "steelblue4", lwd = 1.8)
points(c(1.04, 2.04), c(t_base["mean"], t_post["mean"]), pch = 16, cex = 1.3, col = "steelblue4")

legend("topright",
       legend = c("ISTDP (n = 36)", "Waitlist Control (n = 39)"),
       col = c("steelblue4", "gray35"), lty = c(1, 2), pch = c(16, 17), lwd = 2, bty = "n")

# --- EDA Figure 2: Baseline Scores by Attrition Status (N = 86) ---
b_c_comp <- ci90(base_df$PANAS_NA[base_df$Tx_condition == "Control" & base_df$Dropout == "Completer"])
b_c_drop <- ci90(base_df$PANAS_NA[base_df$Tx_condition == "Control" & base_df$Dropout == "Dropout"])
b_t_comp <- ci90(base_df$PANAS_NA[base_df$Tx_condition == "ISTDP"   & base_df$Dropout == "Completer"])
b_t_drop <- ci90(base_df$PANAS_NA[base_df$Tx_condition == "ISTDP"   & base_df$Dropout == "Dropout"])

plot(NA, xlim = c(0.5, 2.5), ylim = c(10, 52), xaxt = "n",
     xlab = "Treatment Condition",
     ylab = "Baseline PANAS-NA Score (10-50 Scale)",
     main = "EDA Figure 2: Baseline Scores by Completion Status")
grid(nx = NA, ny = NULL, col = "gray88", lty = "dotted")
axis(1, at = c(1, 2), labels = c("Waitlist Control", "ISTDP"))

# Completers
arrows(c(0.9, 1.9), c(b_c_comp["low"], b_t_comp["low"]),
       c(0.9, 1.9), c(b_c_comp["high"], b_t_comp["high"]),
       angle = 90, code = 3, length = 0.08, col = "steelblue4", lwd = 2)
points(c(0.9, 1.9), c(b_c_comp["mean"], b_t_comp["mean"]), pch = 16, cex = 1.4, col = "steelblue4")

# Dropouts
arrows(c(1.1, 2.1), c(b_c_drop["low"], b_t_drop["low"]),
       c(1.1, 2.1), c(b_c_drop["high"], b_t_drop["high"]),
       angle = 90, code = 3, length = 0.08, col = "firebrick3", lwd = 2)
points(c(1.1, 2.1), c(b_c_drop["mean"], b_t_drop["mean"]), pch = 15, cex = 1.4, col = "firebrick3")

legend("bottomright",
       legend = c("Completers (n = 75)", "Dropouts (n = 11)"),
       col = c("steelblue4", "firebrick3"), pch = c(16, 15), lwd = 2, bty = "n")


# ==============================================================================
# 3. DEFINE THE THREE PRIOR REGIMES
# ==============================================================================

prior_names <- c("Weakly Informative", "Literature-Based", "Skeptical")

# Control priors: mu_0,C ~ N(mu0_C, tau0_C^2)
mu0_C  <- c(0,  -1,  -1)
tau0_C <- c(10,  2,  1)

# ISTDP priors: mu_0,T ~ N(mu0_T, tau0_T^2)
mu0_T  <- c(0,  -8, -1)
tau0_T <- c(10,  4,  1)


# ==============================================================================
# 4. NORMAL-NORMAL CONJUGATE POSTERIOR & MONTE CARLO SIMULATION
# ==============================================================================

M <- 100000  # Number of Monte Carlo draws
results_table <- data.frame()
mc_list <- list()

for (i in 1:3) {
  # --- Step 4a: Exact Normal-Normal conjugate update for Control (C) ---
  tau2_n_C <- 1 / (1 / tau0_C[i]^2 + 1 / var_C)
  mu_n_C   <- tau2_n_C * (mu0_C[i] / tau0_C[i]^2 + ybar_C / var_C)
  
  # --- Step 4b: Exact Normal-Normal conjugate update for ISTDP (T) ---
  tau2_n_T <- 1 / (1 / tau0_T[i]^2 + 1 / var_T)
  mu_n_T   <- tau2_n_T * (mu0_T[i] / tau0_T[i]^2 + ybar_T / var_T)
  
  # --- Step 4c: Exact analytical posterior for delta = mu_T - mu_C ---
  # Subtracting two independent Normal posteriors yields an exact Normal posterior
  delta_mean <- mu_n_T - mu_n_C
  delta_sd   <- sqrt(tau2_n_T + tau2_n_C)
  ci_exact   <- qnorm(c(0.025, 0.975), mean = delta_mean, sd = delta_sd)
  
  # --- Step 4d: Monte Carlo verification via rnorm() ---
  draws_C     <- rnorm(M, mean = mu_n_C, sd = sqrt(tau2_n_C))
  draws_T     <- rnorm(M, mean = mu_n_T, sd = sqrt(tau2_n_T))
  draws_delta <- draws_T - draws_C
  mc_list[[prior_names[i]]] <- draws_delta
  
  ci_mc <- quantile(draws_delta, probs = c(0.025, 0.975))
  
  # Store results row
  row_i <- data.frame(
    Prior      = prior_names[i],
    Exact_Mean = round(delta_mean, 3),
    MC_Mean    = round(mean(draws_delta), 3),
    Post_SD    = round(delta_sd, 3),
    CI_Low     = round(ci_exact[1], 3),
    CI_High    = round(ci_exact[2], 3),
    MC_Low     = round(ci_mc[1], 3),
    MC_High    = round(ci_mc[2], 3),
    P_lt_0     = round(pnorm(0,   mean = delta_mean, sd = delta_sd), 4),
    P_lt_3.2   = round(pnorm(-3.2, mean = delta_mean, sd = delta_sd), 4),
    P_lt_4.44     = round(pnorm(-4.44,  mean = delta_mean, sd = delta_sd), 4),
    P_lt_8.87    = round(pnorm(-8.87, mean = delta_mean, sd = delta_sd), 4)
  )
  results_table <- rbind(results_table, row_i)
}

cat("=== Posterior Summaries for delta = mu_T - mu_C (Exact vs. Monte Carlo) ===\n")
print(results_table, row.names = FALSE)
cat("\n")


# ==============================================================================
# 5. POSTERIOR VISUALIZATIONS (PRIOR/LIKELIHOOD/POSTERIOR & PRIOR SENSITIVITY)
# ==============================================================================

# --- Figure 3: Prior, Likelihood, and Posterior (Literature-Based Prior) ---
par(mfrow = c(1, 2))

# Panel A: Waitlist Control (Literature Prior: N(-1, 2^2))
tau2_lit_C <- 1 / (1 / 2^2 + 1 / var_C)
mu_lit_C   <- tau2_lit_C * (-1 / 2^2 + ybar_C / var_C)
x_grid_C   <- seq(-8, 6, length.out = 500)

plot(x_grid_C, dnorm(x_grid_C, mu_lit_C, sqrt(tau2_lit_C)), type = "l", lwd = 2.5,
     xlab = expression(mu[C]~"(PANAS-NA Change)"), ylab = "Density",
     main = "Waitlist Control (Literature Prior)", cex.main = 0.9)

lines(x_grid_C, dnorm(x_grid_C, -1, 2), col = "darkgreen", lwd = 2, lty = 2)
lines(x_grid_C, dnorm(x_grid_C, ybar_C, se_C), col = "red", lwd = 2, lty = 3)
legend("topright", c("Posterior", "Prior", "Likelihood"),
       col = c("black", "darkgreen", "red"), lty = c(1, 2, 3), lwd = 2, bty = "n", cex = 0.85)

# Panel B: ISTDP Treatment (Literature Prior: N(-8, 4^2))
tau2_lit_T <- 1 / (1 / 4^2 + 1 / var_T)
mu_lit_T   <- tau2_lit_T * (-8 / 4^2 + ybar_T / var_T)
x_grid_T   <- seq(-22, 2, length.out = 500)

plot(x_grid_T, dnorm(x_grid_T, mu_lit_T, sqrt(tau2_lit_T)), type = "l", lwd = 2.5,
     xlab = expression(mu[T]~"(PANAS-NA Change)"), ylab = "Density",
     main = "ISTDP Treatment (Literature Prior)", cex.main = 0.9)
lines(x_grid_T, dnorm(x_grid_T, -8, 4), col = "darkgreen", lwd = 2, lty = 2)
lines(x_grid_T, dnorm(x_grid_T, ybar_T, se_T), col = "red", lwd = 2, lty = 3)
legend("topright", c("Posterior", "Prior", "Likelihood"),
       col = c("black", "darkgreen", "red"), lty = c(1, 2, 3), lwd = 2, bty = "n", cex = 0.85)

par(mfrow = c(1, 1))


# --- Figure 4: Overlaid Posterior Densities of delta Across All 3 Priors ---
x_delta <- seq(-20, 2, length.out = 600)
cols    <- c("gray35", "darkgreen", "mediumvioletred")

plot(x_delta, dnorm(x_delta, results_table$Exact_Mean[1], results_table$Post_SD[1]),
     type = "l", lwd = 2.5, col = cols[1], ylim = c(0, 0.45),
     xlab = expression(delta == mu[T] - mu[C]~"(PANAS-NA Points)"),
     ylab = "Posterior Density",
     main = "Prior Sensitivity: Posterior Distribution of Treatment Difference")

for (i in 2:3) {
  lines(x_delta, dnorm(x_delta, results_table$Exact_Mean[i], results_table$Post_SD[i]),
        lwd = 2.5, col = cols[i])
}

abline(v = 0,     lty = 3, col = "black")
abline(v = -4.44, lty = 2, col = "firebrick3", lwd = 1.8)
text(-4.44, 0.43, "0.5 SD (-4.44)", col = "firebrick3", pos = 2, cex = 0.85)

legend("topleft", legend = prior_names, col = cols, lwd = 2.5, bty = "n")

# ==============================================================================
# 6. SENSITIVITY ANALYSIS: MISSING AT RANDOM (MAR) REGRESSION STANDARDIZATION
# ==============================================================================

# Create wide_data with all N = 86 randomized participants (including 11 dropouts)
wide_all <- merge(base_df[, c("id", "Tx_condition", "PANAS_NA")],
                  post_df[, c("id", "PANAS_NA")],
                  by = "id",
                  all.x = TRUE,
                  suffixes = c("_Baseline", "_Post"))

# Split into Control (n = 43) and ISTDP (n = 43)
ctrl_all  <- subset(wide_all, Tx_condition == "Control")
istdp_all <- subset(wide_all, Tx_condition == "ISTDP")

# Fit separate linear regressions on completers per arm (allowing heteroscedasticity)
mar_ctrl  <- lm(PANAS_NA_Post ~ PANAS_NA_Baseline, data = ctrl_all)
mar_istdp <- lm(PANAS_NA_Post ~ PANAS_NA_Baseline, data = istdp_all)

# Standardize predicted mean change over all 43 baseline scores per arm
xbar_C <- mean(ctrl_all$PANAS_NA_Baseline)
xbar_T <- mean(istdp_all$PANAS_NA_Baseline)

X_C <- c(1, xbar_C)
X_T <- c(1, xbar_T)

mu_mar_C  <- as.numeric(X_C %*% coef(mar_ctrl)  - xbar_C)
mu_mar_T  <- as.numeric(X_T %*% coef(mar_istdp) - xbar_T)
var_mar_C <- as.numeric(X_C %*% vcov(mar_ctrl)  %*% X_C)
var_mar_T <- as.numeric(X_T %*% vcov(mar_istdp) %*% X_T)

# Normal-Normal conjugate update under Literature-Based Prior
post_var_mar_C  <- 1 / (1 / 2^2 + 1 / var_mar_C)
post_mean_mar_C <- post_var_mar_C * (-1 / 2^2 + mu_mar_C / var_mar_C)

post_var_mar_T  <- 1 / (1 / 4^2 + 1 / var_mar_T)
post_mean_mar_T <- post_var_mar_T * (-8 / 4^2 + mu_mar_T / var_mar_T)

delta_mar_mean <- post_mean_mar_T - post_mean_mar_C
delta_mar_sd   <- sqrt(post_var_mar_T + post_var_mar_C)
ci_mar         <- qnorm(c(0.025, 0.975), mean = delta_mar_mean, sd = delta_mar_sd)

cat("=== MAR Regression Standardization Sensitivity (N = 86, Literature Prior) ===\n")
cat(sprintf("MAR Likelihoods: Control = %.3f (SE^2 = %.3f) | ISTDP = %.3f (SE^2 = %.3f)\n",
            mu_mar_C, var_mar_C, mu_mar_T, var_mar_T))
cat(sprintf("MAR Posterior delta: Mean = %.3f, SD = %.3f, 95%% CI [%.3f, %.3f], P(d < -4.44) = %.4f\n\n",
            delta_mar_mean, delta_mar_sd, ci_mar[1], ci_mar[2],
            pnorm(-4.44, mean = delta_mar_mean, sd = delta_mar_sd)))
# ==============================================================================
# 7. SENSITIVITY ANALYSIS: ATTRITION (ITT DROPOUT)
# ==============================================================================

# Intention-to-Treat (N = 86) Dropout Scenarios (Literature Prior) ---
# Scenario 1: Zero-change (BOCF) for all 11 dropouts
change_itt0 <- ifelse(is.na(wide_df$PANAS_NA_Post), 0,
                      wide_df$PANAS_NA_Post - wide_df$PANAS_NA_Baseline)

# Scenario 2: Worst-case MNAR (+5 worsening for ISTDP dropouts, 0 for Control dropouts)
post_worst5 <- ifelse(!is.na(wide_df$PANAS_NA_Post), wide_df$PANAS_NA_Post,
                      ifelse(wide_df$Tx_condition == "ISTDP",
                             pmin(wide_df$PANAS_NA_Baseline + 5, 50),
                             wide_df$PANAS_NA_Baseline))
change_worst5 <- post_worst5 - wide_df$PANAS_NA_Baseline

itt_scenarios <- list("ITT Zero-Change (N=86)" = change_itt0,
                      "ITT Worst-Case +5 (N=86)" = change_worst5)

cat("=== Attrition Sensitivity (Literature-Based Prior) ===\n")
for (sc_name in names(itt_scenarios)) {
  ch <- itt_scenarios[[sc_name]]
  c_vals <- ch[wide_df$Tx_condition == "Control"]
  t_vals <- ch[wide_df$Tx_condition == "ISTDP"]
  
  vC <- var(c_vals) / length(c_vals)
  vT <- var(t_vals) / length(t_vals)
  
  p_vC <- 1 / (1 / 2^2 + 1 / vC)
  p_mC <- p_vC * (-1 / 2^2 + mean(c_vals) / vC)
  
  p_vT <- 1 / (1 / 4^2 + 1 / vT)
  p_mT <- p_vT * (-8 / 4^2 + mean(t_vals) / vT)
  
  d_m  <- p_mT - p_mC
  d_sd <- sqrt(p_vT + p_vC)
  ci   <- qnorm(c(0.025, 0.975), d_m, d_sd)
  
  cat(sprintf("%-25s Mean = %6.3f, 95%% CI [%6.3f, %6.3f], P(d < -4.44) = %.4f\n",
              sc_name, d_m, ci[1], ci[2], pnorm(-4.44, d_m, d_sd)))
}
cat("\n")

sessionInfo()

