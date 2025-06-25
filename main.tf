terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.0.0"
}

provider "google" {
  project = var.gcp_project_id
  region  = "us-central1"
}

variable "gcp_project_id" {
  description = "ID du projet GCP"
  type        = string
}

variable "domain_name" {
  description = "Nom de domaine pour le site"
  type        = string
  default     = "www.monsitedanslenuage.work.gd"
}

# Bucket de stockage pour les fichiers statiques
resource "google_storage_bucket" "site_bucket" {
  name     = "monsitedanslenuage-workgd-${var.gcp_project_id}"
  location = "US"

  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }

  uniform_bucket_level_access = true
  force_destroy               = true
}

# Rendre le bucket accessible publiquement
resource "google_storage_bucket_iam_member" "public_access" {
  bucket = google_storage_bucket.site_bucket.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# Upload des fichiers du site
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
    svg  = "image/svg+xml"
    ico  = "image/x-icon"
  }, split(".", each.value)[length(split(".", each.value)) - 1], "application/octet-stream")
}

# Réserver une adresse IP statique
resource "google_compute_global_address" "website_ip" {
  name = "website-ip"
}

# Certificat SSL managé par Google
resource "google_compute_managed_ssl_certificate" "ssl_cert" {
  name = "website-ssl-cert"

  managed {
    domains = [var.domain_name]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Backend bucket pour le Load Balancer
resource "google_compute_backend_bucket" "website_backend" {
  name        = "website-backend"
  bucket_name = google_storage_bucket.site_bucket.name
  enable_cdn  = true
  description = "Backend bucket pour le site web statique"
}

# URL Map pour router le trafic
resource "google_compute_url_map" "website_url_map" {
  name            = "website-url-map"
  default_service = google_compute_backend_bucket.website_backend.id

  host_rule {
    hosts        = [var.domain_name]
    path_matcher = "allpaths"
  }

  path_matcher {
    name            = "allpaths"
    default_service = google_compute_backend_bucket.website_backend.id
  }
}

# HTTP(S) Proxy pour SSL
resource "google_compute_target_https_proxy" "website_https_proxy" {
  name    = "website-https-proxy"
  url_map = google_compute_url_map.website_url_map.id
  ssl_certificates = [
    google_compute_managed_ssl_certificate.ssl_cert.id
  ]
}

# HTTP Proxy pour redirection vers HTTPS
resource "google_compute_target_http_proxy" "website_http_proxy" {
  name    = "website-http-proxy"
  url_map = google_compute_url_map.website_url_map.id
}

# Global Forwarding Rule pour HTTPS
resource "google_compute_global_forwarding_rule" "website_https_forwarding_rule" {
  name       = "website-https-forwarding-rule"
  target     = google_compute_target_https_proxy.website_https_proxy.id
  port_range = "443"
  ip_address = google_compute_global_address.website_ip.address
}

# Global Forwarding Rule pour HTTP (redirection)
resource "google_compute_global_forwarding_rule" "website_http_forwarding_rule" {
  name       = "website-http-forwarding-rule"
  target     = google_compute_target_http_proxy.website_http_proxy.id
  port_range = "80"
  ip_address = google_compute_global_address.website_ip.address
}

# Activer les APIs nécessaires
resource "google_project_service" "compute_api" {
  service = "compute.googleapis.com"
}

resource "google_project_service" "storage_api" {
  service = "storage.googleapis.com"
}

# Outputs
output "bucket_url" {
  description = "URL publique d'accès direct au bucket"
  value       = "https://storage.googleapis.com/${google_storage_bucket.site_bucket.name}/index.html"
}

output "website_ip" {
  description = "Adresse IP du Load Balancer"
  value       = google_compute_global_address.website_ip.address
}

output "website_url" {
  description = "URL du site web avec domaine personnalisé"
  value       = "https://${var.domain_name}"
}

output "dns_configuration" {
  description = "Configuration DNS à ajouter chez votre registraire"
  value = {
    type  = "A"
    name  = var.domain_name
    value = google_compute_global_address.website_ip.address
  }
}