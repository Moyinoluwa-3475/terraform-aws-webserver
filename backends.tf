terraform {
  required_version = "1.16.5"

  cloud {

    organization = "Moyinoluwa"

    workspaces {
      name = "Moyinoluwa_amd"
    }
  }
}