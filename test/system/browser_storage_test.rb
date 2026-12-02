require 'application_system_test_case'

class BrowserStorageTest < ApplicationSystemTestCase
  test 'reset clears browser storage between tests' do
    visit events_path
    page.execute_script(<<~JS)
      document.cookie = 'reset_test=value; path=/';
      localStorage.setItem('reset_test', 'value');
      sessionStorage.setItem('reset_test', 'value');
    JS

    Capybara.reset_sessions!
    visit events_path

    assert_nil page.evaluate_script("localStorage.getItem('reset_test')")
    assert_nil page.evaluate_script("sessionStorage.getItem('reset_test')")
    assert_not_includes page.evaluate_script('document.cookie'), 'reset_test=value'
  end
end
