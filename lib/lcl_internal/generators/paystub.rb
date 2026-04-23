require 'prawn/table'
require 'prawn'

module LclInternal
  module Generators
    class Paystub
      def self.generate(company_name, employee_name, hours, amount, bonus, path)
        Prawn::Document.generate(path) do
          text "#{company_name} - OFFICIAL PAYSTUB", size: 20, style: :bold
          move_down 20
          text "Employee: #{employee_name}"
          text "Date: #{Time.now.strftime('%Y-%m-%d')}"
          move_down 10
          stroke_horizontal_rule
          move_down 20
          
          table_data = [
            ["Description", "Details"],
            ["Hours Worked", "#{hours}"],
            ["Base Amount", "$#{amount}"],
            ["PHP Bonus", "#{bonus} PHP"]
          ]
          
          table(table_data, header: true, width: 500)
          
          move_down 50
          text "Thank you for your hard work!", style: :italic, align: :center
        end
      end
    end
  end
end
