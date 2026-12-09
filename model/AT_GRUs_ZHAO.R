library(keras)
library(tidyverse)
library(ggplot2)

source(file = "src/build_RNN_data.R")


input <- layer_input(name = "Input_Layer",
                     shape = c(SEQUENCE_LENGTH, N_COL_INPUT))
output <- input %>% 
  layer_gru(name = "GRU_Layer",
            units = 128, recurrent_dropout = 0.5) 
  
output <- layer_attention(name = "Attention_Layer",
                          inputs = list(output, output)) %>%
  layer_dense(name = "Dense_Layer_ReLU_1",
              units = 256, activation = "relu") %>%
  layer_dense(name = "Dense_Layer_ReLU_2",
              units = 256, activation = "relu") %>%
  layer_dense(name = "Output_Layer",
              units = 1, activation = OUTPUT_ACTIVATION)

model <- keras_model(input, output)

model %>% compile(optimizer = OPTIMIZER,
                  loss = LOSS_FUNC,
                  metrics = METRIC_FUNC)

callbacks <- list(callback_model_checkpoint("stored_callbacks/AT_GRUs_ZHAO.keras",
                                            save_best_only = TRUE))

history <- model %>%
  fit(train_dataSet,
      epochs = EPOCHS,
      validation_data = val_dataSet,
      callbacks = callbacks)
