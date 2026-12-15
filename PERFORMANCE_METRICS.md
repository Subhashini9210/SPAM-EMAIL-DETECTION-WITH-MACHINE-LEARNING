# Email Classifier Performance

## Reported hold-out evaluation

The repository README reports the following results for the bundled email
classifier. The model was trained on 2,796 messages from the Apache SpamAssassin
`easy_ham_2` and `spam_2` folders. Evaluation used a stratified 80/20 split with
random seed 42.

| Metric | Reported result |
| --- | ---: |
| Accuracy | 97.86% |
| Spam precision | 98.55% |
| Spam recall | 97.14% |
| Spam F1 | 97.84% |
| Hold-out messages | 560 |

Confusion matrix (true labels in rows, predicted labels in columns; ham then
spam):

```text
             Predicted ham  Predicted spam
True ham             276               4
True spam              8             272
```

The classifier uses a scikit-learn pipeline with TF-IDF unigram/bigram features
and class-weighted Logistic Regression. The hold-out scores are a reference
reported for the bundled model, not an independently reproduced result in this
document. The corpus is older and does not establish performance on current
email.

The app also abstains on low-margin predictions. Its margin threshold was
selected after looking at held-out results. The evaluation note in
`templates/model eva/accuracy_report.md` reports 75.7% coverage and 100%
accuracy among classified messages at a 1.25 margin. These are exploratory
figures, not independent validation, and should not be presented without this
caveat. Cross-validation results have not been reported.

## Separate SMS classifier

`spam-detection/` contains a separate SMS experiment using the UCI SMS Spam
Collection and Multinomial Naive Bayes. It has a training script and tests, but
this repository does not publish a measured performance result for it. Do not
reuse the email classifier's metrics for that SMS model.
