This module provides shared assets for Cloud Custodian (policies, templates, and helper scripts) and is now intended to be driven by Azure Pipelines instead of AWS CodeBuild.

Requirements
- An IAM assume role in each target AWS account created via `aws/modules/custodian-iam-assume-role` and trusted by your Azure pipeline's AWS principal.
- Azure pipeline variables for account configuration:
  - `CUSTODIAN_ACCOUNT_IDS`: Comma-separated AWS account IDs
  - `CUSTODIAN_ACCOUNT_NAMES`: Comma-separated account names
  - `CUSTODIAN_ACCOUNT_ENVIRONMENTS`: Comma-separated environment tags
  - `ENVIRONMENT_NAME`: Environment name for artifact pathing
- AWS credentials available to the pipeline job (env vars or service connection).

Azure Pipeline usage (snippet)
Add a toggleable stage that installs and runs Custodian using the scripts in this module:

```yaml
parameters:
  - name: EnableCustodianScan
    type: boolean
    default: true
  - name: CustodianTargetEnvironment
    type: string
    default: all

stages:
  - stage: Custodian_Scan
    displayName: "Custodian scan"
    condition: and(succeeded(), eq(${{ parameters.EnableCustodianScan }}, true))
    jobs:
      - job: RunCustodian
        pool:
          vmImage: 'ubuntu-latest'
        steps:
          - checkout: self
          - task: UsePythonVersion@0
            inputs:
              versionSpec: '3.x'
              addToPath: true
          - script: |
              chmod +x aws/modules/custodian/c7n/scripts/install_custodian.sh
              aws/modules/custodian/c7n/scripts/install_custodian.sh
            displayName: "Install c7n, c7n-org, c7n-mailer"
          - script: |
              chmod +x aws/modules/custodian/c7n/scripts/run_custodian.sh
              export PIPELINE_START_TIME=$(date +%s000)
              aws/modules/custodian/c7n/scripts/run_custodian.sh
            displayName: "Run custodian scan"
            env:
              AWS_ACCESS_KEY_ID: $(AWS_ACCESS_KEY_ID)
              AWS_SECRET_ACCESS_KEY: $(AWS_SECRET_ACCESS_KEY)
              AWS_SESSION_TOKEN: $(AWS_SESSION_TOKEN)
              AWS_DEFAULT_REGION: $(AWS_DEFAULT_REGION)
              ENVIRONMENT: $(ENVIRONMENT_NAME)
              TARGET_ENVIRONMENT: ${{ parameters.CustodianTargetEnvironment }}
              CUSTODIAN_ACCOUNT_IDS: $(CUSTODIAN_ACCOUNT_IDS)
              CUSTODIAN_ACCOUNT_NAMES: $(CUSTODIAN_ACCOUNT_NAMES)
              CUSTODIAN_ACCOUNT_ENVIRONMENTS: $(CUSTODIAN_ACCOUNT_ENVIRONMENTS)
```

Notes
- Account configuration is generated automatically from pipeline variables; no S3 or static files needed.
- If using an external policies repository, set `EXTERNAL_POLICIES=true` and export `PIPELINE_EXTERNAL_POLICIES_DIR` to the checkout path before running the script.
- IAM policies named `iam_*.yml` are deployed in `us-east-1` by the run script.
- Results are published as Azure artifacts (`custodian-outputs`); S3 upload is disabled by default.
