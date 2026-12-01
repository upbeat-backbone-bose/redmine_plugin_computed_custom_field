require File.expand_path('../../test_helper', __FILE__)
require File.expand_path('../../../db/migrate/20170205204732_convert_custom_fields', __FILE__)

# The conversion migration only does something for the legacy 'computed' field
# format, which no Redmine fixture produces, so it is never exercised by a
# fresh installation. It runs when an installation is upgraded from plugin
# 0.x.
class ConvertCustomFieldsMigrationTest < ComputedCustomFieldTestCase
  def test_converts_a_legacy_computed_field
    field = legacy_field(formula: 'cfs[1]', output_format: 'integer')

    ConvertCustomFields.new.up

    field.reload
    assert field.is_computed
    assert_equal 'int', field.field_format
    assert_equal 'cfs[1]', field.formula
  end

  def test_output_format_is_stored_verbatim
    # A value that would have broken the interpolated UPDATE statement the
    # migration used to build.
    hostile = "link' WHERE 1=1 --"
    field = legacy_field(formula: '"x"', output_format: hostile)

    ConvertCustomFields.new.up

    assert_equal hostile, field.reload.field_format
  end

  private

  def legacy_field(formula:, output_format:)
    field = IssueCustomField.create(name: 'legacy', field_format: 'string', is_for_all: true)
    # Populate the store through the model so the column coder runs, then force
    # the legacy format directly: the 'computed' format no longer exists, so
    # the field cannot be saved with it any more.
    field.format_store = {formula: formula, output_format: output_format}
    assert field.save(validate: false), field.errors.full_messages.join(', ')
    field.update_columns(field_format: 'computed')
    field
  end
end
