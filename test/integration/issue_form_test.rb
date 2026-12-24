require_relative '../test_helper'

class IssueFormTest < Redmine::IntegrationTest
  fixtures :all

  def setup
    super
    User.current = nil
    @issue = Issue.find 1
    @project = @issue.project
    %w(supply resource).each { |name| EnabledModule.create! project: @project, name: name }
    Role.find(1).add_permission! :view_issue_supply_items, :manage_issue_supply_items,
                                 :view_issue_resources, :manage_issue_resources

    @supply_item = SupplyItem.generate! project: @project
    @issue.issue_supply_items.create! supply_item: @supply_item, quantity: 2
    @issue.issue_resource_items.create! resource_item: Asset.generate!(project: @project)
  end

  def test_items_can_be_removed_in_the_issue_form
    log_user 'jsmith', 'jsmith'
    get '/issues/1/edit'
    assert_response :success

    assert_select '.issue_supply_item_wrap a.icon-del[title]', count: 1
    assert_select '.issue_resource_item_wrap a.icon-del[title]', count: 1

    # since Redmine 6.0 a link without an SVG icon would be invisible
    if IssuesController.helpers.respond_to? :sprite_icon
      assert_select '.issue_supply_item_wrap a.icon-del svg', count: 1
      assert_select '.issue_resource_item_wrap a.icon-del svg', count: 1
    end
  end
end
