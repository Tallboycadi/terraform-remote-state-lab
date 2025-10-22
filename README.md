# Terraform Remote State & Locking Lab (AWS)

---

### ⚙️ **Project Highlights**

* 🧭 **Remote Backend (S3):** Centralized Terraform state file with encryption & versioning
* 🔒 **DynamoDB Locking:** Prevents simultaneous Terraform updates (state lock mechanism)
* 🌎 **Terraform State Management:** Demonstrates enterprise-grade IaC workflow
* 💾 **State Versioning:** Enabled S3 versioning for audit trail & rollback
* 🧱 **Modular Code Design:** Separate `main.tf`, `backend.tf`, `variables.tf`, `outputs.tf` for reusability
* 📸 **Proof-of-Work Screenshots:** Full CLI + AWS Console visuals included

---

This lab demonstrates how to configure **Terraform Remote State Storage** on **AWS S3** with **DynamoDB state locking**.
It ensures that Terraform state files are **secure**, **versioned**, and **protected from concurrent updates**—a best practice in DevOps environments.

---

## 🚀 Project Overview

**Goal:**
Use Terraform to manage infrastructure while storing the state file in an S3 bucket and using DynamoDB to lock state operations.

**Core Concepts:**

* Remote backend configuration with `S3`
* State locking with `DynamoDB`
* Versioning and encryption for state files
* Infrastructure as Code workflow using Terraform CLI

---

## 🧱 Project Structure

```
terraform-remote-state-lab/
│
├── backend.tf        # Remote backend configuration (S3 + DynamoDB)
├── main.tf           # AWS provider + demo S3 resource
├── variables.tf      # Region and naming variables
├── outputs.tf        # Output for bucket name
└── README.md         # Project documentation
```

---

## ⚙️ Prerequisites

* AWS Account with IAM permissions for S3 & DynamoDB
* AWS CLI installed and configured (`aws configure`)
* Terraform v1.6 or newer
* Visual Studio Code with the AWS Toolkit (optional)

---

## 🪜 Setup Steps

### 1️⃣ Create AWS Resources for Backend

```bash
aws s3api create-bucket --bucket clif-terraform-state --region us-east-1
aws s3api put-bucket-versioning --bucket clif-terraform-state --versioning-configuration Status=Enabled

aws dynamodb create-table \
  --table-name terraform-lock-table \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST
```

---

### 2️⃣ Configure the Backend

**`backend.tf`:**

```hcl
terraform {
  backend "s3" {
    bucket         = "clif-terraform-state"
    key            = "global/s3/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-lock-table"
    encrypt        = true
  }
}
```

Initialize backend:

```bash
terraform init
```

---

### 3️⃣ Add Demo Resource

**`main.tf`:**

```hcl
provider "aws" {
  region = var.region
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

resource "aws_s3_bucket" "demo" {
  bucket = "${var.project_prefix}-demo-${random_string.suffix.result}"
  tags = {
    Project = "terraform-remote-state-lab"
    Owner   = "Clif"
    Env     = "demo"
  }
}

resource "aws_s3_bucket_versioning" "demo" {
  bucket = aws_s3_bucket.demo.id
  versioning_configuration {
    status = "Enabled"
  }
}
```

---

### 4️⃣ Run Terraform

```bash
terraform validate
terraform plan
terraform apply -auto-approve
```

✅ **Observe During Apply**

* A lock item appears in DynamoDB (`terraform-lock-table`)
* A new state file appears in S3 (`global/s3/terraform.tfstate`)
* The output displays your demo bucket name

---

### 5️⃣ Verify

```bash
aws dynamodb list-tables
aws s3 ls
```

---

### 6️⃣ Clean Up

```bash
terraform destroy -auto-approve
```

> This removes only the demo bucket. Your backend (state bucket + lock table) remain for future projects.

---

## 🖼️ Proof of Work (Screenshots)

Screenshots are stored under `readme/screenshots/` and referenced below.

**Terraform CLI**

![Terraform Validate](readme/screenshots/terraform-validate.png)
*`terraform validate` — configuration syntax & providers are valid.*

![Terraform Plan](readme/screenshots/terraform-plan.png)
*`terraform plan` — shows **3 to add** (random string + S3 bucket + versioning) with no changes or destroys.*

![Terraform Apply](readme/screenshots/terraform-apply.png)
*`terraform apply` — successful apply with output `demo_bucket_name` and green summary.*

![Terraform Destroy](readme/screenshots/terraform-destroy.png)
*`terraform destroy` — clean teardown of demo resources; backend (S3 state + DynamoDB lock table) remains.*

![Terraform Init](readme/screenshots/terraform-init.png)
*`terraform init` — backend **s3** successfully configured; remote state enabled.*

**AWS Console**

![DynamoDB Lock](readme/screenshots/dynamodb-lock.png)
*DynamoDB `terraform-lock-table` shows a lock item **during apply**, proving state locking.*

![S3 State File](readme/screenshots/s3-state.png)
*S3 bucket `clif-terraform-state` contains `global/s3/terraform.tfstate` — remote state in place with versioning.*

---

## 🧾 Resume & Portfolio Description

**Project Title:** Terraform Remote State & Locking (AWS)
**Summary:** Configured a secure, production-style remote Terraform backend using AWS S3 for state storage and DynamoDB for state locking. Implemented encryption, versioning, and IAM best practices.
**Skills Demonstrated:** Terraform | AWS S3 | DynamoDB | Backend Configuration | Infrastructure as Code (IaC)

---

## 🙌 Author

**Cliffton C. Benford**
Cloud & DevOps Engineer in Training
GitHub: [@Tallboycadi](https://github.com/Tallboycadi)

---


---
