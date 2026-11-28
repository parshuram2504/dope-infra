# dope-infra
dope web host infrastructure

## Jenkins pipeline

Create a Jenkins Pipeline or Multibranch Pipeline job for this repository and use
the root-level `Jenkinsfile`. The Jenkins agent needs Terraform installed and
AWS credentials with permissions for the resources in this configuration. Use
an instance role or Jenkins' AWS credentials integration; do not put credentials
in the repository.

The job can independently toggle the NAT gateway, EKS, and jump host. EKS
requires the NAT gateway because its nodes run in private subnets. The jump
host AMI ID and instance type are configurable per build. Unchecking
`ENABLE_RESOURCES` destroys all Terraform-managed resources; the build will
proceed only if `CONFIRM_DESTROY` is set to `DESTROY`.

Terraform's default local backend writes `terraform.tfstate` to the repository
root in the Jenkins workspace (`$WORKSPACE/terraform.tfstate`). The pipeline
archives this file after each build, so it appears under that build's
**Artifacts**. Restrict Jenkins artifact access: Terraform state can contain
sensitive infrastructure data. Archiving does not make the state available to
later builds; use a remote Terraform backend for reliable state persistence
across workspace cleanup or agent changes.
