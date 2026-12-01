require File.expand_path('../../test_helper', __FILE__)

# Guards the patch wiring itself. Redmine re-runs the plugin initializer on
# every code reload, so ComputedCustomField.patch_models is called repeatedly
# and must stay idempotent.
class PatchTest < ComputedCustomFieldTestCase
  def test_patch_models_is_idempotent
    assert_equal 1, model_patch_count, 'ModelPatch should be included exactly once'

    ComputedCustomField.patch_models
    ComputedCustomField.patch_models

    assert_equal 1, model_patch_count, 'repeated calls must not include the patch again'
  end

  def test_all_patches_are_attached
    assert Issue.ancestors.include?(ComputedCustomField::IssuePatch)
    assert CustomField.ancestors.include?(ComputedCustomField::CustomFieldPatch)
    assert CustomFieldsHelper.ancestors.include?(ComputedCustomField::CustomFieldsHelperPatch)
    assert ComputedCustomField::Hooks.ancestors.include?(Redmine::Hook::ViewListener)
  end

  def test_every_patched_model_gets_the_validation_hook
    ComputedCustomField.patched_models.each do |model|
      assert model.ancestors.include?(ComputedCustomField::ModelPatch),
             "#{model.name} should include ModelPatch"
    end
  end

  def test_computed_fields_are_read_only_attributes
    field = field_with_string_format
    admin = User.find(1)

    assert_includes issue.read_only_attribute_names(admin), field.id.to_s
    refute issue.editable_custom_field_values(admin).any? { |value| value.custom_field_id == field.id }
  end

  def test_non_computed_fields_stay_editable
    field = field_with_string_format
    field.update_column(:is_computed, false)
    admin = User.find(1)

    refute_includes issue.read_only_attribute_names(admin), field.id.to_s
  end

  private

  def model_patch_count
    Issue.ancestors.count { |ancestor| ancestor == ComputedCustomField::ModelPatch }
  end
end
