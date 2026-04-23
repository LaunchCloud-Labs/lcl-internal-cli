require 'fileutils'
require 'sqlite3'
require 'json'
require 'mail'

module LclPayroll
  LIB_DIR = File.expand_path('lcl_internal', __dir__)
  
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
    attr_accessor :db, :json_mode, :auth_claims
  end
end
