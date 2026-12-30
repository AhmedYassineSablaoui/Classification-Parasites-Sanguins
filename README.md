# Mini-projet MATLAB — Classification d’images de parasites sanguins

Ce dépôt contient le code MATLAB et les données nécessaires pour reproduire les expériences du mini-projet de classification de trois catégories de parasites sanguins : **Babesiosis**, **Plasmodium-gametocyte** et **Trypanosomiasis**.

## 0. Publier les fichiers sur GitHub sans utiliser de commandes Git

Le dépôt peut être alimenté directement depuis le navigateur : aucun terminal ni aucune commande Git n’est nécessaire.

1. Ouvrir la page principale du dépôt : https://github.com/AhmedYassineSablaoui/Classification-Parasites-Sanguins
2. Se connecter au compte GitHub qui a le droit de modifier le dépôt.
3. Cliquer sur **Add file** puis **Upload files**.
4. Faire glisser-déposer les trois fichiers dans la zone d’envoi :
   - `livrable2Finale_portable.m` ;
   - `Projet_Parasites_Code_Pret_GitHub.zip` ;
   - `README.md` (ce guide ; le fichier doit être nommé exactement `README.md` pour s’afficher automatiquement sur la page d’accueil du dépôt).
5. Attendre la fin du téléversement, saisir un message tel que `Ajout du code MATLAB, du dataset et du guide`, puis cliquer sur **Commit changes**.

GitHub enregistre alors les fichiers dans le dépôt. Pour les prochaines mises à jour, répéter **Add file > Upload files** et remplacer/ajouter les fichiers concernés depuis le navigateur.

**Attention à la taille de l’archive ZIP :** GitHub applique une limite aux fichiers envoyés via l’interface web. Si le téléversement du ZIP est refusé à cause de sa taille, ne pas essayer de l’ajouter en plusieurs morceaux sans modifier le code. Héberger plutôt l’archive complète sur OneDrive (ou un espace institutionnel), créer un lien de téléchargement accessible à l’enseignante, puis ajouter ce lien dans ce README à la place de l’archive GitHub.

## 1. Fichiers à récupérer

Dans la page principale du dépôt GitHub, télécharger les trois éléments suivants :

1. **`livrable2Finale_portable.m`** — script MATLAB principal du Livrable 2 ;
2. **`Projet_Parasites_Code_Pret_GitHub.zip`** — archive contenant les deux dossiers de données ;
3. **`README.md`** — le présent guide d’installation et d’exécution (nom reconnu automatiquement par GitHub).

> Le lien à utiliser est la page principale du dépôt :  
> https://github.com/AhmedYassineSablaoui/Classification-Parasites-Sanguins  
> Ne pas utiliser l’adresse terminée par `/projects` : elle mène à l’espace GitHub Projects et non à la page des fichiers du dépôt.

## 2. Préparer les fichiers sur l’ordinateur

1. Télécharger `livrable2Finale_portable.m`.
2. Télécharger `Projet_Parasites_Code_Pret_GitHub.zip`.
3. Extraire l’archive ZIP avec l’outil Windows **Extraire tout…** (ou un logiciel équivalent).
4. Vérifier que l’archive extraite contient les deux dossiers suivants :

```text
Projet_Parasites_Code_Pret_GitHub/
├── BloodSmearImages/
│   ├── babesiosis/
│   ├── plasmodium-gametocyte/
│   └── trypanosomiasis/
└── NouveauImages/
    ├── Babesia/
    ├── Plasmodium/
    └── Trypanosome/
```

Le script MATLAB peut fonctionner avec l’une des organisations suivantes :

**Organisation recommandée :** le fichier `.m` et les deux dossiers de données sont placés côte à côte.

```text
MonProjet/
├── livrable2Finale_portable.m
├── BloodSmearImages/
└── NouveauImages/
```

**Autre organisation acceptée :** le fichier `.m` est à côté du dossier extrait de l’archive.

```text
MonProjet/
├── livrable2Finale_portable.m
└── Projet_Parasites_Code_Pret_GitHub/
    ├── BloodSmearImages/
    └── NouveauImages/
```

Le script recherche automatiquement les dossiers dans ces emplacements. Si l’un des dossiers n’est pas détecté, une fenêtre de sélection s’ouvre pour permettre de le localiser manuellement.

## 3. Logiciels et toolboxes MATLAB nécessaires

Utiliser MATLAB avec les toolboxes suivantes :

- **Wavelet Toolbox** : fonctions `waveletScattering2` et `featureMatrix` ;
- **Image Processing Toolbox** : lecture, redimensionnement, conversion des images et transformations ;
- **Statistics and Machine Learning Toolbox** : PCA, SVM et classification multiclasse ECOC.

La disponibilité des fonctions dépend de la version de MATLAB et des licences installées sur l’ordinateur.

## 4. Exécuter le programme

1. Ouvrir MATLAB.
2. Dans MATLAB, ouvrir le dossier `MonProjet` (ou le dossier où se trouve le fichier `.m`).
3. Ouvrir `livrable2Finale_portable.m` dans l’éditeur MATLAB.
4. Vérifier que les dossiers `BloodSmearImages` et `NouveauImages` ont été extraits.
5. Cliquer sur **Run**.
6. Si MATLAB demande de localiser un dataset, sélectionner le dossier correspondant qui contient directement ses sous-dossiers de classes.

Aucune commande Git, invite de commandes ou configuration de chemin propre à un utilisateur n’est nécessaire pour exécuter le script.

## 5. Ce que réalise le script

Le programme :

1. charge les 48 images de `BloodSmearImages` et les images de `NouveauImages` ;
2. sélectionne aléatoirement **843 images par classe** dans `NouveauImages` avec `rng(42)` ;
3. exclut les images excédentaires uniquement de l’`ImageDatastore` — **aucun fichier n’est supprimé ni déplacé du disque** ;
4. fusionne les deux sources pour former un dataset de 2 577 images, soit 859 images par classe ;
5. réalise une séparation stratifiée et reproductible de 70 % pour l’entraînement et 30 % pour le test ;
6. applique aux images d’entraînement quatre orientations : 0°, 90°, 180° et 270° ; les images de test restent originales ;
7. compare quatre expériences :
   - **E1 :** Wavelet Scattering + SVM ;
   - **E2 :** PCA conservant 95 % de la variance + SVM ;
   - **E3 :** Wavelet Scattering + histogrammes HSV + SVM ;
   - **E4 :** PCA 95 % + histogrammes HSV + SVM ;
8. affiche les matrices de confusion et un tableau final de comparaison.

Les histogrammes HSV utilisent 16 bins par canal (H, S et V), soit 48 caractéristiques de couleur par image. Les paramètres PCA et de standardisation sont estimés sur les données d’entraînement uniquement, puis appliqués au test.

## 6. Fichiers générés pendant l’exécution

Le script crée dans le dossier du projet des fichiers `.mat` contenant notamment la sélection des images, la séparation entraînement/test et les résultats des expériences. Ces fichiers sont des résultats générés localement ; ils ne sont pas nécessaires pour la première exécution.

## 7. Dépannage

- **« BloodSmearImages introuvable » ou « NouveauImages introuvable » :** extraire l’archive ZIP et vérifier que les noms des dossiers sont exactement ceux indiqués dans ce README. Si une fenêtre s’ouvre, sélectionner le dossier de classe parent (pas un sous-dossier de maladie).
- **Fonction `waveletScattering2` introuvable :** vérifier que Wavelet Toolbox est installée et que la licence MATLAB permet son utilisation.
- **Fonction `fitcecoc` ou `templateSVM` introuvable :** vérifier Statistics and Machine Learning Toolbox.
- **Mémoire insuffisante :** la PCA et l’extraction des caractéristiques peuvent demander une mémoire importante. Fermer les autres applications, puis relancer MATLAB ; un ordinateur avec davantage de mémoire peut être nécessaire.

## 8. Reproductibilité et précautions

La graine `rng(42)` est utilisée pour rendre la sélection et la séparation reproductibles, à condition que les fichiers sources et leur organisation restent identiques. Les résultats peuvent varier si le contenu du dataset change.

Les performances mesurées sur une séparation aléatoire par image ne garantissent pas une généralisation à de nouvelles lames, de nouveaux spécimens ou à un autre laboratoire. Il est recommandé de vérifier les doublons et, lorsque les informations existent, de séparer les données par lame ou par spécimen.

Le programme est un prototype académique. Il ne constitue pas un outil de diagnostic médical.

---

**Projet étudiant — Master 2, Mini-projet MATLAB et Applications Multimédia.**
