module LclPayroll
  class Config
    def self.setup(args)
      company_id = args.shift || 'LCL'
      db = LclPayroll::DB.connect(company_id)
      LclPayroll::DB.init_schema(db)
      puts "Configured system for Company: #{company_id}"
    end
  end
end
