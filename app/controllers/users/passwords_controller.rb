module Users
  # Devise's paranoid mode answers every reset request the same way, a blank or mistyped address included.
  # Those get a field error instead, which says nothing about which emails have accounts.
  class PasswordsController < Devise::PasswordsController
    EMAIL_FORMAT = /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/

    def create
      email = resource_params[:email].to_s.strip
      return super if EMAIL_FORMAT.match?(email)

      self.resource = resource_class.new(email: resource_params[:email])
      resource.errors.add(:email, email.empty? ? "can't be blank" : 'enter a valid email address')
      respond_with resource
    end
  end
end
