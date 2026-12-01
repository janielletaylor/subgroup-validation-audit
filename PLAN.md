# Analysis plan

> **Provenance.** The question, setting, primary comparison and its test, the list of exploratory analyses, the hypotheses and the multiplicity rule were committed on 6 November 2026, before any results were produced ([that version](https://github.com/janielletaylor/subgroup-validation-audit/blob/1c6bfac/PLAN.md)). That version was drafted by Claude (Anthropic), an AI assistant, from Janielle K. Taylor's research question, and edited and committed by her. A pilot on Fairlearn's copy of the data, also done with Claude, preceded that commit. The remaining details (sections 3 to 6, 9, 11 and 13, and the rationale sentences elsewhere) were completed on 1 December 2026, after the analysis had been run, to document the choices implemented in `notebooks/audit.ipynb`. Those choices were proposed by Claude (Anthropic), an AI assistant accessed through Claude Code, which also drafted these sections (see README, "Contributions and use of AI"). Because of the pilot and this timing, every result in this repository is exploratory.

Reporting is informed by the TRIPOD+AI statement (Collins et al., *BMJ* 2024;385:e078378). The checklist has not been formally completed, so the work does not claim adherence to it.

## 1. Question

Is a 30-day readmission risk model equally well calibrated across race and payer groups?

## 2. Setting and limits

- Public data, 130 US hospitals, 1999-2008.
- The model is a stand-in for a deployed tool. This is not an audit of a real clinical AI product.
- No neighborhood deprivation variable is available.

## 3. Outcome

1 = readmitted within 30 days of discharge (`readmitted == "<30"`); 0 = readmitted after 30 days (`">30"`) or not readmitted (`"NO"`).

Exclusions, applied before choosing each patient's encounter:

- Encounters ending in death or hospice (`discharge_disposition_id` 11, 13, 14, 19, 20, 21 in the UCI ID mapping), where readmission is impossible or not the goal of care.
- Encounters with unknown or invalid gender (3).

## 4. Unit and split

One row per patient (`patient_nbr`): the first remaining encounter, taken as the lowest `encounter_id`. This avoids treating one patient's repeat admissions as independent observations, as in the original study of these data (Strack et al., 2014). Patient-level train/test split, 70/30, random seed 2026.

## 5. Predictors and model

- **Numeric (standardised):** time in hospital, numbers of lab procedures, procedures, medications, outpatient, emergency and inpatient visits in the prior year, and number of diagnoses.
- **Categorical (one-hot):** age band, gender, admission type, discharge disposition, admission source, medical specialty (10 most common, Other, Missing), primary diagnosis grouped into ICD-9 chapters, maximum glucose serum, HbA1c result, insulin, metformin, medication change, and any diabetes medication.
- **Not used:** race and payer, because they are the audit variables (the audit asks how a model that does not see them performs across them); weight, which is missing for 96.9% of encounters; and secondary diagnoses and the other 21 medication columns, which this stand-in model leaves out for simplicity.
- **Models:** L2-penalised logistic regression (C = 1.0), the primary model; and histogram gradient boosting, as a sensitivity analysis. Both output predicted probabilities between 0 and 1.

## 6. Strata

- **Race:** White, Black, Hispanic, Asian/Other, Unknown. Source labels are recoded ("Caucasian" to White, "AfricanAmerican" to Black). Asian and Other are combined because each is small, which merges very different populations. Missing race is kept as its own group (Unknown) rather than dropped. White is the reference group. Race here is a category recorded by hospitals, a social construct rather than a biological variable.
- **Payer:** from `payer_code`. Medicare (MC); Medicaid (MD); Private (HM, BC, UN, CP, PO, CM, MP, SI); Self-pay (SP); Other (OG, DM, CH, WC, OT, FR); Missing. UCI does not document these codes, so this grouping is an assumption. Missing (43.5% of patients) is kept as its own group. Private is the reference group.

## 7. PRIMARY comparison (one only)

Calibration slope, by race, on the held-out test set, using the logistic-regression model, with a test of whether the slope differs by race (likelihood-ratio test of a race × logit(predicted risk) interaction).

- Calibration slope: the coefficient on logit(predicted probability) when the outcome is regressed on it. Ideal = 1.
- Calibration is primary and AUROC secondary because a care team acts on the predicted probability itself, and an AUROC alone can hide a subgroup in which risks are systematically over- or understated (Van Calster et al., *BMC Med* 2019).

## 8. Secondary analyses (all exploratory)

- Calibration intercept (calibration-in-the-large) by race.
- Same calibration metrics by payer.
- AUROC by race and by payer, with bootstrap confidence intervals.
- Fairness metrics (section 9).
- Decision-curve analysis (net benefit) by stratum.

## 9. Fairness metrics

A patient is **flagged** if their predicted risk is in the top 20% of the training set (cut-off 0.113 for logistic regression). The 20% is an illustrative capacity assumption: a follow-up programme able to call about one in five discharged patients. Metrics, by race and by payer:

- **False-negative rate** (the main fairness metric): the share of readmitted patients the flag misses. In a follow-up-call programme a missed patient gets no call, so unequal false-negative rates mean unequal access to the intervention.
- **False-positive rate:** the share of patients who were not readmitted but were flagged, that is, unneeded calls.
- **Positive predictive value:** the share of flagged patients who are readmitted, a measure of staff workload per useful call.
- **Calibration within groups** (observed/expected ratio): whether a given predicted risk means the same thing in each group.

When base rates differ between groups, equal error rates and calibration within groups cannot all hold at once (Chouldechova 2017; Kleinberg et al. 2017), so these metrics are reported side by side rather than combined into one score. False-negative rates are given with bootstrap confidence intervals.

## 10. Hypotheses

- H0: calibration slope is homogeneous across strata (no interaction).
- H1: the slope differs by stratum.
- Finding no difference is a valid result. With small groups, however, it is not evidence that calibration is equal.

## 11. Monitoring rule

An illustrative rule, implemented in notebook Step 9 and applied to the test set as one review period:

- **Calibration alert:** a group's observed/expected ratio is outside 0.80 to 1.25 and its 95% CI excludes 1.
- **Equity alert:** a group's false-negative rate exceeds the overall false-negative rate by more than 0.10.
- Groups with fewer than 25 events in a period are pooled over four periods before they are assessed.

The thresholds are placeholders carried over from the pilot and have not been validated. In NIST AI RMF terms the metrics belong to **Measure** and the escalation to **Manage**. Who reviews the alerts, how often, and what triggers modifying or retiring the model (**Govern**) would be set by the organisation that deploys it.

## 12. Multiplicity

One primary comparison. Everything else is secondary and exploratory.

## 13. Cross-check

Three numbers are recomputed in base R (`R/crosscheck.R`) from the saved test-set predictions: overall AUROC for logistic regression (by the Mann-Whitney formula), the logistic-regression calibration slope in Black patients, and the false-negative rate of the flag in Black patients. This checks the metric calculations, not the model fitting.
