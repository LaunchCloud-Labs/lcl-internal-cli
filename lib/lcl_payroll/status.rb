module LclPayroll
  class Status
    def self.run(args)
      company_id = args.shift || 'LCL'
      db = LclPayroll::DB.connect(company_id)
      
      LclPayroll::UI.header("Business Status: #{company_id}")
      
      emp_count = db.get_first_value("SELECT COUNT(*) FROM employees")
      last_run = db.get_first_value("SELECT run_date FROM payroll_runs ORDER BY id DESC LIMIT 1") || "Never"
      
      LclPayroll::UI.table_row("Total Employees", emp_count)
      LclPayroll::UI.table_row("Last Payroll Run", last_run)
      
      puts "\n  #{LclPayroll::UI::BOLD}Active Projects:#{LclPayroll::UI::RESET}"
      puts "  - lcl-liveagent (Development)"
      puts "  - grok-cli (Integration)"
      puts "  - lclcli (Maintenance)"
      puts "\n"
    end
  end
end
