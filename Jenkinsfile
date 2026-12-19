// Pipeline Jenkins - Spring Boot + Docker (projet dans le sous-dossier POV-JAVA)
pipeline {
    agent any

    tools {
        maven 'maven'          // même nom que dans Manage Jenkins > Tools
    }

    environment {
        IMAGE_NAME     = 'lachgar/pos'
        CONTAINER_NAME = 'test-pos'
    }

    stages {
        stage('Git Clone') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                dir('POV-JAVA') {
                    bat 'mvn clean install'
                }
            }
            post {
                always {
                    junit testResults: 'POV-JAVA/target/surefire-reports/*.xml', allowEmptyResults: true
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
                // Supprime l'ancien conteneur s'il existe (sans faire échouer le build)
                bat "docker rm -f ${CONTAINER_NAME} || exit /b 0"
                bat "docker run --name ${CONTAINER_NAME} -d -p 8585:8282 ${IMAGE_NAME}"
            }
        }

        stage('Verify') {
            steps {
                // Attend ~20 s le démarrage de Spring Boot, puis appelle l'application
                bat 'ping -n 21 127.0.0.1 > nul'
                bat 'curl.exe -s http://localhost:8585/'
            }
        }
    }

    post {
        success { echo 'Pipeline termine : application disponible sur http://localhost:8585' }
        failure { echo 'Pipeline en echec : consulter la Console Output du build' }
    }
}
