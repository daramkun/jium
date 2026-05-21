module Authentication
  class Oauth2Authenticator
    def authenticate(_credentials)
      raise NotImplementedError, "OAuth 2 authentication is not configured"
    end
  end
end
