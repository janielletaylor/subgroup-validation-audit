# Data

Raw data is not committed (see `.gitignore`). Download it yourself and save it here as `data/diabetic_data.csv`.

**Source.** Diabetes 130-US Hospitals for Years 1999-2008, UCI Machine Learning Repository, dataset 296:
https://archive.ics.uci.edu/dataset/296. Unzip the download and copy `diabetic_data.csv` into this folder.

**Use the UCI original, not Fairlearn's copy.** `fairlearn.datasets.fetch_diabetes_hospital` returns a cleaned
version with no `patient_nbr` or `payer_code`, so the patient-level split and the payer strata cannot be built from it.
The notebook stops with an error if those columns are missing.

**Check you have the right file.** Expected: 101,766 rows plus a header, 50 columns.

| Line endings | SHA-256 |
|---|---|
| Windows (CRLF), as shipped in the UCI zip | `0689e7ec031237dc63031b938805c48377748761a3b26acab621567afa24df97` |
| Unix (LF), as found in some GitHub mirrors | `da21942c25a10a51a8842907ab01a8530b06232616b17d317441d592a20c4359` |

Both hashes are the same content, and the analysis gives identical results with either one.
On macOS or Linux run `shasum -a 256 data/diabetic_data.csv`; in Windows PowerShell run `Get-FileHash data\diabetic_data.csv`.

**Licence and citation.** CC BY 4.0, so attribution is required:

- Clore J, Cios K, DeShazo J, Strack B. *Diabetes 130-US Hospitals for Years 1999-2008* [dataset]. UCI Machine Learning Repository; 2014. https://doi.org/10.24432/C5230J
- Strack B, DeShazo JP, Gennings C, et al. Impact of HbA1c measurement on hospital readmission rates: analysis of 70,000 clinical database patient records. *BioMed Research International*. 2014;2014:781670.
