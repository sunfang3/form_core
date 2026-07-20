# frozen_string_literal: true

require "test_helper"

class NavigationTest < ActionDispatch::IntegrationTest
  test "renders the form index through the Rails 8 asset pipeline" do
    get root_url

    assert_response :success
    assert_select "title", "Form Core"
    assert_select "link[href*='application']"
    assert_select "script[src*='application']"
  end

  test "creates a form and renders its field editor" do
    assert_difference("Form.count") do
      post forms_url, params: { form: { title: "Rails 8 form", description: "Ready" } }
    end

    form = Form.order(:id).last
    assert_redirected_to form_fields_url(form)

    follow_redirect!
    assert_response :success
    assert_select ".title", "Rails 8 form"
  end

  test "renders a generated dynamic form preview" do
    form = Form.create!(title: "Preview")
    Fields::IntegerField.create!(
      form: form,
      section: form.sections.first,
      name: "age",
      label: "Age",
      accessibility: :read_and_write
    )

    get form_preview_url(form)

    assert_response :success
    assert_select "input[name='preview[age]']"
  end
end
