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

## Statistical Methodology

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

### 2. Logistic Regression and Statistical Inference

- Binary logistic regression
- Model singularity investigation and correction
- Generalized variance inflation factors
- Likelihood ratio tests
- Odds ratio estimation
- Wald confidence intervals
- Bootstrap resampling with 1,000 replications

### 3. Nonlinear Modeling

- Natural cubic splines
- Generalized additive models
- Penalized smooth functions
- Restricted maximum likelihood estimation
- Basis dimension diagnostics
- Concurvity assessment
- Model sensitivity analysis

### 4. Decision Tree Modeling

- Recursive partitioning
- Complexity parameter tuning
- Customer segmentation
- Variable importance analysis

### 5. Predictive Validation

- Stratified 80/20 training-testing split
- Five-fold cross-validation
- Out-of-fold predictions
- Classification threshold optimization using Youden's index
- ROC and precision-recall analysis
- Paired DeLong tests
- Holm multiple-testing adjustment
- Brier scores and probability calibration
- Confusion matrices and classification metrics

## Model Performance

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

GAM provided the most favorable overall balance between nonlinear flexibility, statistical interpretability, and predictive performance.

The decision tree achieved the highest sensitivity and balanced accuracy, but generated more false positive predictions.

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
| Targeted conversion rate | 40.68% |
| Retrospective marketing lift | **3.61x** |

These findings suggest that statistical models can help prioritize customers with higher estimated subscription probabilities.

The results represent a retrospective evaluation rather than a guaranteed improvement in future campaign profitability.

## Tools and Technologies

**Programming Language:** R

**Development Environment:** RStudio

**Statistical and Visualization Packages:**

- ggplot2
- mgcv
- car
- caret
- rpart
- rpart.plot
- pROC
- PRROC
- splines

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

## Limitations

- Observational data do not establish causal relationships.
- Class imbalance requires evaluation beyond conventional accuracy.
- Economic predictors exhibit substantial nonlinear dependencies.
- Random validation does not fully assess performance across future economic periods.
- Customer identifiers were unavailable to investigate repeated observations.
- Classification thresholds were not optimized using actual marketing costs and revenue.
- Exploratory model specification used the full dataset before predictive validation.

## Future Research

Future extensions will investigate Random Forest and Extreme Gradient Boosting (XGBoost).

The central research question is:

> Does a more advanced machine learning algorithm provide enough predictive improvement to justify sacrificing some statistical interpretability?

Future comparisons will consider predictive performance, probability calibration, computational complexity, and model interpretability.

## Reproducibility

The accompanying R script documents the statistical analysis workflow. It was consolidated from the original analysis records and has not yet been rerun in its entirety.

## Academic Context

**Course:** STAT 696 – Statistical Computing

**Institution:** Minnesota State University, Mankato

**Semester:** Fall 2026

## Data Reference

Moro, S., Rita, P., & Cortez, P. (2014). Bank Marketing [Dataset]. UCI Machine Learning Repository.

https://doi.org/10.24432/C5K306
