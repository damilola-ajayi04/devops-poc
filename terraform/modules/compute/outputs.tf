output "app_instance_id" {
  value = aws_instance.app.id
}

output "db_instance_id" {
  value = aws_instance.db.id
}
