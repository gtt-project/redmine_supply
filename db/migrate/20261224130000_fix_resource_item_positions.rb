# New items have to start without a position: Redmine then puts them at the end
# of their list. The old default of 0 gave all of them the same place.
class FixResourceItemPositions < ActiveRecord::Migration[5.2]
  class Item < ActiveRecord::Base
    self.table_name = :resource_items
    self.inheritance_column = nil
  end

  def up
    change_column_default :resource_items, :position, from: 0, to: nil
    number_items
  end

  def down
    change_column_default :resource_items, :position, from: nil, to: 0
  end

  # Numbers the items of each list from 1, in the order they have now.
  def number_items
    lists = Item.pluck(:project_id, :type, :position, :id)
                .group_by { |project_id, type, _, _| [project_id, type] }
    lists.each_value do |items|
      ids = items.sort_by { |_, _, position, id| [position.to_i, id] }.map(&:last)
      ids.each.with_index(1) do |id, position|
        Item.where(id: id).update_all position: position
      end
    end
  end
end
