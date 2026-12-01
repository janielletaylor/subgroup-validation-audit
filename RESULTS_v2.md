# Reference implementation and exploratory results

**Use of AI.** Claude (Anthropic), an AI assistant, wrote this reference implementation, ran the analysis and drafted the accompanying notes, working from the author's PLAN.md and scaffold. The author reviewed the code and results before adding them to this repository and is responsible for the analysis. Python results were cross-checked against an independent base-R recomputation (`R/crosscheck.R`).

**Not pre-registered.** A pilot analysis on Fairlearn's copy of this dataset was run before PLAN.md was written, so every result below, including the primary comparison, is exploratory.

This branch adds a worked reference implementation that follows `PLAN.md` and the notebook outline. `notebooks/audit.ipynb` (the scaffold to write yourself) and the `TODO`s in `PLAN.md` and `README.md` are left untouched.

| Path | What it is |
|---|---|
| `notebooks/audit_reference.ipynb` | Steps 0 to 10, clean (no outputs) |
| `notebooks/audit_reference_executed.ipynb` | Same notebook with outputs from the run below |
| `R/crosscheck.R` | PLAN 13: recomputes overall AUROC, one calibration slope and one false-negative rate in base R |
| `results/` | Tables; files start with `PRIMARY_` or `EXPLORATORY_` |
| `figures/` | Calibration plots and decision curves |

## Run it

1. Put the UCI `diabetic_data.csv` in `data/` (see `data/README.md`; it is git-ignored). Fairlearn's copy will not work, because it has no `patient_nbr` or `payer_code`.
2. `pip install -r requirements.txt` (versions are pinned, and `dcurves` is now included)
3. Open `notebooks/audit_reference.ipynb` and Run All (about 2 minutes).
4. From the repo root: `Rscript R/crosscheck.R` (it reads `results/test_predictions.csv`, which the notebook writes; that file is not committed because it holds patient-level rows).

## Results of the reference run

**Real run, 28 Nov 2026,** on the UCI original (`data/diabetic_data.csv`, not committed). Its SHA-256 (0689e7ec…df97) and size match the copies hosted on GitHub, and its readmission and race counts match Fairlearn's copy exactly. All results are exploratory (not pre-registered). The notebook with outputs is `notebooks/audit_reference_executed.ipynb`; `notebooks/audit_reference.ipynb` is the clean version. Every GUESS in CONFIG was left as is.

- **Cohort:** 101,766 encounters → 69,987 patients after excluding death or hospice discharges (2,423 encounters), 3 with unknown gender, and keeping first encounters. Test set: 20,997 patients, 1,884 readmitted (9.0%).
- **Overall:** AUROC 0.645 (95% CI 0.631 to 0.658) for LR, 0.649 for gradient boosting. Calibration slope 0.96 (0.88 to 1.04).
- **Primary (slope by race, LR):** no evidence the slope differs by race, χ² = 2.55, df = 4, p = 0.64. White 0.94 (0.85 to 1.04), Black 0.95 (0.77 to 1.14). The smaller groups are too imprecise to judge: Hispanic 1.35 (0.76 to 1.94), Unknown 1.14 (0.44 to 1.83), Asian/Other 1.16 (0.60 to 1.71).
- **Exploratory, payer:** calibration-in-the-large differs by payer (p = 0.022). Patients with missing payer are underpredicted (O/E 1.08, intercept CI excludes 0) and privately insured patients are overpredicted by point estimate (O/E 0.91), though their intercept CI (-0.22 to 0.02) includes 0. Medicare's slope is 0.80 (0.64 to 0.96), which means predictions are too spread out for Medicare patients.
- **Exploratory, fairness at the top-20% flag:** false-negative rates are similar by race (0.61 to 0.67). By payer they are not: 0.61 for Medicare vs 0.73 for Private, 0.80 for Self-pay and 0.81 for Other. That is the same direction as the pilot on Fairlearn's copy, where readmitted patients without Medicare or Medicaid were missed more. The pilot's finding that Unknown race was flagged less often did **not** hold up (FNR 0.65 vs 0.63 for White). The notebook has no CIs for these gaps yet.
- **R cross-check:** overall AUROC, Black slope and Black FNR match Python to within 3e-15.
- **Independent re-run, 1 Dec 2026:** in a fresh environment with the pinned `requirements.txt`, the notebook reproduced every table in `results/` exactly (largest difference 0). Running `R/crosscheck.R` under R 4.3.3 reproduced `crosscheck_python_vs_R.csv` exactly.

The pipeline was first tested on a shuffled-outcome file. Those smoke-test numbers are not saved here.

## Choices still open in PLAN.md (marked GUESS in the CONFIG cell)

| PLAN section | Guess |
|---|---|
| 4 | First encounter per patient (lowest encounter_id); 70/30 patient-level split; seed 2026 |
| 3 | Exclude discharges to death or hospice (codes 11, 13, 14, 19, 20, 21) |
| 5 | Predictors as listed; race, payer and weight excluded; ICD-9 chapter groups for diag_1 |
| 6 | Race: White, Black, Hispanic, Asian/Other (combined), Unknown (missing). Payer from payer_code: Medicare, Medicaid, Private, Self-pay, Other, Missing (UCI does not document the codes) |
| 7 | Primary uses logistic regression; gradient boosting is a sensitivity check |
| 9 | Flag = top 20% of predicted risk, threshold fixed on training data; FNR, FPR, PPV and within-group O/E |
| 11 | Monitoring rule carried over from the pilot as a placeholder |
| 13 | R rechecks overall AUROC, the LR slope in Black patients, and the FNR in Black patients |
