 # User-defined DR plan groups example

This example shows how to add user-defined DR plan groups to an existing OCI Full Stack Disaster Recovery (FSDR) DR plan by using the local `opsy` provider.

The main Terraform file is [`opsy.tf`](./opsy.tf). It calls two OPSY stack definitions from [`opsyyamls/`](./opsyyamls/):

- [`refresh_verify_triggers.yaml`](./opsyyamls/refresh_verify_triggers.yaml) refreshes and verifies DR plans when their plan sub-state requires it.
- [`user_defined_plangroups.yaml`](./opsyyamls/user_defined_plangroups.yaml) updates an existing DR plan and inserts user-defined plan groups into the plan group sequence.

> **Important:** The OCIDs in `opsy.tf` are placeholders. Replace every sample OCID, region, bucket, namespace, instance ID, function ID, and DR plan ID with values from your tenancy before running Terraform.

## Workflow overview

At a high level, this example prepares the existing DR plan first, then updates only the user-defined DR plan groups that you configure:

```text
Terraform apply
      |
      v
refresh_verify_triggers OPSY stack
      |
      |-- wait for both DR protection groups (DRPGs) to become ACTIVE
      |-- find the standby DRPG, where FSDR manages DR plans
      |-- refresh DR plans with NEEDS_REFRESH
      |-- verify DR plans with NEEDS_VERIFICATION
      v
user_defined_plangroups OPSY stack
      |
      |-- read the target DR plan
      |-- remove matching user-defined DR plan groups from the in-memory plan model
      |-- insert the configured user-defined DR plan groups at the requested positions
      |-- update the DR plan through the OCI CLI
      |-- read the DR plan again and verify the result
```

The refresh and verify step is required because FSDR can block DR plan updates when a plan is out of date or has not been verified after changes to the associated DRPG members. Running this preparation step first helps ensure that the target DR plan is current, verified, and ready to accept user-defined DR plan group updates.

## What this example does

The example performs two high-level operations:

1. **Refresh and verify DR plans**
   - Waits for the primary and standby DR protection groups (DRPGs) to become `ACTIVE`.
   - Detects which DRPG currently has the `STANDBY` role.
   - Lists DR plans from the standby DRPG.
   - Refreshes plans whose sub-state is `NEEDS_REFRESH`.
   - Verifies plans whose sub-state is `NEEDS_VERIFICATION`.

2. **Add user-defined DR plan groups to a DR plan**
   - Reads an existing DR plan by `plan_id`.
   - Builds user-defined DR plan groups from the `user_defined_groups` JSON payload.
   - Inserts each user-defined DR plan group after a configured existing DR plan group using `plan_group_order`.
   - Updates the DR plan through the OCI CLI.
   - Reads the plan again and verifies that the configured user-defined groups were added.

## File layout

```text
examples/user-defined-group/
├── README.md
├── opsy.tf
└── opsyyamls/
    ├── refresh_verify_triggers.yaml
    └── user_defined_plangroups.yaml
```

## Terraform resources in `opsy.tf`

### 1. Local OPSY provider

```hcl
provider "opsy" {
  local {
    path = "${path.module}/linux_darwin_opsy_provider_v1.zip"
  }
}
```

The example uses a local OPSY provider package. Ensure the provider ZIP file exists at the path referenced above, or update the path to match your environment.

### 2. `opsy_seristack.refresh_verify_triggers`

```hcl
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
```

This resource runs the `refresh_verify_triggers` OPSY stack. It is used as a preparation step before modifying DR plan groups.

FSDR DR plans can enter sub-states such as `NEEDS_REFRESH` or `NEEDS_VERIFICATION` when the DRPG topology, members, or plan metadata change. Updating a DR plan while it is in one of these sub-states can fail or apply changes to stale plan data. This helper stack refreshes and verifies the available DR plans first so the subsequent user-defined DR plan group update starts from the latest valid plan structure.

Update these values:

| Variable | Description |
| --- | --- |
| `primary_drpg_id` | OCID of the DR protection group currently expected to be primary. |
| `standby_drpg_id` | OCID of the peer DR protection group currently expected to be standby. |
| `primary_region` | Region of the primary DRPG, for example `us-ashburn-1`. |
| `standby_region` | Region of the standby DRPG, for example `us-phoenix-1`. |
| `time` | Timestamp trigger. It changes each plan run so Terraform can recreate this helper action when required. |

### 3. `opsy_seristack.user_defined_plangroups`

```hcl
resource "opsy_seristack" "user_defined_plangroups" {
  type       = "user_defined_plangroups"
  depends_on = [opsy_seristack.refresh_verify_triggers]

  vars = {
    plan_id = "ocid1.drplan.oc1.phx."
    region  = "us-phoenix-1"

    user_defined_groups = jsonencode([...])
    plan_group_order    = jsonencode([...])
  }
}
```

This resource updates the specified DR plan. It depends on `refresh_verify_triggers`, so Terraform refreshes and verifies DR plans before trying to insert user-defined DR plan groups.

Update these values:

| Variable | Description |
| --- | --- |
| `plan_id` | OCID of the DR plan to update. FSDR plans are managed in the standby DRPG. |
| `region` | Region where the DR plan exists. |
| `user_defined_groups` | JSON array describing the user-defined DR plan groups and their steps. |
| `plan_group_order` | JSON array that tells the script where to insert each user-defined DR plan group. |

## User-defined groups configured in this example

The example defines three user-defined DR plan groups. Each group has one user-defined step.

### Group 1: Run a local script command on an instance

```hcl
{
  "display-name" = "Import application secrets on primary compute"
  steps = [
    {
      "display-name" = "Import Secrets to Vaults in INT IAD"
      "error-mode"   = "STOP_ON_ERROR"
      "is-enabled"   = true
      "member-id"    = "ocid1.instance.oc1.iad."
      timeout         = 3600
      type            = "USER_DEFINED"
      "user-defined-step" = {
        "run-as-user"             = "opc"
        "run-on-instance-id"      = "ocid1.instance.oc1.iad."
        "run-on-instance-region"  = "us-ashburn-1"
        "script-command"          = "/bin/date"
        "step-type"               = "RUN_LOCAL_SCRIPT"
      }
    }
  ]
  type = "USER_DEFINED"
}
```

This user-defined DR plan group adds a `RUN_LOCAL_SCRIPT` step. The command runs directly on the specified compute instance as the `opc` user. In the sample, the command is `/bin/date`; replace it with your real operational script or command.

### Group 2: Run a script stored in Object Storage

```hcl
{
  "display-name" = "Run Object Storage recovery script"
  steps = [
    {
      "display-name" = "Execute application recovery script"
      "error-mode"   = "STOP_ON_ERROR"
      "is-enabled"   = true
      "member-id"    = "ocid1.instance.oc1.iad."
      timeout         = 3600
      type            = "USER_DEFINED"
      "user-defined-step" = {
        "object-storage-script-location" = {
          bucket    = "phx-bucket"
          namespace = "idfwhcj05ugj"
          object    = "opsy.tf"
        }
        "run-as-user"            = "opc"
        "run-on-instance-id"     = "ocid1.instance.oc1.iad."
        "run-on-instance-region" = "us-ashburn-1"
        "script-command"         = "12345"
        "step-type"              = "RUN_OBJECTSTORE_SCRIPT"
      }
    }
  ]
  type = "USER_DEFINED"
}
```

This user-defined DR plan group adds a `RUN_OBJECTSTORE_SCRIPT` step. FSDR retrieves a script object from OCI Object Storage and runs it on the target compute instance.

Update the Object Storage fields:

- `bucket`: bucket that contains the script.
- `namespace`: Object Storage namespace.
- `object`: object name/path for the script.

### Group 3: Invoke an OCI Function

```hcl
{
  "display-name" = "Invoke regional validation function"
  steps = [
    {
      "display-name"      = "Validate application health"
      "error-mode"        = "STOP_ON_ERROR"
      "is-enabled"        = true
      "member-id"         = "ocid1.fnfunc.oc1.iad."
      timeout             = 3600
      type                = "USER_DEFINED"
      "type-display-name" = "User Defined - Invoke function"
      "user-defined-step" = {
        "function-id"     = "ocid1.fnfunc.oc1.iad."
        "function-region" = "us-ashburn-1"
        "request-body"    = "12345"
        "step-type"       = "INVOKE_FUNCTION"
      }
    }
  ]
  type = "USER_DEFINED"
}
```

This user-defined DR plan group adds an `INVOKE_FUNCTION` step. FSDR invokes the configured OCI Function and sends the provided `request-body`.

## Plan group ordering

The `plan_group_order` variable controls where each user-defined DR plan group is inserted in the existing DR plan.

```hcl
plan_group_order = jsonencode([
  {
    group_name   = "Import application secrets on primary compute"
    insert_after = "Autonomous Databases - Switchover"
  },
  {
    group_name   = "Run Object Storage recovery script"
    insert_after = "OSS"
  },
  {
    group_name   = "Invoke regional validation function"
    insert_after = "Function"
  }
])
```

Each entry contains:

- `group_name`: the `display-name` of a user-defined DR plan group from `user_defined_groups`.
- `insert_after`: the display name of an existing DR plan group after which the user-defined DR plan group should be inserted.

If `insert_after` is not found in the current DR plan, the OPSY script keeps the existing plan group sequence unchanged for that item. For best results, confirm the existing group names in the OCI Console or by using the OCI CLI before applying.

The operation is designed to be idempotent. Before inserting a configured user-defined DR plan group, the script removes any existing DR plan group with the same `display-name` from the in-memory plan group list. It then inserts the desired version at the configured location. This prevents duplicate groups when Terraform is applied multiple times and allows a changed group definition or order to replace the previous matching group cleanly.

## How `user_defined_plangroups.yaml` works

The OPSY YAML implements create, read, update, and delete behavior for the `user_defined_plangroups` resource.

### CREATE

During create, the script:

1. Copies OCI CLI credentials into `~/.oci/`.
2. Reads `user_defined_groups` and `plan_group_order` into temporary JSON files.
3. Gets the current DR plan with:

   ```bash
   oci disaster-recovery dr-plan get --dr-plan-id "${PLAN_ID}" --region "${REGION}"
   ```

4. Verifies the DR plan is `ACTIVE`.
5. Removes any existing DR plan groups with the same names as the configured user-defined DR plan groups from the in-memory plan model. This idempotency step prevents duplicate groups on repeated applies and ensures the latest configured group definition is used.
6. Inserts each configured user-defined DR plan group after the requested existing DR plan group.
7. Updates the DR plan using:

   ```bash
   oci disaster-recovery dr-plan update \
     --dr-plan-id "${PLAN_ID}" \
     --region "${REGION}" \
     --plan-groups "file://${PLAN_GROUPS_FILE}" \
     --force
   ```

8. Reads the plan again and verifies that the expected user-defined DR plan groups are present.

### READ

During read, the script compares the actual user-defined DR plan groups and their order in OCI against the Terraform configuration. If they differ, it returns updated values so Terraform can detect drift.

### UPDATE

During update, the script merges desired user-defined DR plan groups and steps with any existing matching groups in the DR plan, then reapplies the configured ordering.

### DELETE

During delete, the script removes only the user-defined DR plan groups listed in `user_defined_groups`. It does not delete the DR plan itself.

## Prerequisites

Before running this example, ensure that:

- OCI CLI is installed and available in the execution environment.
- `jq` is installed.
- The local OPSY provider package exists at the path configured in `opsy.tf`.
- The `opsyyamls` directory is available beside `opsy.tf`.
- OCI CLI credentials are available to the OPSY scripts as `config` and `key.pem`, because the YAML scripts copy these files into `~/.oci/`.
- The DR protection groups and DR plan already exist.
- The target DR plan is in `ACTIVE` lifecycle state.
- The user or principal running Terraform has permission to read and update FSDR DR plans, read DRPGs, run scripts on compute instances, access Object Storage scripts, and invoke OCI Functions as required by your configured steps.

## How to use this example

1. Update `opsy.tf` with your real values:
   - `primary_drpg_id`
   - `standby_drpg_id`
   - `primary_region`
   - `standby_region`
   - `plan_id`
   - `region`
   - compute instance OCIDs
   - function OCIDs
   - Object Storage bucket, namespace, and object names

2. Adjust `user_defined_groups` to match your required DR operations.

3. Adjust `plan_group_order` so each user-defined DR plan group is inserted after the correct existing DR plan group.

4. Initialize Terraform:

   ```bash
   pushd opsyyamls; zip -r linux_darwin_opsy_provider_v1.zip . ; mv linux_darwin_opsy_provider_v1.zip ../; popd
   terraform init
   ```

5. Review the plan:

   ```bash
   terraform plan
   ```

6. Apply the configuration:

   ```bash
   terraform apply
   ```

### Expected result after `terraform apply`

After a successful apply:

- Terraform completes both OPSY resources without errors.
- The `refresh_verify_triggers` resource has refreshed and verified any DR plans that required attention.
- The target DR plan remains in the standby DRPG region and includes the configured user-defined DR plan groups:
  - `Import application secrets on primary compute`
  - `Run Object Storage recovery script`
  - `Invoke regional validation function`
- Each user-defined DR plan group appears after the existing DR plan group configured in `plan_group_order`, provided that the `insert_after` group was found.
- The `user_defined_plangroups` Terraform output returns the updated DR plan data from the OPSY resource.

7. Verify the updated DR plan in the OCI Console or with the OCI CLI.

## Output

The example exposes the updated user-defined DR plan group result:

```hcl
output "user_defined_plangroups" {
  value       = jsondecode(opsy_seristack.user_defined_plangroups.output)
  description = "User-defined DR plan groups"
}
```

After a successful apply, this output contains the DR plan data returned by the OPSY resource.

## Limitations

This example focuses only on inserting, updating, verifying, and deleting user-defined DR plan groups in an existing FSDR DR plan. It does not:

- Create DR protection groups, DR plans, compute instances, Object Storage buckets, functions, or IAM policies.
- Validate the business logic inside your local scripts, Object Storage scripts, or OCI Functions.
- Run a switchover, failover, or full DR drill.
- Automatically discover the correct `insert_after` group names for your environment.
- Replace production change management, approval, backup, or rollback procedures.

## Notes and cautions

- FSDR plans are created and updated in the standby DRPG region.
- The sample `script-command` values are placeholders and should be replaced.
- `error-mode = "STOP_ON_ERROR"` means the DR plan should stop if the custom step fails.
- `timeout = 3600` sets the step timeout to one hour.
- The delete operation removes the configured user-defined groups from the DR plan, but it does not remove the DR plan.
- Always run `terraform plan` and validate the generated changes before applying updates to production DR plans.
