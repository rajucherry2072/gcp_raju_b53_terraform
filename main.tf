
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

provider "google" {
  project = "project-0b0801d6-fc01-4d61-aec"
  region  = "us-central1"
}

#-----------------------------------
# bucket creation
#------------------------------------

resource "google_storage_bucket" "gcp-raju-59-prod-bucket1" {
  name          = "gcp-raju-59-prod-bucket1"
  location      = "US-CENTRAL1"
  force_destroy = false

  storage_class = "COLDLINE"

  uniform_bucket_level_access = true

  public_access_prevention = "enforced"

}

#-----------------------------------
# local csv file upload to GCP bucket
#------------------------------------
resource "google_storage_bucket_object" "emp_csv" {
  name         = "emp.csv"
  source       = "C:\\gcp_raju_de_59\\terraform_dec_class53\\data\\emp.csv"
  bucket       = "gcp-raju-59-prod-bucket1"
  content_type = "text/csv"

}

#-----------------------------------
# BigQuery Dataset Creation
#-----------------------------------

resource "google_bigquery_dataset" "bq_dataset1" {
  dataset_id  = "myfirstproject_dataset1"
  project     = "project-0b0801d6-fc01-4d61-aec"
  description = "This is a dataset1 description"
  location    = "US"
}

#-----------------------------------
# BigQuery CSV Load Job
#-----------------------------------

resource "google_bigquery_job" "load_job_emp_csv" {
  job_id = "load_job_emp_csv"

  load {
    source_uris = [
      "gs://gcp-raju-59-prod-bucket1/emp.csv"
    ]

    destination_table {
      project_id = "project-0b0801d6-fc01-4d61-aec"
      dataset_id = google_bigquery_dataset.bq_dataset1.dataset_id
      table_id   = "emp"
    }

    write_disposition = "WRITE_TRUNCATE"
    autodetect        = true
    source_format     = "CSV"
    skip_leading_rows = 1
  }

  depends_on = [
    google_storage_bucket_object.emp_csv,
    google_bigquery_dataset.bq_dataset1
  ]
}

#3nd running

resource "google_composer_environment" "gcp-raju-59-prod-composer-env" {
  provider = google-beta
  name = "gcp-raju-59-prod-composer-env"
  region = "us-central1"

  config {
    software_config {
      image_version = "IMAGE_VERSION"
    }
    node_config {
      service_account = "rajucherry2072@gmail.com"
    }
  }
}



