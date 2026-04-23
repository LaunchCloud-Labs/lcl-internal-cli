require 'jwt'
require 'net/http'
require 'openssl'

module LclPayroll
  class Auth
    HUB_KEY_URL = "https://launchcloudlabs.com/api/public_key"

    def self.authorized?(db, email, required_role = 'ADMIN')
      role = db.get_first_value("SELECT role FROM employees WHERE email = ?", [email])
      return true if role == 'MASTER' # Master can do everything
      return true if role == 'ADMIN' && required_role == 'ADMIN'
      false
    end

    def self.verify_token!(token)
      pub_key = fetch_hub_public_key
      payload, _header = JWT.decode(token, pub_key, true, { algorithm: 'RS256' })
      
      # Ensure they have payroll entitlement in the JWT
      ents = payload['entitlements'] || {}
      # Use string keys as JWT decode usually returns strings
      unless ents['payroll'] == true || ents[:payroll] == true
        raise "Access Denied: Hub has not granted 'payroll' entitlement to this session."
      end
      
      payload
    rescue StandardError => e
      raise "Auth Error: #{e.message}"
    end

    private

    def self.fetch_hub_public_key
      # Optimization: Fallback to local file if on same server
      local_key_path = "/home/gary/.lcl_keys/public.pem"
      return OpenSSL::PKey::RSA.new(File.read(local_key_path)) if File.exist?(local_key_path)

      # Portability: Fetch via Hub API
      begin
        uri = URI(HUB_KEY_URL)
        res = Net::HTTP.get(uri)
        json = JSON.parse(res)
        OpenSSL::PKey::RSA.new(json['public_key'])
      rescue => e
        raise "Public Key Retrieval Failed: #{e.message}"
      end
    end
  end
end
