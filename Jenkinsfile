pipeline {
  agent any

  options {
    disableConcurrentBuilds()
    timestamps()
  }

  parameters {
    booleanParam(name: 'ENABLE_RESOURCES', defaultValue: true, description: 'Create or update the infrastructure; unchecking destroys all managed resources')
    booleanParam(name: 'ENABLE_NAT_GATEWAY', defaultValue: true, description: 'Create the NAT gateway and private-subnet egress route')
    booleanParam(name: 'ENABLE_EKS', defaultValue: true, description: 'Create the EKS cluster and node group (requires NAT)')
    booleanParam(name: 'ENABLE_JUMP_HOST', defaultValue: true, description: 'Create the jump EC2 instance and security group')
    string(name: 'EC2_AMI', defaultValue: 'ami-0cd977c8141478382', description: 'AMI ID for the jump host in the configured AWS region')
    string(name: 'EC2_INSTANCE_TYPE', defaultValue: 't2.micro', description: 'Instance type for the jump host')
    string(name: 'CONFIRM_DESTROY', defaultValue: '', description: 'Type DESTROY when ENABLE_RESOURCES is unchecked')
  }

  stages {
    stage('Validate parameters') {
      steps {
        script {
          if (params.ENABLE_RESOURCES && params.ENABLE_EKS && !params.ENABLE_NAT_GATEWAY) {
            error('ENABLE_EKS requires ENABLE_NAT_GATEWAY because the EKS nodes use private subnets.')
          }
          if (!params.ENABLE_RESOURCES && params.CONFIRM_DESTROY != 'DESTROY') {
            error('Destruction was not confirmed. Set CONFIRM_DESTROY to DESTROY to proceed.')
          }
          if (params.ENABLE_RESOURCES && (!params.EC2_AMI.trim() || !params.EC2_INSTANCE_TYPE.trim())) {
            error('EC2_AMI and EC2_INSTANCE_TYPE must not be empty.')
          }
        }
      }
    }

    stage('Terraform init') {
      steps {
        sh 'terraform init -input=false'
      }
    }

    stage('Apply infrastructure') {
      when {
        expression { params.ENABLE_RESOURCES }
      }
      steps {
        sh '''
          terraform apply -input=false -auto-approve \
            -var="enable_nat_gateway=${ENABLE_NAT_GATEWAY}" \
            -var="enable_eks=${ENABLE_EKS}" \
            -var="enable_jump_host=${ENABLE_JUMP_HOST}" \
            -var="jump_host_ami=${EC2_AMI}" \
            -var="jump_host_instance_type=${EC2_INSTANCE_TYPE}"
        '''
      }
    }

    stage('Destroy infrastructure') {
      when {
        expression { !params.ENABLE_RESOURCES }
      }
      steps {
        sh 'terraform destroy -input=false -auto-approve'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'terraform.tfstate', fingerprint: true, allowEmptyArchive: true
      deleteDir()
    }
  }
}