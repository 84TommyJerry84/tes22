# Projet Cloud Computing – Hébergement d'un site statique avec Terraform & GCP

## Structure du projet

```bash
├── site/
│   ├── index.html
│   ├── styles.css
│   ├── script.js
│   └── images/
│       ├── banner_placeholder.jpg
│       ├── gallery_placeholder_1.webp
│       └── logo_placeholder.png
├── main.tf
├── AUTHORS
└── README.md
```

## Auteurs

- **Touhami BOUGHRARA**

## Objectif

Déployer un site web statique sur **Google Cloud Storage (GCS)** avec une infrastructure complète incluant **Load Balancer**, **CDN**, **SSL automatique** et **domaine personnalisé**, le tout géré par **Terraform**.

## Architecture déployée

- **Google Cloud Storage** : Hébergement des fichiers statiques
- **Global Load Balancer** : Distribution mondiale du trafic
- **CDN intégré** : Cache mondial pour de meilleures performances
- **Certificat SSL managé** : HTTPS automatique
- **IP statique globale** : Adresse fixe pour le domaine
- **Domaine personnalisé** : <www.monsitedanslenuage.work.gd>

## Fonctionnalités réalisées

- [x] Infrastructure as Code avec Terraform
- [x] Création automatique du bucket GCS pour hébergement statique
- [x] Téléversement automatique des fichiers HTML / CSS / JS / images
- [x] Permissions publiques configurées via IAM (Object Viewer)
- [x] **Load Balancer global avec IP statique**
- [x] **CDN activé pour performances optimales**
- [x] **Certificat SSL managé automatiquement**
- [x] **Domaine personnalisé configuré** (<www.monsitedanslenuage.work.gd>)
- [x] **Redirection HTTP vers HTTPS**
- [x] **Infrastructure scalable et professionnelle**

## Prérequis pour l'enseignant

1. **Credentials Google Cloud configurés :**

   ```bash
   gcloud auth login
   gcloud auth application-default login
   ```

2. **Project ID disponible** (sera fourni automatiquement dans l'environnement Qwiklabs)

3. **APIs activées automatiquement :**
   - Compute Engine API
   - Cloud Storage API

## Instructions de déploiement

### 1. Preparation de l'environnement

```bash
# Cloner le projet
git clone https://forge.univ-lyon1.fr/p2312105/note-site-dans-le-nuage.git
cd note-site-dans-le-nuage
```

### 2. Initialisation Terraform

```bash
terraform init
```

### 3. Déploiement complet

```bash
# Appliquer avec le Project ID de l'environnement
terraform apply -auto-approve -var="gcp_project_id=$(gcloud config get-value project)"

```

### 4. Vérification du déploiement

À la fin du déploiement, Terraform affiche :

```bash

Outputs:

bucket_url = "https://storage.googleapis.com/monsitedanslenuage-workgd-PROJECT_ID/index.html"
website_ip = "35.190.61.90"
website_url = "https://www.monsitedanslenuage.work.gd"
dns_configuration =
{
  "name" = "www.monsitedanslenuage.work.gd"
  "type" = "A"
  "value" = "35.190.61.90"
}
```

### 5. Accès au site

Le site est accessible via :

- **URL directe du bucket :** <https://storage.googleapis.com/monsitedanslenuage-workgd-PROJECT_ID/index.html>
- **Domaine personnalisé :** <https://www.monsitedanslenuage.work.gd> *(après propagation DNS)*

## Tests de vérification

```bash
# Test de l'infrastructure
terraform output

# Test HTTP/HTTPS
curl -I http://www.monsitedanslenuage.work.gd
curl -I https://www.monsitedanslenuage.work.gd

# Vérification DNS
dig www.monsitedanslenuage.work.gd

# Vérification du certificat SSL
gcloud compute ssl-certificates list
```

## Ressources créées

| Ressource | Type | Description |
|-----------|------|-------------|
| `monsitedanslenuage-workgd-*` | Storage Bucket | Hébergement des fichiers statiques |
| `website-ip` | Global Address | IP statique pour le Load Balancer |
| `website-ssl-cert` | SSL Certificate | Certificat HTTPS automatique |
| `website-backend` | Backend Bucket | Backend Load Balancer avec CDN |
| `website-url-map` | URL Map | Routage du trafic |
| `website-https-proxy` | Target HTTPS Proxy | Proxy HTTPS avec SSL |
| `website-http-proxy` | Target HTTP Proxy | Proxy HTTP (redirection) |
| `website-https-forwarding-rule` | Forwarding Rule | Distribution HTTPS |
| `website-http-forwarding-rule` | Forwarding Rule | Distribution HTTP |

## Remarques techniques

- **Terraform** >= 1.0 requis
- **Provider Google** >= v5.0
- **Certificat SSL** : Génération automatique (15-60 minutes)
- **DNS** : Configuration manuelle requise pour le domaine personnalisé
- **CDN** : Cache configuré pour 1h (statique), 24h (max)
- **Force destroy** : Enabled pour faciliter les tests

## Nettoyage

Pour supprimer toute l'infrastructure :

```bash
terraform destroy -auto-approve -var="gcp_project_id=$(gcloud config get-value project)"
```

## Architecture résultante

```bash
Internet → DNS (A: 35.190.61.90) → Global Load Balancer → CDN → Google Cloud Storage
                                         ↓
                                  Certificat SSL automatique
```

## Performance et sécurité

- ✅ **HTTPS obligatoire** avec redirection automatique
- ✅ **CDN mondial** pour latence réduite
- ✅ **Cache optimisé** (1h statique, 24h max)
- ✅ **HTTP/2** supporté
- ✅ **Infrastructure scalable** automatiquement
- ✅ **Monitoring** intégré Google Cloud

## Démonstration

Ce projet montre :

- **Infrastructure as Code** avec Terraform
- **Architecture cloud avancée** sur Google Cloud Platform
- **Sécurisation automatique** avec HTTPS/SSL
- **Optimisation des performances** avec CDN global
- **Gestion des domaines** et configuration DNS
- **Best practices** pour l'hébergement web moderne
