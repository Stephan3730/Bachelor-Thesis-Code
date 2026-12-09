library(tidyverse)
library(keras)


source(file = "src/build_RNN_data.R")

number_iterations = 5

precision_evaluation_1 <- matrix(0,nrow = number_iterations,ncol = 6,
                                 dimnames = list(seq(number_iterations), MODEL_NAMES))

precision_evaluation_2 <- matrix(0,nrow = number_iterations,ncol = 6,
                                 dimnames = list(seq(number_iterations), MODEL_NAMES))

precision_evaluation_3 <- matrix(0,nrow = number_iterations,ncol = 6,
                                 dimnames = list(seq(number_iterations), MODEL_NAMES))

precision_evaluation_4 <- matrix(0,nrow = number_iterations,ncol = 6,
                                 dimnames = list(seq(number_iterations), MODEL_NAMES))


for (i in 1:number_iterations) 
{
  
  ##### train models ######
  
  source("model/naive_RNN.R")
  cat("naive RNN initialized")
  rm(callbacks, input, output, history, model)
  source("model/D_LSTM_DING.R")
  cat("Deep RNN initialized")
  rm(callbacks, input, output, history, model)
  source("model/LSTM_ZHAO.R")
  cat("LSTM initialized")
  rm(callbacks, input, output, history, model)
  source("model/GRUs_ZHAO.R")
  cat("GRUs initialized")
  rm(callbacks, input, output, history, model)
  source("model/AT_LSTM_ZHAO.R")
  cat("AT-LSTM initialized")
  rm(callbacks, input, output, history, model)
  source("model/AT_GRUs_ZHAO.R")
  cat("AT-GRUs initialized")
  rm(callbacks, input, output, history, model)
  
  
  #### load models to make predictions ####
  models <- list(
    LSTM_ZHAO = load_model_tf("stored_callbacks/LSTM_ZHAO.keras"),
    GRUs_ZHAO = load_model_tf("stored_callbacks/GRUs_ZHAO.keras"),
    AT_LSTM_ZHAO = load_model_tf("stored_callbacks/AT_LSTM_ZHAO.keras"),
    AT_GRUs_ZHAO = load_model_tf("stored_callbacks/AT_GRUs_ZHAO.keras"),
    naive_RNN = load_model_tf("stored_callbacks/naive_RNN.keras"),
    D_LSTM_DING = load_model_tf("stored_callbacks/D_LSTM_DING.keras")
  )
 
  #### evaluate models and save corresponding metrics ####
  for (k in MODEL_NAMES) 
  {
    tmp <- models[[k]] %>% evaluate(test_dataSet, verbose = 0) 
    precision_evaluation_1[i,k] <- tmp[1]
    precision_evaluation_2[i,k] <- tmp[2]
    precision_evaluation_3[i,k] <- tmp[3]
    precision_evaluation_4[i,k] <- tmp[4]
    
    rm(tmp)
  }
  
  rm(models)
  
}




precisions <- list(precision_evaluation_1,
                   precision_evaluation_2,
                   precision_evaluation_3,
                   precision_evaluation_4)

save_metric_data <- function(x,y)
{
  data_location <- as.character(x) %>% 
    str_split_1(., pattern = fixed("(")) %>%
    first %>% paste("test_metrics/", ., "_data_", TARGET_COL,"_", DELAY, sep = "")
  
  y %>% saveRDS(file = data_location, compress = FALSE)
}

j <- 1

for (func in c(LOSS_FUNC, METRIC_FUNC)) {
  save_metric_data(func, precisions[[j]])
  j <- j + 1
}
