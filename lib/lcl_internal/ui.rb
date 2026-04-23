module LclInternal
  class UI
    CYAN = "\e[36m"
    GREEN = "\e[32m"
    RED = "\e[31m"
    BLUE = "\e[34m"
    BOLD = "\e[1m"
    RESET = "\e[0m"

    def self.header(text)
      puts "#{BLUE}#{BOLD}#{'='*60}#{RESET}"
      puts "  #{CYAN}#{BOLD}#{text.upcase}#{RESET}"
      puts "#{BLUE}#{BOLD}#{'='*60}#{RESET}"
    end

    def self.table_row(label, value)
      printf "  #{BOLD}%-25s#{RESET} : %s\n", label, value
    end

    def self.success(text)
      puts "  #{GREEN}✓ #{text}#{RESET}"
    end

    def self.error(text)
      puts "  #{RED}✗ #{text}#{RESET}"
    end

    def self.display_help
      self.header("LaunchCore Internal CLI - System Reference")
      puts "  #{BOLD}GLOBAL PROTOCOLS:#{RESET}"
      puts "  - Multi-Tenancy: Every tenant has a dedicated SQLite file in data/tenants/[TENANT].sqlite"
      puts "  - JSON Output: Append --json to any command for machine-readable results."
      puts "  - Role Enforcement: MASTER > ADMIN > EMPLOYEE."
      puts ""
      puts "  #{BOLD}MANAGEMENT MODULES (/):#{RESET}"
      puts "  /payroll [TENANT] [email|--all] [remittance] [rate]"
      puts "    Calculates and commits payroll. Generates PDF. Dispatches Email."
      puts ""
      puts "  /status [TENANT]"
      puts "    Returns high-level business health, employee counts, and last run dates."
      puts ""
      puts "  /add-employee [TENANT] [ADMIN_EMAIL] [NEW_EMAIL] [NAME] [ROLE]"
      puts "    Provisions a new account. ADMIN role required for execution."
      puts ""
      puts "  /settings [TENANT] [KEY] [VALUE]"
      puts "    Configures company rules (e.g., company_name, payroll_email)."
      puts ""
      puts "  /config [TENANT]"
      puts "    Initializes or repairs the database schema for a new company."
      puts ""
      puts "  #{BOLD}ROLE PERMISSIONS:#{RESET}"
      puts "  - MASTER  : Full system control. Can provision ADMINS and edit any setting."
      puts "  - ADMIN   : Can run payroll and add new EMPLOYEES."
      puts "  - EMPLOYEE: Read-only access to their own data (coming soon)."
      puts "#{BLUE}#{BOLD}#{'='*60}#{RESET}"
    end
  end
end
