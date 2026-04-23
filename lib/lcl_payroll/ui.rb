module LclPayroll
  class UI
    CYAN   = "\e[36m"
    GREEN  = "\e[32m"
    RED    = "\e[31m"
    BLUE   = "\e[34m"
    MUTED  = "\e[90m"
    BOLD   = "\e[1m"
    RESET  = "\e[0m"

    def self.header(text)
      puts "\n#{BOLD}#{BLUE}" + "━" * 60 + "#{RESET}"
      puts "  #{BOLD}#{CYAN}#{text.upcase}#{RESET}"
      puts "#{BOLD}#{BLUE}" + "━" * 60 + "#{RESET}"
    end

    def self.success(msg) ; puts "  #{GREEN}✓#{RESET} #{msg}" ; end
    def self.error(msg)   ; puts "  #{RED}✘#{RESET} #{msg}" ; end
    def self.info(msg)    ; puts "  #{BLUE}›#{RESET} #{msg}" ; end
    
    def self.splash
      puts "#{GREEN}#{BOLD}"
      puts "  ____                             _ _"
      puts " |  _ \\ __ _ _   _ _ __ ___  | | |"
      puts " | |_) / _' | | | | '__/ _ \\ | | |"
      puts " |  __/ (_| | |_| | | | (_) || | |"
      puts " |_|   \\__,_|\\__, |_|  \\___/ |_|_|"
      puts "             |___/                "
      puts "#{RESET}"
      puts "        #{BLUE}LaunchCore Payroll Module v1.0#{RESET}"
      puts "        #{MUTED}Sovereign Disbursement Engine#{RESET}"
      puts "  " + "#{BLUE}━" * 60 + "#{RESET}"
    end

    def self.display_help
      self.header("Payroll System Reference")
      puts "  #{BOLD}COMMANDS:#{RESET}"
      puts "  /payroll [TENANT] [email|--all] [remittance] [rate]"
      puts "    Executes a payroll cycle. Pulls hours from TimeClock spoke."
      puts ""
      puts "  /status [TENANT]"
      puts "    Shows total employees and last run date."
      puts ""
      puts "  /sync-employees [TENANT] [JSON_PAYLOAD]"
      puts "    Migrates employee data from the Hub."
      puts ""
      puts "  /exit"
      puts "    Returns to the main Hub."
    end
  end
end
