module Users
  # Devise warns everyone it sends to Log in that they need to sign in, a first visit included.
  # Landing there isn't an error, so only failures with a reason of their own (a timeout, a locked account) say so.
  class FailureApp < Devise::FailureApp
    def redirect
      super
      flash.delete(:alert) if warden_message.nil?
    end
  end
end
