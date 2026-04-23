module LclPayroll
  class Onboarding
    def self.add_employee(args)
      company_id = args.shift
      admin_email = args.shift
      new_email = args.shift
      new_name = args.shift
      new_role = args.shift || 'EMPLOYEE'

      db = LclPayroll::DB.connect(company_id)

      # In Spoke, we trust the verified auth_claims from the Hub
      claims = LclPayroll.auth_claims
      unless claims && (claims['email'].end_with?('@launchcloudlabs.com') || claims['user_class'] == 'administrator')
        LclPayroll::UI.error("Access Denied: High-privelege Hub token required.")
        return
      end

      begin
        db.execute("INSERT INTO employees (email, fullname, role) VALUES (?, ?, ?)", [new_email, new_name, new_role])
        LclPayroll::UI.success("Employee Added: #{new_name} (#{new_email}) as #{new_role}")
      rescue SQLite3::ConstraintException
        LclPayroll::UI.error("Employee already exists: #{new_email}")
      end
    end

    def self.sync_employees(args)
      company_id = args.shift
      payload_raw = args.shift
      
      begin
        payload = JSON.parse(payload_raw)
        db = LclPayroll::DB.connect(company_id)
        
        LclPayroll::UI.header("SYNCING EMPLOYEES: #{company_id}")
        
        payload.each do |emp|
          email = emp['email']
          name  = emp['fullname'] || emp['name']
          role  = emp['role'] || 'EMPLOYEE'
          
          db.execute("INSERT OR REPLACE INTO employees (email, fullname, role) VALUES (?, ?, ?)", [email, name, role])
          LclPayroll::UI.success("Synced: #{email}")
        end
      rescue => e
        LclPayroll::UI.error("Sync Failed: #{e.message}")
      end
    end
  end
end
