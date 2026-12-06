# Auteur : Sofiane Amimi

library(leaflet)
library(leaflet.extras) # Indispensable pour la fonctionnalité Heatmap

pn = IRVE$puissance_nominale

pn <- pn[pn > 0 & pn <= 350]

# 1. TÂCHE BONUS : Palette de couleurs pour la puissance nominale
# On crée des paliers de puissance représentatifs du marché français
palette_puissance <- colorBin(
  palette = "YlOrRd", # Dégradé de couleurs du Jaune (lent) au Rouge (ultra-rapide)
  domain = pn,
  bins = c(0, 7.4, 22, 50, 150, 350) # Seuils standards en kW
)

# 2. Construction de la carte maîtresse
carte_irve <- leaflet(IRVE) %>%
  addTiles() %>% # Ajoute le fond de carte OpenStreetMap standard
  
  # CARTE DE CHALEUR (HEATMAP) : Densité pure des points
  addHeatmap(
    lng = ~consolidated_longitude, 
    lat = ~consolidated_latitude,
    blur = 15, 
    max = 0.05, 
    radius = 15,
    group = "Carte de chaleur (Densité)"
  ) %>%
  
  # REGROUPEMENT DYNAMIQUE (CLUSTERS) + COULEURS PAR PUISSANCE (BONUS)
    addCircleMarkers(
    lng = ~consolidated_longitude, 
    lat = ~consolidated_latitude,
    radius = 6,
    color = ~palette_puissance(puissance_nominale),
    stroke = FALSE, 
    fillOpacity = 0.8,
    popup = ~paste0("<b>Opérateur :</b> ", nom_operateur, "<br>",
                    "<b>Puissance :</b> ", puissance_nominale, " kW<br>",
                    "<b>Tarif :</b> ", tarification, " €/kWh"),
    group = "Points de charge (Clusters)",
    
    # --- LA MAGIE EST ICI ---
    clusterOptions = markerClusterOptions(
      iconCreateFunction = JS("function(cluster) {
        var count = cluster.getChildCount();
        var couleur;
        
        // Tes seuils personnalisés
        if (count < 50) { 
          couleur = '#2ecc71'; // Vert
        } else if (count < 500) { 
          couleur = '#f1c40f'; // Jaune
        } else if (count < 5000) { 
          couleur = '#e67e22'; // Orange
        } else { 
          couleur = '#e74c3c'; // Rouge
        }

        // Création de l'icône visuelle avec la couleur choisie
        var html = '<div style=\"background-color: ' + couleur + '; width: 40px; height: 40px; border-radius: 50%; color: white; display: flex; align-items: center; justify-content: center; font-weight: bold; border: 2px solid white; box-shadow: 0 0 4px rgba(0,0,0,0.5);\">' + count + '</div>';

        return new L.DivIcon({
          html: html,
          className: 'custom-cluster', // Désactive l'affichage par défaut de Leaflet
          iconSize: L.point(40, 40)
        });
      }")
    )
  ) %>%
  
  # Ajout de la légende interactive pour les puissances
  addLegend(
    pal = palette_puissance, 
    values = ~puissance_nominale, 
    title = "Puissance Nominale (kW)",
    position = "bottomright"
  ) %>%
  
  # INTERACTIVITÉ : Menu permettant de cocher/décocher les couches
  addLayersControl(
    overlayGroups = c("Carte de chaleur (Densité)", "Points de charge (Clusters)"),
    options = layersControlOptions(collapsed = FALSE)
  )

# Affichage de la carte dans l'onglet Viewer de RStudio
carte_irve