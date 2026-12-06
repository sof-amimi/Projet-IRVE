library(ggplot2)
library(dplyr)
library(tidyverse)
library(stringr)

# Coefficients de corrélation
r_pearson  <- cor(data$puissance_nominale, data$tarification, method = "pearson",  use = "complete.obs")
r_spearman <- cor(data$puissance_nominale, data$tarification, method = "spearman", use = "complete.obs")

# Affichage des résultats
cat("Coefficient de Pearson :", round(r_pearson, 3), "\n",
    "Coefficient de Spearman :", round(r_spearman, 3), "\n")

# Graphique nuage de points 
ggplot(data, aes(x = puissance_nominale, y = tarification)) +
  geom_point(alpha = 0.2, color = "#1D3557") + 
  labs(
    title = "Corrélation entre Puissance et Tarification",
    x = "Puissance nominale (kW)",
    y = "Tarification (€/kWh)"
  ) +
  theme_minimal()

# Matrice de corrélation
data_num <- data %>%
  select(puissance_nominale, tarification, nbre_pdc)

matrice_corr <- cor(data_num, use = "complete.obs", method = "pearson")
print(round(matrice_corr, 2))

# ANOVA
anova_pdc <- aov(nbre_pdc ~ implantation_station, data = data)
summary(anova_pdc)

# Boxplot
ggplot(data, aes(x = implantation_station, y = nbre_pdc, fill = implantation_station)) +
  geom_boxplot(alpha = 0.7, outlier.alpha = 0.1) +
  labs(title = "Nombre de points de charge par type d'implantation",
       x = "Type d'implantation", y = "Nombre de PDC") +
  theme_minimal() + theme(axis.text.x = element_text(angle = 45, hjust = 1), legend.position = "none")

# Nettoyage pour le Chi-Deux
data_qualitatives <- data %>%
  filter(!is.na(implantation_station) & !is.na(categorie_tarif))

# Tableau croisé
table_croisee <- table(data_qualitatives$implantation_station, data_qualitatives$categorie_tarif)

# Test du Chi-Deux
test_chi2 <- chisq.test(table_croisee)
print(test_chi2)

# Mosaicplot
mosaicplot(table_croisee, 
           main = "Lien entre Implantation et Catégorie de Tarif",
           color = TRUE, 
           shade = TRUE,
           las = 2,
           cex.axis = 0.8)