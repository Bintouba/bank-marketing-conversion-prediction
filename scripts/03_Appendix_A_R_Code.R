# STAT 696 — Bank marketing conversion analysis
# Install missing packages
packages <- c("ggplot2", "car", "mgcv", "boot", "caret", "rpart", "rpart.plot", "pROC", "PRROC", "dplyr", "tidyr")
# install.packages(setdiff(packages, rownames(installed.packages())))
invisible(lapply(packages, library, character.only = TRUE))
library(splines)

# ============================================================
# STAT 696: Bank Marketing Conversion Analysis
# Exploratory Data Analysis (EDA)
# ============================================================

# Our goal is to understand which customer and campaign
# characteristics are associated with term-deposit subscriptions.


# ------------------------------------------------------------
# 1. Load the dataset
# ------------------------------------------------------------


bank <- read.csv("Appendix_B_Data.csv")

# Confirm the number of observations and variables.
dim(bank)

# Check the variable names and their data types.
names(bank)
str(bank)

# Get a general overview of the dataset.
summary(bank)

# ------------------------------------------------------------
# 2. Check data quality
# ------------------------------------------------------------

# Count missing values in each variable.
colSums(is.na(bank))

# checking for duplicates
sum(duplicated(bank))

# Review the distributions of numerical variables.
summary(bank[, sapply(bank, is.numeric)])

# Examine the categories in all character variables.
categorical_vars <- names(bank)[sapply(bank, is.character)]
lapply(bank[categorical_vars], table)


# ------------------------------------------------------------
# 3. Examine the subscription outcome
# ------------------------------------------------------------

# Count successful and unsuccessful subscriptions.
table(bank$y)

# Calculate the proportion of each outcome.
prop.table(table(bank$y))

# Create a binary response variable for statistical modeling.
# A value of 1 represents a subscription; 0 represents no subscription.
bank$subscribed <- ifelse(bank$y == "yes", 1, 0)

# Confirm that the binary variable matches the original outcome.
table(bank$subscribed)


# ------------------------------------------------------------
# 4. Visualize overall campaign outcomes
# ------------------------------------------------------------


library(ggplot2)

# Compare the number of successful and unsuccessful subscriptions.
print(ggplot(bank, aes(x = y, fill = y)) + geom_bar() + scale_fill_manual(values = c("no" = "#F8766D", "yes" = "#00BFC4")) + labs(title = "Bank Marketing Campaign Outcomes", x = "Subscription Outcome", y = "Number of Customers") + theme_minimal() + guides(fill = "none"))


# ------------------------------------------------------------
# 5. Explore customer characteristics
# ------------------------------------------------------------

# Check how many observations belong to each occupation.
table(bank$job)

# Review education levels and other customer characteristics.
table(bank$education)
table(bank$marital)
table(bank$housing)
table(bank$loan)
table(bank$default)

# Calculate the subscription rate for each occupation.
# Because subscribed is coded as 0 and 1, its mean is the
# proportion of observations resulting in a subscription.
job_conversion <- aggregate(subscribed ~ job, data = bank, FUN = mean)

# Express the rates as percentages and sort from highest to lowest.
job_conversion$conversion_rate <- round(job_conversion$subscribed * 100, 2)
job_conversion <- job_conversion[order(-job_conversion$conversion_rate), ]

# Display the results.
job_conversion

# Visualize occupation-level conversion rates.
# We compare percentages rather than raw counts because the
# number of observations differs across occupations.
print(ggplot(job_conversion, aes(x = reorder(job, conversion_rate), y = conversion_rate)) + geom_col(fill = "#159895") + coord_flip() + labs(title = "Conversion Rates by Occupation", x = "Occupation", y = "Conversion Rate (%)") + theme_minimal())


# ------------------------------------------------------------
# 6. Explore previous marketing campaigns
# ------------------------------------------------------------

# Review the number of observations in each previous outcome group.
table(bank$poutcome)

# Compare subscription rates by previous campaign outcome.
# These are descriptive associations, not causal effects.
aggregate(subscribed ~ poutcome, data = bank, FUN = mean)

# Compare subscription rates by contact method.
aggregate(subscribed ~ contact, data = bank, FUN = mean)

# Examine subscription rates across months.
# Month differences may reflect economic conditions or changes
# in the customers selected for each campaign.
aggregate(subscribed ~ month, data = bank, FUN = mean)

# Compare subscription rates across education levels.
aggregate(subscribed ~ education, data = bank, FUN = mean)


# ------------------------------------------------------------
# 7. Explore numerical variables
# ------------------------------------------------------------

# Review age, contact frequency, and other numerical predictors.
summary(bank[, sapply(bank, is.numeric)])

# Examine the number of contacts during the current campaign.
# Extreme values should be investigated, not removed automatically.
summary(bank$campaign)
table(bank$campaign)

# The value 999 in pdays indicates no valid elapsed-days value recorded.
# It should not be interpreted as an actual waiting period.
table(bank$pdays == 999)


# ------------------------------------------------------------
# 8. Compare conversion rates across age groups
# ------------------------------------------------------------

# Create age groups to make the descriptive comparison easier.
# These groups are for EDA; we can retain continuous age in our models.
bank$age_group <- cut(bank$age, breaks = c(0, 25, 35, 45, 55, 65, Inf), labels = c("17-25", "26-35", "36-45", "46-55", "56-65", "66+"))

# Calculate the subscription rate within each age group.
age_conversion <- aggregate(subscribed ~ age_group, data = bank, FUN = mean)
age_conversion$conversion_rate <- round(age_conversion$subscribed * 100, 2)

# Display the age-group conversion rates.
age_conversion

# Visualize how subscription rates differ across age groups.
print(ggplot(age_conversion, aes(x = age_group, y = conversion_rate)) + geom_col(fill = "#159895") + geom_text(aes(label = paste0(conversion_rate, "%")), vjust = -0.4) + scale_y_continuous(expand = expansion(mult = c(0, 0.12))) + labs(title = "Conversion Rate by Age Group", x = "Age Group", y = "Conversion Rate (%)") + theme_minimal())


# ------------------------------------------------------------
# 9. Examine correlations between numerical variables
# ------------------------------------------------------------

# Select the numerical variables and calculate Pearson correlations.
# Strong correlations may indicate overlapping information among
# predictors, which will be investigated before regression modeling.
numeric_data <- bank[, sapply(bank, is.numeric)]
cor_matrix <- cor(numeric_data)

# Round the matrix to make the results easier to read.
round(cor_matrix, 2)


# ------------------------------------------------------------
# 10. Preliminary statistical test: occupation and conversion
# ------------------------------------------------------------

# Test whether occupation and subscription outcome are associated.
# H0: Occupation and subscription outcome are independent.
# H1: Occupation and subscription outcome are associated.
job_table <- table(bank$job, bank$y)
job_test <- chisq.test(job_table)

# Display the chi-square statistic, degrees of freedom, and p-value.
job_test

# Check the smallest expected cell count to assess whether
# the chi-square approximation is appropriate.
min(job_test$expected)

# RECONSTRUCTED SECTION — earlier data checks and model fitting from saved results.
original_vars <- names(bank)[1:21]
unknown_counts <- sapply(bank[categorical_vars], function(x) sum(x == "unknown"))
print(unknown_counts)
print(100 * unknown_counts / nrow(bank))
print(mean(bank$subscribed)); print(mean(bank$subscribed[!duplicated(bank[original_vars])]))
print(table(bank$pdays == 999, bank$previous > 0))
print(summary(bank$pdays[bank$pdays != 999]))
print(aggregate(subscribed ~ I(pdays == 999), bank, mean))
print(table(bank$housing, bank$loan))
print(round(cor(bank[c("emp.var.rate", "cons.price.idx", "cons.conf.idx", "euribor3m", "nr.employed")]), 2))
# Calculate Wilson intervals and the age association test.
age_tab <- table(bank$age_group, bank$y)
n <- rowSums(age_tab); phat <- age_tab[, "yes"] / n; z <- qnorm(.975)
center <- (phat + z^2/(2*n))/(1+z^2/n); half <- z*sqrt(phat*(1-phat)/n+z^2/(4*n^2))/(1+z^2/n)
age_ci <- data.frame(Age = rownames(age_tab), Rate = phat, Lower = center-half, Upper = center+half)
print(age_ci)
print(ggplot(age_ci, aes(Age, Rate)) + geom_col(fill="#159895") + geom_errorbar(aes(ymin=Lower,ymax=Upper),width=.2) + scale_y_continuous(labels=scales::percent) + theme_minimal())
age_test <- chisq.test(age_tab); print(age_test); print(sqrt(unname(age_test$statistic)/sum(age_tab)))
# Retain the original records for statistical inference.
bank_model <- bank
bank_model[] <- lapply(bank_model, function(x) if(is.character(x)) factor(x) else x)
model_logit <- glm(subscribed ~ age + job + marital + education + housing + loan + contact + month + day_of_week + campaign + previous + poutcome + euribor3m + cons.conf.idx, data=bank_model, family=binomial)
print(summary(model_logit)); print(alias(model_logit))
# Reparameterize the shared unknown housing and loan category.
bank_model$housing_yes <- as.integer(bank_model$housing == "yes")
bank_model$loan_yes <- as.integer(bank_model$loan == "yes")
bank_model$credit_unknown <- as.integer(bank_model$housing == "unknown")
model_logit_corrected <- glm(subscribed ~ age + job + marital + education + housing_yes + loan_yes + credit_unknown + contact + month + day_of_week + campaign + previous + poutcome + euribor3m + cons.conf.idx, data=bank_model, family=binomial)
print(summary(model_logit_corrected)); print(max(abs(fitted(model_logit)-fitted(model_logit_corrected))))
print(anova(update(model_logit_corrected,.~1),model_logit_corrected,test="Chisq"))
lrt <- drop1(model_logit_corrected,test="Chisq"); print(lrt)
gv <- car::vif(model_logit_corrected); print(gv)
print(ggplot(data.frame(Term=rownames(gv),GVIF=gv[,3]),aes(reorder(Term,GVIF),GVIF))+geom_col(fill="#159895")+geom_hline(yintercept=sqrt(5),linetype=2)+coord_flip()+theme_minimal())
lrt_df <- data.frame(Term=rownames(lrt),LRT=lrt[,"LRT"]); lrt_df <- subset(lrt_df,is.finite(LRT))
print(ggplot(lrt_df,aes(reorder(Term,LRT),LRT))+geom_col(fill="#159895")+coord_flip()+theme_minimal())
co <- summary(model_logit_corrected)$coefficients
or_table <- data.frame(Term=rownames(co),OR=exp(co[,1]),Lower=exp(co[,1]-1.96*co[,2]),Upper=exp(co[,1]+1.96*co[,2]),P_Value=co[,4]); print(or_table)
print(ggplot(subset(or_table,Term!="(Intercept)"),aes(OR,reorder(Term,OR)))+geom_vline(xintercept=1,linetype=2)+geom_point()+geom_errorbar(aes(xmin=Lower,xmax=Upper),width=.15)+scale_x_log10()+theme_minimal())
# Investigate nonlinear age and other continuous predictors.
model_spline <- update(model_logit_corrected,.~.-age+ns(age,df=4))
print(anova(model_logit_corrected,model_spline,test="Chisq"))
model_gam <- gam(update(formula(model_logit_corrected),.~.-age+s(age,k=10)),data=bank_model,family=binomial,method="REML")
print(summary(model_gam)); gam.check(model_gam); plot(model_gam,shade=TRUE)
model_gam_extended <- gam(subscribed ~ s(age,k=10)+job+marital+education+housing_yes+loan_yes+credit_unknown+contact+month+day_of_week+s(campaign,k=6)+s(previous,k=4)+poutcome+s(euribor3m,k=10)+s(cons.conf.idx,k=6),data=bank_model,family=binomial,method="REML")
model_gam_sensitivity <- update(model_gam_extended,.~.-s(euribor3m,k=10)-s(cons.conf.idx,k=6)+s(euribor3m,k=15)+s(cons.conf.idx,k=10))
print(summary(model_gam_extended)); print(summary(model_gam_sensitivity)); gam.check(model_gam_extended); gam.check(model_gam_sensitivity)
plot(model_gam_extended,pages=1,shade=TRUE); plot(model_gam_sensitivity,pages=1,shade=TRUE)
print(AIC(model_logit_corrected,model_spline,model_gam,model_gam_extended,model_gam_sensitivity))
print(concurvity(model_gam_sensitivity,full=TRUE))
cc <- concurvity(model_gam_sensitivity,full=FALSE)$estimate; print(cc)
heatmap(cc,Rowv=NA,Colv=NA,scale="none",main="Pairwise concurvity")
# Sensitivity analysis through model evaluation.
# Assess model fit without the consumer confidence index.
model_gam_no_conf <- update(model_gam_sensitivity, . ~ . - s(cons.conf.idx, k = 10))
# Assess model fit without the Euribor interest rate.
model_gam_no_euribor <- update(model_gam_sensitivity, . ~ . - s(euribor3m, k = 15))
# Compare the three models to evaluate the contribution of each economic indicator.
AIC(model_gam_sensitivity, model_gam_no_conf, model_gam_no_euribor)
# Check whether removing consumer confidence reduces concurvity.
round(concurvity(model_gam_no_conf, full = TRUE), 3)
# Check whether removing Euribor reduces concurvity.
round(concurvity(model_gam_no_euribor, full = TRUE), 3)
# Retain the GAM with both economic indicators because it provides the strongest AIC support.
model_gam_final <- model_gam_sensitivity
# Display the final GAM specification.
formula(model_gam_final)
# Summarize the final model results.
summary(model_gam_final)
# Report the proportion of null deviance explained by the final GAM.
summary(model_gam_final)$dev.expl * 100
# Extract the parametric coefficients and their standard errors.
gam_coef <- summary(model_gam_final)$p.table
# Convert the coefficients into odds ratios and approximate 95% confidence intervals.
gam_or <- data.frame(Predictor = rownames(gam_coef), Estimate = gam_coef[, 1], OR = exp(gam_coef[, 1]), Lower_CI = exp(gam_coef[, 1] - 1.96 * gam_coef[, 2]), Upper_CI = exp(gam_coef[, 1] + 1.96 * gam_coef[, 2]), P_value = gam_coef[, 4])
# Remove the intercept to focus on predictor associations.
gam_or <- gam_or[gam_or$Predictor != "(Intercept)", ]
# Display the final GAM odds ratio table.
print(gam_or, digits = 4)
library(boot)
# Select the coefficients of interest for the bootstrap analysis.
selected_terms <- c("contacttelephone", "poutcomesuccess")
# Define a function that refits the logistic model on each bootstrap sample.
bootstrap_or <- function(data, indices) {
sample_data <- data[indices, ]
fit <- glm(formula(model_logit_corrected), data = sample_data, family = binomial)
return(exp(coef(fit)[selected_terms]))
}
# Verify that the function reproduces the original odds ratios.
bootstrap_or(bank_model, seq_len(nrow(bank_model)))
# Set a seed to ensure reproducible results.
set.seed(696)
# Run a small preliminary bootstrap to verify that the procedure works.
boot_test <- boot(data = bank_model, statistic = bootstrap_or, R = 10)
# Inspect the preliminary bootstrap estimates.
boot_test$t
# Reset the seed for reproducibility.
set.seed(696)
# Extract the existing model matrix and response to avoid rebuilding them repeatedly.
X <- model.matrix(model_logit_corrected)
Y <- model.response(model.frame(model_logit_corrected))
# Identify the coefficients selected for bootstrap inference.
selected_indices <- match(c("contacttelephone", "poutcomesuccess"), colnames(X))
# Define a faster bootstrap function using the existing model matrix.
bootstrap_fast <- function(data, indices) {
fit <- glm.fit(x = X[indices, , drop = FALSE], y = Y[indices], family = binomial())
if (!fit$converged) return(rep(NA_real_, 2))
exp(fit$coefficients[selected_indices])
}
# Measure the computation time for 10 bootstrap replications.
set.seed(696)
system.time(boot_test_fast <- boot(data = bank_model, statistic = bootstrap_fast, R = 10))
# Set a seed to ensure reproducible bootstrap results.
set.seed(696)
# Generate 1,000 bootstrap replications and record the computation time.
system.time(boot_results <- boot(data = bank_model, statistic = bootstrap_fast, R = 1000))
# Display the bootstrap estimates, bias, and standard errors.
print(boot_results)
# Check whether all bootstrap estimates are finite.
colSums(!is.finite(boot_results$t))
# Save the bootstrap results to avoid repeating the expensive computation.
# Calculate the percentile confidence interval for telephone contact.
boot.ci(boot_results, type = "perc", index = 1)
# Calculate the percentile confidence interval for previous campaign success.
boot.ci(boot_results, type = "perc", index = 2)
# Extract the original logistic regression coefficients.
original_coef <- summary(model_logit_corrected)$coefficients[selected_terms, ]
# Calculate the percentile bootstrap confidence intervals.
boot_intervals <- t(sapply(1:2, function(i) boot.ci(boot_results, type = "perc", index = i)$percent[4:5]))
# Combine the Wald and bootstrap results into a single table.
bootstrap_summary <- data.frame(Predictor = c("Telephone vs. Cellular", "Previous Success vs. Failure"), Original_OR = boot_results$t0, Bootstrap_Mean = colMeans(boot_results$t), Bias = colMeans(boot_results$t) - boot_results$t0, Relative_Bias_Percent = 100 * (colMeans(boot_results$t) - boot_results$t0) / boot_results$t0, Bootstrap_SE = apply(boot_results$t, 2, sd), Wald_Lower = exp(original_coef[, 1] - 1.96 * original_coef[, 2]), Wald_Upper = exp(original_coef[, 1] + 1.96 * original_coef[, 2]), Bootstrap_Lower = boot_intervals[, 1], Bootstrap_Upper = boot_intervals[, 2])
# Display the complete bootstrap summary.
print(bootstrap_summary, digits = 5, row.names = FALSE)
# Combine the bootstrap odds ratios into a single data frame.
bootstrap_df <- data.frame(OR = c(boot_results$t[, 1], boot_results$t[, 2]), Predictor = rep(c("Telephone vs. Cellular", "Previous Success vs. Failure"), each = nrow(boot_results$t)))
# Prepare the original estimates and confidence limits for visualization.
bootstrap_lines <- data.frame(Predictor = bootstrap_summary$Predictor, Original = bootstrap_summary$Original_OR, Lower = bootstrap_summary$Bootstrap_Lower, Upper = bootstrap_summary$Bootstrap_Upper)
# Plot the empirical sampling distributions and percentile confidence intervals.
bootstrap_plot <- ggplot(bootstrap_df, aes(x = OR)) + geom_histogram(aes(y = after_stat(density)), bins = 30, fill = "#159895", color = "white", alpha = 0.75) + geom_density(color = "#134E4A", linewidth = 1.1) + geom_vline(data = bootstrap_lines, aes(xintercept = Original, color = "Original OR"), linewidth = 1) + geom_vline(data = bootstrap_lines, aes(xintercept = Lower, color = "95% Bootstrap CI"), linetype = "dashed", linewidth = 0.9) + geom_vline(data = bootstrap_lines, aes(xintercept = Upper, color = "95% Bootstrap CI"), linetype = "dashed", linewidth = 0.9) + facet_wrap(~ Predictor, scales = "free", ncol = 2) + scale_color_manual(values = c("Original OR" = "#172554", "95% Bootstrap CI" = "#DC6868")) + labs(title = "Bootstrap Sampling Distributions of Adjusted Odds Ratios", subtitle = "1,000 nonparametric bootstrap replications", x = "Odds Ratio", y = "Density", color = NULL, caption = "Dashed lines represent the 2.5th and 97.5th bootstrap percentiles.") + theme_minimal(base_size = 12) + theme(legend.position = "bottom", strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
# Display the bootstrap sampling distributions.
print(bootstrap_plot)
# Organize the Wald and bootstrap confidence intervals for comparison.
ci_comparison <- rbind(data.frame(Predictor = bootstrap_summary$Predictor, Method = "Wald", OR = bootstrap_summary$Original_OR, Lower = bootstrap_summary$Wald_Lower, Upper = bootstrap_summary$Wald_Upper), data.frame(Predictor = bootstrap_summary$Predictor, Method = "Bootstrap", OR = bootstrap_summary$Original_OR, Lower = bootstrap_summary$Bootstrap_Lower, Upper = bootstrap_summary$Bootstrap_Upper))
# Compare the confidence intervals obtained from both statistical methods.
ci_plot <- ggplot(ci_comparison, aes(x = OR, y = Method, color = Method)) + geom_vline(xintercept = 1, linetype = "dashed", color = "#94A3B8") + geom_segment(aes(x = Lower, xend = Upper, yend = Method), linewidth = 1.3) + geom_point(size = 3.5) + facet_wrap(~ Predictor, scales = "free_x", ncol = 2) + scale_color_manual(values = c("Wald" = "#64748B", "Bootstrap" = "#159895")) + labs(title = "Wald and Bootstrap Confidence Interval Comparison", subtitle = "Adjusted odds ratios with 95% confidence intervals", x = "Odds Ratio", y = NULL, caption = "The dashed line represents an odds ratio of 1.") + theme_minimal(base_size = 12) + theme(legend.position = "none", strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
# Display the confidence interval comparison.
print(ci_plot)
# Select predictors available before the current marketing call.
predictor_vars <- c("age", "job", "marital", "education", "housing_yes", "loan_yes", "credit_unknown", "contact", "month", "day_of_week", "campaign", "previous", "poutcome", "euribor3m", "cons.conf.idx")
# Identify the original dataset variables to detect exact duplicate records.
original_vars <- names(bank)[1:21]
# Remove exact duplicate records before splitting the dataset.
bank_predict <- bank_model[!duplicated(bank_model[, original_vars]), c(predictor_vars, "subscribed")]
# Convert categorical predictors into factors for consistent model fitting.
bank_predict[] <- lapply(bank_predict, function(x) if (is.character(x)) factor(x) else x)
# Create a categorical response for classification models.
bank_predict$conversion <- factor(ifelse(bank_predict$subscribed == 1, "Yes", "No"), levels = c("Yes", "No"))
# Verify the dimensions and structure of the predictive dataset.
dim(bank_predict)
str(bank_predict)
# Check for missing values.
colSums(is.na(bank_predict))
# Examine the distribution of the response variable.
table(bank_predict$conversion)
round(prop.table(table(bank_predict$conversion)) * 100, 2)
# Set a seed to make the data partition reproducible.
set.seed(696)
# Create a stratified 80/20 training and testing partition.
train_index <- createDataPartition(bank_predict$conversion, p = 0.80, list = FALSE)
# Create the training and testing datasets.
train_data <- bank_predict[train_index, ]
test_data <- bank_predict[-train_index, ]
# Confirm the number of observations in each dataset.
dim(train_data)
dim(test_data)
# Examine the class distribution in each dataset.
table(train_data$conversion)
table(test_data$conversion)
# Verify that the conversion rates remain consistent.
round(prop.table(table(train_data$conversion)) * 100, 2)
round(prop.table(table(test_data$conversion)) * 100, 2)
# Summarize sample sizes and conversion rates across the datasets.
split_summary <- data.frame(Dataset = c("Full Dataset", "Training Dataset", "Testing Dataset"), Observations = c(nrow(bank_predict), nrow(train_data), nrow(test_data)), Subscribed = c(sum(bank_predict$subscribed), sum(train_data$subscribed), sum(test_data$subscribed)), Not_Subscribed = c(sum(bank_predict$subscribed == 0), sum(train_data$subscribed == 0), sum(test_data$subscribed == 0)), Conversion_Rate = round(c(mean(bank_predict$subscribed), mean(train_data$subscribed), mean(test_data$subscribed)) * 100, 2))
# Display the partition summary.
print(split_summary, row.names = FALSE)
# Confirm that the training and testing datasets contain different records.
length(intersect(rownames(train_data), rownames(test_data)))
# Fit logistic regression using only the training observations.
model_logit_train <- glm(formula(model_logit_corrected), data = train_data, family = binomial)
# Examine the fitted predictive model.
summary(model_logit_train)
# Verify successful convergence and the number of training observations.
model_logit_train$converged
nobs(model_logit_train)
# Estimate the probability of subscription for each training observation.
prob_logit_train <- predict(model_logit_train, newdata = train_data, type = "response")
# Examine the distribution of predicted probabilities.
summary(prob_logit_train)
# Check that all predicted probabilities are valid.
sum(!is.finite(prob_logit_train))
range(prob_logit_train)
# Refit the selected GAM specification using only the training observations.
model_gam_train <- gam(formula(model_gam_final), data = train_data, family = binomial, method = "REML")
# Examine the fitted predictive GAM.
summary(model_gam_train)
# Verify successful convergence and the number of training observations.
model_gam_train$converged
nobs(model_gam_train)
# Estimate subscription probabilities using the training GAM.
prob_gam_train <- predict(model_gam_train, newdata = train_data, type = "response")
# Examine the distribution of predicted probabilities.
summary(prob_gam_train)
# Verify that all predicted probabilities are valid.
sum(!is.finite(prob_gam_train))
range(prob_gam_train)
# Compare the training model fit while accounting for model complexity.
AIC(model_logit_train, model_gam_train)
# Calculate the percentage of null deviance explained by logistic regression.
logit_train_deviance <- 100 * (1 - model_logit_train$deviance / model_logit_train$null.deviance)
# Extract the percentage of null deviance explained by the GAM.
gam_train_deviance <- 100 * summary(model_gam_train)$dev.expl
# Summarize the training model fit.
training_fit_summary <- data.frame(Model = c("Logistic Regression", "GAM"), Observations = c(nobs(model_logit_train), nobs(model_gam_train)), AIC = c(AIC(model_logit_train), AIC(model_gam_train)), Deviance_Explained = c(logit_train_deviance, gam_train_deviance))
# Display the comparison table.
print(training_fit_summary, row.names = FALSE)
library(caret)
# Set a seed to make the cross-validation folds reproducible.
set.seed(696)
# Create five stratified validation folds within the training dataset.
cv_folds <- createFolds(train_data$conversion, k = 5, list = TRUE, returnTrain = FALSE)
# Examine the number of observations in each validation fold.
sapply(cv_folds, length)
# Summarize the sample size and conversion rate within each validation fold.
cv_summary <- do.call(rbind, lapply(names(cv_folds), function(f) data.frame(Fold = f, Observations = length(cv_folds[[f]]), Subscribed = sum(train_data$subscribed[cv_folds[[f]]]), Not_Subscribed = sum(train_data$subscribed[cv_folds[[f]]] == 0), Conversion_Rate = round(mean(train_data$subscribed[cv_folds[[f]]]) * 100, 2))))
# Display the cross-validation summary.
print(cv_summary, row.names = FALSE)
# Verify that every training observation appears in exactly one validation fold.
all(sort(unlist(cv_folds, use.names = FALSE)) == seq_len(nrow(train_data)))
# Initialize vectors to store out-of-fold predicted probabilities.
oof_logit <- rep(NA_real_, nrow(train_data))
oof_gam <- rep(NA_real_, nrow(train_data))
# Fit both models on four folds and predict the remaining validation fold.
for (i in seq_along(cv_folds)) {
validation_index <- cv_folds[[i]]
fold_train <- train_data[-validation_index, ]
fold_validation <- train_data[validation_index, ]
fold_logit <- glm(formula(model_logit_train), data = fold_train, family = binomial)
fold_gam <- gam(formula(model_gam_train), data = fold_train, family = binomial, method = "REML")
if (!fold_logit$converged || !fold_gam$converged) stop("Model convergence failed.")
oof_logit[validation_index] <- predict(fold_logit, newdata = fold_validation, type = "response")
oof_gam[validation_index] <- predict(fold_gam, newdata = fold_validation, type = "response")
cat("Completed fold", i, "of", length(cv_folds), "\n")
}
# Confirm that every training observation has a valid out-of-fold prediction.
sum(!is.finite(oof_logit))
sum(!is.finite(oof_gam))
# Examine the distributions of cross-validated predicted probabilities.
summary(oof_logit)
summary(oof_gam)
# Save the common folds and predictions for reproducible model comparisons.
saveRDS(list(folds = cv_folds, logistic = oof_logit, gam = oof_gam), "cross_validation_results.rds")
# Construct the classification formula using the same 15 predictors.
classification_formula <- reformulate(predictor_vars, response = "conversion")
# Verify the model formula before fitting.
classification_formula
# Identify the training observations for each validation fold.
cv_train_indices <- lapply(cv_folds, function(x) setdiff(seq_len(nrow(train_data)), x))
# Reuse the same five folds to ensure a fair comparison across models.
cv_control <- trainControl(method = "cv", number = 5, index = cv_train_indices, indexOut = cv_folds, classProbs = TRUE, summaryFunction = twoClassSummary, savePredictions = "final")
# Define candidate complexity parameters to control tree size and reduce overfitting.
tree_grid <- expand.grid(cp = c(0.0001, 0.0005, 0.001, 0.002, 0.005, 0.01, 0.02, 0.05))
# Set a seed to ensure reproducible model training.
set.seed(696)
# Train and tune the decision tree using cross-validated ROC-AUC.
system.time(model_tree_train <- train(classification_formula, data = train_data, method = "rpart", metric = "ROC", trControl = cv_control, tuneGrid = tree_grid, control = rpart.control(minsplit = 20, maxdepth = 15, xval = 0), verbose = TRUE))
# Examine the cross-validation performance.
print(model_tree_train)
# Identify the optimal complexity parameter.
model_tree_train$bestTune
# Compare the performance of all candidate complexity parameters.
model_tree_train$results
# Visualize how tree complexity affects cross-validated discrimination.
tree_tuning_plot <- ggplot(model_tree_train$results, aes(x = cp, y = ROC)) + geom_errorbar(aes(ymin = ROC - ROCSD, ymax = ROC + ROCSD), width = 0.06, color = "#94A3B8") + geom_line(color = "#159895", linewidth = 1.1) + geom_point(color = "#159895", size = 3) + geom_vline(xintercept = model_tree_train$bestTune$cp, linetype = "dashed", color = "#DC6868") + geom_point(data = subset(model_tree_train$results, cp == model_tree_train$bestTune$cp), color = "#DC6868", size = 4) + scale_x_log10() + labs(title = "Decision Tree Hyperparameter Tuning", subtitle = "Stratified five-fold cross-validation", x = "Complexity Parameter (Log Scale)", y = "Mean ROC-AUC", caption = "Error bars represent one standard deviation across folds.") + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), panel.grid.minor = element_blank())
# Display the hyperparameter tuning graph.
print(tree_tuning_plot)
# Extract the final decision tree fitted on the complete training dataset.
final_tree <- model_tree_train$finalModel
# Examine the splitting rules and terminal nodes.
print(final_tree)
# Count the internal splitting nodes.
sum(final_tree$frame$var != "<leaf>")
# Count the terminal nodes.
sum(final_tree$frame$var == "<leaf>")
# Determine the maximum depth of the fitted tree.
max(rpart:::tree.depth(as.numeric(rownames(final_tree$frame))))
# Display the classification rules and estimated subscription probabilities.
rpart.plot(final_tree, type = 2, extra = 106, fallen.leaves = TRUE, box.palette = "GnBu", shadow.col = "gray", main = "Decision Tree for Customer Conversion")
# Calculate the depth of each node in the original decision tree.
node_depth <- floor(log2(as.numeric(rownames(final_tree$frame))))
# Identify internal nodes at depth three.
nodes_to_prune <- as.numeric(rownames(final_tree$frame))[node_depth == 3 & final_tree$frame$var != "<leaf>"]
# Create a simplified copy of the tree for visualization only.
tree_visual <- rpart::snip.rpart(final_tree, toss = nodes_to_prune)
# Display the main decision rules and class probabilities without overcrowding.
rpart.plot(tree_visual, type = 2, extra = 104, fallen.leaves = TRUE, box.palette = "GnBu", shadow.col = 0, roundint = FALSE, digits = 3, tweak = 1.1, main = "Decision Tree: Main Customer Conversion Rules")
# Compare the complexity of the predictive tree and its simplified visualization.
tree_structure <- data.frame(Tree = c("Full Predictive Tree", "Visualization Tree"), Splits = c(sum(final_tree$frame$var != "<leaf>"), sum(tree_visual$frame$var != "<leaf>")), Terminal_Nodes = c(sum(final_tree$frame$var == "<leaf>"), sum(tree_visual$frame$var == "<leaf>")), Max_Depth = c(max(floor(log2(as.numeric(rownames(final_tree$frame))))), max(floor(log2(as.numeric(rownames(tree_visual$frame)))))))
print(tree_structure, row.names = FALSE)
# Extract the relative importance of the decision tree predictors.
tree_importance <- varImp(model_tree_train, scale = TRUE)
# Display the variable importance scores.
print(tree_importance)
# Extract the validation predictions from the selected decision tree.
tree_cv_predictions <- model_tree_train$pred
# Verify that every training observation has exactly one validation prediction.
stopifnot(nrow(tree_cv_predictions) == nrow(train_data), !anyDuplicated(tree_cv_predictions$rowIndex), setequal(tree_cv_predictions$rowIndex, seq_len(nrow(train_data))))
# Restore the original observation order.
oof_tree <- tree_cv_predictions$Yes[order(tree_cv_predictions$rowIndex)]
# Check the completeness and distribution of predicted probabilities.
length(oof_tree)
sum(!is.finite(oof_tree))
summary(oof_tree)
# Define a consistent function for calculating ROC-AUC.
calculate_auc <- function(actual, predicted) as.numeric(pROC::auc(pROC::roc(actual, predicted, levels = c(0, 1), direction = "<", quiet = TRUE)))
# Compare model performance using out-of-fold predictions.
cv_auc_summary <- data.frame(Model = c("Logistic Regression", "GAM", "Decision Tree"), ROC_AUC = c(calculate_auc(train_data$subscribed, oof_logit), calculate_auc(train_data$subscribed, oof_gam), calculate_auc(train_data$subscribed, oof_tree)))
# Display the preliminary model comparison.
print(cv_auc_summary, row.names = FALSE)
# Convert the variable importance scores into a data frame.
tree_imp_df <- data.frame(Variable = rownames(tree_importance$importance), Importance = tree_importance$importance$Overall)
# Select the ten most important predictors for a readable visualization.
tree_imp_df <- head(tree_imp_df[order(-tree_imp_df$Importance), ], 10)
# Replace technical variable names with readable labels.
tree_labels <- c("euribor3m" = "Euribor 3-month rate", "poutcomesuccess" = "Previous campaign success", "cons.conf.idx" = "Consumer confidence index", "previous" = "Previous contacts", "poutcomenonexistent" = "No previous campaign outcome", "age" = "Age", "monthmar" = "March", "campaign" = "Current campaign contacts", "contacttelephone" = "Telephone contact", "monthjun" = "June")
tree_imp_df$Variable <- unname(tree_labels[tree_imp_df$Variable])
# Highlight the three most influential predictors.
tree_imp_df$Group <- ifelse(tree_imp_df$Importance >= 55, "Top 3", "Other")
# Visualize the relative importance of the ten leading predictors.
tree_importance_plot <- ggplot(tree_imp_df, aes(x = reorder(Variable, Importance), y = Importance, fill = Group)) + geom_col(width = 0.7) + geom_text(aes(label = sprintf("%.2f", Importance)), hjust = -0.2, size = 3.8) + coord_flip() + scale_fill_manual(values = c("Top 3" = "#159895", "Other" = "#8BBBC5")) + scale_y_continuous(limits = c(0, 115)) + labs(title = "Decision Tree Variable Importance", subtitle = "Top 10 predictors of customer conversion", x = NULL, y = "Relative Importance Score", caption = "Scores are normalized to the most important predictor (100).") + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "none", panel.grid.major.y = element_blank(), panel.grid.minor = element_blank())
print(tree_importance_plot)
# Save the fitted decision tree and validation results to avoid unnecessary recomputation.
saveRDS(list(model = model_tree_train, visualization = tree_visual, importance = tree_importance, oof_predictions = oof_tree), "decision_tree_results.rds")
# Define a function to identify the optimal classification threshold using Youden's J statistic.
find_threshold <- function(actual, predicted) {
roc_object <- pROC::roc(actual, predicted, levels = c(0, 1), direction = "<", quiet = TRUE)
optimal <- pROC::coords(roc_object, x = "best", best.method = "youden", ret = c("threshold", "sensitivity", "specificity"), transpose = FALSE)
optimal <- optimal[order(-optimal$sensitivity, optimal$threshold), , drop = FALSE]
return(optimal[1, , drop = FALSE])
}
# Identify the optimal threshold for each model using out-of-fold predictions.
threshold_logit <- find_threshold(train_data$subscribed, oof_logit)
threshold_gam <- find_threshold(train_data$subscribed, oof_gam)
threshold_tree <- find_threshold(train_data$subscribed, oof_tree)
# Combine the optimal thresholds into a comparison table.
threshold_summary <- rbind(threshold_logit, threshold_gam, threshold_tree)
threshold_summary$Model <- c("Logistic Regression", "GAM", "Decision Tree")
threshold_summary$Youden_J <- threshold_summary$sensitivity + threshold_summary$specificity - 1
# Arrange the columns for a readable comparison.
threshold_summary <- threshold_summary[, c("Model", "threshold", "sensitivity", "specificity", "Youden_J")]
print(threshold_summary, row.names = FALSE)
# Generate subscription probabilities using the fitted logistic regression model.
prob_logit_test <- predict(model_logit_train, newdata = test_data, type = "response")
# Generate subscription probabilities using the fitted GAM.
prob_gam_test <- predict(model_gam_train, newdata = test_data, type = "response")
# Extract the predicted subscription probabilities from the fitted decision tree.
prob_tree_test <- predict(model_tree_train, newdata = test_data, type = "prob")[, "Yes"]
# Combine the observed outcomes and predicted probabilities.
test_predictions <- data.frame(Actual = test_data$subscribed, Logistic = prob_logit_test, GAM = prob_gam_test, Tree = prob_tree_test)
# Verify the number of test observations and prediction columns.
dim(test_predictions)
# Check for missing or nonfinite values.
sapply(test_predictions, function(x) sum(!is.finite(x)))
# Check each column for missing or nonfinite values.
sapply(test_predictions, function(x) sum(!is.finite(x)))
# Examine the distribution of observed outcomes and predicted probabilities.
summary(test_predictions)
# Verify that all predicted probabilities fall between zero and one.
sapply(test_predictions, function(x) all(is.finite(x) & x >= 0 & x <= 1))
# Verify the distribution of actual outcomes in the test dataset.
table(test_predictions$Actual)
# Load the package required for ROC analysis.
library(pROC)
# Construct ROC curves from the test-set predicted probabilities.
roc_logit <- pROC::roc(test_predictions$Actual, test_predictions$Logistic, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_gam <- pROC::roc(test_predictions$Actual, test_predictions$GAM, levels = c(0, 1), direction = "<", quiet = TRUE)
roc_tree <- pROC::roc(test_predictions$Actual, test_predictions$Tree, levels = c(0, 1), direction = "<", quiet = TRUE)
# Calculate the area under each ROC curve.
auc_logit <- as.numeric(pROC::auc(roc_logit))
auc_gam <- as.numeric(pROC::auc(roc_gam))
auc_tree <- as.numeric(pROC::auc(roc_tree))
# Display the test-set ROC-AUC values.
auc_logit
auc_gam
auc_tree
# Estimate uncertainty around each ROC-AUC using DeLong's method.
ci_logit <- as.numeric(pROC::ci.auc(roc_logit, conf.level = 0.95, method = "delong"))
ci_gam <- as.numeric(pROC::ci.auc(roc_gam, conf.level = 0.95, method = "delong"))
ci_tree <- as.numeric(pROC::ci.auc(roc_tree, conf.level = 0.95, method = "delong"))
# Display the confidence intervals.
ci_logit
ci_gam
ci_tree
# Compare ROC-AUC values using paired DeLong tests because all models use the same test observations.
delong_logit_gam <- pROC::roc.test(roc_logit, roc_gam, method = "delong", paired = TRUE)
delong_logit_tree <- pROC::roc.test(roc_logit, roc_tree, method = "delong", paired = TRUE)
delong_gam_tree <- pROC::roc.test(roc_gam, roc_tree, method = "delong", paired = TRUE)
# Summarize the pairwise differences and statistical test results.
delong_summary <- data.frame(Comparison = c("GAM vs Logistic Regression", "Logistic Regression vs Decision Tree", "GAM vs Decision Tree"), AUC_Difference = c(auc_gam - auc_logit, auc_logit - auc_tree, auc_gam - auc_tree), P_Value = c(delong_logit_gam$p.value, delong_logit_tree$p.value, delong_gam_tree$p.value))
# Adjust the p-values to account for multiple pairwise comparisons.
delong_summary$Adjusted_P_Value <- p.adjust(delong_summary$P_Value, method = "holm")
# Identify statistically significant differences after adjustment.
delong_summary$Significant <- ifelse(delong_summary$Adjusted_P_Value < 0.05, "Yes", "No")
print(delong_summary, digits = 5, row.names = FALSE)
# Define a function to calculate the precision-recall curve.
calculate_pr <- function(actual, predicted) {
PRROC::pr.curve(scores.class0 = predicted[actual == 1], scores.class1 = predicted[actual == 0], curve = TRUE)
}
# Calculate precision-recall curves for each model.
pr_logit <- calculate_pr(test_predictions$Actual, test_predictions$Logistic)
pr_gam <- calculate_pr(test_predictions$Actual, test_predictions$GAM)
pr_tree <- calculate_pr(test_predictions$Actual, test_predictions$Tree)
# Extract the integrated area under each precision-recall curve.
pr_auc_logit <- pr_logit$auc.integral
pr_auc_gam <- pr_gam$auc.integral
pr_auc_tree <- pr_tree$auc.integral
# Calculate the reference PR-AUC for random predictions.
pr_baseline <- mean(test_predictions$Actual)
# Compare the precision-recall performance of the three models.
pr_summary <- data.frame(Model = c("Logistic Regression", "GAM", "Decision Tree"), PR_AUC = c(pr_auc_logit, pr_auc_gam, pr_auc_tree), Baseline = pr_baseline)
print(pr_summary, digits = 5, row.names = FALSE)
# Define consistent colors for the three predictive models.
model_colors <- c("Logistic Regression" = "#5684B8", "GAM" = "#159895", "Decision Tree" = "#D97706")
# Create a combined ROC curve plot using the test dataset.
roc_plot <- pROC::ggroc(list("Logistic Regression" = roc_logit, "GAM" = roc_gam, "Decision Tree" = roc_tree), legacy.axes = TRUE, linewidth = 1.1) + geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = "gray60") + scale_color_manual(values = model_colors, breaks = names(model_colors), labels = c(sprintf("Logistic Regression (AUC = %.4f)", auc_logit), sprintf("GAM (AUC = %.4f)", auc_gam), sprintf("Decision Tree (AUC = %.4f)", auc_tree))) + labs(title = "ROC Curve Comparison", subtitle = "Predictive performance on the test dataset (n = 8,234)", x = "False Positive Rate (1 - Specificity)", y = "True Positive Rate (Sensitivity)", color = NULL) + coord_equal() + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "bottom", legend.direction = "vertical", panel.grid.minor = element_blank())
print(roc_plot)
# Combine the precision-recall curve coordinates for all three models.
pr_df <- rbind(data.frame(Recall = pr_logit$curve[, 1], Precision = pr_logit$curve[, 2], Model = "Logistic Regression"), data.frame(Recall = pr_gam$curve[, 1], Precision = pr_gam$curve[, 2], Model = "GAM"), data.frame(Recall = pr_tree$curve[, 1], Precision = pr_tree$curve[, 2], Model = "Decision Tree"))
# Plot the precision-recall curves with the observed conversion rate as a reference.
pr_plot <- ggplot(pr_df, aes(x = Recall, y = Precision, color = Model)) + geom_line(linewidth = 1.1) + geom_hline(yintercept = pr_baseline, linetype = "dashed", color = "gray60") + scale_color_manual(values = model_colors, breaks = names(model_colors), labels = c(sprintf("Logistic Regression (AUC = %.4f)", pr_auc_logit), sprintf("GAM (AUC = %.4f)", pr_auc_gam), sprintf("Decision Tree (AUC = %.4f)", pr_auc_tree))) + scale_x_continuous(labels = scales::label_percent()) + scale_y_continuous(labels = scales::label_percent()) + labs(title = "Precision-Recall Curve Comparison", subtitle = "Predictive performance for the minority class (n = 927 subscribers)", x = "Recall (Sensitivity)", y = "Precision", color = NULL, caption = "Dashed line: observed conversion rate (11.26%)") + coord_equal(xlim = c(0, 1), ylim = c(0, 1)) + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "bottom", legend.direction = "vertical", panel.grid.minor = element_blank())
print(pr_plot)
# Consolidate the discrimination metrics and confidence intervals.
discrimination_summary <- data.frame(Model = c("Logistic Regression", "GAM", "Decision Tree"), CV_ROC_AUC = c(calculate_auc(train_data$subscribed, oof_logit), calculate_auc(train_data$subscribed, oof_gam), calculate_auc(train_data$subscribed, oof_tree)), Test_ROC_AUC = c(auc_logit, auc_gam, auc_tree), CI_Lower = c(ci_logit[1], ci_gam[1], ci_tree[1]), CI_Upper = c(ci_logit[3], ci_gam[3], ci_tree[3]), Test_PR_AUC = c(pr_auc_logit, pr_auc_gam, pr_auc_tree))
print(discrimination_summary, digits = 5, row.names = FALSE)
# Calculate the mean squared error of the predicted probabilities.
calculate_brier <- function(actual, predicted) mean((actual - predicted)^2)
# Calculate the Brier score for each predictive model.
brier_logit <- calculate_brier(test_predictions$Actual, test_predictions$Logistic)
brier_gam <- calculate_brier(test_predictions$Actual, test_predictions$GAM)
brier_tree <- calculate_brier(test_predictions$Actual, test_predictions$Tree)
# Use the training conversion rate as a constant probability benchmark.
baseline_probability <- mean(train_data$subscribed)
# Evaluate the constant probability benchmark on the test dataset.
brier_baseline <- calculate_brier(test_predictions$Actual, baseline_probability)
# Compare probability prediction accuracy across the models.
brier_summary <- data.frame(Model = c("Logistic Regression", "GAM", "Decision Tree", "Baseline"), Brier_Score = c(brier_logit, brier_gam, brier_tree, brier_baseline))
# Calculate the relative improvement over the baseline Brier score.
brier_summary$Brier_Skill_Score <- 1 - brier_summary$Brier_Score / brier_baseline
print(brier_summary, digits = 6, row.names = FALSE)
library(dplyr)
library(tidyr)
# Reshape the test predictions into a common format for calibration analysis.
calibration_data <- test_predictions %>% pivot_longer(cols = c(Logistic, GAM, Tree), names_to = "Model", values_to = "Probability")
# Replace abbreviated model names with readable labels.
calibration_data$Model <- factor(calibration_data$Model, levels = c("Logistic", "GAM", "Tree"), labels = c("Logistic Regression", "GAM", "Decision Tree"))
# Group predicted probabilities into ten fixed probability intervals.
calibration_data$Probability_Group <- cut(calibration_data$Probability, breaks = seq(0, 1, by = 0.1), include.lowest = TRUE)
# Compare average predicted probabilities with observed conversion rates within each interval.
calibration_summary <- calibration_data %>% group_by(Model, Probability_Group) %>% summarise(Observations = n(), Mean_Predicted = mean(Probability), Observed_Rate = mean(Actual), .groups = "drop")
print(calibration_summary, n = Inf)
# Display all calibration results without truncating the columns.
print(calibration_summary, n = Inf, width = Inf)
# Confirm that all test observations are included in the calibration analysis.
calibration_summary %>% group_by(Model) %>% summarise(Total_Observations = sum(Observations))
library(ggplot2)
# Maintain consistent colors across all model comparison graphs.
model_colors <- c("Logistic Regression" = "#5684B8", "GAM" = "#159895", "Decision Tree" = "#D97706")
# Compare predicted probabilities with observed conversion rates.
calibration_plot <- ggplot(calibration_summary, aes(x = Mean_Predicted, y = Observed_Rate, color = Model)) + geom_abline(intercept = 0, slope = 1, linetype = "dashed", color = "gray60") + geom_line(linewidth = 0.9) + geom_point(aes(size = Observations), alpha = 0.8) + scale_color_manual(values = model_colors) + scale_size_continuous(range = c(2, 6)) + scale_x_continuous(labels = scales::label_percent()) + scale_y_continuous(labels = scales::label_percent()) + coord_equal(xlim = c(0, 1), ylim = c(0, 1)) + labs(title = "Model Calibration Comparison", subtitle = "Observed versus predicted subscription probabilities", x = "Mean Predicted Probability", y = "Observed Conversion Rate", color = NULL, size = "Observations", caption = "Dashed line represents perfect calibration.") + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), legend.position = "bottom", legend.box = "vertical", panel.grid.minor = element_blank())
# Display the calibration graph.
print(calibration_plot)
# Apply the thresholds previously optimized using cross-validation.
class_logit <- ifelse(prob_logit_test >= threshold_logit$threshold, "Yes", "No")
class_gam <- ifelse(prob_gam_test >= threshold_gam$threshold, "Yes", "No")
class_tree <- ifelse(prob_tree_test >= threshold_tree$threshold, "Yes", "No")
# Convert the observed outcomes into classification labels.
actual_class <- factor(ifelse(test_predictions$Actual == 1, "Yes", "No"), levels = c("Yes", "No"))
# Evaluate each model using its optimized classification threshold.
cm_logit <- caret::confusionMatrix(factor(class_logit, levels = c("Yes", "No")), actual_class, positive = "Yes")
cm_gam <- caret::confusionMatrix(factor(class_gam, levels = c("Yes", "No")), actual_class, positive = "Yes")
cm_tree <- caret::confusionMatrix(factor(class_tree, levels = c("Yes", "No")), actual_class, positive = "Yes")
# Display the confusion matrices.
cm_logit$table
cm_gam$table
cm_tree$table
# Extract the essential classification metrics from each confusion matrix.
extract_metrics <- function(cm) {
c(Accuracy = unname(cm$overall["Accuracy"]), Sensitivity = unname(cm$byClass["Sensitivity"]), Specificity = unname(cm$byClass["Specificity"]), Precision = unname(cm$byClass["Precision"]), F1 = unname(cm$byClass["F1"]), Balanced_Accuracy = unname(cm$byClass["Balanced Accuracy"]))
}
# Combine classification performance into a single comparison table.
classification_summary <- data.frame(Model = c("Logistic Regression", "GAM", "Decision Tree"), rbind(extract_metrics(cm_logit), extract_metrics(cm_gam), extract_metrics(cm_tree)))
print(classification_summary, digits = 4, row.names = FALSE)
# Combine the confusion matrices into a single data frame.
cm_df <- rbind(transform(as.data.frame(cm_logit$table), Model = "Logistic Regression"), transform(as.data.frame(cm_gam$table), Model = "GAM"), transform(as.data.frame(cm_tree$table), Model = "Decision Tree"))
# Calculate percentages within each actual outcome class.
cm_df <- cm_df %>% group_by(Model, Reference) %>% mutate(Percentage = Freq / sum(Freq) * 100) %>% ungroup()
# Distinguish correct predictions from classification errors.
cm_df$Result <- ifelse(cm_df$Prediction == cm_df$Reference, "Correct", "Incorrect")
# Create readable labels containing counts and percentages.
cm_df$Label <- sprintf("%s\n(%.1f%%)", format(cm_df$Freq, big.mark = ",", trim = TRUE), cm_df$Percentage)
# Maintain a consistent model order.
cm_df$Model <- factor(cm_df$Model, levels = c("Logistic Regression", "GAM", "Decision Tree"))
# Display predicted subscribers in the top row.
cm_df$Prediction <- factor(cm_df$Prediction, levels = c("No", "Yes"))
cm_df$Reference <- factor(cm_df$Reference, levels = c("Yes", "No"))
# Visualize the three confusion matrices side by side.
confusion_plot <- ggplot(cm_df, aes(x = Reference, y = Prediction, fill = Result)) + geom_tile(color = "white", linewidth = 2) + geom_text(aes(label = Label, color = Result), size = 4.5, fontface = "bold") + facet_wrap(~ Model, nrow = 1) + scale_fill_manual(values = c("Correct" = "#159895", "Incorrect" = "#F4D6B1")) + scale_color_manual(values = c("Correct" = "white", "Incorrect" = "#754411")) + labs(title = "Confusion Matrix Comparison", subtitle = "Test-set classification using optimized thresholds (n = 8,234)", x = "Actual Outcome", y = "Predicted Outcome", caption = "Percentages are calculated within each actual outcome class.") + coord_equal() + theme_minimal(base_size = 12) + theme(plot.title = element_text(face = "bold"), strip.text = element_text(face = "bold"), legend.position = "none", panel.grid = element_blank())
print(confusion_plot)

# consolidate the reported metrics and targeting illustration.
print(cbind(discrimination_summary, Brier_Score=brier_summary$Brier_Score[1:3], Brier_Skill=brier_summary$Brier_Skill_Score[1:3], classification_summary[,-1]))
selected <- class_gam == "Yes"
targeting_summary <- data.frame(Selected=sum(selected), Subscribers=sum(test_predictions$Actual[selected]), Selected_Rate=mean(test_predictions$Actual[selected]), Overall_Rate=mean(test_predictions$Actual), Lift=mean(test_predictions$Actual[selected])/mean(test_predictions$Actual), Contact_Fraction=mean(selected))
print(targeting_summary)
sessionInfo()
