# CodeBook.md

## Project Title
Getting and Cleaning Data Course Project — UCI HAR Dataset (Human Activity Recognition Using Smartphones)

---

## 1. Data Source

**Original dataset:** UCI Human Activity Recognition Using Smartphones Dataset  
- Link: http://archive.ics.uci.edu/ml/datasets/Human+Activity+Recognition+Using+Smartphones  
- Download zip used in this project:  
  https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip

The raw data were collected from the accelerometer and gyroscope of a Samsung Galaxy S smartphone worn by subjects while performing different activities.

---

## 2. Raw Files Used

This project reads the following raw files from the unzipped folder `UCI HAR Dataset/`:

### Metadata
- `features.txt`  
  Contains the full list of feature (measurement) names. Each row has an index and a feature name.
- `activity_labels.txt`  
  Maps activity numeric IDs (1–6) to descriptive activity names.

### Training split
- `train/X_train.txt` — measurements for training set
- `train/y_train.txt` — activity IDs for training set
- `train/subject_train.txt` — subject IDs for training set

### Test split
- `test/X_test.txt` — measurements for test set
- `test/y_test.txt` — activity IDs for test set
- `test/subject_test.txt` — subject IDs for test set

---

## 3. Transformations / Data Cleaning Steps

The script `run_analysis.R` performs the following steps:

### Step 1 — Merge the training and test sets
- Reads training and test measurement tables (`X_train.txt`, `X_test.txt`)
- Reads activity IDs (`y_train.txt`, `y_test.txt`)
- Reads subject IDs (`subject_train.txt`, `subject_test.txt`)
- Combines each split by column-binding: `Subject + ActivityID + Measurements`
- Merges train and test by row-binding to create one dataset

### Step 2 — Extract only mean() and std() measurements
- Uses `features.txt` to identify columns whose names contain **exactly** `mean()` or `std()`
- Excludes variables like `meanFreq()` (not required by the assignment)
- Subsets the measurement matrix to keep only these columns

Result: the dataset contains:
- 1 column: `Subject`
- 1 column: `ActivityID`
- 66 measurement columns (mean/std features)
Total before summarizing: 68 columns including IDs (before mapping ActivityID to Activity name)

### Step 3 — Use descriptive activity names
- Joins `activity_labels.txt` to replace numeric `ActivityID` (1–6) with descriptive `Activity` labels
- Drops the `ActivityID` column after mapping
- Reorders columns to: `Subject`, `Activity`, measurements...

### Step 4 — Label dataset with descriptive variable names
The project renames measurement variables to be more descriptive using these rules:

- Prefix `t` → `Time`  
  (e.g., `tBodyAcc-mean()-X` → `TimeBodyAccelerometer_mean_X`)
- Prefix `f` → `Frequency`  
  (e.g., `fBodyGyro-std()-Z` → `FrequencyBodyGyroscope_std_Z`)
- `Acc` → `Accelerometer`
- `Gyro` → `Gyroscope`
- `Mag` → `Magnitude`
- `BodyBody` → `Body` (removes duplicate word)
- Removes `()` parentheses
- Replaces `-` with `_`
- Removes whitespace and replaces commas with `_` if any

### Step 5 — Create final tidy dataset (submitted output)
- Groups the merged dataset by **each Subject** and **each Activity**
- Computes the **mean** of each measurement variable within each Subject-Activity group
- Writes the result to a text file using:

`write.table(tidy_df, file = "tidy_data.txt", row.names = FALSE)`

---

## 4. Final Output: tidy_data.txt

### Output file
- `tidy_data.txt`

### Dimensions
- **180 rows** = 30 subjects × 6 activities  
- **68 columns** = `Subject` + `Activity` + 66 averaged measurement variables

### Tidy Data Definition (how it is tidy)
- Each row is one observation: one Subject doing one Activity
- Each column is one variable
- One table contains all variables for the same observational unit

---

## 5. Variables in tidy_data.txt

### Identifier Variables
1. **Subject**  
   - Type: Integer  
   - Range: 1–30  
   - Meaning: Unique ID for each participant

2. **Activity**  
   - Type: Character (activity label)  
   - Possible values:
     - WALKING
     - WALKING_UPSTAIRS
     - WALKING_DOWNSTAIRS
     - SITTING
     - STANDING
     - LAYING  
   - Meaning: Activity performed by the subject

### Measurement Variables (66 columns)
All remaining columns are numeric and represent **the average** (mean) value of the corresponding original mean()/std() feature, computed within each Subject-Activity group.

**Naming convention in the output:**
- Starts with `Time` or `Frequency`
- Contains sensor signal source (Body/Gravity), instrument (Accelerometer/Gyroscope)
- Contains `mean` or `std`
- Ends with axis `_X`, `_Y`, `_Z` where applicable

Examples:
- `TimeBodyAccelerometer_mean_X`
- `TimeBodyAccelerometer_std_Y`
- `FrequencyBodyGyroscope_std_Z`
- `TimeGravityAccelerometer_mean_X`
- `TimeBodyAccelerometerJerk_mean_X`
- `FrequencyBodyAccelerometerJerk_std_Y`
- `TimeBodyGyroscopeJerkMagnitude_mean`
- `FrequencyBodyBodyGyroscopeMagnitude_std` (after cleaning becomes BodyGyroscopeMagnitude...)

> 注：具体的 66 个变量名来自 `features.txt` 中匹配 `mean()` 或 `std()` 的条目，并按上述规则重命名。

---

## 6. Units / Notes

- 原始数据在 UCI HAR 数据集文档中说明已经做过预处理与归一化（normalized），因此这些测量值通常可视为**无量纲/标准化后的数值**（unitless）。
- 本项目不改变原始信号的数值含义，仅做：
  1) 筛选 mean/std 特征  
  2) 合并 train/test  
  3) 变量重命名  
  4) 对 Subject-Activity 分组求均值

---

## 7. Reproducibility

To reproduce the tidy dataset:
1. Place `run_analysis.R` in a working directory
2. Run `source("run_analysis.R")`
3. The script will download/unzip data if needed and generate `tidy_data.txt`