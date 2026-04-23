module LclInternal
  class DB
    def self.connect(company_id)
      return LclInternal.db if LclInternal.db # Use existing connection if available
      
      db_path = File.expand_path("../../data/tenants/#{company_id}.sqlite", __dir__)
      FileUtils.mkdir_p(File.dirname(db_path))
      db = SQLite3::Database.new(db_path)
      db.results_as_hash = true # Cleaner for JSON output
      init_schema(db)
      
      LclInternal.db = db # Cache the connection
      db
    end

    def self.init_schema(db)
      db.execute "CREATE TABLE IF NOT EXISTS employees (id INTEGER PRIMARY KEY, email TEXT UNIQUE, fullname TEXT, hourly_rate REAL DEFAULT 3.0, min_hours REAL DEFAULT 2.0, role TEXT DEFAULT 'EMPLOYEE');"
      db.execute "CREATE TABLE IF NOT EXISTS payroll_runs (id INTEGER PRIMARY KEY, employee_id INTEGER, run_date TEXT, amount REAL, hours REAL, bonus REAL, paystub_path TEXT, FOREIGN KEY(employee_id) REFERENCES employees(id));"
      db.execute "CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT);"
    end
  end
end
