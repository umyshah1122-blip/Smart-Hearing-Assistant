# Machine Learning Model Training Plan

This document details the workflow, supervised classification algorithms, and statistical metrics that will be used to benchmark and select the optimal machine learning model for audiological diagnostic prediction.

---

## 🛠️ Supervised Classification Algorithms

We will train, evaluate, and compare the following statistical classifiers on the patient audibility dataset:

1. **Decision Tree Classifier**: Creates an explainable nested rule-based tree perfect for transparent clinical diagnosis routing.
2. **K-Nearest Neighbors (KNN)**: Classifies user hearing conditions based on proximity clustering of similar age/response vectors.
3. **Naive Bayes**: Generates probabilistic audiological assessments using Bayesian priors assuming feature independence.
4. **Support Vector Machine (SVM)**: Identifies optimal high-dimensional separating hyperplanes between hearing health states.
5. **Logistic Regression**: Serves as a baseline statistical classifier modeling the log-odds of a hearing condition.
6. **Neural Network (Multi-Layer Perceptron)**: Captures complex, non-linear audiological patterns across different age categories.

---

## 📈 Model Performance Evaluation Metrics

To ensure medical reliability, accuracy, and patient safety, all trained models will be rigorously scored using:

- **Accuracy**: The total percentage of correct hearing condition classifications.
- **Precision (Positive Predictive Value)**: Measures the model's ability to minimize false positives (certifying normal hearing when loss is present).
- **Recall / Sensitivity**: Measures the model's ability to successfully capture all actual hearing deficits.
- **F1 Score**: The balanced harmonic mean of Precision and Recall.
- **Confusion Matrix**: A layout displaying the distribution of True Positives, True Negatives, False Positives, and False Negatives.

---

## 🔄 Model Selection Process

1. **Train-Test Split**: Partition the dataset into an `80%` training split and a `20%` evaluation validation set.
2. **K-Fold Cross-Validation**: Execute `5-fold` cross-validation during fitting to prevent overfitting.
3. **Hyperparameter Tuning**: Perform grid search to optimize key model variables (e.g. tree depth, $k$-neighbors, SVM kernels).
4. **Deployment**: Export the classifier with the highest F1 Score and Sensitivity to the production API service layer.
