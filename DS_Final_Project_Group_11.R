install.packages("dplyr")
install.packages("tm")
install.packages("SnowballC")
install.packages("textclean")
install.packages("cluster")
install.packages("factoextra")
install.packages("dbscan")
install.packages("tokenizers")
install.packages(c("hunspell", "textstem"))
install.packages("tidyverse")
install.packages("tidytext")
install.packages("sylly.en")
install.packages("koRpus.lang.en")

library(tidyverse)
library(tidytext)
library(tm) 
# corpus and text processing
library(SnowballC)  # stemming
library(textclean)  # contractions, emojis
library(hunspell)   # spell checking
library(textstem)
# lemmatization
library(dplyr)
library(cluster)
library(factoextra)
library(dbscan)
library(syuzhet)
library(NLP)
library(tokenizers)
library(RColorBrewer)
library(stringi)
library(reshape2)

mydata<-read.csv("C:/R/data_amazon.- Sheet1.csv",header=TRUE,sep=",")
str(mydata)


colSums(is.na(mydata) | mydata == "" )


clean_data <- mydata[!(is.na(mydata$Title) | mydata$Title == "" |
                         is.na(mydata$Review) | mydata$Review == ""), ]

colSums(is.na(clean_data) | clean_data == "" )


#sampling 
set.seed(123)
sample <- clean_data[sample(nrow(clean_data),2000), ]

colSums(is.na(sample) | sample == "" )
reviews_raw <-as.character(sample$Review)

#text pre-processing
corpus <- iconv(sample$Review)
corpus <- VCorpus(VectorSource(corpus))

inspect((corpus[1:5]))

# Lowercase
corpus <- tm_map(corpus, content_transformer(tolower))

#  Remove numbers
corpus <- tm_map(corpus, removeNumbers)

# Remove punctuation
corpus <- tm_map(corpus, removePunctuation)

#  Remove extra whitespace
corpus <- tm_map(corpus, stripWhitespace)

# Remove stopwords
corpus <- tm_map(corpus, removeWords, stopwords("english"))



#remove emojis (using regex from stringi)
removeEmoji <- content_transformer(function(x) {
  stri_replace_all_regex(x, "[\\p{Emoji_Presentation}\\p{Emoji}]", "")
})

corpus <- tm_map(corpus, removeEmoji)

clean_text <- sapply(corpus, content)


#Tokenization + stemming + lemmatization

tokens_list <- tokenize_words(clean_text, lowercase = TRUE)


# Apply stemming
stemmed_text <- sapply(tokens_list, wordStem, language = "en")

# Apply lemmatization
lemmatized_text <- sapply(tokens_list, lemmatize_words)

stemmed_text <- sapply(stemmed_text, paste, collapse = " ")
lemmatized_text <- sapply(lemmatized_text, paste, collapse = " ")






reviews_df <- data.frame(
  doc_id = seq_along(clean_text),
  raw = reviews_raw,
  cleaned = clean_text,
  stemmed = stemmed_text,
  lemmatized = lemmatized_text,
  stringsAsFactors = FALSE
)




#final_corpus
review_final <- lemmatized_text


#Create DocumentTermmatrix
dtm <- DocumentTermMatrix(review_final)
dtm <- DocumentTermMatrix(review_final,
                          control = list(wordLengths = c(2, Inf)))
#dtm <- as.matrix(dtm)
#dtm[1:10, 1:5]

#TF-Idf
tfidf <- weightTfIdf(dtm)
tfidfTrim <- removeSparseTerms(tfidf, 0.99)

tfidfMat <- as.matrix(tfidfTrim)
tfidfMat <- tfidfMat[, apply(tfidfMat, 2, sd, na.rm = TRUE) > 0, drop = FALSE]
tfidfScaled <- scale(tfidfMat)



#PCA
pca <- prcomp(tfidfScaled, center = TRUE, scale. = TRUE)

pca_df <- data.frame(
  doc_id = seq_along(clean_text),
  PC1 = pca$x[, 1],
  PC2 = pca$x[, 2]
)

# 7) Sentiment (syuzhet)

syuzhet_scores <- get_sentiment(reviews_df$lemmatized, method = "syuzhet")

reviews_df$sentiment_score <- syuzhet_scores
reviews_df$sentiment_label <- ifelse(reviews_df$sentiment_score > 0, "positive",
                                     ifelse(reviews_df$sentiment_score < 0, "negative", "neutral"))

table(reviews_df$sentiment_label)



# K-means


set.seed(123)
k <- 3
kmeans_res <- kmeans(tfidfScaled, centers = k, nstart = 25)
pca_df$kmeans_cluster <- factor(kmeans_res$cluster)

#k-means vizualization 
p_kmeans <- ggplot(pca_df, aes(PC1, PC2, color = kmeans_cluster)) +
  geom_point(size=2, alpha=0.8) + ggtitle("K-means clusters (k=3)") + theme_minimal()
print(p_kmeans)
#hierarchical clustering
#distance
distance <- dist(tfidfScaled, method = "euclidean")
hc <- hclust(distance, method = "ward.D2")
hc_cluster <- cutree(hc, k = k)
pca_df$hc_cluster <- factor(hc_cluster)

plot(hc, hang = -1, labels=FALSE)
#rect.hclust(hc,k = k, border = 2:5)  # highlights k clusters

p_hclust <- ggplot(pca_df, aes(PC1, PC2, color = hc_cluster)) +
  geom_point(size=2, alpha=0.8) + ggtitle("Hierarchical clusters (k=3)") + theme_minimal()
print(p_hclust)



length(combined$hc_cluster)
length(combined$sentiment_label)

sum(is.na(combined$hc_cluster))
sum(is.na(combined$sentiment_label))

# DBSCAN
pc_for_db <- pca$x[,1:5]
k_nn <- 4
kNNd <- kNNdist(as.matrix(pc_for_db), k = k_nn)
eps_guess <- as.numeric(quantile(kNNd, 0.90))
dbscan_res <- dbscan(as.matrix(pc_for_db), eps = eps_guess, minPts = 5)
pca_df$dbscan_cluster <- factor(ifelse(dbscan_res$cluster == 0, NA, dbscan_res$cluster))


p_dbscan <- ggplot(pca_df, aes(PC1, PC2, color = dbscan_cluster)) +
  geom_point(size=2, alpha=0.8, na.rm=TRUE) + 
  ggtitle(paste0("DBSCAN clusters (eps=", round(eps_guess,3), ")")) + theme_minimal()




# 10) Evaluation
combined <- left_join(pca_df, reviews_df %>% 
                        select(doc_id, sentiment_label, sentiment_score), by = "doc_id")

cat("\nK-means vs Sentiment:\n")
print(table(combined$kmeans_cluster, combined$sentiment_label))

cat("\nHierarchical vs Sentiment:\n")
print(table(combined$hc_cluster, combined$sentiment_label))

cat("\nDBSCAN vs Sentiment:\n")
print(table(combined$dbscan_cluster, combined$sentiment_label, useNA = "ifany"))

sil_km <- silhouette(kmeans_res$cluster, distance)
cat("\nK-means average silhouette:", mean(sil_km[, "sil_width"]), "\n")

sil_hc <- silhouette(hc_clusters, distance)
cat("Hierarchical average silhouette:", mean(sil_hc[, "sil_width"]), "\n")



# 11) Save cluster results
# -----------------------------
reviews_df$kmeans_cluster <- kmeans_res$cluster
reviews_df$hclust_cluster <- hc_clusters
reviews_df$dbscan_cluster <- dbscan_res$cluster

head(reviews_df %>% 
       select(doc_id, sentiment_label, sentiment_score, 
              kmeans_cluster, hclust_cluster, dbscan_cluster, raw), 8)




#viz

# Count of sentiments
sentiment_count <- table(reviews_df$sentiment_label)
sentiment_count


ggplot(reviews_df, aes(x = sentiment_label, fill = sentiment_label)) +
  geom_bar() +
  labs(title = "Distribution of Sentiment in Reviews", x = "Sentiment", y = "Count") +
  scale_fill_manual(values = c("positive"="green", "neutral"="blue", "negative"="red")) +
  theme_minimal()




























#review length
reviews_df$review_length <- sapply(strsplit(reviews_df$raw, "\\s+"), length)

ggplot(reviews_df, aes(x = review_length)) +
  geom_histogram(binwidth = 10, fill = "skyblue", color = "black") +
  labs(title = "Distribution of Review Length", x = "Number of Words", y = "Count") +
  theme_minimal()

# Create combined dataframe with sentiment labels
combined <- left_join(
  pca_df, 
  reviews_df %>% select(doc_id, sentiment_label), 
  by = "doc_id"
)


# Now plot K-means clusters vs sentiment
ggplot(combined, aes(x = kmeans_cluster, fill = sentiment_label)) +
  geom_bar(position = "fill") +
  labs(title = "K-means Clusters vs Sentiment", x = "Cluster", y = "Proportion") +
  scale_fill_manual(values = c("positive"="green", "neutral"="blue", "negative"="red")) +
  theme_minimal()


# Bar plot of sentiment distribution across K-means clusters
ggplot(combined, aes(x = factor(kmeans_cluster), fill = sentiment_label)) +
  geom_bar(position = "dodge") +
  labs(title = "K-means Clusters vs Sentiment Distribution",
       x = "K-means Cluster", y = "Count", fill = "Sentiment") +
  scale_fill_manual(values = c("positive" = "green",
                               "neutral"  = "blue",
                               "negative" = "red")) +
  theme_minimal()



















# Sentiment distribution
sentiment_table <- table(reviews_df$sentiment_label)
print("Sentiment Distribution:")
print(sentiment_table)

# Bar chart
barplot(sentiment_table, 
        main = "Overall Sentiment of Reviews",
        xlab = "Sentiment", 
        ylab = "Number of Reviews",
        col = c("red", "blue", "green"),
        ylim = c(0, max(sentiment_table) * 1.1))
text(1:3, sentiment_table, labels = sentiment_table, pos = 3)


# Compare silhouette scores
silhouette_scores <- c(
  Kmeans = mean(sil_km[, "sil_width"]),
  Hierarchical = mean(sil_hc[, "sil_width"])
)

print("Silhouette Scores (higher is better):")
print(round(silhouette_scores, 3))

barplot(silhouette_scores,
        main = "Cluster Quality Comparison",
        ylab = "Silhouette Score",
        col = "lightgreen",
        ylim = c(0, 1))
abline(h = 0.5, lty = 2, col = "red")  # Reference line



# Create comparison data
sil_scores <- data.frame(
  Method = c("K-means", "Hierarchical"),
  Score = c(mean(sil_km[, "sil_width"]), mean(sil_hc[, "sil_width"]))
)

# Create bar plot
barplot(sil_scores$Score,
        names.arg = sil_scores$Method,
        main = "Silhouette Score Comparison",
        ylab = "Average Silhouette Width",
        col = c("lightblue", "lightgreen"),
        ylim = c(0, 1))

# Add value labels on bars
text(0.7, sil_scores$Score[1] + 0.03, 
     labels = round(sil_scores$Score[1], 3), col = "darkblue", font = 2)
text(1.9, sil_scores$Score[2] + 0.03, 
     labels = round(sil_scores$Score[2], 3), col = "darkgreen", font = 2)

# Add reference line for interpretation
abline(h = 0.5, col = "red", lty = 2, lwd = 2)
text(2.5, 0.52, "Reasonable structure (0.5)", col = "red")



cleaned_reviews <- reviews_df %>% select(lemmatized, sentiment_label)

# Function to generate word cloud for a sentiment
generate_wordcloud <- function(sentiment){
  words <- cleaned_reviews %>%
    filter(sentiment_label == sentiment) %>%
    pull(lemmatized)
  
  words_corpus <- Corpus(VectorSource(words))
  words_corpus <- tm_map(words_corpus, removeWords, stopwords("en"))
  
  dtm <- TermDocumentMatrix(words_corpus)
  matrix <- as.matrix(dtm)
  word_freq <- sort(rowSums(matrix), decreasing = TRUE)
  wordcloud(names(word_freq), freq = word_freq, min.freq = 5,
            max.words = 100, random.order = FALSE, colors = brewer.pal(8, "Dark2"),
            scale = c(3,0.5), main = paste("Word Cloud:", sentiment))
}


generate_wordcloud("positive")
generate_wordcloud("neutral")
generate_wordcloud("negative")
