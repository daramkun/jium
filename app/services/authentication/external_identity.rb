module Authentication
  ExternalIdentity = Data.define(:provider, :provider_uid, :email, :display_name)
end
