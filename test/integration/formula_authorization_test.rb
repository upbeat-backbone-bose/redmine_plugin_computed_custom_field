require File.expand_path('../../test_helper', __FILE__)

# SECURITY.md states that a formula can only be written by an administrator,
# because a formula is Ruby code that runs inside the Redmine process. That is
# enforced by Redmine's CustomFieldsController rather than by the plugin, so
# this asserts the boundary the plugin relies on.
class FormulaAuthorizationTest < Redmine::IntegrationTest
  # Redmine loads `fixtures :all` globally, which the login helpers need.

  def test_non_admin_cannot_open_the_custom_field_form
    log_user 'jsmith', 'jsmith'

    get '/custom_fields/new', params: {type: 'IssueCustomField'}

    assert_response :forbidden
  end

  def test_admin_can_open_the_custom_field_form
    log_user 'admin', 'admin'

    get '/custom_fields/new', params: {type: 'IssueCustomField'}

    assert_response :success
    assert_select 'textarea#custom_field_formula'
    assert_select 'input#custom_field_is_computed'
  end

  def test_non_admin_cannot_write_a_formula
    field = IssueCustomField.create!(name: 'guarded', field_format: 'string', is_for_all: true)
    log_user 'jsmith', 'jsmith'

    patch "/custom_fields/#{field.id}",
          params: {custom_field: {formula: 'system("id")', is_computed: '1'}}

    assert_response :forbidden

    field.reload
    assert_nil field.formula
    refute field.is_computed
  end
end
