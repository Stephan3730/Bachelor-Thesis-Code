library(tidyverse)
library(latex2exp)
library(zeallot)
library(magrittr)
library(kableExtra)


## printing function for binary forecast
create_evaluation_print_binary <- function(stock, step_n)
{
 
  path_prec <- paste("test_metrics/", stock, "_metrics/Precision_data_",
                     step_n, "_", sep = "")
  path_auc <- paste("test_metrics/", stock, "_metrics/AUC_data_",
                    step_n, "_", sep = "")
  path_binaryCrossentropy <- paste("test_metrics/", stock, 
                                   "_metrics/binary_crossentropy_data_",
                                   step_n, "_", sep = "")
  path_acc <- paste("test_metrics/", stock, "_metrics/BinaryAccuracy_data_",
                    step_n, "_", sep = "")
  
  df_auc <- readRDS(file = path_auc) %>% 
    data.frame() 
  df_loss <- readRDS(file = path_binaryCrossentropy) %>%
    data.frame() 
  df_binaryAccuracy <- readRDS(file = path_acc) %>%
    data.frame() 
  df_precision <- readRDS(file = path_prec) %>%
    data.frame() 
  
  
  calc_mean <- function(X){
    X[,1:6] %>% apply(2,mean) %>% t() %>% data.frame() 
  }
 
  df_loss <-  rbind(df_loss, calc_mean(df_loss))
  df_auc <-  rbind(df_auc, calc_mean(df_auc))
  df_precision <-  rbind(df_precision, calc_mean(df_precision))
  df_binaryAccuracy <-  rbind(df_binaryAccuracy, calc_mean(df_binaryAccuracy))
  
  df <- rbind(
    df_loss,
    df_auc,
    df_precision,
    df_binaryAccuracy
  )
  
  df %>% kbl(booktabs = T, format = "latex")  %>%
    kable_styling(latex_options = c("striped", "HOLD_position, scale_down")) %>%
    pack_rows("Binary Crossentropy", 1, 6) %>%
    pack_rows("AUC", 7, 12) %>%
    pack_rows("Precision", 13, 18) %>%
    pack_rows("Binary Accuracy", 19, 24)
}
############


## printing function for continuous forecast
create_evaluation_print_close <- function(stock, delay_n)
{
 
  path_mae <- paste("test_metrics/", stock,
                    "_metrics/MeanAbsoluteError_data_close_",
                    delay_n, sep = "")
  path_mape <- paste("test_metrics/", stock,
                     "_metrics/MeanAbsolutePercentageError_data_close_",
                     delay_n, sep = "")
  path_mse <- paste("test_metrics/", stock, "_metrics/mse_data_close_",
                    delay_n, sep = "")
  path_msle <- paste("test_metrics/", stock,
                     "_metrics/MeanSquaredLogarithmicError_data_close_",
                     delay_n, sep = "")
  
  df_mae <- readRDS(file = path_mae) %>% 
    data.frame() 
  df_mse <- readRDS(file = path_mse) %>%
    data.frame() 
  df_mape <- readRDS(file = path_mape) %>%
    data.frame() 
  df_msle <- readRDS(file = path_msle) %>%
    data.frame() 
  
  
  calc_mean <- function(X){
    X[,1:6] %>% apply(2,mean) %>% t() %>% data.frame()
    }
  
  
  df_mse <-  rbind(df_mse, calc_mean(df_mse))
  df_mae <-  rbind(df_mae, calc_mean(df_mae))
  df_mape <-  rbind(df_mape, calc_mean(df_mape))
  df_msle <-  rbind(df_msle, calc_mean(df_msle))
  
  df <- rbind(
    df_mse,
    df_mae,
    df_mape,
    df_msle
  )
  
  df %>% kbl(booktabs = T, format = "latex")  %>%
    kable_styling(latex_options = c("striped", "HOLD_position, scale_down")) %>%
    pack_rows("MSE", 1, 6) %>%
    pack_rows("MAE", 7, 12) %>%
    pack_rows("MAPE", 13, 18) %>%
    pack_rows("MSLE", 19, 24)

}
###########

create_evaluation_print_binary("google", "step_1")
create_evaluation_print_binary("google", "step_5")
create_evaluation_print_binary("sp", "step_1")
create_evaluation_print_binary("sp", "step_5")

create_evaluation_print_close("google", NULL)
create_evaluation_print_close("google", 5)
create_evaluation_print_close("sp", NULL)
create_evaluation_print_close("sp", 5)