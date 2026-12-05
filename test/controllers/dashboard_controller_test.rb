require "test_helper"

class DashboardControllerTest < ActionDispatch::IntegrationTest
  test "renders translated headings in Arabic" do
    get root_path(locale: :ar)

    assert_response :success
    assert_includes response.body, I18n.t("headings.counter_open", locale: :ar)
    assert_includes response.body, I18n.t("headings.recent_orders", locale: :ar)
    assert_select "html[dir='rtl']"
  end

  test "renders Arabic dates and Arabic-Indic digits" do
    get root_path(locale: :ar)

    assert_response :success
    month_name = I18n.t("date.month_names", locale: :ar)[Date.current.month]
    assert_includes response.body, month_name
    assert_match(/[٠-٩]/, response.body)
  end

  test "sidebar renders the dashboard label, not a translation subtree" do
    get root_path
    assert_response :success
    assert_select "p.sidebar-section-label", text: "Dashboard"
    assert_not_includes response.body, "front_counter"

    get root_path(locale: :ar)
    assert_response :success
    assert_select "p.sidebar-section-label", text: I18n.t("dashboard", locale: :ar)
    assert_not_includes response.body, "front_counter"
  end

  test "renders the sidebar toggle" do
    get root_path

    assert_response :success
    assert_select "button[data-sidebar-target='toggle'][aria-controls='app-sidebar']"
    assert_select "aside#app-sidebar[data-sidebar-target='sidebar']"
  end
end
