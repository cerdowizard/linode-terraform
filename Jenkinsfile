pipeline {
  agent any

  environment {
    DO_TOKEN = credentials('do-token')
  }

  options {
    timestamps()
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Verify tools') {
      steps {
        sh '''
          set -e
          git --version
          packer version
          terraform version
          curl --version
        '''
      }
    }

    stage('Build golden image') {
      steps {
        dir('packer') {
          sh '''
            set -euo pipefail
            export PKR_VAR_do_token="$DO_TOKEN"

            packer init .
            packer build -machine-readable . | tee packer.log
          '''
        }
      }
    }

    stage('Extract image ID') {
      steps {
        dir('packer') {
          script {
            env.IMAGE_ID = sh(
              script: "awk -F, '/artifact,0,id/ {print \\$6}' packer.log | tail -n1",
              returnStdout: true
            ).trim()

            if (!env.IMAGE_ID) {
              error("Failed to extract image ID from packer output")
            }

            echo "Golden image ID: ${env.IMAGE_ID}"
          }
        }
      }
    }

    stage('Terraform apply') {
      steps {
        dir('terraform') {
          sh '''
            set -euo pipefail
            export TF_VAR_digitalocean_token="$DO_TOKEN"
            export TF_VAR_golden_image="$IMAGE_ID"

            terraform init
            terraform apply -auto-approve
          '''
        }
      }
    }

    stage('Smoke test') {
      steps {
        dir('terraform') {
          script {
            env.NODE_IP = sh(
              script: "terraform output -raw ip",
              returnStdout: true
            ).trim()
          }
        }

        sh '''
          set -euo pipefail
          echo "Testing ${NODE_IP}"

          for i in $(seq 1 30); do
            if curl -fsS "http://${NODE_IP}" > /dev/null; then
              echo "App is up"
              exit 0
            fi
            sleep 10
          done

          echo "App failed to start in time"
          exit 1
        '''
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'packer/packer.log', allowEmptyArchive: true
    }
  }
}