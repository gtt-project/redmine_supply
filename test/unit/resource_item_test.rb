require_relative '../test_helper'
require_relative '../../db/migrate/20261224130000_fix_resource_item_positions'

class ResourceItemTest < ActiveSupport::TestCase
  fixtures :projects

  def setup
    @project = Project.find 'ecookbook'
  end

  test 'new items go to the end of their own list' do
    a, b = create_assets 'a', 'b'
    human = Human.create! project: @project, name: 'human'
    other = Asset.create! project: Project.find('onlinestore'), name: 'other'

    assert_equal [1, 2], [a, b].map { |i| i.reload.position }
    assert_equal 1, human.reload.position
    assert_equal 1, other.reload.position
  end

  test 'items keep the order they are moved to' do
    create_assets 'a', 'b', 'c', 'd'

    Asset.find_by_name('d').update! position: 2
    assert_equal %w(a d b c), sorted_names

    Asset.find_by_name('a').update! position: 4
    assert_equal %w(d b c a), sorted_names
  end

  test 'migration numbers existing items and keeps their order' do
    a, b, c = create_assets 'a', 'b', 'c'
    human = Human.create! project: @project, name: 'human'
    # c was moved to the end, the others still have the old default
    ResourceItem.where(id: [a.id, b.id, human.id]).update_all position: 0
    ResourceItem.where(id: c.id).update_all position: 5

    FixResourceItemPositions.new.number_items

    assert_equal [1, 2, 3], [a, b, c].map { |i| i.reload.position }
    assert_equal 1, human.reload.position
  end

  private

  def create_assets(*names)
    names.map { |name| Asset.create! project: @project, name: name }
  end

  def sorted_names
    Asset.where(project: @project).sorted.pluck :name
  end
end
