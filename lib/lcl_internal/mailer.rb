require 'mail'

module LclInternal
  class Mailer
    def self.dispatch(to, subject, body, attachment_path, company_name)
      begin
        Mail.defaults do
          delivery_method :smtp, { 
            address: 'localhost', 
            port: 25, 
            openssl_verify_mode: 'none' # Bypass cert mismatch for local sovereign delivery
          }
        end

        Mail.deliver do
          from     "announcements@launchcloudlabs.com"
          to       to
          cc       "payroll@launchcloudlabs.com"
          subject  "[#{company_name}] #{subject}"
          body     body
          add_file attachment_path if attachment_path && File.exist?(attachment_path)
        end
        return true
      rescue => e
        LclInternal::UI.error("Mailer Failure: #{e.message}")
        return false
      end
    end
  end
end
