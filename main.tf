terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1" # Or your desired region
}

# 1. Create the S3 Bucket
resource "aws_s3_bucket" "narrator_bucket" {
  # The bucket name must be globally unique
  bucket = "my-text-narrator-audio-files-2025-unique-name"
}

# 2. Create the IAM Role for the Lambda function
resource "aws_iam_role" "lambda_role" {
  name = "polly-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      },
    ]
  })
}

# 3. Attach the necessary permissions to the IAM Role
resource "aws_iam_role_policy_attachment" "polly_access" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonPollyFullAccess"
}

resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess"
}

resource "aws_iam_role_policy_attachment" "lambda_execution" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
# 4. Create the Lambda Function
resource "aws_lambda_function" "text_to_speech_lambda" {
  # This points to the .zip file you created
  filename      = "lambda_function_payload.zip" 
  function_name = "TextToSpeechPolly"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.lambda_handler"
  runtime       = "python3.12"
  
  environment {
    variables = {
      S3_BUCKET_NAME = aws_s3_bucket.narrator_bucket.bucket
    }
  }
}