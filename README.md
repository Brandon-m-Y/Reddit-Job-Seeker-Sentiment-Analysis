# Reddit Comments Scraper & Sentiment Analysis Project

A machine learning project that scrapes Reddit comments from the r/GetEmployed subreddit and predicts negative sentiment using text mining and logistic regression. The project consists of a Python scraper and an R-based text analysis pipeline using word embeddings and linear regression.

## Project Overview

This project analyzes job-related discussions on Reddit to predict negative comments about the job search experience. The workflow involves:

1. **Data Collection**: Scraping Reddit comments using Python
2. **Text Mining**: Processing and transforming text data in R
3. **Feature Engineering**: Creating word embeddings using GloVe
4. **Machine Learning**: Training a logistic regression model to classify sentiment
5. **Model Evaluation**: Assessing model performance with confusion matrix and ROC curve

## Files Description

### `PytonReddittCommentsScraper.py`
Python script that scrapes Reddit comments from a specified thread URL. The script:
- Connects to Reddit's JSON API
- Extracts comment metadata (author, score, timestamp, text, etc.)
- Cleans and formats the data
- Exports results to CSV format for R analysis

**Key Features:**
- Extracts comments from any Reddit thread URL
- Handles deleted comments and missing data
- Removes newlines and extra whitespace
- Saves data in a format optimized for R text mining

### `R_File For text analysis on Reddit Comments.R`
R script that performs comprehensive text analysis and machine learning:

**Text Mining Pipeline:**
- Creates a corpus from comment text
- Performs text preprocessing (lowercase, remove numbers/punctuation, stopwords, stemming)
- Builds Term-Document Matrix (TDM) with TF-IDF weighting
- Performs Latent Semantic Analysis (LSA) with 20 dimensions

**Machine Learning Pipeline:**
- Uses GloVe word embeddings (100 dimensions, 10 iterations)
- Creates sentence vectors by averaging word vectors
- Trains logistic regression model using 5-fold cross-validation
- Evaluates model performance on holdout set

**Key Libraries:**
- `tm`: Text mining and corpus management
- `text2vec`: Word embeddings and vectorization
- `caret`: Machine learning model training
- `ROCR`: ROC curve generation
- `dplyr`: Data manipulation

### `reddit_comments_for_R.csv`
The dataset containing:
- **comment_id**: Unique identifier for each comment
- **author**: Reddit username (or [deleted])
- **created_utc**: Timestamp of comment creation
- **score/ups/downs**: Reddit voting metrics
- **sentiment**: Manual labels (0 = negative, 1 = neutral/positive)
- **text**: The comment body text
- **parent_id/link_id**: Reddit thread structure
- **subreddit**: Source subreddit (GetEmployed)
- **controversiality/gilded**: Additional Reddit metrics

## Methodology

### Data Collection
Comments were scraped from the r/GetEmployed subreddit thread: "How the hell do you actually get a job in 2025?" This thread contains discussions about job searching challenges and strategies.

### Labeling
Sentiment labels were manually assigned by the project creator:
- **0 (Negative)**: Comments expressing frustration, difficulties, or pessimism about job searching
- **1 (Neutral/Positive)**: Comments with neutral or positive sentiment, offering advice or expressing success

### Text Preprocessing
1. Convert to lowercase
2. Remove numbers
3. Remove punctuation
4. Remove English stopwords
5. Strip whitespace
6. Apply stemming (Snowball stemmer)

### Feature Engineering
- **Term-Document Matrix**: Created with TF-IDF weighting
- **Word Embeddings**: Generated using GloVe algorithm (Global Vectors for Word Representation)
  - 100-dimensional vectors
  - Skip-gram window of 5
  - 10 training iterations
- **Sentence Vectors**: Created by averaging word vectors for each document

### Model Training
- **Algorithm**: Logistic Regression (Generalized Linear Model with binomial family)
- **Training Split**: 80% training, 20% holdout
- **Cross-Validation**: 5-fold cross-validation on training set
- **Evaluation Metrics**: Confusion matrix, accuracy, ROC curve

## Results

### Model Performance
- **Accuracy**: 58%
- **Model Type**: Binary classification (negative vs. neutral/positive)

The 58% accuracy suggests that the model performs slightly better than random chance (50%), but there is significant room for improvement.

### Limitations & Observations
1. **Binary Classification**: The model uses only two classes (negative vs. neutral/positive), which may not capture the full nuance of sentiment
2. **Class Imbalance**: The distribution of negative vs. neutral/positive comments may be uneven
3. **Manual Labeling**: Sentiment labels are subjective and may have inconsistencies
4. **Limited Features**: Only text content is used; metadata like upvotes/downvotes could provide additional signals

## Future Improvements

### 1. Add Neutral Label
The current binary classification could be improved by introducing a separate **neutral** label:
- **Negative**: Clearly negative sentiment about job searching
- **Neutral**: Factual or informational comments without strong sentiment
- **Positive**: Encouraging or successful experiences

This three-class approach may improve accuracy by:
- Reducing ambiguity between borderline cases
- Providing more granular sentiment classification
- Better capturing the true distribution of sentiment in the data

### 2. Additional Enhancements
- **Feature Engineering**:
  - Incorporate Reddit metadata (upvotes, downvotes, controversiality)
  - Add n-gram features (bigrams, trigrams)
  - Include comment length, punctuation usage, capitalization patterns
  
- **Model Improvements**:
  - Try ensemble methods (Random Forest, XGBoost)
  - Experiment with deep learning models (LSTM, BERT)
  - Tune hyperparameters more extensively
  - Address class imbalance with SMOTE or class weights
  
- **Data Improvements**:
  - Increase training data size
  - Use inter-annotator agreement for more reliable labels
  - Collect comments from multiple threads/subreddits
  - Balance the dataset across sentiment classes

- **Evaluation Metrics**:
  - Calculate precision, recall, F1-score per class
  - Analyze misclassification patterns
  - Generate confusion matrix heatmaps
  - Plot precision-recall curves

## Usage

### Prerequisites
**Python Requirements:**
- `requests`
- `csv` (built-in)
- `json` (built-in)
- `datetime` (built-in)

**R Requirements:**
- `tm`
- `dplyr`
- `readr`
- `SnowballC`
- `lsa`
- `text2vec`
- `caret`
- `ROCR`
- `glmnet`
- `tidyverse`

### Running the Scraper
1. Edit the `url` variable in `PytonReddittCommentsScraper.py` with your target Reddit thread URL
2. Run the script:
   ```bash
   python PytonReddittCommentsScraper.py
   ```
3. The script will generate `reddit_comments_for_R.csv`

### Running the Analysis
1. Update the file path in the R script to point to your CSV location
2. Ensure you have manually labeled the `sentiment` column in the CSV (0 = negative, 1 = neutral/positive)
3. Run the R script in RStudio or R console:
   ```r
   source("R_File For text analysis on Reddit Comments.R")
   ```

### Expected Output
- Text preprocessing and corpus statistics
- LSA dimension analysis (top terms per dimension)
- Training progress and cross-validation results
- Confusion matrix with accuracy metrics
- ROC curve plot

## Data Source
Comments were collected from r/GetEmployed, a subreddit focused on job searching advice, career questions, and employment-related discussions. The specific thread analyzed was: "How the hell do you actually get a job in 2025?"

## Ethical Considerations
- This project uses publicly available Reddit data
- Comments are anonymized (usernames are included but not used for analysis)
- The scraper respects Reddit's rate limits with appropriate User-Agent headers
- Sentiment analysis is for educational/research purposes

## License
This project is provided as-is for educational and research purposes.

## Author Notes
- Sentiment labels were manually assigned by the project creator
- The 58% accuracy reflects the challenges of binary sentiment classification on nuanced Reddit discussions
- Adding a neutral label is recommended as the primary improvement strategy

## Contact
For questions or suggestions about this project, please refer to the repository or contact the project maintainer.

