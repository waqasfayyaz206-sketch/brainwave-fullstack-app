resource "aws_ecr_repository" "ecr-repo-brainwave" {
  name = "ecr-repo-brainwave"
}

resource "aws_vpc" "brainwave-vpc" {
    cidr_block = "10.0.0.0/16"

    tags = {
      Name = "brainwave-vpc"
    }
}

resource "aws_subnet" "brainwave-subnet" {
    vpc_id = aws_vpc.brainwave-vpc.id
    cidr_block = "10.0.1.0/24"
    availability_zone = "us-east-1a"

    map_public_ip_on_launch = true

    tags = {
      Name = "brainwave-subnet"
      
    }
}

resource "aws_internet_gateway" "bv-ig" {
    vpc_id = aws_vpc.brainwave-vpc.id
    
    tags = {
      Name = "bv-ig"
    }
}

resource "aws_route_table" "bv-rt" {
    vpc_id = aws_vpc.brainwave-vpc.id

    route {
        cidr_block = "10.0.0.0/16"
        gateway_id = aws_internet_gateway.bv-ig.id
    }

    tags = {
      Name = "bv-rt"
    }
}

resource "aws_route_table_association" "bv-rt-ass" {

    subnet_id = aws_subnet.brainwave-subnet.id
    route_table_id = aws_route_table.bv-rt.id
  
}

resource "aws_security_group" "web_sg" {
  name        = "web_sg"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.brainwave-vpc

  # HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]  # change this
  }

  # outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "brainwave-sg"
  }
}

resource "aws_instance" "bv-ec2" {

    ami = "ami-04b4f1a9cf54c11d"
    instance_type = "t2.micro"
  
  subnet_id = aws_subnet.brainwave-subnet.id
  vpc_security_group_ids = [ aws_security_group.web_sg.id ]
   key_name = var.key_name

   associate_public_ip_address = true

   user_data = file("userdata.sh")


   tags = {
     Name = "bv-ec2"

   }
}