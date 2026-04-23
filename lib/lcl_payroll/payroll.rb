require_relative 'generators/paystub'

module LclPayroll
  class Payroll
    def self.run(args)
      company_id = args.shift || 'LCL'
      command_arg = args.shift
      remittance = (args.shift || 0).to_f
      exchange_rate = (args.shift || 1.0).to_f

      db = LclPayroll::DB.connect(company_id)
      
      if command_arg == '--all'
        process_all(db, company_id, remittance, exchange_rate)
      elsif command_arg
        process_single(db, company_id, command_arg, remittance, exchange_rate)
      else
        LclPayroll::UI.error("Usage: lcl-internal /payroll [COMPANY] [email|--all] [remittance] [rate]")
      end
    end

    def self.process_all(db, company_id, total_remittance, rate)
      employees = db.execute("SELECT email FROM employees")
      LclPayroll::UI.header("BATCH PAYROLL: #{employees.size} EMPLOYEES")
      employees.each do |row|
        process_single(db, company_id, row['email'], total_remittance, rate)
      end
    end

    def self.process_single(db, company_id, email, remittance, rate)
      employee = db.get_first_row("SELECT * FROM employees WHERE email = ?", [email])
      unless employee
        LclPayroll::UI.error("Employee not found: #{email}")
        return
      end

      # SANITY FILTER: Ensure no nils for math
      name = employee['fullname'] || "Unknown"
      h_rate = (employee['hourly_rate'] || 3.0).to_f
      m_hours = (employee['min_hours'] || 2.0).to_f
      role = employee['role'] || "EMPLOYEE"
      
      company_name = LclPayroll::Settings.get(db, 'company_name', 'LaunchCloud Labs')
      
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
        LclPayroll::Generators::Paystub.generate(company_name, name, worked_hours, remittance, bonus_php.round(2), stub_path)
        db.execute("INSERT INTO payroll_runs (employee_id, run_date, amount, hours, bonus, paystub_path) VALUES (?, ?, ?, ?, ?, ?)",
                   [employee['id'], Time.now.to_s, remittance, worked_hours, bonus_php, stub_path])
        
        # Email Dispatch (With Rescue)
        body = "Hi #{name},\n\nPlease find your paystub attached.\n\nBest,\n#{company_name} Payroll"
        LclPayroll::Mailer.dispatch(email, "Paystub - #{Time.now.strftime('%Y-%m-%d')}", body, stub_path, company_name)
        
        LclPayroll.audit_log('payroll_disbursed', 'spoke_lcl-payroll', { employee: email, amount: bonus_php })
        
        LclPayroll::UI.success(sprintf("[%-15s] Processed. Bonus: %7.2f PHP", name, bonus_php))
      rescue => e
        LclPayroll::UI.error("Failed [#{name}]: #{e.message}")
      end
    end

    def self.fetch_legacy_hours(email)
      return 0.0 if email.nil?
      
      # Bridging Payroll to TimeClock via Spoke interaction
      token_arg = LclPayroll.raw_token ? "--auth-token=#{LclPayroll.raw_token}" : ""
      cmd = "lcl-timeclock /sync LCL #{email} #{token_arg}"
      output = `#{cmd}`.strip
      
      begin
        data = JSON.parse(output)
        return 0.0 unless data['status'] == 'ok'
        
        # Calculate total duration from closed shifts
        total = 0.0
        data['shifts'].each do |shift|
          total += shift['duration'].to_f
        end
        return total.round(2)
      rescue => e
        LclPayroll::UI.error("TimeClock Sync Failed for #{email}: #{e.message}")
        return 0.0
      end
    end
  end
end
