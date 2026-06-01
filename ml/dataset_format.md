# Machine Learning Dataset Format Specifications

This document outlines the tabular data schema used to aggregate patient hearing response samples. The collected dataset serves as training features and targets for future supervised classification algorithms.

---

## 📊 Dataset Columns

| Column Name | Data Type | Description / Range |
| :--- | :--- | :--- |
| `age` | Integer | The patient's exact age (Range: `3` to `122`). |
| `age_group` | Categorical | Age category derived from age (`Child`, `Adult`, `Elderly`). |
| `frequency` | Integer | Sound tone frequency tested in Hertz (e.g. `250` to `20000`). |
| `heard_response` | Binary | Audibility result (`1` if heard, `0` if not heard). |
| `total_heard` | Integer | Total number of frequency tones heard during the diagnosis. |
| `total_not_heard` | Integer | Total number of frequency tones missed during the diagnosis. |
| `prediction_label` | Categorical | The classified output target labels (see below). |

---

## 🎯 Target Prediction Labels

Our machine learning classifiers predict one of the three discrete audiological classes:

1. **`Normal Hearing`**: High-fidelity sound perception across expected starting frequencies.
2. **`Mild Hearing Loss`**: Partial tone dropouts, typically restricted to higher pitches.
3. **`Severe Hearing Loss`**: Inability to hear core lower registers and multiple fallbacks.

---

## 📝 Example CSV Data Representation

```csv
age,age_group,frequency,heard_response,total_heard,total_not_heard,prediction_label
25,Adult,19000,1,1,0,Normal Hearing
72,Elderly,11000,0,3,4,Severe Hearing Loss
8,Child,18000,1,5,2,Mild Hearing Loss
```
