# Project 1: the Voting App on three AWS servers

This is the repository of Project 1 of the Ironhack DevOps and Cloud Engineering bootcamp. **Fork it and work in your fork.** The brief, with everything you must build, is in the course.
https://github.com/Roshniponnappa/ironhack-project-1
## What is here

| Path | What it is |
|------|------------|
| `vote/`, `worker/`, `result/` | The application: five services in three languages (Redis and PostgreSQL are the other two). **You may not change this code.** You configure it from the outside |
| `terraform/` | Your infrastructure. `providers.tf` and `variables.tf` are given because the teardown proof relies on them. The other files are yours |
| `deploy.sh` | Your deployment script. It only has a few lines of advice |
| `systemd/` | Your unit files, one per service |
| `verify-teardown.sh` | After your `terraform destroy`, it proves nothing that bills is left in AWS |
| `.lab/handle.sh` | Prints your handle (your IAM user name in lowercase). Terraform and the teardown proof use it. **Do not delete it** |

## Your own README

When you write the project's README (how to provision, deploy and reach the private servers, plus your diagram), **replace this file**. You present the project, so your README is the first thing people read.

1. Understand the application
   
   Identify the five services, their ports, and how they communicate.
2. Build AWS infrastructure
   
   Create the VPC, subnets, route tables, Internet Gateway, NAT Gateway, Elastic IP and three EC2 instances.
3. Configure security
   
   Set up security groups and SSH access.
4. Install and configure applications
   
   Install Python, Node.js, .NET, Redis and PostgreSQL on the correct servers.
5. Configure systemd
   
   Make the applications run as services.
6. Create deploy.sh
   
   Automate the deployment using the Bash skills you've learned.
7. Test, document and present
   
   Test the voting flow, document hurdles, prepare your README and Friday presentation.
8. Destroy AWS resources
   
   Run Terraform destroy and verify that nothing billable remains.


   Voting App on Three AWS EC2 Servers

   1. PROJECT OVERVIEW:
 This project deploys a distributed Voting Application on three AWS EC2 instances using Terraform and Bash automation.

The application allows users to submit votes, processes them asynchronously and displays the results in real time.

The infrastructure uses a public subnet for the Web server and private subnets for the Worker and Data servers.

Technologies Used:
- AWS EC2,VPC,Subnets,Internet Gateway and NAT Gateway
- Terraform
- Ubuntu Server 24.04
- Python Flask and Gunicorn
- Node.js and Express
- .Net 10
- Redis
- PostgreSQL
- Linux systemd
- Bash, SSH and rsync

2. ARCHITECTURE
 
 Projects uses three EC2 Servers

 Server      Network Placement       Application/services
 Web         Public Subnet           Vote(Flask/Gunicorn). Result(Node.js)
 Worker      Private Subnet          .Net background worker
 Data        Private Subnet           Redis and PostgreSQL

 AWS Network Configuration

 - AWS Region           :us-east-1
 - Availabilty Zone     :us-east-1
 - VPC CIDR             :10.0.0.0/16
- Public Subnet         :10.0.1.0/24
- Worker Private Subnet :10.0.2.0/24
- Data Private Subnet   :10.0.3.0/24

Public subnet uses an Internet Gateway for Internet Gateway and Private subnets use a NAT Gateway for outbound internet access.

Voting Application Flow:
 1. A user submits a vote through the Flask vote application.
 2. Flash generates or retirves a voter ID and pushes the vote as JSON into the Redis votes queue.
 3. The .NET Worker retrives votes from Redis.
 4. The Worker processes the vote and stores them in postgreSQL.
 5. The Node.js Result application queries PostgreSQL for total votes.
 6. Socket.IO sends updated results to the browser.

 3. INFRASTRUCTURE PROVISIONING:

 Terraform is used to create and manage:

 * VPC and three subnets
 * Internet Gateway and NAT Gateway
 * Elastic IP
 * Public and Private route tables
 * Security Groups
 * Three EC2 Instances
 * SSH Key Pair
 All EC2 Services use Ubuntu Server 24.04 and t3.micro.

 The Worker and Data instance don't have public IP address.

 Terraform Commands

 Run these commands from project root:

 cd terraform
 terraform init
 terraform fmt
 terraform validate
 terraform plan

 Review the plan before applying instructure changes.

 4. APPLICATION DEPLOYMENT:
 deploy.sh script automates application deployment to the three servers.

 It uses:
- Terraform outputs to retrieve server IP addresses.
- SSH and SSH proxyjump to connect to private instances.
- rsync to transfer application files.
- .NET restore and build for the worker.
- systemd to restart the application services.
- Health checks to verify deployment.

Note: Servers must be provisioned and configured , as the script does not perform initial OS installation , create environment files or configure Redis and postgreSQL.

5. SYSTEMD SERVICES:

Project uses 3 systemd services files:

Services            Runtime            Linux user
vote.service        python /Gunicorn   Vote
result.service      Node.js            result
worker.service      .NET 10            worker

Each service runs under a dedicated Linux user and is configured to restart automatically if the services fail.

6. ACCESSING THE APPLICATION:
 
 The applications are accessible through web service:
  - Vote application: http://<WEB_PUBLIC_IP>/
  - result application: http://<WEB_PUBLIC_IP_>:8080/
7. SSH ACCESS:
Project uses RSA 4096-bit SSH key generated by terraform. Private key is saved as votingapp.pem with file permission 0600.

Connect directly to web Server:
ssh -i votingapp.pem ubuntu@<WEB_PUBLIC_IP>

Connect to worker server through web server:
ssh -i votingapp.pem -J ubuntu@<WEB_PUBLIC_IP> ubuntu@<WORKER_PRIVATE_IP>

Connect to data server through web server
ssh -i votingapp.pem _J ubuntu@<WEB_PUBLIC_IP> ubuntu@<DATA_PRIVATE_IP>

SSH proxy jump provides access to private instances without assigning them public IP addresses.

8. TESTING AND VERIFICATION:
Following checks were performed:
 
 -Terraform formatting and validation.
 -Terraform plan confirmed no infrastructure changes were pending.
 -Deployment script execution.
 -All 5 application services verified as active.
 -Vote and Result endpoints returned HTTP 200
 -Redis Connectivity were verified.
 -PostgreSQL connectivity were verified.
 -SSH access to all theree were tested.
 -Voting flow was tested, including queue processing after restarting the worker.

 The final postgreSQL test showed 12 votes: 6 for Cats and 6 for dogs.

 9. SECURITY CONSIDERATIONS:
  -Worker and data instances were placed in private subnets.
  -Redis and postgreSQL are not exposed publicly.
  -SSH access to web server is resitrited to a specified IP.
  -Private instances accept SSH connection from web security group.
  -EC2 metadata access requires IMDSv2 tokens.
  -Applications run using dedicated Linux users.
  -Private Keys, Terraform state files and Environment files are excluded from Git.
Environment files are stored on the servers under /etc/votingapp/.Credentials should never be commited to the repo.

10. LIMITATIONS AND FUTURE IMPROVMENTS:
-All 3 EC2 instances use t3.micro instance type.( As it has limited CPU and memory resource)
-All instances are deployed in single AZ.(If this AZ fails there is no standby AZ)
-HTTP is used instead of HTTPS(No secure connection over HTTP)
-The Web SSH rule uses a fixed public IP address. ( If I connect from another network for example from cafe or mobile hotspot ,I may not be able to connect)



 