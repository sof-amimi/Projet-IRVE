# Auteur : Sofiane Amimi

# =============================================================================
# MODÈLES PRÉDICTIFS — BASE IRVE
# 1. Régression logistique multinomiale : prédire categorie_tarif
# 2. Régression linéaire               : prédire puissance_nominale
# =============================================================================

library(tidyverse)
library(nnet)        # régression logistique multinomiale
library(caret)       # train/test split + métriques
library(ggplot2)
library(corrplot)
library(broom)       # tidy() sur les modèles
library(yardstick)   # métriques classification
library(scales)

# =============================================================================
# 0. PRÉPARATION COMMUNE
# =============================================================================

set.seed(42)

# Extraire année de mise en service (plus utile qu'une date brute)
data <- data %>%
  mutate(
    annee_service = as.numeric(format(date_mise_en_service, "%Y")),
    # Garder seulement les années plausibles
    annee_service = ifelse(annee_service >= 2010 & annee_service <= 2025,
                           annee_service, NA)
  )

# Variables communes aux deux modèles
vars_communes <- c(
  "puissance_nominale",
  "nbre_pdc",
  "prise_type_2", "prise_type_combo_ccs", "prise_type_chademo",
  "prise_type_ef", "prise_type_autre",
  "paiement_cb", "paiement_acte", "paiement_autre",
  "gratuit", "reservation",
  "accessibilite_pmr",
  "implantation_station",
  "condition_acces",
  "annee_service",
  "tarification",
  "categorie_tarif"
)

# Sous-ensemble propre (sans NA sur les variables clés)
df_clean <- data %>%
  select(all_of(vars_communes)) %>%
  mutate(
    # Convertir logiques en 0/1 pour les modèles
    across(where(is.logical), as.integer),
    # Factoriser les catégorielles
    implantation_station = as.factor(implantation_station),
    condition_acces      = as.factor(condition_acces),
    accessibilite_pmr    = as.factor(accessibilite_pmr),
    # categorie_tarif : variable cible logistique
    categorie_tarif = factor(categorie_tarif,
                             levels = c("Bas", "Modéré", "Élevé"))
  ) %>%
  drop_na(categorie_tarif, puissance_nominale)


# =============================================================================
# 1. RÉGRESSION LOGISTIQUE MULTINOMIALE — prédire categorie_tarif
# =============================================================================
# Variable cible  : categorie_tarif (Bas / Modéré / Élevé)
# Variables expl. : puissance_nominale, types de prise, paiement,
#                   implantation, condition_acces, annee_service, nbre_pdc

cat("\n===== RÉGRESSION LOGISTIQUE MULTINOMIALE =====\n")

# ── 1.1 Jeu de données spécifique (on retire tarification pour éviter la fuite)
df_logit <- df_clean %>%
  select(-tarification) %>%
  drop_na()

# ── 1.2 Split train / test (80 / 20)
idx_train <- createDataPartition(df_logit$categorie_tarif, p = 0.8, list = FALSE)
train_log <- df_logit[ idx_train, ]
test_log  <- df_logit[-idx_train, ]

cat("Train :", nrow(train_log), "lignes | Test :", nrow(test_log), "lignes\n")

# ── 1.3 Ajustement du modèle
modele_logit <- multinom(
  categorie_tarif ~ puissance_nominale + nbre_pdc +
    prise_type_2 + prise_type_combo_ccs + prise_type_chademo +
    prise_type_ef + prise_type_autre +
    paiement_cb + paiement_acte + paiement_autre +
    gratuit + reservation +
    accessibilite_pmr + implantation_station +
    condition_acces + annee_service,
  data  = train_log,
  maxit = 300,
  trace = FALSE
)

summary(modele_logit)

# ── 1.4 Prédictions & matrice de confusion
pred_log <- predict(modele_logit, newdata = test_log)

cat("\n--- Matrice de confusion ---\n")
conf_mat <- confusionMatrix(pred_log, test_log$categorie_tarif)
print(conf_mat)

# ── 1.5 Importance des variables (odds ratios)
coef_log <- tidy(modele_logit) %>%
  filter(term != "(Intercept)") %>%
  mutate(odds_ratio = exp(estimate))

# ── 1.6 Visualisation — coefficients (log-odds) par classe
ggplot(coef_log, aes(x = reorder(term, estimate), y = estimate, fill = y.level)) +
  geom_col(position = "dodge", show.legend = TRUE) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey40") +
  coord_flip() +
  scale_fill_manual(values = c("Modéré" = "#F4A261", "Élevé" = "#E76F51")) +
  labs(
    title    = "Coefficients (log-odds) de la régression logistique",
    subtitle = "Classe de référence : Bas",
    x = NULL, y = "Log-odds", fill = "Classe prédite"
  ) +
  theme_minimal(base_size = 12)

# ── 1.7 Visualisation — matrice de confusion
conf_df <- as.data.frame(conf_mat$table)
ggplot(conf_df, aes(x = Reference, y = Prediction, fill = Freq)) +
  geom_tile(color = "white") +
  geom_text(aes(label = Freq), size = 5, fontface = "bold") +
  scale_fill_gradient(low = "#EDF6FF", high = "#1D6FA4") +
  labs(
    title = "Matrice de confusion — Régression logistique",
    x = "Valeur réelle", y = "Valeur prédite"
  ) +
  theme_minimal(base_size = 12)

# ── 1.8 Distribution des probabilités prédites
prob_log <- predict(modele_logit, newdata = test_log, type = "probs") %>%
  as.data.frame() %>%
  mutate(Vraie_classe = test_log$categorie_tarif)

prob_log %>%
  pivot_longer(cols = c("Bas", "Modéré", "Élevé"),
               names_to = "classe", values_to = "probabilite") %>%
  ggplot(aes(x = probabilite, fill = classe)) +
  geom_histogram(bins = 40, alpha = 0.7, position = "identity") +
  facet_wrap(~ Vraie_classe, labeller = label_both) +
  scale_fill_manual(values = c("Bas" = "#2A9D8F", "Modéré" = "#F4A261", "Élevé" = "#E76F51")) +
  labs(
    title = "Distribution des probabilités prédites par vraie classe",
    x = "Probabilité prédite", y = "Nombre d'observations", fill = "Classe"
  ) +
  theme_minimal(base_size = 12)


# =============================================================================
# 2. RÉGRESSION LINÉAIRE — prédire puissance_nominale
# =============================================================================
# Variable cible  : puissance_nominale (kW)
# Variables expl. : types de prise, tarification, categorie_tarif,
#                   implantation, condition_acces, nbre_pdc, annee_service,
#                   paiement, accessibilite_pmr

cat("\n===== RÉGRESSION LINÉAIRE =====\n")

# ── 2.1 Jeu de données spécifique
df_reg <- df_clean %>%
  drop_na(puissance_nominale, tarification) %>%
  # Retirer valeurs aberrantes extrêmes (déjà filtré à 350 mais double sécurité)
  filter(puissance_nominale > 0)

# ── 2.2 Split train / test (80 / 20)
idx_train2 <- createDataPartition(df_reg$puissance_nominale, p = 0.8, list = FALSE)
train_reg <- df_reg[ idx_train2, ]
test_reg  <- df_reg[-idx_train2, ]

cat("Train :", nrow(train_reg), "lignes | Test :", nrow(test_reg), "lignes\n")

# ── 2.3 Ajustement du modèle
modele_reg <- lm(
  puissance_nominale ~ tarification +
    nbre_pdc +
    prise_type_2 + prise_type_combo_ccs + prise_type_chademo +
    prise_type_ef + prise_type_autre +
    paiement_cb + paiement_acte + paiement_autre +
    gratuit + reservation +
    accessibilite_pmr + implantation_station +
    condition_acces + annee_service,
  data = train_reg
)

cat("\n--- Résumé du modèle ---\n")
print(summary(modele_reg))

# ── 2.4 Performances sur le test
pred_reg   <- predict(modele_reg, newdata = test_reg)
rmse_val   <- sqrt(mean((test_reg$puissance_nominale - pred_reg)^2, na.rm = TRUE))
mae_val    <- mean(abs(test_reg$puissance_nominale - pred_reg), na.rm = TRUE)
r2_val     <- cor(test_reg$puissance_nominale, pred_reg, use = "complete.obs")^2

cat("\n--- Métriques sur le jeu de test ---\n")
cat(sprintf("RMSE : %.2f kW\nMAE  : %.2f kW\nR²   : %.4f\n",
            rmse_val, mae_val, r2_val))

# ── 2.5 Visualisation — Valeurs réelles vs prédites
resultats_reg <- tibble(
  reel   = test_reg$puissance_nominale,
  predit = pred_reg
) %>% drop_na()

ggplot(resultats_reg, aes(x = reel, y = predit)) +
  geom_point(alpha = 0.2, color = "#1D6FA4", size = 1.5) +
  geom_abline(slope = 1, intercept = 0, color = "#E76F51",
              linewidth = 1, linetype = "dashed") +
  labs(
    title    = "Valeurs réelles vs prédites — Puissance nominale",
    subtitle = sprintf("R² = %.3f | RMSE = %.1f kW | MAE = %.1f kW",
                       r2_val, rmse_val, mae_val),
    x = "Puissance réelle (kW)", y = "Puissance prédite (kW)"
  ) +
  theme_minimal(base_size = 12)

# ── 2.6 Visualisation — Résidus
resultats_reg <- resultats_reg %>%
  mutate(residu = reel - predit)

ggplot(resultats_reg, aes(x = predit, y = residu)) +
  geom_point(alpha = 0.2, color = "#2A9D8F", size = 1.5) +
  geom_hline(yintercept = 0, color = "#E76F51", linewidth = 1, linetype = "dashed") +
  geom_smooth(method = "loess", se = FALSE, color = "grey30", linewidth = 0.8) +
  labs(
    title = "Graphique des résidus",
    subtitle = "Un bon modèle : résidus centrés sur 0, sans structure",
    x = "Valeur prédite (kW)", y = "Résidu (réel - prédit)"
  ) +
  theme_minimal(base_size = 12)

# ── 2.7 Importance des variables (coefficients standardisés)
coef_reg <- tidy(modele_reg) %>%
  filter(term != "(Intercept)", p.value < 0.05) %>%
  arrange(desc(abs(estimate)))

ggplot(coef_reg, aes(x = reorder(term, estimate), y = estimate,
                     fill = estimate > 0)) +
  geom_col(show.legend = FALSE) +
  coord_flip() +
  scale_fill_manual(values = c("TRUE" = "#2A9D8F", "FALSE" = "#E76F51")) +
  labs(
    title    = "Coefficients significatifs (p < 0.05) — Régression linéaire",
    subtitle = "Vert : effet positif sur la puissance | Rouge : effet négatif",
    x = NULL, y = "Coefficient (kW)"
  ) +
  theme_minimal(base_size = 12)

# ── 2.8 Distribution des résidus (test normalité)
ggplot(resultats_reg, aes(x = residu)) +
  geom_histogram(aes(y = after_stat(density)), bins = 60,
                 fill = "#1D6FA4", alpha = 0.7) +
  stat_function(fun = dnorm,
                args = list(mean = mean(resultats_reg$residu),
                            sd   = sd(resultats_reg$residu)),
                color = "#E76F51", linewidth = 1) +
  labs(
    title = "Distribution des résidus",
    subtitle = "Courbe rouge = distribution normale théorique",
    x = "Résidu (kW)", y = "Densité"
  ) +
  theme_minimal(base_size = 12)