# dope-infra
dope web host infrastructure

## Jenkins pipeline

Create a Jenkins Pipeline or Multibranch Pipeline job for this repository and use
the root-level `Jenkinsfile`. The Jenkins agent needs Terraform 1.10 or later, the AWS CLI, and
AWS credentials with permissions for the resources in this configuration. Use
an instance role or Jenkins' AWS credentials integration; do not put credentials
in the repository.

The job can independently toggle the NAT gateway, jump host, and EKS cluster.
The jump host AMI ID and instance type are configurable per build. Unchecking
`ENABLE_RESOURCES` destroys all Terraform-managed resources; the build will
proceed only if `CONFIRM_DESTROY` is set to `DESTROY`.

## Terraform modules

- `modules/network` creates the VPC, subnets, routing, internet gateway, and
  optional NAT gateway.
- `modules/jump_host` creates the optional jump-host security group and EC2
  instance.
- `modules/eks` creates the EKS cluster, KMS encryption key, cluster and node
  IAM roles, and managed node groups in private subnets.

The root configuration wires the modules together and retains the AWS provider
and S3 backend configuration. `moved` blocks in `main.tf` preserve existing
Terraform-managed resources when their addresses move into the modules.

The EKS public API endpoint is restricted by `eks_public_access_cidrs`. The
Jenkins parameter `EKS_PUBLIC_ACCESS_CIDRS` accepts comma-separated CIDRs and
defaults to `0.0.0.0/0`. Replace the default with your trusted public CIDR
before deployment. The endpoint remains privately accessible from the VPC,
and worker nodes run in the private subnets. `EKS_CLUSTER_VERSION` controls
the Kubernetes version; if it is blank, Terraform's configured default is used.
To grant Kubernetes resource-view access in the AWS console, set
`EKS_CONSOLE_PRINCIPAL_ARN` to the IAM role or user ARN used in the console.
Terraform creates an EKS access entry and associates the cluster-wide
`AmazonEKSAdminViewPolicy`. Leave the parameter blank to skip creating the
access entry. The Jenkins AWS identity must be permitted to create EKS access
entries and associate EKS access policies.

The pipeline uses the S3 backend in [backend.tf](./backend.tf), with the key
`dope-infra/terraform.tfstate` in `ap-south-1`. Set the `TF_STATE_BUCKET`
build parameter to a globally unique bucket name. `CREATE_STATE_BUCKET` defaults
to enabled: the job creates the bucket before Terraform runs if it is missing,
and reuses it if it already exists. The job enables S3 versioning and blocks
public access on the selected bucket. The Jenkins AWS identity needs permission
to check/create/configure the bucket and read/write the state and lock objects.

The state remains in S3 between builds. After Terraform initializes, the
pipeline also downloads the current state and archives it under that build's
**Artifacts**, then deletes the workspace. Restrict access to both S3 and
Jenkins artifacts: Terraform state can contain sensitive infrastructure data.

If resources were previously created using local state, migrate that state to
the configured S3 backend before running apply or destroy. The pipeline uses
`terraform init -migrate-state`, but a clean Jenkins workspace will not contain
the old state automatically. Do not apply or destroy existing resources with an
empty remote state.
