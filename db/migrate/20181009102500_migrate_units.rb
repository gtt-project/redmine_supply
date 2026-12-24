class MigrateUnits < ActiveRecord::Migration[5.2]
  def up
    if cf = RedmineSupply.unit_cf
      SupplyItem.find_each do |i|
        if unit = unit_names[i.unit]
          unless cf.possible_values.include? unit
            cf.possible_values += [unit]
            cf.save
          end

          execute "insert into #{CustomValue.table_name}(customized_id, customized_type, custom_field_id, value) values(#{ActiveRecord::Base.connection.quote i.id}, 'SupplyItem', #{ActiveRecord::Base.connection.quote cf.id}, #{ActiveRecord::Base.connection.quote unit})"
        end
      end

      cf.update_column :is_required, true
    end
  end

  private

  # The unit column holds the place of the unit in units.yml, counted from 1.
  def unit_names
    @unit_names ||= YAML.load(
      IO.read(Rails.root.join("plugins/redmine_supply/config/units.yml"))
    )["units"].each.with_index(1).to_h { |unit, idx| [idx, unit] }
  end
end
