require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "assigns an employee number on create" do
    user = build_user

    assert user.save
    assert_match(/\AEMP-\d{4}\z/, user.employee_number)
  end

  test "rejects an unknown role" do
    user = build_user(role: "owner")

    assert_not user.valid?
    assert_includes user.errors[:role], "is not included in the list"
  end

  test "an inactive account cannot authenticate" do
    user = build_user(active: false)
    user.save!

    assert_not user.active_for_authentication?
  end

  test "recognises manager and admin roles" do
    assert build_user(role: "admin").admin?
    assert build_user(role: "manager").manager?
    assert build_user(role: "cashier").cashier?
    assert build_user(role: "manager").manager_or_admin?
    assert_not build_user(role: "cashier").manager_or_admin?
  end

  private

  def build_user(attributes = {})
    User.new({
      full_name: "Test Employee",
      email: "employee-#{SecureRandom.hex(4)}@test.local",
      role: "cashier",
      active: true,
      password: "password123",
      password_confirmation: "password123"
    }.merge(attributes))
  end
end
