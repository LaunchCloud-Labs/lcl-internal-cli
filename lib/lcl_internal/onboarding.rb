module LclInternal
  class Onboarding
    def self.add_employee(args)
      company_id = args.shift
      admin_email = args.shift
      new_email = args.shift
      new_name = args.shift
      new_role = args.shift || 'EMPLOYEE'

      db = LclInternal::DB.connect(company_id)

      unless LclInternal::Auth.authorized?(db, admin_email, 'ADMIN')
        LclInternal::UI.error("Access Denied: #{admin_email} is not authorized.")
        return
      end

      begin
        db.execute("INSERT INTO employees (email, fullname, role) VALUES (?, ?, ?)", [new_email, new_name, new_role])
        LclInternal::UI.success("Employee Added: #{new_name} (#{new_email}) as #{new_role}")
      rescue SQLite3::ConstraintException
        LclInternal::UI.error("Employee already exists: #{new_email}")
      end
    end
  end
end
