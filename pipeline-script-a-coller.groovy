// À coller dans : job > Configure > Pipeline > "Pipeline script"
// Remplacer VOTRE_PSEUDO par votre identifiant GitHub (et la branche si besoin).
pipeline {
    agent any

    tools {
        maven 'maven'
    }

    environment {
        IMAGE_NAME     = 'lachgar/pos'
        CONTAINER_NAME = 'test-pos'
    }

    stages {
        stage('Git Clone') {
            steps {
                script {
                    checkout([$class: 'GitSCM',
                        branches: [[name: 'main']],
                        userRemoteConfigs: [[url: 'https://github.com/VOTRE_PSEUDO/first_test_jenkis.git']]
                    ])
                }
            }
        }

        stage('Build') {
            steps {
                dir('POV-JAVA') {
                    bat 'mvn clean install'
                }
            }
        }

        stage('Create Docker Image') {
            steps {
                dir('POV-JAVA') {
                    bat "docker build -t ${IMAGE_NAME} ."
                }
            }
        }

        stage('Run') {
            steps {
                bat "docker rm -f ${CONTAINER_NAME} || exit /b 0"
                bat "docker run --name ${CONTAINER_NAME} -d -p 8585:8282 ${IMAGE_NAME}"
            }
        }
    }
}
