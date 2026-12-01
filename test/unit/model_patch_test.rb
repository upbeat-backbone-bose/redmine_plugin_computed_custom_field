require File.expand_path('../../test_helper', __FILE__)

class ModelPatchTest < ComputedCustomFieldTestCase
  def test_invalid_computation
    field = field_with_string_format
    field.update_attribute(:formula, '1/0')
    exception = assert_raise ActiveRecord::RecordInvalid do
      issue.save!
    end
    message = 'Validation failed: Error while formula computing in field ' \
              "\"#{field.name}\": divided by 0"
    assert_equal message, exception.message
  end

  def test_bool_computation
    field = field_with_bool_format
    field.update(formula: '1 == 1')
    issue.save
    assert_equal '1', issue.custom_field_value(field.id)

    field.update(formula: '1 == 0')
    issue.save
    assert_equal '0', issue.custom_field_value(field.id)
  end

  def test_string_computation
    field = field_with_string_format
    field.update_attribute(:formula, 'cfs[1]')
    issue.save
    assert_equal 'MySQL', issue.custom_field_value(field.id)
  end

  def test_list_computation
    field = field_with_list_format
    formula = '"Stable" if id == 3'
    field.update_attribute(:formula, formula)
    issue.save
    assert_equal 'Stable', issue.custom_field_value(field.id)
  end

  def test_multiple_list_computation
    field = field_with_list_format
    formula = "['Stable', 'Beta'] if id == #{issue.id}"
    field.update(formula: formula, multiple: true)
    issue.save!
    assert_equal %w[Beta Stable], issue.custom_field_value(field.id).sort
  end

  def test_float_computation
    field = field_with_float_format
    field.update_attribute(:formula, 'id/2.0')
    issue.save
    assert_equal '1.5', issue.custom_field_value(field.id)
  end

  def test_int_computation
    field = field_with_int_format
    field.update_attribute(:formula, 'id/2.0')
    issue.save
    assert_equal '1', issue.custom_field_value(field.id)
  end

  def test_date_computation
    field = field_with_date_format
    field.update_attribute(:formula, 'Date.new(2017, 1, 18)')
    issue.save
    assert_equal '2017-01-18', issue.custom_field_value(field.id)
  end

  def test_user_computation
    field = field_with_user_format
    field.update_attribute(:formula, 'assigned_to')
    issue.save
    assert_equal '3', issue.custom_field_value(field.id)
  end

  def test_multiple_user_computation
    field = field_with_user_format
    field.update(formula: '[assigned_to, author_id]', multiple: true)
    issue.save
    assert_equal %w[2 3], issue.custom_field_value(field.id).sort
  end

  def test_link_computation
    return if Redmine::VERSION.to_s < '2.5'
    field = field_with_link_format
    field.update_attribute(:formula, '"http://example.com/"')
    issue.save
    assert_equal 'http://example.com/', issue.custom_field_value(field.id)
  end

  # A computed field starts with an empty formula, which must not break saving.
  def test_blank_formula_does_not_raise
    string_field = field_with_string_format
    int_field = field_with_int_format
    string_field.update_attribute(:formula, '')
    int_field.update_attribute(:formula, '')

    assert issue.save, issue.errors.full_messages.join(', ')
    assert_equal '', issue.custom_field_value(string_field.id)
    assert_equal '0', issue.custom_field_value(int_field.id)
  end

  def test_formula_with_unknown_custom_field_id_is_reported_on_save
    field = field_with_int_format
    field.update_attribute(:formula, '1 + cfs[999999]')

    exception = assert_raise ActiveRecord::RecordInvalid do
      issue.save!
    end
    assert_match(/Error while formula computing/, exception.message)
  end

  # A formula may build on the value of another computed field of the same
  # object. The fields are evaluated in one pass, in custom field order.
  def test_computed_field_may_depend_on_another_computed_field
    first = computed_field('int', name: 'chain base')
    first.update_attribute(:formula, 'id * 2')
    second = computed_field('int', name: 'chain derived')
    second.update_attribute(:formula, "cfs[#{first.id}] + 1")

    assert issue.save, issue.errors.full_messages.join(', ')

    base = issue.custom_field_value(first.id).to_i
    assert_equal base, issue.id * 2
    assert_equal (base + 1).to_s, issue.custom_field_value(second.id)
  end

  # ModelPatch is included into six other models besides Issue.
  def test_project_computation
    field = ProjectCustomField.create(name: 'computed identifier', is_computed: true,
                                      field_format: 'string', is_for_all: true)
    field.update_attribute(:formula, 'identifier')

    assert project.save, project.errors.full_messages.join(', ')
    assert_equal 'ecookbook', project.custom_field_value(field.id)
  end
end
