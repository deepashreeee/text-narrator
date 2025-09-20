import boto3
import os
import uuid

def lambda_handler(event, context):
    text_to_narrate = event.get('text', 'Hello, this is a test from your new text narrator.')
    s3_bucket_name = os.environ.get('S3_BUCKET_NAME')

    if not s3_bucket_name:
        raise ValueError("S3_BUCKET_NAME environment variable is not set.")

    polly_client = boto3.client('polly')
    s3_client = boto3.client('s3')

    try:
        response = polly_client.synthesize_speech(
            VoiceId='Joanna',
            OutputFormat='mp3',
            Text=text_to_narrate,
            Engine='neural'
        )

        audio_stream = response['AudioStream'].read()

        file_name = f'audio/{uuid.uuid4()}.mp3'

        s3_client.put_object(
            Bucket=s3_bucket_name,
            Key=file_name,
            Body=audio_stream,
            ContentType='audio/mpeg'
        )

        audio_url = f"https://{s3_bucket_name}.s3.amazonaws.com/{file_name}"

        return {
            'statusCode': 200,
            'body': {
                'message': 'Text successfully narrated and saved to S3!',
                'audio_url': audio_url
            }
        }

    except Exception as e:
        print(f"Error: {e}")
        return {
            'statusCode': 500,
            'body': {
                'message': 'Failed to narrate text.'
            }
        }