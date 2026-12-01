if defined?(ActiveRecord::Migration) && ActiveRecord::Migration.respond_to?(:[])
  class ComputedCustomFieldMigration < ActiveRecord::Migration[4.2]; end
else
  class ComputedCustomFieldMigration < ActiveRecord::Migration; end
end

class ConvertCustomFields < ComputedCustomFieldMigration
  OUTPUT_FORMAT_ALIASES = { 'integer' => 'int', 'percentage' => 'float' }.freeze

  def up
    CustomField.where(field_format: 'computed').find_each do |field|
      store = field.format_store || {}
      output_format = store[:output_format].to_s
      format = OUTPUT_FORMAT_ALIASES.fetch(output_format, output_format)

      # update_columns instead of update_attribute: the legacy 'computed' field
      # format no longer exists, so CustomField#format returns nil and the
      # before_save callback that calls format.before_custom_field_save would
      # raise. A migration must not run model callbacks in the first place.
      #
      # The statement is built by ActiveRecord, so field_format is quoted
      # instead of being interpolated into SQL.
      field.update_columns(formula: store[:formula],
                           is_computed: true,
                           field_format: format)
    end
  end
end
