# frozen_string_literal: true

Redmine::Plugin.register :redmine_battery_field do
  name 'Battery energy custom field (Wh)'
  author 'aktyviam.lt'
  author_url 'https://aktyviam.lt/'
  description 'Adds a "Battery energy" custom field format: type 100 Ah 12 V, 20000 mAh 3.7 V or 1.2 kWh, store watt-hours, show Wh and Ah at 12 V.'
  version '1.0.0'
  url 'https://github.com/ello-lithuania/redmine_battery_field'
  requires_redmine version_or_higher: '5.1.0'
end

# Referencing the class loads it, which registers the field format.
RedmineBatteryField::EnergyFormat
