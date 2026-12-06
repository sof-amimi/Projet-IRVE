# Auteur : Sofiane Amimi

library(tidyverse)
library(stringr)

data = IRVE

colonnes_logiques <- c("gratuit", "prise_type_2", "prise_type_combo_ccs", 
                       "prise_type_chademo", "prise_type_autre","paiement_acte", "paiement_cb",
                       "paiement_autre","reservation")

data <- data %>%
  mutate(
    across(
      all_of(colonnes_logiques), ~ case_when(
        . %in% c("true", "True", "TRUE", "1") ~ TRUE,
        . %in% c("false", "False", "FALSE", "0", "") ~ FALSE,
        TRUE ~ NA
      )))

data <- data %>%
  mutate(
    texte_tarif = tolower(as.character(tarification)),
    texte_tarif = str_replace_all(texte_tarif, "â\u0082¬|â‚¬|�", "€"),
    texte_tarif = str_replace_all(texte_tarif, ",", "."),
    texte_tarif = str_replace_all(texte_tarif, "\\s+", ""),
    
    clean_obs = tolower(as.character(observations)),
    clean_obs = str_replace_all(clean_obs, "â\u0082¬|â‚¬|�", "€"),
    clean_obs = str_replace_all(clean_obs, ",", "."),
    clean_obs = str_replace_all(clean_obs, "\\s+", ""),
    
    prix_tarif = case_when(
      gratuit == TRUE ~ "0",
      
      str_detect(texte_tarif, "gratuit|false|nonconcerné") ~ "0",
      
      str_detect(texte_tarif, "[0-9]+(\\.[0-9]+)?(€|€ttc|e|)(/|par)kwh") ~ str_extract(texte_tarif, "[0-9]+(\\.[0-9]+)?(?=(€|€ttc|e|)(/|par)kwh)"),
      
      str_detect(texte_tarif, "^[0-9]+(\\.[0-9]+)?(€|€ttc|e|)?$") ~ str_extract(texte_tarif, "[0-9]+(\\.[0-9]+)?"),
      
      TRUE ~ NA_character_
    ),
    
    prix_obs = case_when(
      gratuit == TRUE ~ "0",
      str_detect(clean_obs, "gratuit|false|nonconcerné") ~ "0",
      TRUE ~ str_extract(clean_obs, "[0-9]+(\\.[0-9]+)?(?=(€|€ttc|e|)(/|par)kwh)")
    ),
    
    prix_tarif = as.numeric(prix_tarif),
    prix_obs = as.numeric(prix_obs),
    
    tarification = case_when(
      !is.na(prix_tarif) ~ prix_tarif,
      !is.na(prix_obs) ~ prix_obs,
      TRUE ~ NA_real_
    ),
    
    tarification = case_when(
      round(tarification, 2) != tarification ~ round(tarification * 1.2, 2),
      TRUE ~ tarification
    ),
    
    texte_tarif = NULL, clean_obs = NULL, prix_tarif = NULL, prix_obs = NULL
  )

data <- data %>%
  filter(
    tarification <= 1.2
  )

data <- data %>%
  filter(!is.na(tarification))

seuil = quantile(data$tarification, probs = c(0,1/3,2/3,1))
#seuil = c(-0.01, 0.35, 0.55, Inf)

data <- data %>%
  mutate(
    categorie_tarif = cut(
      tarification,
      breaks = seuil,
      labels = c("Bas", "Modéré", "Élevé"),
      right = FALSE
    )
  )

data <- data %>%
  distinct(id_pdc_itinerance, .keep_all = TRUE)

data <- subset(data, puissance_nominale > 0 & puissance_nominale <= 350)

paliers_standards <- c(3.7, 7.4, 11, 22, 43, 50, 100, 120, 150, 200, 250, 300, 350)

data <- data %>%
  mutate(
    # Pour chaque valeur, on cherche le palier dont la différence absolue est la plus petite
    puissance_nominale = sapply(puissance_nominale, function(x) {
      paliers_standards[which.min(abs(paliers_standards - x))]
    })
  )

data <- data %>% 
  mutate(date_mise_en_service = as.Date(date_mise_en_service))

nrow(IRVE) - nrow(data)

write_csv(data, file = "export_IA.csv")
