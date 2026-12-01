
# Bayesian Analysis of ISTDP Treatment Effectiveness

**Course:** SDS 207 — Bayesian Statistics  
**Project Type:** Academic Group Project  
**Group:** 03  
**Team Members:** Aigeremu, Lailya, Zhanar, Alpamys, Rustem  
**My Main Contribution:** Missing at Random (MAR) Analysis

This project investigates the effectiveness of Intensive Short-Term Dynamic Psychotherapy (ISTDP) in reducing negative affect among patients with treatment-resistant depression.

We use Bayesian statistical methods to estimate the treatment effect, quantify uncertainty, and examine the sensitivity of our conclusions to different prior assumptions and missing data.

## Research Question

How likely is ISTDP to reduce negative affect more than waitlist control?

## Dataset

- Total participants: 86
- ISTDP treatment group: 43
- Waitlist control group: 43
- Complete cases: 75
- Missing post-treatment outcomes: 11
- Outcome variable: PANAS-NA score
- Measurements: Baseline and post-treatment

A negative change in PANAS-NA indicates improvement.

## Methodology

- Data Cleaning and Preprocessing
- Exploratory Data Analysis (EDA)
- Normal-Normal Conjugate Bayesian Model
- Posterior Distribution Estimation
- Monte Carlo Simulation
- Prior Sensitivity Analysis
- Posterior Predictive Checks
- Missing At Random (MAR) Analysis
- Missing Not At Random (MNAR) Sensitivity Analysis

## Key Findings

Under the literature-based prior, the estimated posterior treatment effect was -12.172 PANAS-NA points.

| Statistic | Result |
|---|---:|
| Posterior Mean | -12.172 |
| Posterior SD | 1.436 |
| 95% Credible Interval | [-14.987, -9.356] |
| Probability of Treatment Benefit | >99.9999% |

The results provide strong evidence that ISTDP reduces negative affect more than waitlist control in the studied population.

The direction of the treatment effect remains consistent across the three prior specifications, although its magnitude is sensitive to strong skeptical assumptions.

## Prior Sensitivity Analysis

| Prior | Posterior Mean | 95% Credible Interval |
|---|---:|---|
| Weakly Informative | -12.540 | [-15.490, -9.590] |
| Literature-Based | -12.172 | [-14.987, -9.356] |
| Skeptical | -4.371 | [-6.255, -2.488] |

## Missing Data Sensitivity Analysis

| Scenario | Posterior Mean | 95% Credible Interval |
|---|---:|---|
| Complete-Case Analysis | -12.172 | [-14.987, -9.356] |
| MAR | -12.515 | [-14.860, -10.170] |
| Zero Change | -10.258 | [-13.049, -7.467] |
| +5 Worsening | -9.598 | [-12.611, -6.585] |

The estimated treatment advantage remains under all examined missing-data scenarios.


## Visualizations

### EDA — PANAS-NA Trajectory

![PANAS-NA Trajectory](Rplot01.png)

### EDA — Baseline Scores by Completion Status

![Baseline Scores by Completion Status](Rplot04.png)

### Prior, Likelihood and Posterior Distributions

![Posterior Distributions](Rplot02.png)

### Prior Sensitivity Analysis

![Prior Sensitivity](Rplot03.png)


## Project Files

| File | Description |
|---|---|
| [R Analysis Code](Group03_Analysis.R) | Statistical analysis and visualizations |
| [Presentation](ISTDP_Presentation_v16.pdf) | Final project presentation |
| [Individual Report](Report.pdf) | Individual project report |
| [Missing Data Visualization](Rplot.pdf) | Baseline scores by completion status |

## Tools and Skills

- R
- RStudio
- Bayesian Statistics
- Statistical Modeling
- Data Visualization
- Missing Data Analysis
- Sensitivity Analysis

## Data Availability

The participant-level dataset is not included in this public repository to protect participant privacy.

The R script requires the original dataset, `treatments.csv`, to reproduce the analysis.

## My Contribution

My main contribution to this project was the Missing at Random (MAR) analysis.

- Group-specific regression models
- Estimation of mean PANAS-NA changes
- Calculation of sampling variances and standard errors
- Construction of likelihood distributions
- Preparation of the group presentation, including methodology, mathematical formulas, and research results


## Portfolio Owner

Aigeremu Jiaerken

Data Science Student — SDU University

[Personal Portfolio](https://aigeremujiarken-hash.github.io/)
