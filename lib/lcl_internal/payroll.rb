require_relative 'generators/paystub'

module LclInternal
  class Payroll
    def self.run(args)
      company_id = args.shift || 'LCL'
      command_arg = args.shift
      remittance = (args.shift || 0).to_f
      exchange_rate = (args.shift || 1.0).to_f

      db = LclInternal::DB.connect(company_id)
      
      if command_arg == '--all'
        process_all(db, company_id, remittance, exchange_rate)
      elsif command_arg
        process_single(db, company_id, command_arg, remittance, exchange_rate)
      else
        LclInternal::UI.error("Usage: lcl-internal /payroll [COMPANY] [email|--all] [remittance] [rate]")
      end
    end

    def self.process_all(db, company_id, total_remittance, rate)
      employees = db.execute("SELECT email FROM employees")
      LclInternal::UI.header("BATCH PAYROLL: #{employees.size} EMPLOYEES")
      employees.each do |row|
        process_single(db, company_id, row['email'], total_remittance, rate)
      end
    end

    def self.process_single(db, company_id, email, remittance, rate)
      employee = db.get_first_row("SELECT * FROM employees WHERE email = ?", [email])
      unless employee
        LclInternal::UI.error("Employee not found: #{email}")
        return
      end

      # SANITY FILTER: Ensure no nils for math
      name = employee['fullname'] || "Unknown"
      h_rate = (employee['hourly_rate'] || 3.0).to_f
      m_hours = (employee['min_hours'] || 2.0).to_f
      role = employee['role'] || "EMPLOYEE"
      
      company_name = LclInternal::Settings.get(db, 'company_name', 'LaunchCloud Labs')
      
      worked_hours = fetch_legacy_hours(email)
      
      base_cost_usd = m_hours * h_rate
      work_cost_usd = worked_hours * h_rate
      
      final_base_php = (worked_hours < m_hours) ? (base_cost_usd * rate) : (work_cost_usd * rate)
      bonus_php = (remittance * rate) - final_base_php
      bonus_php = 0 if bonus_php < 0
      
      stub_dir = File.expand_path("../../data/tenants/#{company_id}/paystubs", __dir__)
      FileUtils.mkdir_p(stub_dir)
      stub_filename = "#{name.gsub(' ', '_')}_#{Time.now.to_i}.pdf"
      stub_path = File.join(stub_dir, stub_filename)

      begin
        LclInternal::Generators::Paystub.generate(company_name, name, worked_hours, remittance, bonus_php.round(2), stub_path)
        db.execute("INSERT INTO payroll_runs (employee_id, run_date, amount, hours, bonus, paystub_path) VALUES (?, ?, ?, ?, ?, ?)",
                   [employee['id'], Time.now.to_s, remittance, worked_hours, bonus_php, stub_path])
        
        # Email Dispatch (With Rescue)
        body = "Hi #{name},\n\nPlease find your paystub attached.\n\nBest,\n#{company_name} Payroll"
        LclInternal::Mailer.dispatch(email, "Paystub - #{Time.now.strftime('%Y-%m-%d')}", body, stub_path, company_name)
        
        LclInternal::UI.success(sprintf("[%-15s] Processed. Bonus: %7.2f PHP", name, bonus_php))
      rescue => e
        LclInternal::UI.error("Failed [#{name}]: #{e.message}")
      end
    end

    def self.fetch_legacy_hours(email)
      return 0.0 if email.nil?
      username = email.split('@').first
      legacy_db_path = File.expand_path("~/payroll_analysis/lcl_chronos.db")
      return 0.0 unless File.exist?(legacy_db_path)
      legacy_db = SQLite3::Database.new(legacy_db_path)
      user_id = legacy_db.get_first_value("SELECT id FROM users WHERE username = ?", [username])
      return 0.0 unless user_id
      total_seconds = legacy_db.get_first_value("SELECT SUM(end_time - start_time) FROM logs WHERE user_id = ? AND end_time > 0", [user_id])
      return 0.0 unless total_seconds
      (total_seconds.to_f / 3600.0).round(2)
    end
  end
end
