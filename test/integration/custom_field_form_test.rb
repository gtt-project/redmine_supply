require_relative '../test_helper'

class CustomFieldFormTest < Redmine::IntegrationTest
  fixtures :users, :email_addresses, :user_preferences, :roles, :projects

  def test_create_supply_item_custom_field
    log_user 'admin', 'admin'

    get '/custom_fields/new', params: { type: 'SupplyItemCustomField' }
    assert_response :success
    assert_select '#custom_field_project_ids label', text: /eCookbook/

    assert_difference 'SupplyItemCustomField.count' do
      post '/custom_fields', params: {
        type: 'SupplyItemCustomField',
        custom_field: { name: 'Color', field_format: 'string', visible: '1',
                        is_for_all: '0', project_ids: ['', '1'] }
      }
    end
    field = SupplyItemCustomField.find_by_name 'Color'
    assert_equal [1], field.project_ids

    get "/custom_fields/#{field.id}/edit"
    assert_response :success
  end
end
