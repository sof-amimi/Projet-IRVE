#Auteur : Jean Jallet

library(ggplot2)
library(lubridate)
library(tidyverse)
library(dplyr)

clean_IRVE = data
  
clean_IRVE <- subset(clean_IRVE, puissance_nominale > 0 & puissance_nominale <= 350)
clean_IRVE <- subset(clean_IRVE, nbre_pdc > 0 & nbre_pdc <= 100)

clean_IRVE <- clean_IRVE %>%
  mutate(
    annee_service = as.numeric(format(date_mise_en_service, "%Y"))
  )

clean_IRVE <- clean_IRVE %>%
  filter(
    annee_service >= 2010
  )

#graphique 1 PUi_nom
ggplot(clean_IRVE,
       aes(x = puissance_nominale)) +
  geom_histogram(bins = 30,
                 fill="steelblue",
                 color="black") +
  labs(
    title = "Répartition des puissances nominales",
    x = "Puissance (kW)",
    y = "Nombre de stations"
  ) + 
  theme_minimal()

#graph 2 Top 10 opérateur
top_operateur <- clean_IRVE %>% 
  count(nom_operateur, sort=TRUE) %>%
  slice_head(n = 10)

ggplot(top_operateur, aes(x = reorder(nom_operateur, n),
                          y = n)) +
  geom_col(fill="darkgreen") +
  coord_flip() +
  labs(
    title = "Top 10 des opérateurs",
    x = "opérateur",
    y = "Nombre de stations"
  ) +
  theme_minimal()


#graph 3 Nombre de stations par année
stations_annee <- clean_IRVE %>%
  mutate(annee = year(date_mise_en_service)) %>%
  count(annee)

ggplot(stations_annee,
       aes(x = annee,
           y = n)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    title = "Evolution du nombre de stations mise en service",
    x = "Année",
    y = "Nombre de stations") +
  theme_minimal()

#graph 4 types d'implantation
implantations <- clean_IRVE %>%
  count(implantation_station, sort=TRUE)

ggplot(implantations,
       aes(x = reorder(implantation_station, n),
           y = n)) +
  geom_col(fill="orange") +
  coord_flip() +
  labs(
    title = "Nombre de types d'implantations",
    x = "Nombre d'implantations",
    y = "Type d'implantation"
  )
  theme_minimal()

#graph 5 Nombre de points de charge
ggplot(clean_IRVE,
       aes(x = nbre_pdc)) +
  geom_histogram(fill="purple",
                 color="black",
                 bins = 20) +
  theme_minimal()

#graph 6 Type de prise
types_prises <- data.frame(
  prise = c("EF", "type 2", "Combo CCs", "CHAdemo"),
  nombre = c(
    sum(clean_IRVE$prise_type_ef == TRUE, na.rm = TRUE),
    sum(clean_IRVE$prise_type_2 == TRUE, na.rm = TRUE),
    sum(clean_IRVE$prise_type_combo_ccs == TRUE, na.rm = TRUE),
    sum(clean_IRVE$prise_type_chademo == TRUE, na.rm = TRUE)
  )
)

ggplot(types_prises,
       aes(x = reorder(prise, nombre),
           y = nombre)) +
  geom_col(fill="pink") +
  coord_flip() +
  labs(
    title = "Répartition des types de prises",
    x = "Type de prise",
    y = "Nombre de stations"
  ) +
  theme_minimal()

#graph 7 répartition des puissances par opérateur
top10 <- clean_IRVE %>%
  count(nom_operateur, sort=TRUE) %>%
  slice_head(n = 10)

donnees_boxplot <- clean_IRVE %>%
  filter(nom_operateur %in% top10$nom_operateur)

ggplot(donnees_boxplot,
       aes(x = nom_operateur,
           y = puissance_nominale)) +
  geom_boxplot() +
  coord_flip() +
  theme_minimal()

