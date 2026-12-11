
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

                    if (!credentials?.client_id ||
                        !credentials?.username ||
                        !credentials?.jwt_key) {

                        error("Salesforce credential IDs are missing")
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


                    // PMD Configuration

                    env.PMD_RULESET =
                        globalConfig.pmd_ruleset

                    env.PMD_REPORT =
                        globalConfig.pmd_report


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

                    env.CLIENT_ID_CREDENTIAL =
                        credentials.client_id

                    env.USERNAME_CREDENTIAL =
                        credentials.username

                    env.JWT_KEY_CREDENTIAL =
                        credentials.jwt_key

                    echo "YAML configuration loaded successfully"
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
                PMD Ruleset      : ${env.PMD_RULESET}
                PMD Report       : ${env.PMD_REPORT}
                Auto Deployment  : ${env.AUTO_DEPLOYMENT}

                ========================================
                """
            }
        }


        // Stage 6: Verify Salesforce CLI
        stage('Verify Salesforce CLI') {
            steps {
                bat 'sf --version'
            }
        }


        // Stage 7: Salesforce JWT Authentication
        stage('Salesforce JWT Authentication') {
            steps {

                withCredentials([

                    string(
                        credentialsId: env.CLIENT_ID_CREDENTIAL,
                        variable: 'SF_CLIENT_ID'
                    ),

                    string(
                        credentialsId: env.USERNAME_CREDENTIAL,
                        variable: 'SF_USERNAME'
                    ),

                    file(
                        credentialsId: env.JWT_KEY_CREDENTIAL,
                        variable: 'SF_JWT_KEY'
                    )

                ]) {

                    bat '''
                    @echo off

                    sf org login jwt ^
                        --client-id "%SF_CLIENT_ID%" ^
                        --jwt-key-file "%SF_JWT_KEY%" ^
                        --username "%SF_USERNAME%" ^
                        --instance-url "%INSTANCE_URL%" ^
                        --alias "%SF_ORG_ALIAS%"
                    '''

                    echo "Salesforce JWT authentication successful"
                }
            }
        }


        // Stage 8: Verify Salesforce Org Connection
        stage('Verify Salesforce Org Connection') {
            steps {

                bat '''
                @echo off

                sf data query ^
                    --query "SELECT Id, Name FROM Organization" ^
                    --target-org "%SF_ORG_ALIAS%"
                '''

                echo "Salesforce org connection verified"
            }
        }


        // Stage 9: Verify PMD Installation
        stage('Verify PMD Installation') {

            when {
                expression {
                    env.STATIC_CODE_ANALYSIS == 'true'
                }
            }

            steps {

                bat 'where pmd'

                bat 'pmd --version'

                echo "PMD installation verified"
            }
        }


        // Stage 10: PMD Static Code Analysis
        stage('PMD Static Code Analysis') {

            when {
                expression {
                    env.STATIC_CODE_ANALYSIS == 'true'
                }
            }

            steps {

                script {

                    if (!env.PMD_RULESET || !env.PMD_REPORT) {
                        error("PMD configuration is missing in YAML")
                    }

                    if (!fileExists(env.PMD_RULESET)) {
                        error("PMD ruleset file not found")
                    }

                    if (!fileExists(env.SOURCE_DIR)) {
                        error("Salesforce source directory not found")
                    }

                    echo "Starting PMD Static Code Analysis"

                    // Remove reports from previous builds
                    dir('reports') {
                        deleteDir()
                    }

                    bat 'if not exist reports mkdir reports'

                    def pmdStatus = bat(
                        returnStatus: true,
                        script: '''
                        @echo off

                        pmd check ^
                            -d "%SOURCE_DIR%" ^
                            -R "%PMD_RULESET%" ^
                            -f xml ^
                            -r "%PMD_REPORT%" ^
                            --no-progress
                        '''
                    )

                    echo "PMD Exit Code: ${pmdStatus}"

                    if (pmdStatus == 0) {

                        echo "PMD analysis passed successfully"

                    } else if (pmdStatus == 4) {

                        error(
                            "PMD detected code violations. " +
                            "Check the archived PMD report."
                        )

                    } else {

                        error(
                            "PMD execution failed with exit code: " +
                            "${pmdStatus}"
                        )
                    }
                }
            }

            post {

                always {

                    archiveArtifacts(
                        artifacts: 'reports/pmd-report.xml',
                        allowEmptyArchive: true
                    )
                }
            }
        }
    }


    // Post Build Actions
    post {

        success {
            echo '========================================'
            echo 'Pipeline executed successfully'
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
        }
    }
}
