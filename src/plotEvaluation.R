library(ggplot2)
library(tidyverse)
library(latex2exp)
library(zeallot)
library(magrittr)
library(hrbrthemes)

# set overall theme and create ggplot base plot 
theme_set(theme_ipsum(
  base_family = "serif",
  plot_title_family = "Arial Narrow",
  axis_text_size = 12
))
# colorblind friendly palette with black:
cbbPalette <- c("#E69F00", "#56B4E9", "#009E73", "#F0E442",
                "#0072B2", "#D55E00", "#CC79A7", "#000000")
# colorblind friendly palette with grey:
cbPalette <- c("#E69F00", "#56B4E9", "#009E73", "#F0E442",
               "#0072B2", "#D55E00", "#CC79A7", "#999999")




## plotting function for binary forecast
create_evaluation_plot_binary <- function(stock, stock_name,
                                          step_n, limits = c(0,1),
                                          seq_breaks = seq(0,1,1/20),
                                          seq_minor_breaks = seq(0,1,1/100))
{
  
  subtitle <- paste("Evaluation der Modelle zur Vorhersage der binären ",
                    "Variable ''$",step_n,"$''", sep = "") %>%
    TeX()
  
  caption = paste("* Fallstudie ", stock_name)
  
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
    data.frame() %>%
    cbind('Metric Type' = rep("AUC", 5))
  df_loss <- readRDS(file = path_binaryCrossentropy) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("Binary Crossentropy",5))
  df_binaryAccuracy <- readRDS(file = path_acc) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("Binary Accuracy", 5))
  df_precision <- readRDS(file = path_prec) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("Precision", 5))
  
  
  calc_mean <- function(X, metricType){
    X[,1:6] %>% apply(2,mean) %>% t() %>% data.frame() %>%
      cbind("Metric Type" = metricType)
  }
  
  df_means <- rbind(calc_mean(df_loss, "Binary Crossentropy"),
                    calc_mean(df_auc, "AUC"),
                    calc_mean(df_precision, "Precision"),
                    calc_mean(df_binaryAccuracy, "Accuracy")
                    
  )
  
  
  df_long <- df_means %>% pivot_longer(cols = where(is.numeric),
                                       names_to = "RNN Type",
                                       values_to = "Werte")
  
  df_means$`Metric Type` %<>% as.factor()
  df_long$`RNN Type` %<>% as.factor()
  
  ## AUC ##
  
  plot1 <- df_long %>% filter(`Metric Type` == "AUC") %>%
    ggplot(aes(x = reorder(`RNN Type`, `Werte`), y = `Werte`,
               fill = `RNN Type`, colour = `RNN Type`)) +
    geom_bar(stat = "identity", position = "dodge", alpha = 0.5) +
    xlab("RNN Type") + 
    scale_y_continuous(name = "Mittelwert über 5  Versuchsdurchgänge",
                       breaks = seq_breaks,
                       minor_breaks = seq_minor_breaks,
                       limits = limits) +
    labs(title = "Area Under the Curve (AUC)",
         subtitle = subtitle,
         caption = caption) +
    theme(legend.position = "none") +
    scale_fill_manual(values = cbPalette) +
    scale_colour_manual(values = cbPalette) +
    coord_flip()
  
  ## Precision ##
  
  plot2 <- df_long %>% filter(`Metric Type` == "Precision") %>%
    ggplot(aes(x = reorder(`RNN Type`, `Werte`), y = `Werte`, 
               fill = `RNN Type`, colour = `RNN Type`)) +
    geom_bar(stat = "identity", position = "dodge", alpha = 0.5) +
    xlab("RNN Type") + 
    scale_y_continuous(name = "Mittelwert über 5  Versuchsdurchgänge",
                       breaks = seq_breaks,
                       minor_breaks = seq_minor_breaks,
                       limits = limits) +
    labs(title = "Precision",
         subtitle = subtitle,
         caption = caption) +
    theme(legend.position = "none") +
    scale_fill_manual(values = cbPalette) +
    scale_colour_manual(values = cbPalette) +
    coord_flip()
   
  
  return(list(plot1, plot2))
}
############

## plotting function for continous output
create_evaluation_plot_close <- function(stock, stock_name,
                                         delay_n,
                                         limits = c(0,1),
                                         seq_breaks = seq(0,1,1/20),
                                         seq_minor_breaks = seq(0,1,1/100))
{
  
  subtitle <- 
    paste("Evaluation der Modelle zur Vorhersage der kontinuirlichen Variable",
    " ''close'', wobei der Wert t + ",
          ifelse(is.null(delay_n), "1", delay_n), " prognostiziert wird", 
    sep = "")
  
  caption = paste("* Fallstudie ", stock_name)
  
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
    data.frame() %>%
    cbind('Metric Type' = rep("MAE", 5))
  df_mse <- readRDS(file = path_mse) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("MSE",5))
  df_mape <- readRDS(file = path_mape) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("MAPE", 5))
  df_msle <- readRDS(file = path_msle) %>%
    data.frame() %>%
    cbind('Metric Type' = rep("MSLE", 5))
  
  
  calc_mean <- function(X, metricType){
    X[,1:6] %>% apply(2,mean) %>% t() %>% data.frame() %>%
      cbind("Metric Type" = metricType)
  }
  
  df_means <- rbind(calc_mean(df_mse, "MSE"),
                    calc_mean(df_mae, "MAE"),
                    calc_mean(df_mape, "MAPE"),
                    calc_mean(df_msle, "MSLE")
                    
  )
  
  
  df_long <- df_means %>% pivot_longer(cols = where(is.numeric),
                                       names_to = "RNN Type",
                                       values_to = "Werte")
  
  df_means$`Metric Type` %<>% as.factor()
  df_long$`RNN Type` %<>% as.factor()
  
  ## MAE ##
  
  plot1 <- df_long %>% filter(`Metric Type` == "MAE") %>%
    ggplot(aes(x = reorder(`RNN Type`, `Werte`), y = `Werte`,
               fill = `RNN Type`, colour = `RNN Type`)) +
    geom_bar(stat = "identity", position = "dodge", alpha = 0.5) +
    xlab("RNN Type") + 
    scale_y_continuous(name = "Mittelwert über 5  Versuchsdurchgänge",
                       breaks = seq_breaks,
                       minor_breaks = seq_minor_breaks,
                       limits = limits) +
    labs(title = "Mean Absolute Error (MAE)",
         subtitle = subtitle,
         caption = caption) +
    theme(legend.position = "none") +
    scale_fill_manual(values = cbPalette) +
    scale_colour_manual(values = cbPalette) +
    coord_flip()
  
  ## MAPE ##
  
  plot2 <- df_long %>% filter(`Metric Type` == "MAPE") %>%
    ggplot(aes(x = reorder(`RNN Type`, `Werte`), y = `Werte`, 
               fill = `RNN Type`, colour = `RNN Type`)) +
    geom_bar(stat = "identity", position = "dodge", alpha = 0.5) +
    xlab("RNN Type") + 
    scale_y_continuous(name = "Mittelwert über 5  Versuchsdurchgänge",
                       breaks = seq(0,100, 5),
                       minor_breaks = seq(0,100, 1),
                       limits = c(0,100)) +
    labs(title = "Mean Absolute Percentage Error (MAPE)",
         subtitle = subtitle,
         caption = caption) +
    theme(legend.position = "none") +
    scale_fill_manual(values = cbPalette) +
    scale_colour_manual(values = cbPalette) +
    coord_flip()
  
  return(list(plot1, plot2))
}





## ALPHABET INC ##
# binary Variable
plots <- create_evaluation_plot_binary("google", "Alphabet Inc. Aktie",
                                       "step_1", c(0,0.6),
                                       seq_breaks = seq(0,0.6,1/20),
                                       seq_minor_breaks = seq(0,0.6,1/100))
plot(plots[[1]])
plot(plots[[2]])
plots <- create_evaluation_plot_binary("google", "Alphabet Inc. Aktie",
                                       "step_5")
plot(plots[[1]])
plot(plots[[2]])


# close Variable
plots <- create_evaluation_plot_close("google", "Alphabet Inc. Aktie",
                                       NULL,c(0,2),
                                      seq_breaks = seq(0,2, 2/20),
                                      seq_minor_breaks = seq(0,2,2/200))
plot(plots[[1]])
plot(plots[[2]])
plots <- create_evaluation_plot_close("google", "Alphabet Inc. Aktie",
                                       5, c(0,2),
                                      seq_breaks = seq(0,2, 2/20),
                                      seq_minor_breaks = seq(0,2,2/200))
plot(plots[[1]])
plot(plots[[2]])


## S&P 500 ##
# binary Variable
plots <- create_evaluation_plot_binary("sp","S&P 500 Index", "step_1", c(0,0.6),
                                       seq_breaks = seq(0,0.6,1/20),
                                       seq_minor_breaks = seq(0,0.6,1/100))
plot(plots[[1]])
plot(plots[[2]])
plots <- create_evaluation_plot_binary("sp", "S&P 500 Index", "step_5", c(0,1))
plot(plots[[1]])
plot(plots[[2]])


# close Variable
plots <- create_evaluation_plot_close("sp", "S&P 500 Index",
                                      NULL, c(0,2),
                                      seq_breaks = seq(0,2, 2/20),
                                      seq_minor_breaks = seq(0,2,2/200))
plot(plots[[1]])
plot(plots[[2]])
plots <- create_evaluation_plot_close("sp", "S&P 500 Index",
                                      5, c(0,1.5),
                                      seq_breaks = seq(0,1.5, 1.5/15),
                                      seq_minor_breaks = seq(0,1.5,1.5/150))
plot(plots[[1]])
plot(plots[[2]])

