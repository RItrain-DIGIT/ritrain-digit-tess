require 'test_helper'
require 'capybara/selenium/driver'

# Capybara 3.40 uses a wildcard origin that Chrome 158 rejects during reset.
module ChromeStorageResetCompatibility
  private

  def execute_cdp(command, params = {})
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError => e
    raise unless command == 'Storage.clearDataForOrigin' && params[:origin] == '*' &&
                 e.message.include?('* is not a valid URL')

    types = params[:storageTypes].split(',')
    super('Network.clearBrowserCookies') if types.delete('cookies')
    if types.any?
      origin = Capybara.current_session.server&.base_url
      raise unless origin

      super(command, params.merge(origin: origin, storageTypes: types.join(',')))
    end
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetCompatibility)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [1400, 1400] do |options|
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-features=DeferRendererTasksAfterInput')
  end
end

# Monkey-patch to fix https://github.com/teamcapybara/capybara/issues/2865
# Remove when new Capybara gem version is released.
if Gem.loaded_specs.fetch('capybara').version == Gem::Version.new('3.40.0')
  Capybara::Selenium::Driver::ChromeDriver.prepend(Module.new do
    def reset!
      return unless @browser
      return super if chromedriver_version < 158

      standard_reset = Capybara::Selenium::Driver.instance_method(:reset!)
      switch_to_window(window_handles.first)
      window_handles.drop(1).each do |handle|
        within_given_window(handle) { standard_reset.bind_call(self) }
        close_window(handle)
      end
      standard_reset.bind_call(self)
    end
  end)
end
