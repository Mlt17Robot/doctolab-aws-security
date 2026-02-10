variable "aws_region" {
  description = "Région AWS où déployer l'infrastructure"
  type        = string
  default     = "eu-west-3"
}

variable "project_name" {
  description = "Nom du projet (utilisé pour le nommage des ressources)"
  type        = string
  default     = "doctolab"
}

variable "vpc_cidr" {
  description = "Plage IP principale du VPC"
  type        = string
  default     = "10.10.0.0/16"
}
