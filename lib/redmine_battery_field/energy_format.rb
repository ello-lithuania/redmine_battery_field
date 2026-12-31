# frozen_string_literal: true

module RedmineBatteryField
  # Stored as a plain number, so filters, sorting and totals work as for a float field.
  class EnergyFormat < Redmine::FieldFormat::FloatFormat
    add 'energy_wh'
    self.form_partial = nil
    self.totalable_supported = true

    def label
      'label_energy_wh'
    end

    # Text that cannot be read is kept as typed, so that the form can show it next to the error.
    def set_custom_field_value(custom_field, custom_field_value, value)
      value = super
      value.is_a?(Array) ? value.map { |v| normalize(v) } : normalize(value)
    end

    def validate_single_value(custom_field, value, customized=nil)
      Energy.parse(value) ? [] : [::I18n.t(:error_energy_wh)]
    end

    def formatted_value(view, custom_field, value, customized=nil, html=false)
      Array.wrap(value).reject(&:blank?).map { |v| Energy.parse(v) ? Energy.pretty(v) : v.to_s }.join(', ')
    end

    private

    def normalize(value)
      number = Energy.parse(value)
      number ? Energy.store(number) : value
    end
  end
end
