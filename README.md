# Predicting Customer Conversion in Bank Marketing Campaigns

### Statistical Inference | Predictive Modeling | Business Analytics

![R](https://img.shields.io/badge/Language-R-276DC3?logo=r)
![Statistical Modeling](https://img.shields.io/badge/Focus-Statistical%20Modeling-008080)
![Dataset](https://img.shields.io/badge/Observations-41%2C188-blue)
![Project](https://img.shields.io/badge/Project-Graduate%20Research-purple)

## Project Overview

Direct marketing campaigns are an important strategy for financial institutions. However, low customer conversion rates and the costs associated with contacting potential customers create a need for more effective targeting strategies.

This project investigates the factors associated with term-deposit subscriptions and compares three statistical modeling approaches:

- Logistic Regression
- Generalized Additive Models (GAM)
- Decision Trees

The objective is to balance statistical interpretability, predictive performance, and practical business value.

## Project Resources

- [Full Research Report (PDF)](report/bank_marketing_research_report.pdf)
- [Project Presentation (PPTX)](presentation/bank_marketing_presentation.pptx)
- [R Source Code](scripts/bank_marketing_analysis.R)
- [Dataset and Documentation](data/)
- [Complete Statistical Visualizations](scripts/)

## Key Findings

- Previous campaign outcomes, economic conditions, and contact month were among the most important predictors of customer conversion.
- Nonlinear modeling revealed a significant relationship between age and subscription probability that conventional linear logistic regression did not capture.
- Bootstrap resampling supported the stability of selected odds ratio estimates.
- GAM achieved the strongest overall predictive performance.
- Retrospective customer targeting identified a subset with a conversion rate of 40.68%, compared with 11.26% across the test sample.

## Research Questions

1. Which customer characteristics, previous campaign factors, and economic indicators are associated with term-deposit subscriptions?
2. Does a generalized additive model capture nonlinear relationships and improve predictive performance compared with logistic regression?
3. Can predicted subscription probabilities help identify customers who may be more promising targets for future marketing campaigns?

## Dataset

The analysis uses the Bank Marketing dataset from the UCI Machine Learning Repository.

| Characteristic | Description |
|---|---|
| Observations | 41,188 |
| Original predictors | 20 |
| Retained model predictors | 15 |
| Response variable | Term-deposit subscription |
| Problem type | Binary classification |
| Subscription rate | 11.27% |
| Data source | UCI Machine Learning Repository |

[Access the original dataset](https://archive.ics.uci.edu/dataset/222/bank+marketing)

## Statistical Methodology and Results

### 1. Data Preparation and Exploratory Analysis

- Data quality assessment
- Missing and unknown value investigation
- Duplicate observation assessment
- Response distribution and class imbalance
- Customer and campaign conversion patterns
- Wilson confidence intervals
- Chi-square tests and Cramér's V
- Correlation analysis
- Predictor selection and data leakage prevention

#### Customer Conversion by Age

<p align="center">
  <img src="scripts/conversion_by_age.png" width="85%" alt="Customer conversion rates by age group">
</p>

Exploratory analysis revealed substantial differences in subscription rates across age groups, motivating further investigation of nonlinear age effects.

Additional visualizations:

- [Subscription distribution](scripts/subscription_distribution.png)
- [Conversion by occupation](scripts/conversion_by_occupation.png)

### 2. Logistic Regression and Statistical Inference

- Binary logistic regression
- Model singularity investigation and correction
- Generalized variance inflation factors
- Likelihood ratio tests
- Odds ratio estimation
- Wald confidence intervals
- Bootstrap resampling with 1,000 replications

#### Factors Associated with Customer Conversion

<p align="center">
  <img src="scripts/odds_ratios.png" width="95%" alt="Adjusted odds ratios with 95 percent confidence intervals">
</p>

Customers with a successful previous campaign outcome had approximately 6.27 times the adjusted odds of subscription compared with customers whose previous campaign was unsuccessful.

Telephone contact, higher Euribor rates, and additional current campaign contacts were associated with lower subscription odds.

Additional visualizations:

- [Multicollinearity diagnostics](scripts/adjusted_gvif.png)
- [Predictor importance from logistic regression](scripts/lg_variable_importance.png)
- [Bootstrap distributions](scripts/bootstrap_distributions.png)
- [Bootstrap confidence intervals](scripts/bootstrap_confidence_intervals.png)

### 3. Nonlinear Statistical Modeling

- Natural cubic splines
- Generalized additive models
- Penalized smooth functions
- Restricted maximum likelihood estimation
- Basis dimension diagnostics
- Concurvity assessment
- Model sensitivity analysis

#### Nonlinear Association Between Age and Customer Conversion

<p align="center">
  <img src="scripts/gam_age_effect.png" width="90%" alt="Nonlinear age effect estimated using GAM">
</p>

Although the linear age coefficient was not statistically significant, nonlinear modeling identified a significant relationship between age and subscription odds.

The estimated smooth effect exhibited a U-shaped pattern, with wider uncertainty at older ages.

Additional visualizations:

- [AIC comparison of age model specifications](scripts/aic_age_model_comparison.png)
- [Smooth effects from the extended GAM](scripts/gam_extended_smooth_effects.png)
- [Overall concurvity diagnostics](scripts/gam_concurvity_diagnostics.png)
- [Pairwise concurvity heatmap](scripts/concurvity_heatmap.png)

### 4. Decision Tree Modeling

- Recursive partitioning
- Complexity parameter tuning
- Customer segmentation
- Variable importance analysis

#### Interpretable Customer Segmentation

<p align="center">
  <img src="scripts/decision_tree_summary.png" width="75%" alt="Simplified decision tree showing customer conversion segments">
</p>

The decision tree identified distinct customer segments based primarily on economic conditions and previous campaign outcomes.

Among the training observations, customers with a low Euribor rate and a successful previous campaign had an observed subscription rate of approximately 74.29%.

The diagram presents a simplified representation of the fitted tree. Predictive evaluation was conducted using the complete fitted model.

Additional visualizations:

- [Decision tree rules](scripts/decision_tree_rules.png)
- [Complexity parameter tuning](scripts/decision_tree_tuning.png)
- [Decision tree variable importance](scripts/tree_variable_importance.png)

### 5. Predictive Validation

- Stratified 80/20 training-testing split
- Five-fold cross-validation
- Out-of-fold predictions
- Classification threshold selection using Youden's index
- ROC and precision-recall analysis
- Paired DeLong tests
- Holm multiple-testing adjustment
- Brier scores and probability calibration
- Confusion matrices and classification metrics

After duplicate removal, the predictive dataset contained 41,176 observations.

| Dataset | Observations |
|---|---:|
| Training | 32,942 |
| Testing | 8,234 |

Classification thresholds were selected using out-of-fold training predictions rather than test-set outcomes.

[View cross-validated classification performance](scripts/cross_validated_classification_performance.png)

## Predictive Model Performance

### ROC and Precision-Recall Analysis

<p align="center">
  <img src="scripts/roc_curves.png" width="48%" alt="ROC curves">
  <img src="scripts/precision_recall_curves.png" width="48%" alt="Precision-recall curves">
</p>

GAM achieved the highest ROC-AUC and precision-recall AUC.

Paired DeLong tests indicated that the improvement in ROC-AUC over logistic regression was statistically significant after Holm adjustment (adjusted p-value = 0.0114), although the absolute improvement was modest.

### Probability Calibration

<p align="center">
  <img src="scripts/Calibration_curves.png" width="85%" alt="Probability calibration curves">
</p>

GAM achieved the lowest Brier score, corresponding to approximately a 20.44% reduction in mean squared probability prediction error relative to the constant-probability reference model.

### Classification Performance

<p align="center">
  <img src="scripts/confusion_matrices.png" width="95%" alt="Test-set confusion matrices">
</p>

The decision tree identified more actual subscribers but generated more false positives. GAM provided a more favorable balance between sensitivity, specificity, and precision.

### Comprehensive Model Comparison

| Evaluation Metric | Logistic Regression | GAM | Decision Tree |
|---|---:|---:|---:|
| ROC-AUC | 0.7796 | **0.7871** | 0.7646 |
| PR-AUC | 0.4038 | **0.4319** | 0.4158 |
| Brier Score | 0.08194 | **0.07949** | 0.08256 |
| Accuracy | 84.86% | **85.74%** | 81.75% |
| Sensitivity | 56.63% | 58.14% | **63.75%** |
| Specificity | 88.44% | **89.24%** | 84.03% |
| Precision | 38.32% | **40.68%** | 33.62% |
| F1 Score | 0.4571 | **0.4787** | 0.4402 |
| Balanced Accuracy | 72.54% | 73.69% | **73.89%** |

**Overall conclusion:** GAM provided the most favorable balance between nonlinear flexibility, statistical interpretability, and predictive performance.

## Business Implications

The retrospective customer-targeting analysis demonstrates the potential value of predictive modeling in marketing resource allocation.

| Targeting Metric | Result |
|---|---:|
| Total test observations | 8,234 |
| Customers selected by GAM | 1,325 |
| Actual subscribers identified | 539 |
| Proportion of customers selected | 16.09% |
| Proportion of subscribers captured | 58.14% |
| Overall conversion rate | 11.26% |
| Targeted conversion rate | **40.68%** |
| Retrospective marketing lift | **3.61x** |

By selecting approximately 16% of the test sample, GAM identified approximately 58% of actual subscribers.

The selected group exhibited an observed conversion rate approximately 3.61 times the overall test-sample conversion rate.

These findings suggest that statistical models can help prioritize customers with higher estimated subscription probabilities.

The results represent a retrospective evaluation rather than a guaranteed improvement in future campaign profitability.

## Tools and Technologies

**Programming Language:** R

**Development Environment:** RStudio

| Package | Application |
|---|---|
| ggplot2 | Statistical visualization |
| mgcv | Generalized additive modeling |
| car | Regression diagnostics |
| caret | Model training and cross-validation |
| rpart | Decision tree modeling |
| rpart.plot | Decision tree visualization |
| pROC | ROC analysis and DeLong tests |
| PRROC | Precision-recall analysis |
| splines | Natural cubic spline modeling |

## Technical Skills Demonstrated

- Statistical computing
- Exploratory data analysis
- Data preprocessing and feature engineering
- Statistical hypothesis testing
- Regression modeling
- Nonlinear statistical modeling
- Bootstrap inference
- Model diagnostics
- Predictive model validation
- Data visualization
- Business-oriented statistical interpretation
- Academic research and technical reporting

## Repository Structure

```text
bank-marketing-conversion-prediction/
├── data/
│   ├── README.md
│   └── Bank Marketing dataset
├── scripts/
│   ├── README.md
│   ├── bank_marketing_analysis.R
│   └── Statistical visualizations (.png)
├── report/
│   ├── README.md
│   └── bank_marketing_research_report.pdf
├── presentation/
│   ├── README.md
│   └── bank_marketing_presentation.pdf
├── .gitignore
├── LICENSE
└── README.md
```

## Reproducibility

To access the analysis:

1. Download or clone this repository.
2. Open the R script in RStudio.
3. Install the required R packages.
4. Specify the appropriate path to the dataset.
5. Execute the analysis sequentially.

The accompanying R script was consolidated from the original analysis records and has not yet been rerun in its entirety.

## Limitations

- Observational data do not establish causal relationships.
- Class imbalance requires evaluation beyond conventional accuracy.
- Economic predictors exhibit substantial nonlinear dependencies.
- Random validation does not fully assess performance across future economic periods.
- Customer identifiers were unavailable to investigate repeated observations.
- Classification thresholds were not optimized using actual marketing costs and revenue.
- Exploratory model specification used the full dataset before predictive validation.

## Future Research

Future extensions will investigate:

- Random Forest
- Extreme Gradient Boosting (XGBoost)

The central research question is:

> Does a more advanced machine learning algorithm provide enough predictive improvement to justify sacrificing some statistical interpretability?

Future comparisons will consider predictive performance, probability calibration, computational complexity, and model interpretability.

## Academic Context

**Course:** STAT 696 – Statistical Computing

**Institution:** Minnesota State University, Mankato

**Semester:** Fall 2026

## Data Reference

Moro, S., Rita, P., & Cortez, P. (2014). Bank Marketing [Dataset]. UCI Machine Learning Repository.

https://doi.org/10.24432/C5K306

The original dataset is distributed under the Creative Commons Attribution 4.0 International license.
