<h1>Build a Secure AWS Network with Terraform and AWS Systems Manager (SSM)</h1>

<h2>Project Overview</h2>

This project provisions a secure AWS network infrastructure using Terraform. It demonstrates how to build a custom VPC with public and private subnets, configure secure connectivity, and use AWS Systems Manager (SSM) to manage EC2 instances without public IPs or SSH access.

By leveraging Terraform for automation and SSM for secure management, this setup reduces the attack surface and enforces cloud best practices.

<h2>Architecture Components</h2>

Custom VPC with CIDR block 10.0.0.0/16

Public & Private Subnets across multiple Availability Zones

Internet Gateway for public subnet access

NAT Gateway to enable outbound traffic from private subnets

Route Tables for traffic segmentation

Security Groups for controlled access

VPC Endpoints for private EC2 ↔ SSM communication

EC2 Instances (Amazon Linux 2023, t2.micro)

AWS Systems Manager (SSM) for secure instance management (no SSH required)

<img width="437" height="293" alt="image" src="https://github.com/user-attachments/assets/40f6374e-64a2-4fe6-bbc1-ca5967df6fb8" />


<h2>Project Structure</h2>

     ├── main.tf           # Root Terraform configuration
     ├── variables.tf      # Input variables
     ├── outputs.tf        # Output values
     ├── Modules/
     │   ├── vpc/          # VPC module
     │   ├── ec2/          # EC2 module
     │   └── ssm/          # SSM module


<h2>Key Features</h2>

 Infrastructure as Code (IaC): Automated provisioning with Terraform modules.

 Security by Design: No public IPs or SSH access required.

 Centralized Management: Instances registered with AWS Fleet Manager.

 Cost Optimization: Identifies and removes orphaned resources (unused EBS volumes, Elastic IPs).

 Scalable Foundation: Ready for extension with ALB, Auto Scaling Groups, or additional endpoints.

<h2>Deployment Steps</h2>

<h3>Initialize Terraform:</h3>

     terraform init

<h3>Validate and plan deployment:</h3>
         
     terraform validate
     terraform plan

<h3>Apply the configuration:</h3>

     terraform apply

Wait 15 minutes for instances to register with SSM Fleet Manager.

Verify in AWS Console:

<img width="957" height="322" alt="image" src="https://github.com/user-attachments/assets/95771c6f-d2e3-4d4d-975b-546416597663" />

Go to Systems Manager, Fleet Manager and check instance status. Connect to instance

<img width="959" height="104" alt="image" src="https://github.com/user-attachments/assets/e4555319-0f9e-4ef6-8cc0-bf3d6563ccd9" />

Cleanup

To avoid unexpected costs, destroy resources when finished:

     terraform destroy

<img width="709" height="53" alt="image" src="https://github.com/user-attachments/assets/1233815c-7832-4067-94e0-d295f4682eaa" />

<h2>Skills Demonstrated</h2>

AWS VPC Networking (subnets, route tables, NAT, IGW, endpoints)

EC2 provisioning and SSM integration

IAM role & instance profile management

IAM role for least privilege

Terraform modules and automation

Cost monitoring and resource cleanup

<h2>Conclusion</h2>

This project provided hands-on experience designing secure, automated, and cost-optimized cloud infrastructure. The environment can serve as a foundation for production-ready workloads or as a teaching tool for AWS/Terraform best practices.






























 



# AWS-Terraform-project
