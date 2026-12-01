require File.expand_path(File.dirname(__FILE__) + '/../../../test/test_helper')
require File.expand_path('../fixtures_helper', __FILE__)
require File.expand_path('../methods_helper', __FILE__)
require File.expand_path('../../init', __FILE__)

ComputedCustomField.patch_models

class ComputedCustomFieldTestCase < ActiveSupport::TestCase
  fixtures FixturesHelper.fixtures
  include MethodsHelper
end

UI_TEST_CASE_CLASS = if Rails::VERSION::MAJOR >= 5
                       require File.expand_path(File.dirname(__FILE__) + '/../../../test/application_system_test_case')
                       ApplicationSystemTestCase
                     else
                       require File.expand_path(File.dirname(__FILE__) + '/../../../test/ui/base')
                       Redmine::UiTest::Base
                     end

# Capybara 3.40 resets the browser session with Storage.clearDataForOrigin and
# the origin "*", which Chrome 158 and later reject with
# "invalid argument: * is not a valid URL". Redmine 6.1 and 7.0 ship a
# workaround in test/application_system_test_case.rb, Redmine 5.1 and 6.0 do
# not, so the plugin supplies one for those.
# See https://github.com/teamcapybara/capybara/issues/2865
module ComputedCustomField
  module ClearStorageWithoutWildcardOrigin
    private

    def execute_cdp(cmd, params = {})
      return super unless cmd == 'Storage.clearDataForOrigin' && params[:origin] == '*'

      storage_types = params[:storageTypes].to_s.split(',')
      super('Network.clearBrowserCookies') if storage_types.delete('cookies')

      origin = ENV['CAPYBARA_APP_HOST'] || Capybara.current_session.server&.base_url
      if origin && storage_types.any?
        super(cmd, params.merge(origin: origin, storageTypes: storage_types.join(',')))
      end
    end
  end
end

begin
  require 'capybara/selenium/driver'
  require 'capybara/selenium/driver_specializations/chrome_driver'

  chrome_driver = Capybara::Selenium::Driver::ChromeDriver
  unless chrome_driver.ancestors.any? { |mod| mod.name.to_s.include?('ClearStorageWithoutWildcardOrigin') }
    chrome_driver.prepend(ComputedCustomField::ClearStorageWithoutWildcardOrigin)
  end
rescue LoadError
  # Capybara without Selenium support, or an older version without the Chrome
  # driver specialization: nothing to patch.
end
