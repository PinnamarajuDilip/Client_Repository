
pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        CONFIG_FILE = 'pipeline/pipeline_config.yml'
    }

    stages {

        stage('Build Information') {
            steps {
                echo "Job Name: ${env.JOB_NAME}"
                echo "Build Number: ${env.BUILD_NUMBER}"
                echo "Workspace: ${env.WORKSPACE}"
            }
        }

        stage('Checkout Source Code') {
            steps {
                checkout scm

                script {
                    env.CURRENT_BRANCH = env.BRANCH_NAME ?:
                        bat(
                            script: '@git rev-parse --abbrev-ref HEAD',
                            returnStdout: true
                        ).trim()

                    if (env.CURRENT_BRANCH == 'HEAD') {
                        env.CURRENT_BRANCH =
                            env.GIT_BRANCH.replaceFirst('^origin/', '')
                    }

                    echo "Current Branch: ${env.CURRENT_BRANCH}"
                }
            }
        }

        stage('Verify Project Files') {
            steps {
                script {
                    if (!fileExists(env.CONFIG_FILE)) {
                        error("YAML configuration file not found")
                    }

                    if (!fileExists('sfdx-project.json')) {
                        error("Salesforce project file not found")
                    }

                    echo "Required project files are available"
                }
            }
        }

        stage('Read YAML Configuration') {
            steps {
                script {
                    def config = readYaml file: env.CONFIG_FILE

                    def globalConfig = config.global
                    def branchConfig =
                        config.org_specific[env.CURRENT_BRANCH]

                    if (branchConfig == null) {
                        error("Configuration not found for branch: ${env.CURRENT_BRANCH}")
                    }

                    def settings = branchConfig.settings

                    env.PROJECT_NAME = globalConfig.project_name
                    env.SOURCE_DIR = globalConfig.source_dir
                    env.MANIFEST_PATH = globalConfig.manifest_path
                    env.API_VERSION = globalConfig.api_version.toString()
                    env.DEPLOY_TIMEOUT = globalConfig.timeout.toString()

                    env.SF_ORG_ALIAS = settings.sfdc_org_alias
                    env.INSTANCE_URL = settings.instance_url
                    env.TEST_LEVEL = settings.test_level

                    env.TEST_CLASSES =
                        (settings.test_classes ?: []).join(',')

                    env.STATIC_CODE_ANALYSIS =
                        settings.static_code_analysis.toString()

                    env.AUTO_DEPLOYMENT =
                        settings.auto_deployment.toString()

                    echo "YAML configuration loaded successfully"
                }
            }
        }

        stage('Display Configuration') {
            steps {
                echo """
                ========================================
                SALESFORCE PIPELINE CONFIGURATION
                ========================================
                Project Name    : ${env.PROJECT_NAME}
                Branch          : ${env.CURRENT_BRANCH}
                Source Directory: ${env.SOURCE_DIR}
                Manifest Path   : ${env.MANIFEST_PATH}
                API Version     : ${env.API_VERSION}
                Timeout         : ${env.DEPLOY_TIMEOUT}
                Salesforce Org  : ${env.SF_ORG_ALIAS}
                Instance URL    : ${env.INSTANCE_URL}
                Test Level      : ${env.TEST_LEVEL}
                Test Classes    : ${env.TEST_CLASSES}
                PMD Enabled     : ${env.STATIC_CODE_ANALYSIS}
                Auto Deployment : ${env.AUTO_DEPLOYMENT}
                ========================================
                """
            }
        }

        stage('Verify Salesforce CLI') {
            steps {
                bat 'sf --version'
            }
        }
    }

    post {
        success {
            echo 'Pipeline executed successfully'
        }

        failure {
            echo 'Pipeline execution failed'
        }

        always {
            echo "Build completed: ${env.BUILD_NUMBER}"
        }
    }
}
