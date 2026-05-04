# 🧠 Amazon Reviews NLP: Sentiment Analysis & Clustering

## 📌 Project Overview

This project analyzes Amazon product reviews using **Natural Language Processing (NLP)** techniques in R.
It focuses on extracting insights from textual data through **text preprocessing, sentiment analysis, and clustering algorithms**.

---

## 🚀 Key Features

* 🧹 Data Cleaning & Preprocessing
* 🔤 Tokenization, Stemming & Lemmatization
* 📊 TF-IDF Feature Engineering
* 😊 Sentiment Analysis (Positive / Neutral / Negative)
* 🧩 Clustering:

  * K-means
  * Hierarchical Clustering
  * DBSCAN
* 📉 PCA for dimensionality reduction
* 📊 Rich visualizations & evaluation

---

## 🛠️ Tech Stack

* **Language:** R
* **Libraries:**
  `tidyverse`, `tidytext`, `tm`, `SnowballC`, `textclean`,
  `hunspell`, `textstem`, `cluster`, `factoextra`,
  `dbscan`, `tokenizers`, `syuzhet`, `NLP`,
  `stringi`, `reshape2`, `RColorBrewer`

---

## 📂 Dataset

* Amazon Reviews dataset (CSV)
* Fields:

  * Title
  * Review
* Data cleaning:

  * Removed missing values
  * Filtered empty text
* Sample size: **2000 reviews**

---

## ⚙️ Workflow

### 1️⃣ Data Preprocessing

* Convert text to lowercase
* Remove:

  * Numbers
  * Punctuation
  * Stopwords
  * Emojis
* Normalize text

---

### 2️⃣ Text Processing

* Tokenization (`tokenizers`)
* Stemming (`SnowballC`)
* Lemmatization (`textstem`)

---

### 3️⃣ Feature Engineering

* Document-Term Matrix (DTM)
* TF-IDF weighting
* Sparse term removal

---

### 4️⃣ Dimensionality Reduction

* PCA (Principal Component Analysis)
* Used for visualization and clustering

---

### 5️⃣ Sentiment Analysis

* Library: `syuzhet`
* Output:

  * Positive
  * Neutral
  * Negative

---

### 6️⃣ Clustering Techniques

* **K-means Clustering**
* **Hierarchical Clustering**
* **DBSCAN (Density-based clustering)**

---

### 7️⃣ Evaluation

* Silhouette Score comparison
* Cluster vs Sentiment mapping

---

## 📊 Visualizations

* 📈 PCA Scatter Plots
* 📊 Sentiment Distribution Charts
* 📉 Review Length Histogram
* 🔥 Cluster vs Sentiment Comparison
* ☁️ Word Clouds (Positive, Neutral, Negative)

---

## 📌 Results

* Identified meaningful clusters in customer reviews
* Extracted sentiment trends from textual data
* Compared clustering performance using silhouette scores

---

## 📎 Installation & Usage

### Install Required Packages

```r id="5m0tkg"
install.packages(c(
  "dplyr","tm","SnowballC","textclean","cluster",
  "factoextra","dbscan","tokenizers","hunspell",
  "textstem","tidyverse","tidytext","syuzhet",
  "NLP","stringi","reshape2","RColorBrewer"
))
```

### Run the Project

```r id="6p8m0h"
# Load script
source("main.R")
```

---

## 📁 Project Structure

```id="x4l2cn"
├── data/
│   └── amazon_reviews.csv
├── main.R
├── README.md
```

---

## 🔮 Future Improvements

* 🤖 Deep Learning (LSTM / BERT)
* 📊 Dashboard (Shiny / Web App)
* 🧠 Topic Modeling (LDA)
* 📦 Larger dataset for better accuracy

---

## 👨‍💻 Author

* Mansur

---

## ⭐ Support

If you find this project useful:

* ⭐ Star this repo
* 🍴 Fork it
* 🧠 Share feedback

---
