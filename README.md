# Script bash de Création et Gestion des Comptes Utilisateurs Linux

Ce projet contient un script Bash permettant de **créer et gérer des comptes utilisateurs** pour des élèves ou utilisateurs sur un système Linux.  
Il inclut la création sécurisée de mots de passe, la gestion des dossiers personnels, et la vérification des comptes existants.

---

## 📂 Contenu du projet

- `create_users.sh` : script principal pour créer et gérer les comptes
- `liste_eleves.txt` : fichier contenant les utilisateurs à créer (`prenom nom` par ligne)
- `passwords-YYYY-MM-DD.txt` : fichier généré contenant les mots de passe (protégé)
- `actions-YYYY-MM-DD.log` : log horodaté de toutes les actions effectuées
- `erreurs-YYYY-MM-DD.log` : log horodaté des erreurs éventuelles

---

## 🖥️ Pré-requis

- Système Linux avec Bash
- **Droits root** ou utilisation de `sudo`
- `openssl` installé pour générer les mots de passe aléatoires

---

## 📄 Format du fichier `liste_eleves.txt`

Chaque ligne contient **le prénom et le nom** de l’utilisateur séparés par un espace :


#### Lancer le script avec le fichier des utilisateurs :


```bash
sudo ./create_users.sh liste_eleves.txt
```



Les mots de passe sont **générés aléatoirement** avec `openssl rand -base64 12`.
Le fichier des mots de passe est protégé avec :

```bash
chmod 600 passwords-YYYY-MM-DD.txt
```



Chaque dossier personnel est **propriétaire de l’utilisateur** avec des permissions `700` :

```bash
drwx------ 2 utilisateur utilisateur /home/etud/utilisateur
```



Tous les utilisateurs sont **forcés à changer leur mot de passe au premier login** pour sécuriser les comptes.

```bash
user1@user1-Vuln:~/Documents$ su b.bash
Mot de passe :
Vous devez changer votre mot de passe immédiatement (imposé par l'administrateur).
Changement du mot de passe pour b.bash.
Mot de passe actuel :
Nouveau mot de passe :
```


Entrez un mot de passe qui est en accord avec la politique de mot de passe de l'entreprise


```bash
Mot de passe actuel :
Nouveau mot de passe :
MOT DE PASSE INCORRECT : Le mot de passe comporte moins de 8 caractères
Nouveau mot de passe :
MOT DE PASSE INCORRECT : Le mot de passe est un palindrome
Nouveau mot de passe :
MOT DE PASSE INCORRECT : Le mot de passe ne passe pas la vérification dans le dictionnaire - ne contient pas suffisamment de caractères DIFFÉRENTS
```

## ✅ Terminé
- [x] Création des dossiers personnel d'utilisateurs
- [x] Création d'utilisateurs et password
- [x] Changement de mot de passe à la première connection de l'utilisateur
- [x] logs 