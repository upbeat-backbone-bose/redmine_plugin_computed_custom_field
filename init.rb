Redmine::Plugin.register :computed_custom_field do
  name 'Computed custom field'
  author 'Yakov Annikov'
  url 'https://github.com/upbeat-backbone-bose/redmine_plugin_computed_custom_field'
  description 'Custom fields whose value is computed from a formula.'
  version '1.0.8'
  settings default: {}
end

$LOAD_PATH.unshift "#{File.dirname(__FILE__)}/lib"

# Redmine pushes the plugin's `lib` directory into Rails.autoloaders.main, so
# every file below is also a Zeitwerk managed file and is expected to define
# the constant matching its path.
#
# The files are loaded explicitly with `require` rather than
# `require_dependency`:
#
#   * `require_dependency` is deprecated since Rails 7.1 and is scheduled for
#     removal in Rails 9;
#   * the modules must not be wrapped in a `defined?(...)` guard. Zeitwerk
#     registers an autoload for `ComputedCustomField::ModelPatch` and friends
#     as soon as the plugin's `lib` directory is added to the autoload paths,
#     and `defined?` reports a pending autoload as an existing constant. The
#     guard would therefore silently skip the definition and the plugin would
#     fail with `uninitialized constant ComputedCustomField::ModelPatch`
#     whenever the application does not eager load the plugin.
#
# The order matters: `computed_custom_field` defines the namespace that the
# other files reopen.
require 'computed_custom_field'
require 'computed_custom_field/formula_validator'
require 'computed_custom_field/custom_field_patch'
require 'computed_custom_field/custom_fields_helper_patch'
require 'computed_custom_field/issue_patch'
require 'computed_custom_field/model_patch'
require 'computed_custom_field/hooks'

Rails.application.config.to_prepare do
  ComputedCustomField.patch_models
end
