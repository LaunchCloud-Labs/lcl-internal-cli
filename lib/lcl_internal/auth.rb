module LclInternal
  class Auth
    def self.authorized?(db, email, required_role = 'ADMIN')
      role = db.get_first_value("SELECT role FROM employees WHERE email = ?", [email])
      return true if role == 'MASTER' # Master can do everything
      return true if role == 'ADMIN' && required_role == 'ADMIN'
      false
    end
  end
end
