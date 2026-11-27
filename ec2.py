# import boto3
# from botocore.exceptions import ClientError

# # AWS configuration
# REGION = "us-east-1"
# AMI_ID = "ami-0d27e0fb3bac4d724"
# INSTANCE_TYPE = "t3.micro"
# KEY_NAME = "mylinuxkey"
# INSTANCE_COUNT = 1                 # change to 2 for two instances
# SG_NAME = "my-web-ssh-sg"

# # Who can connect. 0.0.0.0/0 = the whole internet.
# # For SSH, use your own IP, e.g. "102.89.1.1/32"
# SSH_CIDR = "0.0.0.0/0"
# HTTP_CIDR = "0.0.0.0/0"

# # Connect to AWS
# ec2 = boto3.client("ec2", region_name=REGION)

# # Get the default VPC
# vpcs = ec2.describe_vpcs(
#     Filters=[
#         {"Name": "isDefault", "Values": ["true"]}
#     ]
# )["Vpcs"]

# if not vpcs:
#     raise RuntimeError("No default VPC found in this region.")

# vpc_id = vpcs[0]["VpcId"]

# # Create a security group with SSH (22) and HTTP (80) open
# try:
#     sg = ec2.create_security_group(
#         GroupName=SG_NAME,
#         Description="Allow SSH (22) and HTTP (80)",
#         VpcId=vpc_id,
#         TagSpecifications=[
#             {
#                 "ResourceType": "security-group",
#                 "Tags": [{"Key": "Name", "Value": SG_NAME}]
#             }
#         ]
#     )
#     security_group_id = sg["GroupId"]

#     ec2.authorize_security_group_ingress(
#         GroupId=security_group_id,
#         IpPermissions=[
#             {
#                 "IpProtocol": "tcp",
#                 "FromPort": 22,
#                 "ToPort": 22,
#                 "IpRanges": [{"CidrIp": SSH_CIDR, "Description": "SSH"}]
#             },
#             {
#                 "IpProtocol": "tcp",
#                 "FromPort": 80,
#                 "ToPort": 80,
#                 "IpRanges": [{"CidrIp": HTTP_CIDR, "Description": "HTTP"}]
#             }
#         ]
#     )
#     print("Created security group:", security_group_id)

# except ClientError as e:
#     # If the group already exists, reuse it
#     if e.response["Error"]["Code"] == "InvalidGroup.Duplicate":
#         security_group_id = ec2.describe_security_groups(
#             Filters=[
#                 {"Name": "vpc-id", "Values": [vpc_id]},
#                 {"Name": "group-name", "Values": [SG_NAME]}
#             ]
#         )["SecurityGroups"][0]["GroupId"]
#         print("Security group already exists, reusing:", security_group_id)
#     else:
#         raise

# # Get a subnet in the default VPC
# subnets = ec2.describe_subnets(
#     Filters=[
#         {"Name": "vpc-id", "Values": [vpc_id]}
#     ]
# )["Subnets"]

# if not subnets:
#     raise RuntimeError("No subnet found in the default VPC.")

# subnet_id = subnets[0]["SubnetId"]

# # Provision the EC2 instance(s)
# response = ec2.run_instances(
#     ImageId=AMI_ID,
#     InstanceType=INSTANCE_TYPE,
#     KeyName=KEY_NAME,
#     MinCount=INSTANCE_COUNT,
#     MaxCount=INSTANCE_COUNT,
#     NetworkInterfaces=[
#         {
#             "DeviceIndex": 0,
#             "SubnetId": subnet_id,
#             "AssociatePublicIpAddress": True,
#             "Groups": [security_group_id]
#         }
#     ],
#     TagSpecifications=[
#         {
#             "ResourceType": "instance",
#             "Tags": [
#                 {"Key": "Name", "Value": "My-EC2-Instance"}
#             ]
#         }
#     ]
# )

# # Display instance details
# print(f"{len(response['Instances'])} EC2 instance(s) launched successfully!")
# print("Default VPC:", vpc_id)
# print("Subnet ID:", subnet_id)
# print("Security Group:", security_group_id)

# for instance in response["Instances"]:
#     print("------------------------------")
#     print("Instance ID:", instance["InstanceId"])
#     print("Instance Type:", instance["InstanceType"])
#     print("State:", instance["State"]["Name"])
#     print("AMI ID:", instance["ImageId"])




# DELETE SINGLE EC2-INSTANCE
import boto3

# AWS configuration
REGION = "us-east-1"
INSTANCE_ID = "i-01382580352a53112"

# Connect to AWS
ec2 = boto3.client("ec2", region_name=REGION)

# Terminate the instance
response = ec2.terminate_instances(
    InstanceIds=[INSTANCE_ID]
)

for instance in response["TerminatingInstances"]:
    print("Instance ID:", instance["InstanceId"])
    print("Previous State:", instance["PreviousState"]["Name"])
    print("Current State:", instance["CurrentState"]["Name"])