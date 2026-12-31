# frozen_string_literal: true

module RedmineBatteryField
  # Reading and writing battery energy in watt-hours.
  module Energy
    NUMBER = /\d+(?:[.,]\d+)?/
    ENERGY = /\A(?:(?<count>\d+)\s*x\s*)?(?<energy>#{NUMBER})\s*(?<unit>wh|kwh)?\z/
    CHARGE = /(?<charge>#{NUMBER})\s*(?<unit>mah|ah)/
    VOLTS = /(?<volts>#{NUMBER})\s*v/
    CHARGE_FIRST = /\A(?:(?<count>\d+)\s*x\s*)?#{CHARGE}\s*(?:at|@|x)?\s*#{VOLTS}\z/
    VOLTS_FIRST = /\A(?:(?<count>\d+)\s*x\s*)?#{VOLTS}\s*(?:x\s*)?#{CHARGE}\z/

    # '100 Ah 12 V' => 1200.0, '2 x 12.8 V 100 Ah' => 2560.0, '1,2 kWh' => 1200.0, '100 Ah' => nil.
    # No unit means watt-hours. Amp-hours alone say nothing about energy, so the voltage is required.
    def self.parse(text)
      text = text.to_s.strip.downcase.tr('×*', 'xx')
      match = CHARGE_FIRST.match(text) || VOLTS_FIRST.match(text)
      value =
        if match
          number(match[:charge]) * number(match[:volts]) / (match[:unit] == 'mah' ? 1000 : 1)
        elsif (match = ENERGY.match(text))
          number(match[:energy]) * (match[:unit] == 'kwh' ? 1000 : 1)
        end
      value && (value * (match[:count] || 1).to_i).round(3).to_f
    end

    def self.number(text)
      text.tr(',', '.').to_r
    end

    # Without a pointless '.0'.
    def self.store(watt_hours, digits = 3)
      value = watt_hours.to_f.round(digits)
      (value == value.to_i ? value.to_i : value).to_s
    end

    # '1280' => '1280 Wh (106.7 Ah at 12 V)'
    def self.pretty(value)
      "#{store(value)} Wh (#{store(value.to_f / 12, 1)} Ah at 12 V)"
    end
  end
end
