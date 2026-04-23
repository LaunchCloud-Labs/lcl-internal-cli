require 'readline'

module LclPayroll
  class REPL
    COMMANDS = %w[/payroll /status /sync-employees /help /exit]

    def self.run
      UI.splash
      UI.display_help
      comp = proc { |s| COMMANDS.grep(/^#{Regexp.escape(s)}/) }
      Readline.completion_append_character = " "
      Readline.completion_proc = comp

      loop do
        prompt = "\e[1m\e[32mpayroll \e[36m>\e[0m "
        input = Readline.readline(prompt, true)
        break if input.nil? || input == '/exit' || input == 'exit'
        next if input.strip.empty?

        begin
          parts = input.split
          cmd = parts.shift
          case cmd
          when '/payroll'         then Payroll.run(parts)
          when '/status'          then Status.run(parts)
          when '/sync-employees'  then Onboarding.sync_employees(parts)
          when '/help'            then UI.display_help
          else
            puts "Unknown command: #{cmd}. Type /help for options."
          end
        rescue StandardError => e
          UI.error(e.message)
        end
      end
    end
  end
end
