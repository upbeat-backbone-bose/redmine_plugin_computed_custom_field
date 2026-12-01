module ComputedCustomField
  # Redmine models that can carry computed custom fields.
  def self.patched_models
    [Enumeration, Group, Issue, Project, TimeEntry, User, Version]
  end

  # Applies the plugin's patches to the Redmine models and helpers.
  #
  # Every patch is guarded, therefore calling this method more than once is
  # harmless. It is called from the plugin initializer, which Redmine re-runs
  # after every code reload.
  def self.patch_models
    patched_models.each do |model|
      next if model.ancestors.include?(ComputedCustomField::ModelPatch)

      model.send :include, ComputedCustomField::ModelPatch
    end

    prepend_to_issue
    include_in_custom_field
    include_in_custom_fields_helper
    register_hook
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

  # Loads the hook listener. Its class body registers the listener with
  # Redmine's hook system, which only happens once the class is loaded.
  def self.register_hook
    ComputedCustomField::Hooks
  end
end
