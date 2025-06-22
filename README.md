# Projet Cloud Computing – Hébergement d’un site statique avec Terraform & GCP

## Structure du projet

├── site/
│ ├── index.html
│ ├── styles.css
│ ├── script.js
│ └── images/
│ ├── banner_placeholder.jpg
│ ├── gallery_placeholder_1.webp
│ └── logo_placeholder.png
├── main.tf
├── AUTHORS
└── README.md

## Auteurs

- **Touhami BOUGHRARA**

## Objectif

Déployer un site web statique sur **Google Cloud Storage (GCS)**, à l’aide de **Terraform**, et le rendre publiquement accessible via HTTPS.

## Fonctionnalités réalisées

- Infrastructure as Code avec Terraform
- Bucket GCS configuré pour hébergement statique
- Upload automatique des fichiers HTML/CSS/JS/images
- Accès public configuré (IAM + uniform access)
- URL HTTPS publique fonctionnelle

## Instructions de déploiement

1. Ouvrir Cloud Shell ou votre terminal local avec gcloud configuré

2. Cloner ou télécharger le dépôt sur votre machine ou dans Cloud Shell :
```bash
   git clone <lien-du-repo> && cd <nom-du-dossier>t
```
3. Lancer l'initialisation Terraform :
```bash
    terraform init
```
4. Appliquer le déploiement :
```bash
    terraform apply -auto-approve -var="gcp_project_id=VOTRE_PROJECT_ID"
```
5. dans la console le site est accésible via cette ligne ex :

Outputs:

site_url = "http://storage.googleapis.com/qwiklabs-gcp-03-370dd32ee534-static-site/index.html"

## Remarques techniques

    Terraform >= 1.0 requis

    Provider Google >= v5.0

    Le nom du bucket est fixé par la variable website_bucket_name dans main.tf

    force_destroy = true permet de supprimer le bucket même si des fichiers sont présents

