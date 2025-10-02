# Cloud Storage Bucket Outputs
output "storage_bucket_names" {
  description = "Map of created storage bucket names"
  value       = { for name, bucket in google_storage_bucket.buckets : name => bucket.name }
}

output "storage_bucket_urls" {
  description = "Map of created storage bucket URLs"
  value       = { for name, bucket in google_storage_bucket.buckets : name => bucket.url }
}

output "storage_bucket_locations" {
  description = "Map of storage bucket locations"
  value       = { for name, bucket in google_storage_bucket.buckets : name => bucket.location }
}

# Cloud SQL Outputs
output "database_instance_name" {
  description = "The name of the database instance"
  value       = google_sql_database_instance.instance.name
}

output "database_instance_connection_name" {
  description = "The connection name of the database instance"
  value       = google_sql_database_instance.instance.connection_name
}

output "database_instance_private_ip" {
  description = "The private IP address of the database instance"
  value       = google_sql_database_instance.instance.private_ip_address
}

output "database_instance_version" {
  description = "The database version of the instance"
  value       = google_sql_database_instance.instance.database_version
}

output "database_instance_settings" {
  description = "The settings of the database instance"
  value = {
    tier              = google_sql_database_instance.instance.settings[0].tier
    availability_type = google_sql_database_instance.instance.settings[0].availability_type
    disk_size        = google_sql_database_instance.instance.settings[0].disk_size
  }
}