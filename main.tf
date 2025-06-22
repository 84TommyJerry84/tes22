terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0.0"
}

# Fournisseur Google Cloud configuré avec notre projet étudiant
provider "google" {
  project = var.gcp_project_id
  region  = "us-central1"
}

# ID du projet GCP (fourni par le lab Cloud Skills Boost)
variable "gcp_project_id" {
  description = "Identifiant unique du projet GCP utilisé pour ce déploiement"
  type        = string
}

# Nom du bucket (doit être unique au monde, utilisé comme nom de domaine potentiel)
variable "website_bucket_name" {
  description = "Nom du bucket de stockage pour notre site web statique"
  default = "www.mon-site-dans-les-nuages-touhami.com"
  type        = string
}

#   Création du bucket configuré pour héberger un site statique
resource "google_storage_bucket" "site_bucket" {
  name     = var.website_bucket_name
  location = "US"
  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }
  uniform_bucket_level_access = true
  force_destroy               = true
}

# Rendre tous les fichiers du bucket accessibles publiquement
resource "google_storage_bucket_iam_member" "public_access" {
  bucket = google_storage_bucket.site_bucket.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# Téléversement automatique de tous les fichiers dans le dossier /site
resource "google_storage_bucket_object" "upload_static_site_files" {
  for_each = fileset("${path.module}/site", "**/*")

  name   = each.value
  bucket = google_storage_bucket.site_bucket.name
  source = "${path.module}/site/${each.value}"
  content_type = lookup({
    html = "text/html"
    css  = "text/css"
    js   = "application/javascript"
    png  = "image/png"
    jpg  = "image/jpeg"
    jpeg = "image/jpeg"
    webp = "image/webp"
  }, split(".", each.value)[length(split(".", each.value)) - 1], "application/octet-stream")
}
#pour afficher l'URL
output "site_url" {
  description = "URL publique du site statique"
  value       = "http://storage.googleapis.com/${var.website_bucket_name}/index.html"
}

