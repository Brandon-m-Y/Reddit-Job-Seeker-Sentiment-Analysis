install.packages(c("tm", "dplyr", "readr", "SnowballC", "lsa", "ggplot2"))
library(tm)
library(dplyr)
library(readr)
library(SnowballC)
library(lsa)
library(ggplot2)

# Load data
text <- read.csv("C:\\Users\\brand\\OneDrive\\Desktop\\Documents\\Reditt Webscraping\\reddit_comments_for_R.csv")
comments_text <- text$text %>% na.omit() %>% as.character()

# Create corpus
corp <- VCorpus(VectorSource(comments_text))

# FULL CLEANING PIPELINE 
corp <- tm_map(corp, content_transformer(tolower))
corp <- tm_map(corp, content_transformer(function(x) gsub("[0-9]+", "", x)))  # kill numbers
corp <- tm_map(corp, removePunctuation)
corp <- tm_map(corp, removeWords, stopwords("en"))
corp <- tm_map(corp, stripWhitespace)
corp <- tm_map(corp, stemDocument)                                           # stem last

# Build final term-document matrix with TF-IDF
tdm <- TermDocumentMatrix(corp, control = list(weighting = weightTfIdf))

# Remove very sparse terms (optional but helps)
tdm <- removeSparseTerms(tdm, sparse = 0.99)

# Convert to plain matrix for lsa package
tdm_matrix <- as.matrix(tdm)

# Run LSA (20 dimensions)
lsa_space <- lsa(tdm_matrix, dims = 20)

# CORRECT: Use $tk (term matrix), not $dk (document matrix!)
term_coords <- lsa_space$tk %*% diag(lsa_space$sk)   # this is the right one
words.df <- as.data.frame(term_coords)
rownames(words.df) <- Terms(tdm)                    # real words!
colnames(words.df) <- paste0("Dim", 1:20)

# Now see the real strongest term per dimension
apply(words.df, 2, function(col) {
  rownames(words.df)[which.max(abs(col))]
})


# Show the top 5 strongest terms for each of the first 10 dimensions
for(i in 1:10) {
  cat("\n=== Dimension", i, "===\n")
  top <- words.df[order(abs(words.df[,i]), decreasing = TRUE), ][1:5, ]
  print(top[, i, drop = FALSE])
}


#################################
# Create a Linear Model Using the data
# Must assign +/- sentiment to comments with binary variable (not done)

#######################################

install.packages(c("text2vec", "caret", "ROCR", "tidyverse"))
library(tidyverse)
library(text2vec)
library(caret)
library(ROCR)
library(glmnet)


data <- read.csv("C:\\Users\\brand\\OneDrive\\Desktop\\Documents\\Reditt Webscraping\\reddit_comments_for_R.csv")

# Clean and prepare the data properly
data <- data %>%
  select(text, sentiment) %>%           # keep only the columns you need
  na.omit() %>%                         # remove rows with missing text or sentiment
  mutate(
    id        = row_number(),
    review    = as.character(text),
    sentiment = as.factor(sentiment)    # ← THIS IS REQUIRED FOR CLASSIFICATION
  ) %>%
  select(id, text, sentiment)         # final clean columns

# Double-check it worked
str(data)        # should show sentiment as: Factor w/ 2 levels "negative","neutral_positive"
table(data$sentiment)   # see the class balance
head(data)




set.seed(1)
trainIndex <- createDataPartition(data$sentiment, p=0.8, list=FALSE)
data_train <- data[trainIndex, ]
data_holdout <- data[-trainIndex, ]


# Tokenize reviews and create term-concurrence matrix (TCM)

prep_fun <- tolower
tok_fun <- word_tokenizer


it_train <- itoken (
  
  data_train$text,
  ids=data_train$id,
  preprocessor=prep_fun,
  tokenizer=tok_fun
  
)


it_holdout <- itoken (
  
  data_holdout$text,
  ids=data_holdout$id,
  preprocessor=prep_fun,
  tokenizer=tok_fun
  
  
)


vocab <- create_vocabulary(it_train)
vocab <- prune_vocabulary(vocab, term_count_min = 5L)
vectorizer <- vocab_vectorizer(vocab)
tcm_train <- create_tcm(it_train, vectorizer, skip_grams_window = 5L)




# Create Word and Sentence Vectors Using Glove
# Code for Loading and Preprocessing Data for Sentiment Analysis


# Determine Word Vectors

glove <- GlobalVectors$new(rank=100, x_max=10)
wv_main <- glove$fit_transform(tcm_train, n_iter=10, convergence_tol=0.01,
                               n_threads=8)

wv_context <- glove$components
word_vectors <- wv_main + t(wv_context)



# Combine word vectors for documents to obtain numerical description of reviews

dtm_train <- create_dtm(it_train, vectorizer)
common_terms <- intersect(colnames(dtm_train), rownames(word_vectors))
dtm_averaged <- normalize(dtm_train[, common_terms], 'l1')
sentence_vectors_train <- dtm_averaged %*% word_vectors[common_terms, ]

dtm_holdout <- create_dtm(it_holdout, vectorizer)
common_terms <- intersect(colnames(dtm_holdout), rownames(word_vectors))
dtm_averaged <- normalize(dtm_holdout[, common_terms], 'l1')
sentence_vectors_holdout <- dtm_averaged %*% word_vectors[common_terms, ]





# Code for training logistic regression models using sentence vectors

train.df <- as.data.frame(as.matrix(sentence_vectors_train))
train.df$sentiment <- data_train$sentiment

trControl <- caret::trainControl(method='cv', number=5, allowParallel = TRUE)
logit.reg <- caret::train(sentiment ~., data = train.df, trControl=trControl,
                          
                          # Fit logistic regression with generalized linear model
                          
                          method='glm', family='binomial')


holdout.df <- as.data.frame(as.matrix(sentence_vectors_holdout))
holdout.df$sentiment <- data_holdout$sentiment

caret::confusionMatrix(predict(logit.reg, holdout.df), holdout.df$sentiment)




# ROC Curve For The Sentiment Analysis Model 
# Trained Using Glove Word Embeddings
s


prob_positive <- predict(logit.reg, newdata = holdout.df, type='prob')[,1]

pred_obj <- prediction(prob_positive, holdout.df$sentiment)
perf <- performance(pred_obj, 'tpr', 'fpr')

perf.df <- data.frame(
  tpr=perf@x.values[[1]],
  fpr=perf@y.values[[1]]
)


ggplot(perf.df, aes(x=tpr, y=fpr)) + 
  geom_line() + 
  geom_segment(aes(x=0, y=0, xend=1, yend=1), color='green', linetype = 'dashed')+
  labs(x='1 - Specificity ', y='Sensititvity')



