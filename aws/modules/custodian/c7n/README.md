# c7n-implementation

## Overview

Cloud Custodian is a very powerful rules engine for managing security and resources on the public cloud (AWS, GCP and Azure).
Might be used to check compliance and to manage existing resources based on predefined filters.

A common use cases of this tool are:
  - Encryption (remove non encrypted ebs, enforce s3 object encryption ...)
  - Unused resources (terminate unused resources)
  - Cost saving (schedule off-hours, remove old snapshots...)
  - Tag and SG compliance (remove sg rules allowing traffic from everywhere on specific ports, enforce tags ...)

## Quick install

### On your local system

#### Via direnv/asdf integration

Change to the module directory and load direnv environment:

```shell
cd aws/modules/custodian/c7n
direnv allow
```

#### Manually

Install `python3-venv`:

```shell
sudo apt-get install python3-venv
```

Set up and activate virtual environment:

```shell
python3 -m venv custodian
source custodian/bin/activate
```

You may need to install `wheel` before `c7n`:

```shell
pip3 install wheel
pip3 install c7n
```

### Using CircleCi

```yaml
version: 2.1
jobs:
  builds:
    docker:
      - image: circleci/python:latest
    working_directory: ~/repo
    steps:
      - checkout:
          path: ~/repo
      - run:
          name: "Export PATH"
          command: |
            echo 'export PATH="${HOME}/.local/bin:${PATH}"' >> $BASH_ENV
      - run:
          name: "Install Custodian"
          command: |
            pip3 install -q --user c7n
            pip3 install -q --user c7n-mailer
      - run:
          name: "Custodian version"
          command: |
            custodian version
      - run:
          name: "Validate policies"
          command: |
            custodian validate policies/*.yml
workflows:
  version: 2
  workflow:
    jobs:
      - builds
```

You could add/change commands on your build spec as needed.


## Quick test

You need a default or custom AWS profile configured. For this example I will use an existing myprofile profile already configured on my aws cli.

### Create simple policy
In this example we will check for security groups allowing worldwide http connections and scan for non encrypted buckets

On your working directory, create a YAML file with the following content:

```yaml
policies:
    - name: check-open-http
      resource: security-group
      filters:
        - or:
              - type: ingress
                FromPort: 80
                Cidr:
                  value: "0.0.0.0/0"
              - type: ingress
                FromPort: 80
                CidrV6:
                  value: "::/0"
    - name: s3-bucket-encryption-off
      resource: s3
      filters:
        - type: bucket-encryption
          state: False
```

We could also add actions to remediate this vulnerability by adding action section for each policy:
```yaml
policies:
    - name: check-open-http
      resource: security-group
      filters:
        - or:
              - type: ingress
                FromPort: 80
                Cidr:
                  value: "0.0.0.0/0"
              - type: ingress
                FromPort: 80
                CidrV6:
                  value: "::/0"
      actions:
        - type: remove-permissions
          ingress: matched
```

### Validate the policy

Run Custodian command to validate the policy, for example:

```shell
custodian validate my_policy.yml
```

Custodian can also generate a JSON schema that can be used for validating the policies in IDEs. The latest schema is
bundled here as `custodian-schema.json`, it was generated using the following command:

```shell
custodian schema --json > custodian-schema.json
```

### Evaluate the policy

The following command will initiate a scan on `eu-west-1` using aws cli profile `myprofile`, policy `quick_test.yml` and output the result to `./output-quick-test`
```shell
custodian run -r eu-west-1 --profile myprofile -c quick_test.yml -s output-quick-test
2019-06-12 08:44:02,772: custodian.policy:INFO policy: check-open-http resource:security-group region:eu-west-1 count:0 time:0.67
2019-06-12 08:44:08,649: custodian.policy:INFO policy: s3-bucket-encryption-off resource:s3 region:eu-west-1 count:1 time:5.88
```

Subfolder to output-quick-test will be created  for each policy name defined:
```
output-quick-test/
├── check-open-http
│   ├── custodian-run.log
│   ├── metadata.json
│   └── resources.json
└── s3-bucket-encryption-off
    ├── custodian-run.log
    ├── metadata.json
    └── resources.json
```

* `custodian-run.log`: stdout logs
* `resources.json`: non compliant resources list in json format
* `metadata.json`: metadata of last execution used for caching purposes

## AWS setup to run c7n

We can use Cloud Custodian in three different way:

  1. Monitoring and alerting: Just a scan tool to monitor tags and sg compliance on our AWS accounts and send notification to the concerned team.
  2. Resource management and compliance enforcement: make actions based on filters on supported resources, like delete unused and non encrypted ebs volumes or enforce encryption on s3 objects...
  3. Combined: both monitoring and resource management.

Depending on the use case we choose we need to define an IAM user with enough privileges.

### Setup IAM user

An IAM user with CLI access only is enough for Cloud Custodian to perform its scans, however iam policy attached to the user will depend on the use case

#### Use c7n for monitoring only

This will require a read only policy on AWS services to monitor.
Example: for ec2 and security groups a readonly access on ec2 is more than enough.

#### Use c7n for monitoring and alerting

In this case we need permission for monitoring and access to the services that will be used to notify teams.
We could use SNS for this but the email will be sent in base64 format and we need to decode it.

We could use SES and SQS to send email, this approach will require a verified email origin address configured on SES and an SQS queue, Cloud Custodian IAM role must be allowed to read and write to
SQS and SES services.

To run a policy that triggers an email to your inbox using SES we need to install c7n-mailer:

Install the mailer on your laptop (if you are not running as a Docker container
    or use `pip install c7n-mailer`.
In your text editor, create a `mailer.yml` file to hold your mailer config.
In the AWS console, create a new standard SQS queue (quick create is fine). Copy the queue URL to `queue_url` in `mailer.yml`.
In AWS, locate or create a role that has read access to the queue. Grab the role ARN and set it as role in `mailer.yml`.

There are different notification endpoints options, you can combine both.

Email:

Make sure your email address is verified in SES, and set it as from_address in mailer.yml. By default, SES is in sandbox mode where you must verify every
individual recipient of emails. If need be, make an AWS support ticket to be taken out of SES sandbox mode.

Your `mailer.yml` should now look something like this:

```yaml
queue_url: https://sqs.us-east-1.amazonaws.com/1234567890/c7n-mailer-test
role: arn:aws:iam::123456790:role/c7n-mailer-test
from_address: you@example.com
```

For more information please refer to the official documentation:
https://github.com/cloud-custodian/cloud-custodian/tree/master/tools/c7n_mailer

#### Use c7n for resource management and compliance enforcement

IAM user used by CloudCustodian requires permissions to change the setup of non-compliant services.
Example: to revoke a rule on a given insecure security group rule the IAM user requires `ec2:RevokeSecurityGroupIngress` permission
to address the vulnerability
