module LclInternal
  class Settings
    def self.run(args)
      company_id = args.shift || 'LCL'
      key = args.shift
      value = args.shift
      
      db = LclInternal::DB.connect(company_id)
      
      if key && value
        db.execute("INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)", [key, value])
        LclInternal::UI.success("Updated #{key} to #{value} for #{company_id}")
      elsif key
        val = db.get_first_value("SELECT value FROM settings WHERE key = ?", [key])
        puts "  #{key}: #{val || 'Not Set'}"
      else
        LclInternal::UI.header("Settings: #{company_id}")
        db.execute("SELECT key, value FROM settings").each do |row|
          LclInternal::UI.table_row(row[0], row[1])
        end
      end
    end

    def self.get(db, key, default = nil)
      db.get_first_value("SELECT value FROM settings WHERE key = ?", [key]) || default
    end
  end
end
