# load libraries to preprocess the data
library(tidyverse)
library(caret)
library(keras)
library(TTR)

# load data
source(file = "src/load_data.R")
# load help functions
source(file = "src/utils_function.R")


source("parameter_settings.R")


# split data into test, evaluation and train data
c(train_data, val_data, test_data) %<-% (gg_data %>% 
                                           split_data(perc_train = PERC_TRAIN,
                                                      perc_val = PERC_VAL))


# initialize normalization of data 
preProcessor <- train_data %>% caret::preProcess(method = "range", 
                                                 ranges = c(0,1))


# add technical indicators and scale 
train_data <- add_technical_indicators(X = train_data, 
                                       n_MA = N_MA,
                                       n_WInd = N_WIND,
                                       variable = TECH_IND_VAR,
                                       preProcessor = preProcessor)

val_data <- add_technical_indicators(X = val_data, 
                                     n_MA = N_MA,
                                     n_WInd = N_WIND,
                                     variable = TECH_IND_VAR,
                                     preProcessor = preProcessor)

test_data <- add_technical_indicators(X = test_data, 
                                      n_MA = N_MA,
                                      n_WInd = N_WIND,
                                      variable = TECH_IND_VAR,
                                      preProcessor = preProcessor)


# transform to Keras ts data set
train_dataSet <- create_keras_ts_data_set(df = train_data,
                                          X_variable = PREDICTOR_COL,
                                          Y_variable = TARGET_COL,
                                          sequence_length = SEQUENCE_LENGTH,
                                          delay = DELAY,
                                          batch_size = BATCH_SIZE,
                                          shuffle = SHUFFLE)

val_dataSet <- create_keras_ts_data_set(df = val_data,
                                        X_variable = PREDICTOR_COL,
                                        Y_variable = TARGET_COL,
                                        sequence_length = SEQUENCE_LENGTH,
                                        delay = DELAY,
                                        batch_size = BATCH_SIZE,
                                        shuffle = SHUFFLE)

test_dataSet <- create_keras_ts_data_set(df = test_data,
                                         X_variable = PREDICTOR_COL,
                                         Y_variable = TARGET_COL,
                                         sequence_length = SEQUENCE_LENGTH,
                                         delay = DELAY,
                                         batch_size = BATCH_SIZE,
                                         shuffle = SHUFFLE)
