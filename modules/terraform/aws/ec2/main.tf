resource "aws_instance" "example" {
    ami           = "ami-0c55b159cbfafe1f0"  # Amazon Linux 2 AMI (update based on region)
    instance_type = "t2.micro"

    tags = {
        Name = "example-instance"
    }
}

output "instance_id" {
    value       = aws_instance.example.id
    description = "The ID of the EC2 instance"
}

output "public_ip" {
    value       = aws_instance.example.public_ip
    description = "The public IP of the EC2 instance"
}