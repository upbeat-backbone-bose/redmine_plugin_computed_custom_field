require File.expand_path('../../test_helper', __FILE__)

# The available custom fields list is rendered into the administrator's custom
# field form, so the custom field names it prints come from stored data.
class CustomFieldsHelperPatchTest < ComputedCustomFieldTestCase
  # Minimal ActionView stand-in: the helper only needs the tag builders and
  # translation, not a full render context.
  class ViewContext
    include ActionView::Helpers::TagHelper
    include ActionView::Helpers::FormTagHelper
    include CustomFieldsHelper

    def l(*args, **options)
      I18n.translate(*args, **options)
    end
  end

  def test_option_labels_are_html_escaped
    hostile = field_with_string_format
    hostile.update_attribute(:name, '<script>alert(1)</script>')
    edited = IssueCustomField.create(name: 'edited', field_format: 'string', is_for_all: true)

    html = view.render_options_for_computed_custom_fields_select(edited)

    assert_includes html, '&lt;script&gt;'
    refute_includes html, '<script>alert(1)</script>'
  end

  def test_options_exclude_the_field_being_edited_and_other_types
    other_issue_field = IssueCustomField.create(name: 'other issue field', field_format: 'string',
                                                is_for_all: true)
    project_field = ProjectCustomField.create(name: 'project field', field_format: 'string',
                                              is_for_all: true)
    edited = IssueCustomField.create(name: 'edited', field_format: 'string', is_for_all: true)

    html = view.render_options_for_computed_custom_fields_select(edited)

    assert_includes html, %(value="#{other_issue_field.id}")
    refute_includes html, %(value="#{project_field.id}")
    refute_includes html, %(value="#{edited.id}")
  end

  def test_select_tag_is_multiple_and_sized
    field = IssueCustomField.create(name: 'target', field_format: 'string', is_for_all: true)

    html = view.render_computed_custom_fields_select(field)

    assert_includes html, 'id="available_cfs"'
    assert_includes html, 'size="5"'
    assert_match(/multiple/, html)
  end

  private

  def view
    @view ||= ViewContext.new
  end
end
