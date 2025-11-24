locals {
  services = {
    # ---------------------------
    # FRONTEND (Public ALB)
    # ---------------------------
    admin-app = {
      service_name = "admin-app"
      port         = 3000
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/admin-app-prod:latest"
      health_check = "/"
      path         = "/"                # Only frontend exposed publicly
      priority     = 10
      is_public    = true               # <— NEW flag (used in ALB module)
    }

    # ---------------------------
    # BACKEND MICROSERVICES (Internal ALB)
    # ---------------------------
    master = {
      service_name = "master-service"
      port         = 5000
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/master-service-prod:latest"
      health_check = "/health-check"
      path         = "/master-service/*"
      priority     = 20
      is_public    = false              # <— goes to internal ALB
    }

    identity = {
      service_name = "identity-service"
      port         = 5001
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/identity-service-prod:latest"
      health_check = "/health-check"
      path         = "/identity-service/*"
      priority     = 30
      is_public    = false
    }

    auth = {
      service_name = "auth-service"
      port         = 5002
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/auth-service-prod:latest"
      health_check = "/health-check"
      path         = "/auth-service/*"
      priority     = 40
      is_public    = false
    }

    trip = {
      service_name = "trip-service"
      port         = 5003
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/trip-service-prod:latest"
      health_check = "/health-check"
      path         = "/trip-service/*"
      priority     = 50
      is_public    = false
    }

    comm = {
      service_name = "communication-service"
      port         = 5004
      image        = "356565075708.dkr.ecr.eu-north-1.amazonaws.com/communication-service-prod:latest"
      health_check = "/health-check"
      path         = "/communication-service/*"
      priority     = 60
      is_public    = false
    }
  }
}
