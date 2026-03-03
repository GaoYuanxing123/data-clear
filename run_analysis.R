## run_analysis.R
## Getting and Cleaning Data Course Project (UCI HAR Dataset)
## This script:
## 1) Downloads & unzips the dataset (if not already present)
## 2) Merges train and test
## 3) Extracts only mean() and std() measurements
## 4) Uses descriptive activity names
## 5) Labels variables with descriptive names
## 6) Creates a tidy dataset with the average of each variable for each activity and each subject
## Output: tidy_data.txt (written with row.names = FALSE)

options(stringsAsFactors = FALSE)

# -----------------------------
# 0. Download & unzip data
# -----------------------------
zip_url <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
zip_file <- "UCI_HAR_Dataset.zip"
data_dir <- "UCI HAR Dataset"

if (!dir.exists(data_dir)) {
  message('Folder "UCI HAR Dataset" not found. Downloading and unzipping dataset...')

  if (!file.exists(zip_file)) {
    download.file(zip_url, destfile = zip_file, mode = "wb")
  }

  unzip(zip_file)

  if (!dir.exists(data_dir)) {
    stop('Unzip finished but "UCI HAR Dataset" folder still not found. Please check unzip result.')
  }
} else {
  message('Found existing "UCI HAR Dataset" folder. Skipping download.')
}

# -----------------------------
# Helper: clean feature names
# -----------------------------
clean_feature_names <- function(x) {
  x <- gsub("^t", "Time", x)
  x <- gsub("^f", "Frequency", x)
  x <- gsub("Acc", "Accelerometer", x)
  x <- gsub("Gyro", "Gyroscope", x)
  x <- gsub("Mag", "Magnitude", x)
  x <- gsub("BodyBody", "Body", x)

  x <- gsub("\\(\\)", "", x)
  x <- gsub("\\(", "", x)
  x <- gsub("\\)", "", x)
  x <- gsub("-", "_", x)
  x <- gsub(",", "_", x)
  x <- gsub("\\s+", "", x)
  x
}

# -----------------------------
# 1. Read metadata
# -----------------------------
activity_labels <- read.table(file.path(data_dir, "activity_labels.txt"),
                              col.names = c("ActivityID", "Activity"))

features <- read.table(file.path(data_dir, "features.txt"),
                       col.names = c("FeatureIndex", "FeatureName"))

# Only mean() and std()  (exclude meanFreq())
mean_std_idx <- grep("mean\\(\\)|std\\(\\)", features$FeatureName)
selected_names_raw <- features$FeatureName[mean_std_idx]
selected_names <- clean_feature_names(selected_names_raw)

# -----------------------------
# 2. Function to read train/test split
# -----------------------------
read_split <- function(split) {
  x_path <- file.path(data_dir, split, paste0("X_", split, ".txt"))
  y_path <- file.path(data_dir, split, paste0("y_", split, ".txt"))
  s_path <- file.path(data_dir, split, paste0("subject_", split, ".txt"))

  X <- read.table(x_path)
  y <- read.table(y_path, col.names = "ActivityID")
  subject <- read.table(s_path, col.names = "Subject")

  # subset mean/std columns
  X <- X[, mean_std_idx]
  colnames(X) <- selected_names

  cbind(subject, y, X)
}

train_df <- read_split("train")
test_df  <- read_split("test")

# -----------------------------
# 3. Merge train & test
# -----------------------------
merged_df <- rbind(train_df, test_df)

# -----------------------------
# 4. Add descriptive activity names
# -----------------------------
merged_df <- merge(merged_df, activity_labels, by = "ActivityID", all.x = TRUE)

# Drop ActivityID and reorder columns
merged_df$ActivityID <- NULL
merged_df <- merged_df[, c("Subject", "Activity", selected_names)]

# -----------------------------
# 5. Create tidy dataset with averages per Subject+Activity
# -----------------------------
tidy_df <- aggregate(. ~ Subject + Activity, data = merged_df, FUN = mean)

# Sort for readability
tidy_df <- tidy_df[order(tidy_df$Subject, tidy_df$Activity), ]

# -----------------------------
# 6. Write output as required
# -----------------------------
output_file <- "tidy_data.txt"
write.table(tidy_df, file = output_file, row.names = FALSE)

message("=====================================")
message("DONE ?")
message("Output file: ", normalizePath(output_file))
message("Rows: ", nrow(tidy_df), " | Cols: ", ncol(tidy_df))
message("Expected rows should be 180 (30 subjects ¡Á 6 activities).")
message("=====================================")