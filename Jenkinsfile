pipeline {
  agent any

  options {
    disableConcurrentBuilds()
    timestamps()
  }

  parameters {
    booleanParam(name: 'ENABLE_RESOURCES', defaultValue: true, description: 'Create or update the infrastructure; unchecking destroys all managed resources')
    string(name: 'TF_STATE_BUCKET', defaultValue: '', description: 'Globally unique S3 bucket name for Terraform state')
    booleanParam(name: 'CREATE_STATE_BUCKET', defaultValue: true, description: 'Create the state bucket if it does not exist; existing buckets are reused')
    booleanParam(name: 'ENABLE_NAT_GATEWAY', defaultValue: true, description: 'Create the NAT gateway and private-subnet egress route')
    booleanParam(name: 'ENABLE_JUMP_HOST', defaultValue: true, description: 'Create the jump EC2 instance and security group')
    booleanParam(name: 'ENABLE_EKS', defaultValue: true, description: 'Create or keep the EKS cluster and managed node groups')
    string(name: 'EKS_CLUSTER_VERSION', defaultValue: '1.37', description: 'Kubernetes version for the EKS cluster')
    string(name: 'EKS_PUBLIC_ACCESS_CIDRS', defaultValue: '0.0.0.0/0', description: 'Comma-separated CIDRs allowed to reach the public EKS API endpoint')
    string(name: 'EKS_CONSOLE_PRINCIPAL_ARN', defaultValue: 'arn:aws:iam::790954697386:root', description: 'IAM principal ARN that should have view access to the EKS cluster')
    string(name: 'EC2_AMI', defaultValue: 'ami-0cd977c8141478382', description: 'AMI ID for the jump host in the configured AWS region')
    string(name: 'EC2_INSTANCE_TYPE', defaultValue: 't2.micro', description: 'Instance type for the jump host')
    string(name: 'CONFIRM_DESTROY', defaultValue: '', description: 'Type DESTROY when ENABLE_RESOURCES is unchecked')
  }

  stages {
    stage('Validate parameters') {
      steps {
        script {
          if (!params.ENABLE_RESOURCES && params.CONFIRM_DESTROY != 'DESTROY') {
            error('Destruction was not confirmed. Set CONFIRM_DESTROY to DESTROY to proceed.')
          }
          if (!params.TF_STATE_BUCKET.trim()) {
            error('TF_STATE_BUCKET must be set to a globally unique S3 bucket name.')
          }
          if (params.ENABLE_RESOURCES && (!params.EC2_AMI.trim() || !params.EC2_INSTANCE_TYPE.trim())) {
            error('EC2_AMI and EC2_INSTANCE_TYPE must not be empty.')
          }
          if (params.ENABLE_RESOURCES && params.ENABLE_EKS && !params.EKS_PUBLIC_ACCESS_CIDRS.trim()) {
            error('EKS_PUBLIC_ACCESS_CIDRS must not be empty.')
          }
        }
      }
    }

    stage('Prepare Terraform state bucket') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding',
           credentialsId: 'terraform_actions']
        ]) {
          sh '''
            set -eu
            bucket_region="ap-south-1"
            state_key="dope-infra/terraform.tfstate"

            if aws s3api head-bucket --bucket "$TF_STATE_BUCKET" --region "$bucket_region" >/dev/null 2>&1; then
              echo "Using existing state bucket: $TF_STATE_BUCKET"
            else
              if [ "$ENABLE_RESOURCES" != "true" ]; then
                echo "Cannot destroy: the configured state bucket is missing or inaccessible." >&2
                exit 1
              fi
              if [ "$CREATE_STATE_BUCKET" != "true" ]; then
                echo "State bucket does not exist and CREATE_STATE_BUCKET is disabled." >&2
                exit 1
              fi

              aws s3api create-bucket \
                --bucket "$TF_STATE_BUCKET" \
                --region "$bucket_region" \
                --create-bucket-configuration LocationConstraint="$bucket_region"
            fi

            aws s3api put-public-access-block \
              --bucket "$TF_STATE_BUCKET" \
              --region "$bucket_region" \
              --public-access-block-configuration \
              BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
            aws s3api put-bucket-versioning \
              --bucket "$TF_STATE_BUCKET" \
              --region "$bucket_region" \
              --versioning-configuration Status=Enabled

            if [ "$ENABLE_RESOURCES" != "true" ] &&
              ! aws s3api head-object --bucket "$TF_STATE_BUCKET" --key "$state_key" --region "$bucket_region" >/dev/null; then
              echo "Cannot destroy: Terraform state was not found at s3://$TF_STATE_BUCKET/$state_key." >&2
              exit 1
            fi
          '''
        }
      }
    }

    stage('Terraform init') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding',
           credentialsId: 'terraform_actions']
        ]) {
          sh '''
            terraform init -input=false -migrate-state \
              -backend-config="bucket=${TF_STATE_BUCKET}" \
              -backend-config="key=dope-infra/terraform.tfstate" \
              -backend-config="region=ap-south-1" \
              -backend-config="encrypt=true" \
              -backend-config="use_lockfile=true"
          '''
        }
        script {
          env.TF_BACKEND_READY = 'true'
        }
      }
    }

    stage('Apply infrastructure') {
      when {
        expression { params.ENABLE_RESOURCES }
      }
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding',
           credentialsId: 'terraform_actions']
        ]) {
          sh '''
            eks_public_access_cidrs='['
            first_cidr=true
            old_ifs="$IFS"
            IFS=','
            for cidr in $EKS_PUBLIC_ACCESS_CIDRS; do
              cidr=$(printf '%s' "$cidr" | sed 's/^ *//;s/ *$//')
              [ -n "$cidr" ] || continue
              if [ "$first_cidr" != "true" ]; then
                eks_public_access_cidrs="${eks_public_access_cidrs},"
              fi
              cidr_value=$(printf '"%s"' "$cidr")
              eks_public_access_cidrs="${eks_public_access_cidrs}${cidr_value}"
              first_cidr=false
            done
            IFS="$old_ifs"
            eks_public_access_cidrs="${eks_public_access_cidrs}]"
            export TF_VAR_eks_public_access_cidrs="$eks_public_access_cidrs"
            export TF_VAR_console_principal_arn="$EKS_CONSOLE_PRINCIPAL_ARN"
            unset TF_VAR_eks_cluster_version
            if [ -n "$EKS_CLUSTER_VERSION" ]; then
              export TF_VAR_eks_cluster_version="$EKS_CLUSTER_VERSION"
            fi

            terraform apply -input=false -auto-approve \
              -var="enable_nat_gateway=${ENABLE_NAT_GATEWAY}" \
              -var="enable_jump_host=${ENABLE_JUMP_HOST}" \
              -var="enable_eks=${ENABLE_EKS}" \
              -var="jump_host_ami=${EC2_AMI}" \
              -var="jump_host_instance_type=${EC2_INSTANCE_TYPE}"
          '''
        }
      }
    }

    stage('Destroy infrastructure') {
      when {
        expression { !params.ENABLE_RESOURCES }
      }
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding',
           credentialsId: 'terraform_actions']
        ]) {
          sh 'terraform destroy -input=false -auto-approve'
        }
      }
    }
  }

  post {
    always {
      script {
        if (env.TF_BACKEND_READY == 'true') {
          withCredentials([
            [$class: 'AmazonWebServicesCredentialsBinding',
             credentialsId: 'terraform_actions']
          ]) {
            sh 'aws s3 cp "s3://${TF_STATE_BUCKET}/dope-infra/terraform.tfstate" terraform.tfstate --region ap-south-1'
            archiveArtifacts artifacts: 'terraform.tfstate', fingerprint: true
          }
        }
      }
    }
    cleanup {
      deleteDir()
    }
  }
}