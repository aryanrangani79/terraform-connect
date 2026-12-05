# Day 16: Import, Drift Detection and Environment Promotion

**Status: reference only.** This project is plan-only. None of the commands in the
import section have been run, and nobody should run them against the shared state
without an approved change.

## 1. Resource ownership in this project

| Class | Examples | How Terraform treats it |
|---|---|---|
| Existing, referenced | Connect instance, `ar_Cards_Queue`, `ar_Fraud_Queue`, `ar_Card_Routing`, `ar_Bank_Business_Hours`, the bank flows | Read through data sources. Not managed. |
| Planned (in code, not in AWS) | Prefixed Lambdas, roles, KMS key, SNS topic, flows, routing profiles, users | Appear in `terraform plan`. Nothing is deployed. |
| Deployed | None | |

## 2. Terraform import

Import connects an existing AWS resource to a Terraform resource block so that
Terraform manages it from then on. It changes shared state, so it needs approval.

### Safe procedure

1. Confirm the resource is yours (tag `user = aryan_rangani`, name prefix `ar_`).
2. Write a `resource` block whose arguments match the live resource exactly.
3. Add an `import { to = ..., id = ... }` block in the **root** module.
4. Run `terraform plan`. The plan shows the import and any difference between
   the code and the live resource. Fix the code until the plan shows no changes
   other than the import itself.
5. An authorised person applies the plan. Import happens at apply time.
6. Remove the `import` block and run `terraform plan` again. It must show
   `No changes`.

`terraform plan -generate-config-out=generated.tf` can draft the resource block
for step 2. Review it before using it.

### Import IDs for the existing bank resources (reference only)

The ID format for Connect resources is `instance_id:resource_id`.
Instance: `10cbce69-375a-4650-b14c-9b53be745e5a`.

| Resource | Terraform type | ID |
|---|---|---|
| `ar_Cards_Queue` | `aws_connect_queue` | `10cbce69-375a-4650-b14c-9b53be745e5a:220bacaa-2e61-4b59-b3e6-77bc9867238b` |
| `ar_Fraud_Queue` | `aws_connect_queue` | `10cbce69-375a-4650-b14c-9b53be745e5a:3574601b-cffb-41db-8775-e84288dd8e82` |
| `ar_Card_Routing` | `aws_connect_routing_profile` | `10cbce69-375a-4650-b14c-9b53be745e5a:92108205-d883-4683-8a57-51b64218eb72` |
| `ar_Bank_Agent_Security` | `aws_connect_security_profile` | `10cbce69-375a-4650-b14c-9b53be745e5a:d62e44c4-0c1c-45db-be94-cc0bcd15a36f` |
| `ar_Bank_Business_Hours` | `aws_connect_hours_of_operation` | `10cbce69-375a-4650-b14c-9b53be745e5a:32686de7-1777-47ab-ac91-740253eee5b8` |
| `ar_transfer_to_cards` | `aws_connect_quick_connect` | `10cbce69-375a-4650-b14c-9b53be745e5a:8a56ed57-be3b-4ff0-826e-a83e2a564f8e` |
| `ar_transfer_to_fraud` | `aws_connect_quick_connect` | `10cbce69-375a-4650-b14c-9b53be745e5a:addd408a-587f-4184-a47a-d3e7a5158647` |
| `ar_bank_customer_queue_flow` | `aws_connect_contact_flow` | `10cbce69-375a-4650-b14c-9b53be745e5a:1ac76edb-391a-4487-83e9-98b886fb66c4` |
| `ar_bank_agent_whisper_flow` | `aws_connect_contact_flow` | `10cbce69-375a-4650-b14c-9b53be745e5a:b5e4d1c7-6639-46d4-9f13-023c833cc65c` |
| `ar_Bank_Queue_Transfer_Cards_Flow` | `aws_connect_contact_flow` | `10cbce69-375a-4650-b14c-9b53be745e5a:416ae9d3-f6dd-4e00-bd62-8c4c3a49e79c` |
| `ar_Bank_Queue_Transfer_Fraud_Flow` | `aws_connect_contact_flow` | `10cbce69-375a-4650-b14c-9b53be745e5a:a2f384c0-a238-4df0-940e-bb746ac909a4` |
| `ar_practice` | `aws_connect_contact_flow` | `10cbce69-375a-4650-b14c-9b53be745e5a:c2c6a31d-41a1-40a2-9549-92eb6abbaff4` |
| `bankagent1` | `aws_connect_user` | `10cbce69-375a-4650-b14c-9b53be745e5a:d9d26db8-1167-419a-8e09-65aed2e8da2e` |
| `ar_connect_lambda` | `aws_lambda_function` | `ar_connect_lambda` |

Example of the config-driven form (reference only):

    import {
      to = aws_connect_queue.cards
      id = "10cbce69-375a-4650-b14c-9b53be745e5a:220bacaa-2e61-4b59-b3e6-77bc9867238b"
    }

The equivalent CLI form is `terraform import <address> <id>`. Prefer the
config-driven form, because it is reviewed in a plan before it touches state.

### Not to import

- The shared Connect instance and the company call-recording bucket and key.
- Anything without the `user = aryan_rangani` tag or an `ar_` prefix, including the
  `ar_movie_*` and `ar_appointment_*` resources, which belong to other work.

## 3. Drift detection

Drift is any difference between Terraform state and what exists in AWS, usually
caused by console edits.

| Check | Command | Meaning |
|---|---|---|
| Is anything different? | `terraform plan -detailed-exitcode -var-file=environments/dev.tfvars` | Exit 0 = none, exit 2 = changes, exit 1 = error |
| What drifted in AWS? | `terraform plan -refresh-only -var-file=environments/dev.tfvars` | Shows live changes without proposing code changes |
| Are there unmanaged resources? | `aws resourcegroupstaggingapi get-resources --region us-east-1 --tag-filters Key=user,Values=aryan_rangani` | Compare the ARNs with `terraform state list` |

Handling drift: decide whether the console change was intended. If yes, update
the Terraform code to match. If no, the next approved apply reverts it.

Today there is nothing to drift: no planned resource has been deployed.

A scheduled drift check (a second workflow running the first command nightly)
is a possible future step. It is not enabled.

## 4. Environment promotion: dev to QA

Dev and QA run the same code with different inputs.

| Item | Dev | QA |
|---|---|---|
| Variables | `environments/dev.tfvars` | `environments/qa.tfvars` |
| State key | `ar-connect/terraform.tfstate` | `ar-connect/qa/terraform.tfstate` |
| Name prefix | `ar_bank_dev` | `ar_bank_qa` |

Promotion steps:

1. Change code on a branch and run `terraform fmt -check`, `validate` and a dev
   plan (the plan-only workflow, environment `dev`).
2. Review the plan and merge to `main`.
3. Run the plan-only workflow with environment `qa` and compare it with the dev plan.
   The resources must be identical apart from names.
4. In a deploying project, an approver would apply dev first, test it, and then apply QA.
   That apply stage is not part of this project.

Promotion moves code, never state. Never copy a state file between environments.

## 5. Reconciliation checklist

- [ ] Resource is tagged and prefixed as ours.
- [ ] A backup of the state exists (bucket versioning on).
- [ ] The plan shows only the intended import and no changes or destroys.
- [ ] An approver has reviewed the plan.
- [ ] After the change, a new plan shows `No changes`.
