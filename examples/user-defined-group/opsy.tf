provider "opsy" {
  local {
    path = "${path.module}/linux_darwin_opsy_provider_v1.zip"
  }
}

resource "opsy_seristack" "refresh_verify_triggers" {
    type = "refresh_verify_triggers"
    vars = {
        time            = formatdate("YYYYMMDDHHmmss", plantimestamp())
        primary_drpg_id = "ocid1.drprotectiongroup.oc1.iad."
        standby_drpg_id = "ocid1.drprotectiongroup.oc1.phx."
        primary_region  = "us-ashburn-1"
        standby_region  = "us-phoenix-1"
    }
}

resource "opsy_seristack" "user_defined_plangroups" {
  type = "user_defined_plangroups"
  depends_on = [ opsy_seristack.refresh_verify_triggers ]

  vars = {
    plan_id = "ocid1.drplan.oc1.phx."
    region  = "us-phoenix-1"

    user_defined_groups = jsonencode([
      {
        "display-name" = "Import application secrets on primary compute"
        steps = [
          {
            "display-name" = "Import Secrets to Vaults in INT IAD"
            "error-mode"   = "STOP_ON_ERROR"
            "is-enabled"    = true
            "member-id"     = "ocid1.instance.oc1.iad."
            timeout         = 3600
            type            = "USER_DEFINED"
            "user-defined-step" = {
              "run-as-user"        = "opc"
              "run-on-instance-id" = "ocid1.instance.oc1.iad."
              "run-on-instance-region" = "us-ashburn-1"
              "script-command"     = "/bin/date"
              "step-type"          = "RUN_LOCAL_SCRIPT"
            }
          }
        ]
        type = "USER_DEFINED"
      },{
        "display-name" = "Run Object Storage recovery script"
        "steps" = [
          {
            "display-name" = "Execute application recovery script"
            "error-mode" = "STOP_ON_ERROR"
            "is-enabled" = true
            "member-id" = "ocid1.instance.oc1.iad."
            "timeout" = 3600
            "type" = "USER_DEFINED"
            "user-defined-step" = {
              "object-storage-script-location" = {
                "bucket" = "phx-bucket"
                "namespace" = "idfwhcj05ugj"
                "object" = "opsy.tf"
              }
              "run-as-user" = "opc"
              "run-on-instance-id" = "ocid1.instance.oc1.iad."
              "run-on-instance-region" = "us-ashburn-1"
              "script-command" = "12345"
              "step-type" = "RUN_OBJECTSTORE_SCRIPT"
            }
          },
        ]
        "type" = "USER_DEFINED"
      },{
        "display-name" = "Invoke regional validation function"
        "steps" = [
          {
            "display-name" = "Validate application health"
            "error-mode" = "STOP_ON_ERROR"
            "is-enabled" = true
            "member-id" = "ocid1.fnfunc.oc1.iad."
            "timeout" = 3600
            "type" = "USER_DEFINED"
            "type-display-name" = "User Defined - Invoke function"
            "user-defined-step" = {
              "function-id" = "ocid1.fnfunc.oc1.iad."
              "function-region" = "us-ashburn-1"
              "request-body" = "12345"
              "step-type" = "INVOKE_FUNCTION"
            }
          },
        ]
        "type" = "USER_DEFINED"
      }
    ])

    plan_group_order = jsonencode([
      {
        group_name   = "Import application secrets on primary compute"
        insert_after = "Autonomous Databases - Switchover"
      },      {
        group_name   = "Run Object Storage recovery script"
        insert_after = "OSS"
      },      {
        group_name   = "Invoke regional validation function"
        insert_after = "Function"
      }
    ])
  }
}
output "user_defined_plangroups" {
  value       = jsondecode(opsy_seristack.user_defined_plangroups.output)
  description = "User-defined DR plan groups"
}