require File.expand_path('../../test_helper', __FILE__)

# The validator decides whether an administrator is allowed to save a formula.
class FormulaValidatorTest < ComputedCustomFieldTestCase
  def test_syntax_error_is_reported_on_the_formula
    field = field_with_string_format
    field.formula = '1 +'

    refute field.valid?
    assert field.errors[:formula].any?,
           'a SyntaxError must be reported instead of escaping the validator'
  end

  def test_runtime_error_is_reported_on_the_formula
    field = field_with_float_format
    field.formula = '1/0'

    refute field.valid?
    assert_match(/divided by 0/, field.errors[:formula].join)
  end

  # A formula may refer to a custom field that does not exist (a typo, or a
  # field that was deleted). That has to resolve to nil rather than blow up.
  def test_unknown_custom_field_id_evaluates_to_nil
    field = field_with_string_format
    field.formula = 'cfs[999999]'

    assert field.valid?, field.errors.full_messages.join(', ')
  end

  def test_unknown_custom_field_id_in_arithmetic_is_reported
    field = field_with_int_format
    field.formula = '1 + cfs[999999]'

    refute field.valid?
    assert field.errors[:formula].any?
  end

  def test_formula_may_use_the_customized_object
    field = field_with_string_format
    field.formula = 'subject'

    assert field.valid?, field.errors.full_messages.join(', ')
  end
end
