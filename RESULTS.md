# Results

All results are exploratory: a pilot on another copy of the data preceded the analysis plan, and some analytic details were set after results had been seen (see the provenance note in [`PLAN.md`](PLAN.md)). "PRIMARY" marks the main question the audit answers, not a confirmatory test. Every number below comes from a file in `results/`; the notebook that produces them is `notebooks/audit.ipynb` (outputs in `notebooks/audit_executed.ipynb`).

**Use of AI.** Claude (Anthropic), an AI assistant accessed through Claude Code, wrote the analysis code, proposed the analytic choices the author's plan left open, ran the analysis and drafted this document (27 November to 1 December 2026). Python results were cross-checked against a separate base-R recomputation (`R/crosscheck.R`), also written by Claude. Janielle K. Taylor reviewed the code and results. See README, "Contributions and use of AI".

## Run and verification

- **Data:** UCI `diabetic_data.csv`, SHA-256 `0689e7ec…df97` (not committed; see `data/README.md`).
- **Original run:** 28 November 2026. **Independent re-run:** 1 December 2026, in a fresh environment built from the pinned `requirements.txt` (Python 3.13). It reproduced every table exactly.
- **R cross-check** (R 4.3.3, base R only), from the saved test-set predictions:

| Quantity | Python | R | Absolute difference |
|---|---:|---:|---:|
| Overall AUROC, logistic regression | 0.644597 | 0.644597 | 0 |
| Calibration slope, logistic regression, Black patients | 0.952628 | 0.952628 | 2.7e-15 |
| False-negative rate of the flag, Black patients | 0.664773 | 0.664773 | 0 |

This checks the metric calculations, not the model fitting.

## Cohort

101,766 encounters (71,518 patients) → 99,343 after excluding discharges to death or hospice (2,423 encounters) → 99,340 after excluding unknown gender (3) → 69,987 patients, one encounter each (`results/exclusions.csv`). 6,285 patients (9.0%) were readmitted within 30 days. Patient-level split: 48,990 training and 20,997 test patients, of whom 1,884 (9.0%) were readmitted.

A data-quality check (notebook Step 2) found 17 patients whose first encounter was excluded and who enter the cohort through a later encounter. For 5 of them the excluded encounter was coded "Expired", which is impossible as recorded and suggests `encounter_id` order is not strictly chronological. The effect on the results is negligible.

## Overall performance (test set, 20,997 patients)

| Model | AUROC (95% CI) | Brier score | Calibration slope (95% CI) | Calibration intercept (95% CI) | O/E |
|---|---|---:|---|---|---:|
| Logistic regression | 0.645 (0.631 to 0.658) | 0.0793 | 0.96 (0.88 to 1.04) | 0.00 (−0.04 to 0.05) | 1.00 |
| Gradient boosting | 0.649 (0.636 to 0.662) | 0.0791 | 1.04 (0.95 to 1.12) | 0.01 (−0.04 to 0.05) | 1.01 |

## Primary: does the calibration slope differ by race?

No evidence that it does: likelihood-ratio test of the race × logit(predicted risk) interaction for logistic regression, χ² = 2.55, df = 4, p = 0.64 (`results/PRIMARY_slope_by_race_interaction.csv`). White and Black patients have precise slopes close to 1. The three smaller groups have 36 to 42 events each, and their intervals are too wide to rule out a meaningful difference.

![Calibration by race](figures/calibration_by_race.png)

### Calibration by race: logistic regression (PRIMARY model)

| Group | Patients | Readmitted | Slope (95% CI) | Intercept (95% CI) | O/E |
|---|---:|---:|---|---|---:|
| All | 20,997 | 1,884 | 0.96 (0.88 to 1.04) | 0.00 (−0.04 to 0.05) | 1.00 |
| White | 15,711 | 1,414 | 0.94 (0.85 to 1.04) | −0.01 (−0.07 to 0.04) | 0.99 |
| Black | 3,755 | 352 | 0.95 (0.77 to 1.14) | 0.10 (−0.01 to 0.21) | 1.09 |
| Asian/Other | 488 | 42 | 1.16 (0.60 to 1.71) | 0.01 (−0.31 to 0.33) | 1.01 |
| Unknown | 582 | 40 | 1.14 (0.44 to 1.83) | −0.18 (−0.50 to 0.15) | 0.85 |
| Hispanic | 461 | 36 | 1.35 (0.76 to 1.94) | −0.09 (−0.43 to 0.26) | 0.93 |

### Calibration by race: gradient boosting (sensitivity analysis)

| Group | Patients | Readmitted | Slope (95% CI) | Intercept (95% CI) | O/E |
|---|---:|---:|---|---|---:|
| All | 20,997 | 1,884 | 1.04 (0.95 to 1.12) | 0.01 (−0.04 to 0.05) | 1.01 |
| White | 15,711 | 1,414 | 1.02 (0.92 to 1.12) | −0.01 (−0.07 to 0.05) | 0.99 |
| Black | 3,755 | 352 | 1.03 (0.83 to 1.23) | 0.10 (−0.01 to 0.21) | 1.09 |
| Asian/Other | 488 | 42 | 0.98 (0.42 to 1.54) | 0.03 (−0.29 to 0.35) | 1.03 |
| Unknown | 582 | 40 | 1.72 (1.00 to 2.45) | −0.16 (−0.49 to 0.16) | 0.86 |
| Hispanic | 461 | 36 | 1.51 (0.90 to 2.13) | −0.09 (−0.44 to 0.25) | 0.92 |

## Exploratory analyses

None of these were confirmatory, and none are adjusted for multiple comparisons.

### Heterogeneity tests

The payer intercept test (p = 0.022) would not survive a Bonferroni correction across the 7 exploratory tests (threshold 0.007).

| Model | Stratum | Test | χ² | df | p | Label |
|---|---|---|---:|---:|---:|---|
| Logistic regression | Race | Slope differs | 2.55 | 4 | 0.636 | PRIMARY |
| Logistic regression | Race | Intercept differs | 4.65 | 4 | 0.325 | exploratory |
| Logistic regression | Payer | Slope differs | 7.35 | 5 | 0.196 | exploratory |
| Logistic regression | Payer | Intercept differs | 13.15 | 5 | 0.022 | exploratory |
| Gradient boosting | Race | Slope differs | 6.01 | 4 | 0.199 | exploratory |
| Gradient boosting | Race | Intercept differs | 4.53 | 4 | 0.340 | exploratory |
| Gradient boosting | Payer | Slope differs | 2.79 | 5 | 0.732 | exploratory |
| Gradient boosting | Payer | Intercept differs | 12.19 | 5 | 0.032 | exploratory |

### Calibration by payer

Patients with no payer recorded were underpredicted (O/E 1.08; intercept 95% CI 0.01 to 0.15). For Medicare patients the logistic-regression slope was 0.80 (0.64 to 0.96), meaning predictions were too spread out. Privately insured patients were overpredicted by point estimate (O/E 0.91), but their intercept CI includes 0.

#### Logistic regression

| Group | Patients | Readmitted | Slope (95% CI) | Intercept (95% CI) | O/E |
|---|---:|---:|---|---|---:|
| All | 20,997 | 1,884 | 0.96 (0.88 to 1.04) | 0.00 (−0.04 to 0.05) | 1.00 |
| Medicare | 5,977 | 552 | 0.80 (0.64 to 0.96) | −0.06 (−0.15 to 0.02) | 0.94 |
| Missing | 9,071 | 896 | 1.03 (0.91 to 1.15) | 0.08 (0.01 to 0.15) | 1.08 |
| Medicaid | 655 | 59 | 0.87 (0.41 to 1.32) | 0.11 (−0.16 to 0.38) | 1.10 |
| Private | 3,932 | 277 | 1.06 (0.84 to 1.28) | −0.10 (−0.22 to 0.02) | 0.91 |
| Self-pay | 941 | 64 | 0.73 (0.24 to 1.21) | −0.16 (−0.41 to 0.10) | 0.87 |
| Other | 421 | 36 | 0.79 (0.13 to 1.44) | 0.15 (−0.20 to 0.49) | 1.14 |

#### Gradient boosting

| Group | Patients | Readmitted | Slope (95% CI) | Intercept (95% CI) | O/E |
|---|---:|---:|---|---|---:|
| All | 20,997 | 1,884 | 1.04 (0.95 to 1.12) | 0.01 (−0.04 to 0.05) | 1.01 |
| Medicare | 5,977 | 552 | 0.93 (0.76 to 1.09) | −0.04 (−0.13 to 0.05) | 0.97 |
| Missing | 9,071 | 896 | 1.09 (0.97 to 1.22) | 0.08 (0.01 to 0.15) | 1.08 |
| Medicaid | 655 | 59 | 1.04 (0.57 to 1.51) | 0.08 (−0.19 to 0.35) | 1.08 |
| Private | 3,932 | 277 | 1.02 (0.79 to 1.24) | −0.12 (−0.24 to 0.01) | 0.90 |
| Self-pay | 941 | 64 | 0.93 (0.52 to 1.34) | −0.20 (−0.46 to 0.06) | 0.84 |
| Other | 421 | 36 | 1.06 (0.44 to 1.68) | 0.08 (−0.27 to 0.43) | 1.08 |

### AUROC by group (exploratory; bootstrap 95% CIs)

| Group | Readmitted | Logistic regression | Gradient boosting |
|---|---:|---|---|
| White | 1,414 | 0.642 (0.627 to 0.658) | 0.646 (0.631 to 0.662) |
| Black | 352 | 0.640 (0.607 to 0.670) | 0.647 (0.616 to 0.675) |
| Asian/Other | 42 | 0.672 (0.581 to 0.755) | 0.629 (0.545 to 0.721) |
| Unknown | 40 | 0.664 (0.581 to 0.743) | 0.720 (0.631 to 0.798) |
| Hispanic | 36 | 0.729 (0.639 to 0.808) | 0.743 (0.650 to 0.825) |
| Medicare | 552 | 0.612 (0.587 to 0.636) | 0.621 (0.595 to 0.648) |
| Missing | 896 | 0.665 (0.646 to 0.684) | 0.665 (0.644 to 0.684) |
| Medicaid | 59 | 0.621 (0.547 to 0.688) | 0.637 (0.560 to 0.716) |
| Private | 277 | 0.641 (0.607 to 0.675) | 0.644 (0.610 to 0.676) |
| Self-pay | 64 | 0.573 (0.488 to 0.654) | 0.600 (0.524 to 0.680) |
| Other | 36 | 0.603 (0.504 to 0.700) | 0.659 (0.562 to 0.747) |

### Error rates at the top-20% flag (logistic regression, cut-off 0.113; exploratory)

| Group | Patients | Flagged | False-negative rate (95% CI) | Gap vs reference (95% CI) | False-positive rate | PPV |
|---|---:|---:|---|---|---:|---:|
| White | 15,711 | 20.9% | 0.63 (0.60 to 0.65) | reference | 0.19 | 0.16 |
| Black | 3,755 | 16.1% | 0.66 (0.61 to 0.71) | +0.04 (−0.01 to 0.09) | 0.14 | 0.19 |
| Asian/Other | 488 | 18.2% | 0.62 (0.47 to 0.76) | −0.01 (−0.16 to 0.14) | 0.16 | 0.18 |
| Unknown | 582 | 17.7% | 0.65 (0.50 to 0.79) | +0.02 (−0.14 to 0.17) | 0.16 | 0.14 |
| Hispanic | 461 | 17.8% | 0.61 (0.45 to 0.78) | −0.02 (−0.18 to 0.15) | 0.16 | 0.17 |
| Medicare | 5,977 | 26.1% | 0.61 (0.57 to 0.65) | reference | 0.25 | 0.14 |
| Missing | 9,071 | 20.8% | 0.59 (0.56 to 0.63) | −0.02 (−0.07 to 0.04) | 0.19 | 0.19 |
| Medicaid | 655 | 15.6% | 0.69 (0.58 to 0.81) | +0.08 (−0.04 to 0.20) | 0.14 | 0.18 |
| Private | 3,932 | 11.2% | 0.73 (0.68 to 0.78) | +0.12 (0.05 to 0.19) | 0.10 | 0.17 |
| Self-pay | 941 | 12.8% | 0.80 (0.69 to 0.89) | +0.19 (0.08 to 0.29) | 0.12 | 0.11 |
| Other | 421 | 11.6% | 0.81 (0.67 to 0.92) | +0.20 (0.05 to 0.32) | 0.11 | 0.14 |

False-negative-rate CIs: 2,000 bootstrap resamples of patients within each group (`results/EXPLORATORY_fnr_bootstrap_ci.csv`). Reference groups: White for race, Medicare for payer.

By race, no gap's CI excludes 0. By payer, privately insured, self-pay and Other patients who were readmitted were missed more often than Medicare patients. Much of this reflects one threshold applied to groups with different risk profiles: Medicare patients are older, so more of them (26.1%) cross the threshold than privately insured patients (11.2%). When base rates differ, equal error rates and calibration within groups cannot both hold, so they are reported side by side (see PLAN.md section 9).

**Comparison with the pilot.** The pilot on Fairlearn's copy of the data also found readmitted patients without Medicare or Medicaid missed more often, the same direction as here. Its finding that patients of Unknown race were flagged less often did not hold up (false-negative rate 0.65 against 0.63 for White patients).

### Decision-curve analysis

The logistic-regression model's net benefit exceeded both "flag everyone" and "flag no one" for decision thresholds from 0.04 to 0.29; at 0.11 its net benefit was 0.012 (`results/EXPLORATORY_decision_curves.csv`).

![Decision curves](figures/EXPLORATORY_decision_curves.png)

### Monitoring rule (demonstration)

Applied to the whole test set as one review period, the illustrative rule in PLAN.md section 11 raised no calibration or false-negative-rate alerts for any race group (notebook Step 9). Its thresholds have not been validated.

## Files

| File | Contents |
|---|---|
| `results/exclusions.csv` | Cohort flow |
| `results/overall_performance.csv` | AUROC and Brier score by model |
| `results/calibration_by_race.csv` | Slope, intercept and O/E by race, both models |
| `results/PRIMARY_slope_by_race_interaction.csv` | The primary test |
| `results/EXPLORATORY_interaction_tests.csv` | All eight heterogeneity tests |
| `results/EXPLORATORY_calibration_by_payer.csv` | Slope, intercept and O/E by payer, both models |
| `results/EXPLORATORY_auroc_by_group.csv` | AUROC with bootstrap CIs |
| `results/EXPLORATORY_fairness_metrics.csv` | Selection rate, FNR, FPR, PPV and O/E at the flag, both models |
| `results/EXPLORATORY_fnr_bootstrap_ci.csv` | False-negative rates with bootstrap CIs and gaps |
| `results/EXPLORATORY_decision_curves.csv` | Net benefit by threshold and group |
| `results/crosscheck_python.csv`, `crosscheck_python_vs_R.csv` | R cross-check |
| `figures/calibration_overall_p_lr.png`, `calibration_overall_p_gb.png` | Overall calibration, each model |
| `figures/calibration_by_race.png` | Calibration by race, logistic regression |
| `figures/EXPLORATORY_decision_curves.png` | Decision curves, overall and by group |
