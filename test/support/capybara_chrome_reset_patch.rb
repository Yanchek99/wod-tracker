# Chrome 158 rejects the wildcard origin Capybara 3.40.0 passes to Storage.clearDataForOrigin at the end of
# ChromeDriver#reset!, so every system test errors in teardown with "invalid argument: * is not a valid URL".
# Clear cookies browser-wide and the remaining storage for the app server's origin instead.
# Remove once Capybara ships a fix: https://github.com/teamcapybara/capybara/issues/2865
unless Gem.loaded_specs.fetch('capybara').version == Gem::Version.new('3.40.0')
  raise 'Capybara was upgraded: check whether teamcapybara/capybara#2865 is fixed and remove ' \
        'test/support/capybara_chrome_reset_patch.rb'
end

require 'capybara/selenium/driver'

module CapybaraChromeResetPatch
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

    storage_types = params[:storageTypes].split(',')
    super('Network.clearBrowserCookies') if storage_types.delete('cookies')

    origin = Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin:, storageTypes: storage_types.join(','))) if origin && storage_types.any?
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)
