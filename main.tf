terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = ">= 3.0.2"
    }
  }
}

provider "docker" {}

resource "docker_image" "mysql8" {
  name         = "mysql:8.0"
  keep_locally = false
}

resource "docker_container" "mysql_single" {
  image = docker_image.mysql8.image_id
  name  = "mysql8-single-instance"

  env = [
    "MYSQL_ROOT_PASSWORD=rootpass",
    "MYSQL_DATABASE=test_db",
    "MYSQL_USER=test_user",
    "MYSQL_PASSWORD=test_pass"
  ]

  ports {
    internal = 3306
    external = 3306
  }

  volumes {
    host_path      = abspath("${path.module}/init.sql")
    container_path = "/docker-entrypoint-initdb.d/init.sql"
  }
}
