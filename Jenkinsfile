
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

        // Stage 1: Build Information
        stage('Build Information') {
            steps {
                echo "Job Name: ${env.JOB_NAME}"
                echo "Build Number: ${env.BUILD_NUMBER}"
                echo "Workspace: ${env.WORKSPACE}"
            }
        }


        // Stage 2: Checkout Source Code
        stage('Checkout Source Code') {
            steps {
                script {

                    def scmVars = checkout scm

                    def branch = env.BRANCH_NAME ?:
                                 scmVars.GIT_BRANCH

                    if (!branch) {
                        error("Unable to identify the Git branch")
                    }

                    env.CURRENT_BRANCH = branch
                        .replaceFirst('^refs/remotes/origin/', '')
                        .replaceFirst('^refs/heads/', '')
                        .replaceFirst('^origin/', '')

                    echo "Git Branch: ${scmVars.GIT_BRANCH}"
                    echo "Current Branch: ${env.CURRENT_BRANCH}"
                    echo "Git Commit: ${scmVars.GIT_COMMIT}"
                }
            }
        }


        // Stage 3: Verify Project Files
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


        // Stage 4: Read YAML Configuration
        stage('Read YAML Configuration') {
            steps {
                script {

                    def config = readYaml file: env.CONFIG_FILE

                    def globalConfig = config.global

                    def branchConfig =
                        config.org_specific[env.CURRENT_BRANCH]

                    if (branchConfig == null) {
                        error(
                            "Configuration not found for branch: " +
                            "${env.CURRENT_BRANCH}"
                        )
                    }

                    def settings = branchConfig.settings
                    def credentials = branchConfig.credentials

                    if (!credentials) {
                        error("Credentials configuration not found")
                    }

                    if (!credentials.client_id ||
                        !credentials.username ||
                        !credentials.jwt_key) {
                        error("Required credential IDs are missing")
                    }


                    // Global Configuration
                    env.PROJECT_NAME =
                        globalConfig.project_name

                    env.SOURCE_DIR =
                        globalConfig.source_dir

                    env.MANIFEST_PATH =
                        globalConfig.manifest_path

                    env.API_VERSION =
                        globalConfig.api_version.toString()

                    env.DEPLOY_TIMEOUT =
                        globalConfig.timeout.toString()


                    // Branch-Specific Configuration
                    env.SF_ORG_ALIAS =
                        settings.sfdc_org_alias

                    env.INSTANCE_URL =
                        settings.instance_url

                    env.TEST_LEVEL =
                        settings.test_level

                    env.TEST_CLASSES =
                        (settings.test_classes ?: []).join(',')

                    env.STATIC_CODE_ANALYSIS =
                        settings.static_code_analysis.toString()

                    env.AUTO_DEPLOYMENT =
                        settings.auto_deployment.toString()


                    // Jenkins Credential References
                    env.SF_CLIENT_ID_CRED =
                        credentials.client_id

                    env.SF_USERNAME_CRED =
                        credentials.username

                    env.SF_JWT_KEY_CRED =
                        credentials.jwt_key

                    echo "YAML configuration loaded successfully"
                    echo "Credential references loaded successfully"
                }
            }
        }


        // Stage 5: Display Configuration
        stage('Display Configuration') {
            steps {
                echo """
                ========================================
                SALESFORCE PIPELINE CONFIGURATION
                ========================================

                Project Name     : ${env.PROJECT_NAME}
                Branch           : ${env.CURRENT_BRANCH}
                Source Directory : ${env.SOURCE_DIR}
                Manifest Path    : ${env.MANIFEST_PATH}
                API Version      : ${env.API_VERSION}
                Timeout          : ${env.DEPLOY_TIMEOUT}
                Salesforce Org   : ${env.SF_ORG_ALIAS}
                Instance URL     : ${env.INSTANCE_URL}
                Test Level       : ${env.TEST_LEVEL}
                Test Classes     : ${env.TEST_CLASSES}
                PMD Enabled      : ${env.STATIC_CODE_ANALYSIS}
                Auto Deployment  : ${env.AUTO_DEPLOYMENT}

                ========================================
                JENKINS CREDENTIAL REFERENCES
                ========================================

                Client ID Reference : ${env.SF_CLIENT_ID_CRED}
                Username Reference  : ${env.SF_USERNAME_CRED}
                JWT Key Reference   : ${env.SF_JWT_KEY_CRED}

                ========================================
                """
            }
        }


        // Stage 6: Verify Salesforce CLI
        stage('Verify Salesforce CLI') {
            steps {

                bat 'sf --version'

                echo "Salesforce CLI verification successful"
            }
        }


        // Stage 7: Salesforce JWT Authentication
        stage('Salesforce JWT Authentication') {
            steps {

                echo "Authenticating with Salesforce..."

                withCredentials([

                    string(
                        credentialsId: env.SF_CLIENT_ID_CRED,
                        variable: 'SF_CLIENT_ID'
                    ),

                    string(
                        credentialsId: env.SF_USERNAME_CRED,
                        variable: 'SF_USERNAME'
                    ),

                    file(
                        credentialsId: env.SF_JWT_KEY_CRED,
                        variable: 'SF_JWT_KEY'
                    )

                ]) {

                    bat '''
                        @echo off

                        sf org login jwt ^
                            --client-id "%SF_CLIENT_ID%" ^
                            --username "%SF_USERNAME%" ^
                            --jwt-key-file "%SF_JWT_KEY%" ^
                            --instance-url "%INSTANCE_URL%" ^
                            --alias "%SF_ORG_ALIAS%"
                    '''
                }

                echo "Salesforce JWT authentication successful"
            }
        }


        // Stage 8: Verify Salesforce Org Connection
        stage('Verify Salesforce Org Connection') {
            steps {

                echo "Verifying Salesforce org connection..."

                bat '''
                    @echo off

                    sf data query ^
                        --query "SELECT Id, Name FROM Organization" ^
                        --target-org "%SF_ORG_ALIAS%"
                '''

                echo "Salesforce org connection verified"
            }
        }
    }


    // Post Build Actions
    post {

        success {
            echo '========================================'
            echo 'Pipeline executed successfully'
            echo 'Salesforce authentication completed'
            echo '========================================'
        }

        failure {
            echo '========================================'
            echo 'Pipeline execution failed'
            echo 'Check Console Output for error details'
            echo '========================================'
        }

        always {
            echo "Build completed: ${env.BUILD_NUMBER}"
            echo "Git Branch: ${env.CURRENT_BRANCH}"
        }
    }
}
