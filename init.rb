Redmine::Plugin.register :computed_custom_field do
  name 'Computed custom field'
  author 'Yakov Annikov'
  url 'https://github.com/upbeat-backbone-bose/redmine_plugin_computed_custom_field'
  description 'Custom fields whose value is computed from a formula.'
  version '1.0.8'
  settings default: {}
end

# Redmine pushes the plugin's `lib` directory into Rails.autoloaders.main, so
# every file below is a Zeitwerk managed file that is loaded on demand and is
# expected to define the constant matching its path.
#
# The files must therefore NOT be `require`d here. Requiring a Zeitwerk
# managed file and letting Zeitwerk autoload it as well can execute the file
# twice, which breaks the ActiveSupport::Concern based patches
# (`Cannot define multiple 'included' blocks for a Concern`). For the same
# reason the modules must not be wrapped in a `defined?(...)` guard: Zeitwerk
# registers an autoload for `ComputedCustomField::ModelPatch` and friends as
# soon as the plugin's `lib` directory is added to the autoload paths, and
# `defined?` reports a pending autoload as an existing constant, so the guard
# would silently skip the definition.
#
# Referencing the constants is enough, Zeitwerk loads the matching file.
# Redmine re-runs this initializer after every code reload, so the patches are
# re-applied then as well.
ComputedCustomField.patch_models
