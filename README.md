
# Bayesian Analysis of ISTDP Treatment Effectiveness

**SDS 207 — Bayesian Statistics**

**SDU University | Data Science | 2026**

---

## 1. Project Overview

This project investigates the effectiveness of Intensive Short-Term Dynamic Psychotherapy (ISTDP) in reducing negative affect among patients with treatment-resistant depression.

We apply Bayesian statistical methods to estimate the treatment effect, quantify uncertainty, and examine whether the conclusions remain consistent under different prior assumptions and missing-data scenarios.

## 2. Research Question

**How likely is ISTDP to reduce negative affect more than waitlist control?**

The parameter of interest is:

$$
\delta = \mu_T - \mu_C
$$

- $\mu_T$: Mean PANAS-NA change in the ISTDP group.
- $\mu_C$: Mean PANAS-NA change in the waitlist control group.
- $\delta < 0$: Favours ISTDP.

## 3. Dataset and Study Design

The dataset comes from a randomized controlled study of patients with treatment-resistant depression.

| Participant Information | Control | ISTDP | Total |
|---|---:|---:|---:|
| Participants | 43 | 43 | 86 |
| Complete Cases | 39 | 36 | 75 |
| Missing Post-treatment Outcomes | 4 | 7 | 11 |

The outcome variable is the PANAS Negative Affect (PANAS-NA) score, measured at baseline and post-treatment.

The individual change score is defined as:

$$
D_i = Y_{i,\text{post}} - Y_{i,\text{baseline}}
$$

A negative change indicates an improvement in negative affect.

## 4. Exploratory Data Analysis (EDA)

### 4.1. PANAS-NA Trajectory

![PANAS-NA Trajectory](Rplot01.png)

The figure presents mean PANAS-NA scores at baseline and post-treatment, with 90% confidence intervals.

| Group | Sample Size | Mean Change |
|---|---:|---:|
| Waitlist Control | 39 | -0.923 |
| ISTDP | 36 | -13.722 |

Both groups had similar baseline scores. However, the ISTDP group showed a substantially larger reduction in PANAS-NA scores after treatment.

### 4.2. Baseline Scores by Completion Status

![Baseline Scores by Completion Status](Rplot04.png)

| Group | Completers | Dropouts |
|---|---:|---:|
| Waitlist Control | 36.077 | 36.500 |
| ISTDP | 35.444 | 36.571 |

The baseline means are relatively similar between completers and dropouts within each treatment group.

However, this comparison alone cannot establish the missing-data mechanism.

## 5. Bayesian Model

### 5.1. Likelihood

We use a Normal likelihood for the estimated mean change in each group.

$$
\bar{D}_k \mid \mu_k
\sim \mathcal{N}(\mu_k, SE_k^2)
$$

The sampling variances are estimated from the complete cases and treated as fixed.

| Statistic | Control | ISTDP |
|---|---:|---:|
| Sample Size | 39 | 36 |
| Mean Change | -0.923 | -13.722 |
| Sample SD | 3.723 | 8.376 |
| Standard Error | 0.596 | 1.396 |
| Sampling Variance | 0.355 | 1.949 |

### 5.2. Prior Distributions

Three independent group-specific Normal prior specifications are used to examine the influence of prior assumptions.

| Prior | Control | ISTDP |
|---|---|---|
| Weakly Informative | N(0, 100) | N(0, 100) |
| Literature-Based | N(-1, 4) | N(-8, 16) |
| Skeptical | N(-1, 1) | N(-1, 1) |

The Normal distributions are expressed using their means and variances.

- **Weakly Informative:** Broad and neutral priors that allow the observed data to have a stronger influence.
- **Literature-Based:** Priors informed by previous research, expecting greater improvement in the ISTDP group.
- **Skeptical:** Strong priors assuming little improvement in either group and no average treatment advantage.

The literature-based prior was informed by Town et al. (2017) and the effect-size re-expression approach described in the Cochrane Handbook.

### 5.3. Posterior Distributions

We use a Normal-Normal conjugate Bayesian model.

$$
p(\mu_k \mid data)
\propto
p(data \mid \mu_k)p(\mu_k)
$$

The posterior variance is:

$$
V_k =
\left(
\frac{1}{\tau_k^2}
+
\frac{1}{SE_k^2}
\right)^{-1}
$$

The posterior mean is:

$$
M_k =
V_k
\left(
\frac{m_k}{\tau_k^2}
+
\frac{\bar{D}_k}{SE_k^2}
\right)
$$

Assuming independent group posteriors, the posterior distribution of the treatment difference is:

$$
\delta \mid data
\sim
\mathcal{N}(M_T-M_C,V_T+V_C)
$$

### 5.4. Posterior Visualization

![Prior Likelihood and Posterior](Rplot02.png)

Under the literature-based prior:

| Statistic | Control | ISTDP |
|---|---:|---:|
| Prior Mean | -1.000 | -8.000 |
| Observed Mean Change | -0.923 | -13.722 |
| Posterior Mean | -0.929 | -13.101 |
| Posterior Variance | 0.3264 | 1.7370 |

The posterior distributions are closer to the likelihoods than to the priors, indicating that the observed data have a stronger influence on the posterior estimates.

### 5.5. Monte Carlo Verification

The analytical posterior results are verified using 100,000 Monte Carlo draws from the independent group-specific posterior distributions.

The treatment difference is calculated for each pair of posterior draws.

## 6. Posterior Treatment Effect

Under the literature-based prior and complete-case analysis:

| Statistic | Result |
|---|---:|
| Posterior Mean | -12.172 |
| Posterior SD | 1.436 |
| 95% Credible Interval | [-14.987, -9.356] |
| P(δ < 0) | >99.9999% |

ISTDP is estimated to reduce PANAS-NA scores by approximately 12.17 points more than waitlist control.

### Practical Significance

The baseline PANAS-NA standard deviation was approximately 8.87 points.

Two distribution-based benchmarks were considered:

| Treatment Advantage | Posterior Probability |
|---|---:|
| P(δ < 0) | >99.9999% |
| P(δ < -4.44) | >99.9999% |
| P(δ < -8.87) | 98.92% |

The thresholds represent 0.5 and 1 baseline standard deviation. They are distribution-based benchmarks, not validated clinical cutoffs.

## 7. Prior Sensitivity Analysis

![Prior Sensitivity Analysis](Rplot03.png)

| Prior | Posterior Mean | Posterior SD | 95% Credible Interval |
|---|---:|---:|---|
| Weakly Informative | -12.540 | 1.505 | [-15.490, -9.590] |
| Literature-Based | -12.172 | 1.436 | [-14.987, -9.356] |
| Skeptical | -4.371 | 0.961 | [-6.255, -2.488] |

### Posterior Probabilities

| Prior | P(δ < 0) | P(δ < -4.44) | P(δ < -8.87) |
|---|---:|---:|---:|
| Weakly Informative | >99.9999% | >99.9999% | 99.26% |
| Literature-Based | >99.9999% | >99.9999% | 98.92% |
| Skeptical | 99.9997% | 47.16% | 0.000142% |

All three 95% credible intervals exclude zero.

The direction of the treatment effect is robust to prior choice, while its magnitude is sensitive to strong skeptical assumptions.

## 8. Posterior Predictive Check

The posterior predictive check assesses whether the Bayesian model can reproduce the observed mean changes in both groups.

| Prior | Control z-score | ISTDP z-score |
|---|---:|---:|
| Weakly Informative | -0.004 | -0.133 |
| Literature-Based | 0.008 | -0.324 |
| Skeptical | 0.026 | -5.205 |

The weakly informative and literature-based models reproduce the observed group means reasonably well.

The skeptical model has difficulty reproducing the observed ISTDP mean.

## 9. Missing Data Analysis

Among the 86 participants, 11 had missing post-treatment outcomes.

- Waitlist Control: 4 missing outcomes.
- ISTDP Treatment: 7 missing outcomes.

We examine the sensitivity of the treatment effect to different assumptions about these missing outcomes.

### 9.1. Complete-Case Analysis (CCA)

The initial Bayesian analysis uses the 75 participants with both baseline and post-treatment measurements.

Under the literature-based prior:

- Posterior mean: -12.172
- Posterior SD: 1.436
- 95% credible interval: [-14.987, -9.356]

### 9.2. Missing At Random (MAR)

Under the MAR assumption, missingness does not additionally depend on the unobserved post-treatment outcome after conditioning on baseline scores and treatment group.

We use separate linear regression models for the two treatment groups:

$$
Y_{i,\text{post}}
=
\alpha_k+\beta_kY_{i,\text{baseline}}+\epsilon_i
$$

Regression standardization is then used to estimate mean changes across all 86 participants.

#### Regression Model Results

| Parameter | Control | ISTDP |
|---|---:|---:|
| Intercept | -1.93243 | 9.9834 |
| Baseline Slope | 1.02798 | 0.3312 |
| Residual Variance | 14.16383 | 42.44160 |

#### Estimated Mean Changes

| Statistic | Control | ISTDP |
|---|---:|---:|
| Sample Size | 43 | 43 |
| Estimated Mean Change | -0.922 | -13.845 |
| Standard Error | 0.603 | 1.086 |
| Estimated Variance | 0.363 | 1.180 |

#### MAR Posterior Results

| Statistic | Result |
|---|---:|
| Posterior Mean | -12.515 |
| Posterior SD | 1.196 |
| 95% Credible Interval | [-14.860, -10.170] |

The estimated treatment advantage remains similar after accounting for missing outcomes under MAR.

### 9.3. Missing Not At Random (MNAR) Sensitivity Analysis

We examine two alternative scenarios for the missing post-treatment outcomes.

#### Scenario 1 — Zero Change

All 11 participants with missing outcomes are assumed to have no change in their PANAS-NA scores.

The posterior treatment effect is:

- Posterior mean: -10.258
- 95% credible interval: [-13.049, -7.467]

#### Scenario 2 — +5 Worsening

Control dropouts are assumed to have no change.

ISTDP dropouts are assumed to worsen by 5 PANAS-NA points, with post-treatment scores capped at 50.

The posterior treatment effect is:

- Posterior mean: -9.598
- 95% credible interval: [-12.611, -6.585]

These scenarios assess how the conclusions change under alternative assumptions about unobserved outcomes.

### 9.4. Comparison of CCA, MAR and MNAR

| Scenario | Sample Size | Posterior Mean | 95% Credible Interval |
|---|---:|---:|---|
| Complete-Case Analysis | 75 | -12.172 | [-14.987, -9.356] |
| MAR | 86 | -12.515 | [-14.860, -10.170] |
| MNAR: Zero Change | 86 | -10.258 | [-13.049, -7.467] |
| MNAR: +5 Worsening | 86 | -9.598 | [-12.611, -6.585] |

All 95% credible intervals remain below zero.

The estimated treatment advantage decreases under more pessimistic dropout assumptions, but the direction of the treatment effect remains consistent across the examined missing-data scenarios.

## 10. Conclusion

The Bayesian analysis provides strong evidence that ISTDP reduces negative affect more than waitlist control in the studied population.

The main findings are:

- ISTDP is estimated to reduce PANAS-NA scores by approximately 12.17 points more than waitlist control under the literature-based prior and complete-case analysis.
- The direction of the treatment effect remains consistent across all three prior specifications.
- The magnitude of the treatment effect is sensitive to strong skeptical prior assumptions.
- The estimated treatment advantage remains under MAR and the two examined MNAR sensitivity scenarios.

The results should be interpreted within the studied population and the assumptions of the Bayesian model.

## 11. Tools and Skills

- R Programming
- RStudio
- Data Cleaning and Preprocessing
- Exploratory Data Analysis
- Bayesian Statistics
- Normal-Normal Conjugate Models
- Monte Carlo Simulation
- Posterior Predictive Checks
- Prior Sensitivity Analysis
- Regression Standardization
- Missing Data Analysis
- Statistical Visualization

## 12. Project Files

| File | Description |
|---|---|
| [Presentation](ISTDP_Presentation_v16.pdf) | Final project presentation |
| [Individual Report](Report.pdf) | Individual project report |
| [R Analysis Code](Group03_Analysis.R) | Statistical analysis and visualization code |
| [EDA Figure 1](Rplot01.png) | PANAS-NA trajectory |
| [EDA Figure 2](Rplot04.png) | Baseline scores by completion status |
| [Posterior Distributions](Rplot02.png) | Prior, likelihood and posterior distributions |
| [Prior Sensitivity](Rplot03.png) | Posterior treatment effect under three priors |
| [Missing Data Figure — PDF](Rplot.pdf) | Original missing-data visualization |

## 13. Data Availability

The participant-level dataset is not included in this public repository to protect participant privacy.

The R analysis script requires the original dataset, `treatments.csv`, to reproduce the analysis.

## 14. References

- Town et al. (2017) — Halifax Depression Study.
- Cochrane Handbook for Systematic Reviews of Interventions, Section 15.5.3.
- Norman et al. (2003) — Distribution-based benchmarks for interpreting changes in health-related outcome measures.

## 15. About Me

**Aigeremu Jiaerken**

Data Science Student at SDU University

This project was completed as part of the SDS 207 Bayesian Statistics course and is included in my personal academic portfolio.

[Personal Portfolio](https://aigeremujiarken-hash.github.io/)

[GitHub Profile](https://github.com/aigeremujiarken-hash)

[Email](mailto:aigeremujiarken@gmail.com)

## 16. My Contribution

My main responsibility in this group project was the Missing At Random (MAR) analysis.

My contribution focused on:

- Investigating missing post-treatment outcomes.
- Examining the MAR assumption.
- Applying group-specific linear regression models.
- Using regression standardization to estimate mean changes for all 86 participants.
- Constructing approximate Normal likelihoods under MAR.
- Estimating the posterior treatment effect.
- Comparing the MAR results with Complete-Case Analysis (CCA).

Through this work, I developed a deeper understanding of missing data analysis, regression modeling, and Bayesian inference.

