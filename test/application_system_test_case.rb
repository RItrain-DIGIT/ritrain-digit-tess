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
