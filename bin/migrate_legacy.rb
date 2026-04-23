require_relative '../lib/lcl_internal'
require 'sqlite3'
require 'json'

# 1. Init LCL tenant
LclInternal::Config.setup(['LCL'])
db = LclInternal::DB.connect('LCL')

# 2. Source from legacy DB
legacy_db_path = File.expand_path("~/payroll_analysis/lcl_chronos.db")
legacy_db = SQLite3::Database.new(legacy_db_path)

puts "Migrating employees..."
legacy_db.execute("SELECT username, fullname FROM users").each do |row|
  username, fullname = row
  email = username.include?('@') ? username : "#{username}@launchcloudlabs.com"
  begin
    db.execute("INSERT INTO employees (email, fullname) VALUES (?, ?)", [email.downcase, fullname])
  rescue SQLite3::ConstraintException
    # Skip duplicates
  end
end

puts "Migration complete."
