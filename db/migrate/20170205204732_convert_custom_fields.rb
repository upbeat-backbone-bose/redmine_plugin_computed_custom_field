if defined?(ActiveRecord::Migration) && ActiveRecord::Migration.respond_to?(:[])
  class ComputedCustomFieldMigration < ActiveRecord::Migration[4.2]; end
else
  class ComputedCustomFieldMigration < ActiveRecord::Migration; end
end

class ConvertCustomFields < ComputedCustomFieldMigration
  OUTPUT_FORMAT_ALIASES = { 'integer' => 'int', 'percentage' => 'float' }.freeze

  def up
    fields = CustomField.where(field_format: 'computed')
    fields.each do |field|
      field.update_attribute(:formula, field.format_store[:formula])
      format = OUTPUT_FORMAT_ALIASES.fetch(field.format_store[:output_format].to_s,
                                           field.format_store[:output_format].to_s)
      # The previous implementation built the statement by string
      # interpolation, which made `field_format` an injection point. Let
      # ActiveRecord quote the values instead.
      CustomField.where(id: field.id).update_all(is_computed: true, field_format: format)
    end
  end
end
