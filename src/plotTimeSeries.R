library(ggplot2)
library(tidyverse)
library(latex2exp)
library(hrbrthemes)
source("src/load_data.R")


# set overall theme and create ggplot base plot 
theme_set(theme_ipsum())
# colorblind friendly palette with black:
cbbPalette <- c("#E69F00", "#56B4E9", "#009E73", "#F0E442", "#0072B2", "#D55E00", "#CC79A7", "#000000")
# colorblind friendly palette with grey:
cbPalette <- c("#E69F00", "#56B4E9", "#009E73", "#F0E442", "#0072B2", "#D55E00", "#CC79A7", "#999999")

create_stock_plot <- function(df, title)
{
  
  ## find dates which separate test, val, and training data 
  n <- nrow(df)
  n_train <- round(n * 0.65)
  n_val <- round(n * 0.1)
  n_test <- n - n_train - n_val 
  
  startDate_train <- df$timestamp %>% first()
  endDate_train <- df$timestamp[n_train]
  
  startDate_val <- df$timestamp[n_train+1]
  endDate_val <- df$timestamp[n_train+1+n_val]
  
  startDate_test <- df$timestamp[2+n_train+n_val]
  endDate_test <- df$timestamp %>% last()
  
  
  df %>% ggplot() +
    geom_rect(data = data.frame(xmin = startDate_train,
                                xmax = endDate_train,
                                ymin = -Inf,
                                ymax = Inf),
              aes(xmin = xmin, xmax = xmax, 
                  ymin = ymin, ymax = ymax,
                  fill = "Trainingsdaten"),
              alpha = 0.5) +
    geom_rect(data = data.frame(xmin = startDate_val,
                                xmax = endDate_val,
                                ymin = -Inf,
                                ymax = Inf),
              aes(xmin = xmin, xmax = xmax,
                  ymin = ymin, ymax = ymax,
                  fill = "Validationsdaten"),
              alpha = 0.5) +
    geom_rect(data = data.frame(xmin = startDate_test,
                                xmax = endDate_test,
                                ymin = -Inf,
                                ymax = Inf),
              aes(xmin = xmin, xmax = xmax,
                  ymin = ymin, ymax = ymax,
                  fill = "Testdaten"),
              alpha = 0.5) +
    geom_smooth(mapping = aes(x=timestamp, y=close),
                linewidth = 0.5, color = "red") +
    geom_line(mapping = aes(x=timestamp, y=close)) +
    scale_x_date(date_labels = "%Y", date_breaks = "1 year") +
    ylab("Schlusskurs") +
    xlab("Zeitpunkt") +
    scale_fill_manual("Einsatz der Daten",
                      values = c("Trainingsdaten" = "#E69F00",
                                 "Validationsdaten" = "#56B4E9",
                                 "Testdaten" ="#009E73")) +
    theme(axis.text.x=element_text(angle=60, hjust=1)) +
    ggtitle(title)
  
}

gg_data %>% create_stock_plot("Kursentwicklung Alphabet Inc.")
sp_data %>% create_stock_plot("Kursentwicklung S&P 500 Index")
