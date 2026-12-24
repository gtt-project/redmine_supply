# frozen_string_literal: true

module SupplyIconsHelper
  # Content of a link with an icon. Redmine 6.0 and later draw icons as SVG,
  # Redmine 5.1 does it with the CSS class of the link.
  def supply_icon(name, label, icon_only: false)
    if respond_to?(:sprite_icon)
      sprite_icon(name, label, icon_only: icon_only)
    else
      icon_only ? '' : label
    end
  end
end
