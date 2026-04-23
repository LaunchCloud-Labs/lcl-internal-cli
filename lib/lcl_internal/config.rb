module LclInternal
  class Config
    def self.setup(args)
      company_id = args.shift || 'LCL'
      db = LclInternal::DB.connect(company_id)
      LclInternal::DB.init_schema(db)
      puts "Configured system for Company: #{company_id}"
    end
  end
end
