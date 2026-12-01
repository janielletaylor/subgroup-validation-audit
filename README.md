# Subgroup calibration audit of a 30-day readmission model

**Question.** Is a 30-day readmission risk model equally well calibrated across race and insurance groups?

**Purpose.** A practice run of the methods planned for Aim 2 of the author's proposed dissertation, using public data and a stand-in model.

**Status.** Complete, December 2026. All results are exploratory (see [Analysis plan](#methods)).

## Summary

In 69,987 patients with diabetes from 130 US hospitals (1999–2008), a logistic-regression model of 30-day readmission was well calibrated overall (calibration slope 0.96, 95% CI 0.88 to 1.04) but discriminated only modestly (AUROC 0.645). There was no evidence that the calibration slope differed by race (likelihood-ratio test χ² = 2.55, df = 4, p = 0.64), although the Hispanic, Asian/Other and Unknown groups were too small to rule out meaningful differences. In exploratory analyses, calibration-in-the-large differed by insurance (p = 0.022), and when the top 20% of predicted risk was flagged, the model missed more readmitted patients who were privately insured (73%) or self-paying (80%) than Medicare patients (61%).

<img src="figures/calibration_by_race.png" alt="Calibration by race" width="560">

*Calibration of the logistic-regression model by race on the held-out test set (20,997 patients). Each point is a bin of predicted risk; bars are 95% CIs; the dashed line is perfect calibration. Groups with fewer than 40 events use 5 bins instead of 10.*

## Data

[Diabetes 130-US Hospitals for Years 1999–2008](https://doi.org/10.24432/C5230J) (UCI Machine Learning Repository, CC BY 4.0): a de-identified extract of inpatient encounters for patients with diabetes. The file is not committed; `data/README.md` explains how to download it and check its SHA-256.

| Step | Encounters | Patients |
|---|---:|---:|
| All encounters | 101,766 | 71,518 |
| Exclude discharges to death or hospice | 99,343 | 69,990 |
| Exclude unknown gender | 99,340 | 69,987 |
| Keep each patient's first remaining encounter | 69,987 | 69,987 |

Outcome: readmission within 30 days (`readmitted == "<30"`), which occurred in 6,285 patients (9.0%).

## Methods

1. **Analysis plan.** [`PLAN.md`](PLAN.md). The question, primary comparison, hypotheses and multiplicity rule were committed on 6 November 2026, before any results; a pilot on another copy of the data came first, and the remaining details were documented after the analysis was run. All results are therefore exploratory. Reporting is informed by TRIPOD+AI (Collins et al., *BMJ* 2024); the checklist was not formally completed.
2. **Split.** Patient-level 70/30 train/test split (seed 2026): 48,990 training and 20,997 test patients (1,884 readmitted).
3. **Models.** L2-penalised logistic regression (primary) and gradient boosting (sensitivity analysis), each outputting probabilities. Race and insurance were not used as predictors.
4. **Primary analysis.** Calibration slope by race on the test set, with a likelihood-ratio test of a race × logit(predicted risk) interaction.
5. **Exploratory analyses.** Calibration intercept and observed/expected (O/E) ratio by race and insurance; AUROC by group; false-negative rate, false-positive rate and positive predictive value at a top-20% flag; decision-curve analysis. Confidence intervals are 95%, from bootstrap resampling of patients where noted.
6. **Verification.** Three numbers are recomputed independently in base R (`R/crosscheck.R`) and agree to within 3e-15. A full re-run from a clean environment reproduces every table in `results/` exactly.
7. **Use of AI.** An AI assistant (Claude, Anthropic) drafted the project scaffold and initial plan from the author's research question, was used for the pilot, wrote and ran the analysis code, and proposed the analytic choices the plan left open; see [Contributions and use of AI](#contributions-and-use-of-ai).

## Results

### Primary: calibration slope by race (logistic regression, test set)

| Group | Patients | Readmitted | Calibration slope (95% CI) | O/E |
|---|---:|---:|---|---:|
| All | 20,997 | 1,884 | 0.96 (0.88 to 1.04) | 1.00 |
| White | 15,711 | 1,414 | 0.94 (0.85 to 1.04) | 0.99 |
| Black | 3,755 | 352 | 0.95 (0.77 to 1.14) | 1.09 |
| Asian/Other | 488 | 42 | 1.16 (0.60 to 1.71) | 1.01 |
| Unknown | 582 | 40 | 1.14 (0.44 to 1.83) | 0.85 |
| Hispanic | 461 | 36 | 1.35 (0.76 to 1.94) | 0.93 |

A slope of 1 is ideal; below 1 means predictions are too spread out, above 1 too compressed. Test of a difference in slope across race groups: χ² = 2.55, df = 4, p = 0.64. The gradient-boosting model gives the same conclusion (p = 0.20).

### Exploratory

- **Insurance.** Calibration-in-the-large differed by payer group (p = 0.022; would not survive a Bonferroni correction across the 7 exploratory tests). Patients with no payer recorded were underpredicted (O/E 1.08; intercept 0.08, 95% CI 0.01 to 0.15). For Medicare patients the slope was 0.80 (0.64 to 0.96), meaning predictions were too spread out.
- **Discrimination.** AUROC ranged from 0.64 to 0.73 across race groups and from 0.57 (self-pay) to 0.67 across payer groups, with wide, overlapping intervals in the small groups.
- **Missed readmissions.** At a flag for the top 20% of predicted risk (cut-off 0.113, set on training data), false-negative rates by race were similar; every gap's CI included 0. By payer they were not:

| Payer group | Readmitted | False-negative rate (95% CI) | Gap vs Medicare (95% CI) |
|---|---:|---|---|
| Medicare | 552 | 0.61 (0.57 to 0.65) | reference |
| Missing | 896 | 0.59 (0.56 to 0.63) | −0.02 (−0.07 to 0.04) |
| Medicaid | 59 | 0.69 (0.58 to 0.81) | +0.08 (−0.04 to 0.20) |
| Private | 277 | 0.73 (0.68 to 0.78) | +0.12 (0.05 to 0.19) |
| Self-pay | 64 | 0.80 (0.69 to 0.89) | +0.19 (0.08 to 0.29) |
| Other | 36 | 0.81 (0.67 to 0.92) | +0.20 (0.05 to 0.32) |

  These gaps largely reflect one threshold applied to groups with different risk profiles: Medicare patients are older, and 26% of them were flagged, against 11% of privately insured patients. When base rates differ, equal error rates and calibration within groups cannot both hold, so the two are reported side by side.
- **Clinical usefulness.** The model's net benefit exceeded both "flag everyone" and "flag no one" for decision thresholds from 0.04 to 0.29 ([decision curves](figures/EXPLORATORY_decision_curves.png)).

Full tables are in [`RESULTS.md`](RESULTS.md) and `results/`. Files are prefixed `PRIMARY_` or `EXPLORATORY_`.

## Limitations

- The data span 1999 to 2008 and come from a diabetes cohort in US hospitals, so the numbers may not carry over to current practice or other settings.
- The model is a stand-in for a deployed tool; this is not an audit of a real clinical AI product.
- No neighborhood deprivation measure is available.
- UCI does not document the payer codes, so the payer grouping is an assumption, and 43.5% of patients have no payer recorded. "Missing" may reflect which hospitals reported payer rather than anything about the patients.
- The Hispanic, Asian/Other and Unknown groups have 36 to 42 test-set events, well below the 100 to 200 events recommended for validation studies (Collins et al., *Stat Med* 2016), so their estimates are imprecise.
- Race is recorded by hospitals; Asian and Other are combined because of small numbers.
- Readmissions to other hospitals are not captured.
- Five patients have an encounter after one coded "Expired", so `encounter_id` order may not be strictly chronological.
- The monitoring rule (notebook Step 9) uses illustrative thresholds that have not been validated.
- Individual and causal fairness were not assessed.

## Reproduce

1. Download `diabetic_data.csv` from UCI into `data/` and check its SHA-256 (see `data/README.md`).
2. Install the pinned environment (Python 3.13) and run the analysis (about 3 minutes):

```
pip install -r requirements.txt
cd notebooks
jupyter nbconvert --to notebook --execute audit.ipynb --output audit_executed.ipynb
cd ..
Rscript R/crosscheck.R
```

Every table in `results/` should match the committed version exactly.

## Repository structure

```
PLAN.md                        analysis plan
RESULTS.md                     detailed results
notebooks/audit.ipynb          the analysis (no outputs)
notebooks/audit_executed.ipynb the same notebook with outputs
R/crosscheck.R                 independent recomputation of three numbers in base R
results/                       tables (PRIMARY_*, EXPLORATORY_*)
figures/                       calibration plots and decision curves
data/README.md                 how to obtain and verify the data
requirements.txt               pinned Python packages
```

## Contributions and use of AI

Claude (Anthropic), an AI assistant, was used throughout this project. It drafted the project scaffold around Janielle K. Taylor's research question; she edited the scaffold and committed it on 6 November 2026. Claude was also used for the earlier pilot analysis and, accessed through Claude Code from 27 November to 1 December 2026, wrote and ran the analysis and drafted the documentation. In line with ICMJE and COPE guidance, the AI is not an author; its role is listed task by task below.

| Task | Done by |
|---|---|
| Research question | Janielle K. Taylor |
| Project scaffold, including the analysis-plan template with the question, primary comparison and hypotheses (committed 6 November 2026) | Drafted by Claude; edited and committed by Janielle K. Taylor |
| Pilot analysis on Fairlearn's copy of the data, before the plan was written (not in this repository) | Done with Claude |
| Analytic choices left open by that plan (exclusions, category groupings, predictors, flag threshold, monitoring thresholds) | Proposed by Claude; documented in `PLAN.md` |
| Analysis code (`notebooks/audit.ipynb`) and R cross-check (`R/crosscheck.R`) | Written and run by Claude |
| Results tables and figures | Produced by that code |
| `RESULTS.md`, the later sections of `PLAN.md`, and this README | Drafted by Claude |
| Verification: R cross-check, full re-run from a clean environment, numbers in the documentation checked against `results/` | Carried out by Claude |
| Review of the code and results | Janielle K. Taylor |
| Merging changes into this repository | Janielle K. Taylor |

Janielle K. Taylor is responsible for the content. Commits written by Claude are marked as such in the commit history.

## Citation

Data: Clore J, Cios K, DeShazo J, Strack B. *Diabetes 130-US Hospitals for Years 1999-2008*. UCI Machine Learning Repository; 2014. https://doi.org/10.24432/C5230J. Original study: Strack B, et al. *BioMed Research International*. 2014;2014:781670.

AI assistant: Anthropic. (2026). *Claude* [Large language model]. https://claude.com/claude-code

To cite this repository, use the "Cite this repository" button (from `CITATION.cff`).

## Author

Janielle K. Taylor, MSPH · [github.com/janielletaylor](https://github.com/janielletaylor)
