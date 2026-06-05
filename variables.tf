// Copyright (c) 2025, Oracle and/or its affiliates.
// Licensed under the Universal Permissive License v 1.0 as shown at https://oss.oracle.com/licenses/upl


variable "region1_config" {
  description = "Region1 config is required. This is PRIMARY."
  type = object({
    compartment_id                = string
    protection_group_display_name = string
    peer_region                   = string
    defined_tags                  = optional(map(string), null)
    freeform_tags                 = optional(map(string), null)
    log_location = object({
      bucket    = string
      namespace = string
    })
    disassociate_trigger = optional(number, null)
    add_members = optional(list(object({
      autonomous_database_standby_type_for_dr_drills = optional(string, null)
      member_id                                      = string
      member_type                                    = string
      bucket                                         = optional(string, null)
      connection_string_type                         = optional(string, null)
      destination_availability_domain                = optional(string, null)
      destination_backup_policy_id                   = optional(string, null)
      destination_capacity_reservation_id            = optional(string, null)
      destination_compartment_id                     = optional(string, null)
      destination_dedicated_vm_host_id               = optional(string, null)
      destination_load_balancer_id                   = optional(string, null)
      destination_network_load_balancer_id           = optional(string, null)
      destination_snapshot_policy_id                 = optional(string, null)
      gtid_reconciliation_timeout                    = optional(number, 0)
      is_continue_on_gtid_reconciliation_timeout     = optional(bool, false)
      is_movable                                     = optional(bool, false)
      is_retain_fault_domain                         = optional(bool, false)
      is_start_stop_enabled                          = optional(bool, false)
      jump_host_id                                   = optional(string, null)
      namespace                                      = optional(string, null)
      password_vault_secret_id                       = optional(string, null)
      peer_cluster_id                                = optional(string, null)
      peer_db_system_id                              = optional(string, null)
      backend_set_mappings = optional(list(object({
        destination_backend_set_name   = optional(string, null)
        is_backend_set_for_non_movable = optional(bool, false)
        source_backend_set_name        = optional(string, null)
      })), [])
      backup_config = optional(object({
        backup_schedule                   = optional(string, null)
        exclude_namespaces                = optional(list(string), [])
        image_replication_vault_secret_id = optional(string, null)
        max_number_of_backups_retained    = optional(number, null)
        namespaces                        = optional(list(string), [])
        replicate_images                  = optional(string, null)
      }), null)
      backup_location = optional(object({
        bucket    = optional(string, null)
        namespace = optional(string, null)
      }), null)
      resource_modifier_mappings = optional(list(object({
        config_map = optional(string, null)
        namespace  = optional(string, null)
      })), [])
      block_volume_attach_and_mount_operations = optional(object({
        attachments = optional(list(object({
          block_volume_id                         = optional(string, null)
          volume_attachment_reference_instance_id = optional(string, null)
        })), [])
        mounts = optional(list(object({
          mount_point = optional(string, null)
        })), [])
      }), {})
      common_destination_key = optional(object({
        encryption_key_id = optional(string, null)
        vault_id          = optional(string, null)
      }), null)
      db_system_admin_user_details = optional(object({
        password_vault_secret_id = optional(string, null)
        username                 = optional(string, null)
      }), null)
      db_system_replication_user_details = optional(object({
        password_vault_secret_id = optional(string, null)
        username                 = optional(string, null)
      }), null)
      destination_encryption_key = optional(object({
        encryption_key_id = optional(string, null)
        vault_id          = optional(string, null)
      }), null)
      export_mappings = optional(list(object({
        destination_mount_target_id = optional(string, null)
        export_id                   = optional(string, null)
      })), [])
      file_system_operations = optional(list(object({
        export_path = optional(string, null)
        mount_details = optional(object({
          mount_target_id = optional(string, null)
        }), null)
        unmount_details = optional(object({
          mount_target_id = optional(string, null)
        }), null)
        mount_point     = optional(string, null)
        mount_target_id = optional(string, null)
      })), [])
      load_balancer_mappings = optional(list(object({
        destination_load_balancer_id = optional(string, null)
        source_load_balancer_id      = optional(string, null)
      })), [])
      managed_node_pool_configs = optional(list(object({
        id      = optional(string, null)
        maximum = optional(number, null)
        minimum = optional(number, null)
      })), [])
      network_load_balancer_mappings = optional(list(object({
        destination_network_load_balancer_id = optional(string, null)
        source_network_load_balancer_id      = optional(string, null)
      })), [])
      source_volume_to_destination_encryption_key_mappings = optional(list(object({
        source_volume_id = optional(string, null)
        destination_encryption_key = optional(object({
          encryption_key_id = optional(string, null)
          vault_id          = optional(string, null)
        }), null)
      })), [])
      vault_mappings = optional(list(object({
        destination_vault_id = optional(string, null)
        source_vault_id      = optional(string, null)
      })), [])
      virtual_node_pool_configs = optional(list(object({
        id      = optional(string, null)
        maximum = optional(number, null)
        minimum = optional(number, null)
      })), [])
      vnic_mapping = optional(list(object({
        destination_nsg_id_list = optional(list(string), [])
        destination_subnet_id   = optional(string, null)
        source_vnic_id          = optional(string, null)
      })), [])
      vnic_mappings = optional(list(object({
        destination_nsg_id_list                       = optional(list(string), [])
        destination_primary_private_ip_address        = optional(string, null)
        destination_primary_private_ip_hostname_label = optional(string, null)
        destination_reserved_public_ip_id             = optional(string, null)
        destination_subnet_id                         = optional(string, null)
        source_vnic_id                                = optional(string, null)
      })), [])
    })), [])

    remove_members = optional(list(string), [])
    dr_plan_and_execution = optional(list(object({
      plan_display_name = string
      type              = string
      defined_tags      = optional(map(string), null)
      freeform_tags     = optional(map(string), null)
      source_plan_id    = optional(string, null)
      refresh_trigger   = optional(number, null)
      verify_trigger    = optional(number, null)
      plan_execution = optional(list(object({
        plan_execution_type    = string
        are_prechecks_enabled  = optional(bool, false)
        are_warnings_ignored   = optional(bool, false)
        defined_tags           = optional(map(string), null)
        execution_display_name = string
        freeform_tags          = optional(map(string), null)
        timeouts_create        = optional(string, "20m")
        timeouts_update        = optional(string, "20m")
      })), [])
    })), [])
  })
}

variable "region2_config" {
  description = "Region2 config is required. This is STANDBY."
  type = object({
    compartment_id                = string
    protection_group_display_name = string
    defined_tags                  = optional(map(string), null)
    freeform_tags                 = optional(map(string), null)
    log_location = object({
      bucket    = string
      namespace = string
    })
    disassociate_trigger = optional(number, null)
    add_members = optional(list(object({
      autonomous_database_standby_type_for_dr_drills = optional(string, null)
      member_id                                      = string
      member_type                                    = string
      bucket                                         = optional(string, null)
      connection_string_type                         = optional(string, null)
      destination_availability_domain                = optional(string, null)
      destination_backup_policy_id                   = optional(string, null)
      destination_capacity_reservation_id            = optional(string, null)
      destination_compartment_id                     = optional(string, null)
      destination_dedicated_vm_host_id               = optional(string, null)
      destination_load_balancer_id                   = optional(string, null)
      destination_network_load_balancer_id           = optional(string, null)
      destination_snapshot_policy_id                 = optional(string, null)
      gtid_reconciliation_timeout                    = optional(number, 0)
      is_continue_on_gtid_reconciliation_timeout     = optional(bool, false)
      is_movable                                     = optional(bool, false)
      is_retain_fault_domain                         = optional(bool, false)
      is_start_stop_enabled                          = optional(bool, false)
      jump_host_id                                   = optional(string, null)
      namespace                                      = optional(string, null)
      password_vault_secret_id                       = optional(string, null)
      peer_cluster_id                                = optional(string, null)
      peer_db_system_id                              = optional(string, null)
      backend_set_mappings = optional(list(object({
        destination_backend_set_name   = optional(string, null)
        is_backend_set_for_non_movable = optional(bool, false)
        source_backend_set_name        = optional(string, null)
      })), [])
      backup_config = optional(object({
        backup_schedule                   = optional(string, null)
        exclude_namespaces                = optional(list(string), [])
        image_replication_vault_secret_id = optional(string, null)
        max_number_of_backups_retained    = optional(number, null)
        namespaces                        = optional(list(string), [])
        replicate_images                  = optional(string, null)
      }), null)
      backup_location = optional(object({
        bucket    = optional(string, null)
        namespace = optional(string, null)
      }), null)
      resource_modifier_mappings = optional(list(object({
        config_map = optional(string, null)
        namespace  = optional(string, null)
      })), [])
      block_volume_attach_and_mount_operations = optional(object({
        attachments = optional(list(object({
          block_volume_id                         = optional(string, null)
          volume_attachment_reference_instance_id = optional(string, null)
        })), [])
        mounts = optional(list(object({
          mount_point = optional(string, null)
        })), [])
      }), {})
      common_destination_key = optional(object({
        encryption_key_id = optional(string, null)
        vault_id          = optional(string, null)
      }), null)
      db_system_admin_user_details = optional(object({
        password_vault_secret_id = optional(string, null)
        username                 = optional(string, null)
      }), null)
      db_system_replication_user_details = optional(object({
        password_vault_secret_id = optional(string, null)
        username                 = optional(string, null)
      }), null)
      destination_encryption_key = optional(object({
        encryption_key_id = optional(string, null)
        vault_id          = optional(string, null)
      }), null)
      export_mappings = optional(list(object({
        destination_mount_target_id = optional(string, null)
        export_id                   = optional(string, null)
      })), [])
      file_system_operations = optional(list(object({
        export_path = optional(string, null)
        mount_details = optional(object({
          mount_target_id = optional(string, null)
        }), null)
        unmount_details = optional(object({
          mount_target_id = optional(string, null)
        }), null)
        mount_point     = optional(string, null)
        mount_target_id = optional(string, null)
      })), [])
      load_balancer_mappings = optional(list(object({
        destination_load_balancer_id = optional(string, null)
        source_load_balancer_id      = optional(string, null)
      })), [])
      managed_node_pool_configs = optional(list(object({
        id      = optional(string, null)
        maximum = optional(number, null)
        minimum = optional(number, null)
      })), [])
      network_load_balancer_mappings = optional(list(object({
        destination_network_load_balancer_id = optional(string, null)
        source_network_load_balancer_id      = optional(string, null)
      })), [])
      source_volume_to_destination_encryption_key_mappings = optional(list(object({
        source_volume_id = optional(string, null)
        destination_encryption_key = optional(object({
          encryption_key_id = optional(string, null)
          vault_id          = optional(string, null)
        }), null)
      })), [])
      vault_mappings = optional(list(object({
        destination_vault_id = optional(string, null)
        source_vault_id      = optional(string, null)
      })), [])
      virtual_node_pool_configs = optional(list(object({
        id      = optional(string, null)
        maximum = optional(number, null)
        minimum = optional(number, null)
      })), [])
      vnic_mapping = optional(list(object({
        destination_nsg_id_list = optional(list(string), [])
        destination_subnet_id   = optional(string, null)
        source_vnic_id          = optional(string, null)
      })), [])
      vnic_mappings = optional(list(object({
        destination_nsg_id_list                       = optional(list(string), [])
        destination_primary_private_ip_address        = optional(string, null)
        destination_primary_private_ip_hostname_label = optional(string, null)
        destination_reserved_public_ip_id             = optional(string, null)
        destination_subnet_id                         = optional(string, null)
        source_vnic_id                                = optional(string, null)
      })), [])
    })), [])
    remove_members = optional(list(string), [])
    dr_plan_and_execution = optional(list(object({
      plan_display_name = string
      type              = string
      defined_tags      = optional(map(string), null)
      freeform_tags     = optional(map(string), null)
      source_plan_id    = optional(string, null)
      refresh_trigger   = optional(number, null)
      verify_trigger    = optional(number, null)
      plan_execution = optional(list(object({
        plan_execution_type    = string
        are_prechecks_enabled  = optional(bool, false)
        are_warnings_ignored   = optional(bool, false)
        defined_tags           = optional(map(string), null)
        execution_display_name = string
        freeform_tags          = optional(map(string), null)
        timeouts_create        = optional(string, "20m")
        timeouts_update        = optional(string, "20m")
      })), [])
    })), [])
  })
}
