# frozen_string_literal: true

module Storage
  class LabelUploader
    BUCKET = ENV.fetch('S3_BUCKET', 'shipping-labels')

    def upload_label(tracking_number:, content:)
      key = "labels/#{tracking_number}.txt"
      client.put_object(bucket: BUCKET, key: key, body: content)
      key
    rescue Aws::S3::Errors::ServiceError => e
      Rails.logger.error({ event: 's3_upload_failed', tracking_number: tracking_number, error: e.message }.to_json)
      nil
    end

    private

    def client
      @client ||= Aws::S3::Client.new(
        endpoint: ENV.fetch('S3_ENDPOINT', 'http://localhost:9000'),
        region: 'us-east-1',
        access_key_id: ENV.fetch('MINIO_ROOT_USER', 'minioadmin'),
        secret_access_key: ENV.fetch('MINIO_ROOT_PASSWORD', 'minioadmin'),
        force_path_style: true
      )
    end
  end
end
