module Authentication
  class LdapAuthenticator
    def authenticate(_credentials)
      raise NotImplementedError, "LDAP/Active Directory authentication is not configured"
    end
  end
end
