# frozen_string_literal: true

module Security
  class HmacVerifier
    def self.valid?(raw_body:, signature_header:, secret: ENV.fetch('WEBHOOK_SECRET', 'dev_secret'))
      return false if raw_body.blank? || signature_header.blank?

      expected = OpenSSL::HMAC.hexdigest('SHA256', secret, raw_body)
      provided = signature_header.sub(/\Asha256=/, '')
      return false unless expected.bytesize == provided.bytesize

      ActiveSupport::SecurityUtils.secure_compare(expected, provided)
    end
  end
end
