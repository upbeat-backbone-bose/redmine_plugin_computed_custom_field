module ComputedCustomField
  # Redmine models that can carry computed custom fields.
  def self.patched_models
    [Enumeration, Group, Issue, Project, TimeEntry, User, Version]
  end

  # Applies the plugin's patches to the Redmine models and helpers.
  #
  # This is called from the `to_prepare` hook configured in init.rb rather
  # than at file load time, so that the patches are re-applied after every
  # code reload. Every patch is guarded, therefore calling this method more
  # than once is harmless.
  def self.patch_models
    patched_models.each do |model|
      next if model.ancestors.include?(ComputedCustomField::ModelPatch)

      model.send :include, ComputedCustomField::ModelPatch
    end

    prepend_to_issue
    include_in_custom_field
    include_in_custom_fields_helper
  end

  def self.prepend_to_issue
    return if Issue.ancestors.include?(ComputedCustomField::IssuePatch)

    Issue.prepend ComputedCustomField::IssuePatch
  end

  def self.include_in_custom_field
    return if CustomField.ancestors.include?(ComputedCustomField::CustomFieldPatch)

    CustomField.send :include, ComputedCustomField::CustomFieldPatch
  end

  def self.include_in_custom_fields_helper
    return if CustomFieldsHelper.ancestors.include?(ComputedCustomField::CustomFieldsHelperPatch)

    CustomFieldsHelper.send :include, ComputedCustomField::CustomFieldsHelperPatch
  end
end
