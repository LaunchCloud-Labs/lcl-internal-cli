require 'fileutils'
require 'sqlite3'
require 'json'
require 'mail'

module LclPayroll
  LIB_DIR = File.expand_path('lcl_payroll', __dir__)
  
  autoload :Config,   File.join(LIB_DIR, 'config')
  autoload :Payroll,  File.join(LIB_DIR, 'payroll')
  autoload :DB,       File.join(LIB_DIR, 'db')
  autoload :UI,       File.join(LIB_DIR, 'ui')
  autoload :Status,   File.join(LIB_DIR, 'status')
  autoload :Settings, File.join(LIB_DIR, 'settings')
  autoload :Mailer,   File.join(LIB_DIR, 'mailer')
  autoload :Auth,     File.join(LIB_DIR, 'auth')
  autoload :Onboarding, File.join(LIB_DIR, 'onboarding')

  # Global Context to store DB connection, JSON mode flag, and verified claims
  class << self
    attr_accessor :db, :json_mode, :auth_claims, :raw_token

    def audit_log(action, resource, metadata = {})
      return unless auth_claims
      require 'net/http'
      require 'json'
      
      uri = URI('https://launchcloudlabs.com/api/audit')
      # Fallback to local API port if in same env for testing
      uri = URI('http://localhost:4567/api/audit') if ENV['LCL_LOCAL_AUDIT']
      
      begin
        req = Net::HTTP::Post.new(uri, 'Content-Type' => 'application/json')
        req.body = {
          user_id: auth_claims['sub'],
          action: action,
          resource: resource,
          metadata: metadata
        }.to_json
        
        # Non-blocking async fire-and-forget
        Thread.new { Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == 'https') { |http| http.request(req) } }
      rescue => e
        # Silently fail if hub is unreachable so spoke keeps working
      end
    end
  end
end
