#!/bin/bash

# 1. Vérification des droits root
if [ "$EUID" -ne 0 ]; then
  echo "Veuillez lancer ce script en tant que root ou avec sudo."
  exit 1
fi

# 2. Vérification de l'argument
if [ $# -ne 1 ]; then
    echo "Usage: $0 <liste_eleves.txt>"
    exit 1
fi

FICHIER_ENTREE=$1
BASE_DIR="/home/etud"
DATE_JOUR=$(date +%Y-%m-%d)

LOG_ACTIONS="actions-$DATE_JOUR.log"
LOG_ERREURS="erreurs-$DATE_JOUR.log"
LOG_MDP="passwords-$DATE_JOUR.txt"

touch "$LOG_ACTIONS" "$LOG_ERREURS" "$LOG_MDP"
chmod 600 "$LOG_MDP"

log_time() {
    date "+%Y-%m-%d %H:%M:%S"
}

echo "$(log_time) Début du script" >> "$LOG_ACTIONS"

while IFS=' ' read -r prenom nom || [ -n "$prenom" ]; do

    [ -z "$prenom" ] && continue

    p_initial=$(echo "${prenom:0:1}" | tr '[:upper:]' '[:lower:]')
    nom_clean=$(echo "$nom" | tr '[:upper:]' '[:lower:]' | tr -d ' ')
    LOGIN="${p_initial}.${nom_clean}"

    CHEMIN_COMPLET="$BASE_DIR/$LOGIN"

    # Création utilisateur si inexistant
    if ! id "$LOGIN" &>/dev/null; then

        useradd -d "$CHEMIN_COMPLET" -M -s /bin/bash "$LOGIN"

        if [ $? -ne 0 ]; then
            echo "$(log_time) Erreur création utilisateur $LOGIN" | tee -a "$LOG_ERREURS"
            continue
        fi

        echo "$(log_time) Utilisateur $LOGIN créé" | tee -a "$LOG_ACTIONS"

        # Génération d'un mot de passe aléatoire
        PASSWORD=$(openssl rand -base64 12)
        echo "$LOGIN:$PASSWORD" | chpasswd
        echo "$(log_time) $LOGIN : $PASSWORD" >> "$LOG_MDP"

    else
        echo "$(log_time) Utilisateur $LOGIN existe déjà" | tee -a "$LOG_ACTIONS"

        # Pour tous les utilisateurs existants, on génère un mot de passe si aucun n'est défini
        STATUS=$(passwd -S "$LOGIN" | awk '{print $2}')
        if [ "$STATUS" = "NP" ]; then
            PASSWORD=$(openssl rand -base64 12)
            echo "$LOGIN:$PASSWORD" | chpasswd
            echo "$(log_time) $LOGIN : $PASSWORD" >> "$LOG_MDP"
            echo "$(log_time) Mot de passe créé pour $LOGIN" | tee -a "$LOG_ACTIONS"
        fi
    fi

    # Forcer le changement du mot de passe à la première connexion pour tous
    chage -d 0 "$LOGIN"
    echo "$(log_time) Mot de passe à changer au premier login pour $LOGIN" | tee -a "$LOG_ACTIONS"

    # Vérification du home directory
    HOME_ACTUEL=$(getent passwd "$LOGIN" | cut -d: -f6)

    if [ "$HOME_ACTUEL" != "$CHEMIN_COMPLET" ]; then
        usermod -d "$CHEMIN_COMPLET" "$LOGIN"
        echo "$(log_time) Home corrigé pour $LOGIN" | tee -a "$LOG_ACTIONS"
    fi

    # Vérification du dossier
    if [ ! -d "$CHEMIN_COMPLET" ]; then
        mkdir -p "$CHEMIN_COMPLET"
        echo "$(log_time) Dossier créé : $CHEMIN_COMPLET" | tee -a "$LOG_ACTIONS"
    fi

    # Correction des droits
    chown -R "$LOGIN:$LOGIN" "$CHEMIN_COMPLET"
    chmod 700 "$CHEMIN_COMPLET"

    echo "$(log_time) Compte $LOGIN vérifié" | tee -a "$LOG_ACTIONS"

done < "$FICHIER_ENTREE"

echo "$(log_time) Fin du script" >> "$LOG_ACTIONS"

echo "Script terminé."
echo "Logs :"
echo "Actions -> $LOG_ACTIONS"
echo "Erreurs -> $LOG_ERREURS"
echo "Passwords -> $LOG_MDP"
