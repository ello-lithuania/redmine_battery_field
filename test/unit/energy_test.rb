# frozen_string_literal: true

require File.expand_path('../../../../test/test_helper', __dir__)

class EnergyTest < ActiveSupport::TestCase
  fixtures :all

  Energy = RedmineBatteryField::Energy

  def test_reads_common_spellings
    {
      '100 Ah 12 V' => 1200.0, '100Ah@12V' => 1200.0, '12.8 V 100 Ah' => 1280.0, '2 x 12,8 V 100 Ah' => 2560.0,
      '20000 mAh 3.7 V' => 74.0, '100 Ah x 12 V' => 1200.0, '1,2 kWh' => 1200.0, '2 × 500 Wh' => 1000.0,
      '518' => 518.0, '0' => 0.0
    }.each { |text, wh| assert_equal wh, Energy.parse(text), text }
  end

  def test_rejects_other_text
    ['abc', '', '100 Ah', '12 V', '-5 Wh', '60 W', '12 V 12 V', '1.5 x 100 Wh', "12 Wh\nx"].each do |text|
      assert_nil Energy.parse(text), text
    end
  end

  def test_pretty
    assert_equal '1200 Wh (100 Ah at 12 V)', Energy.pretty('1200')
    assert_equal '1280 Wh (106.7 Ah at 12 V)', Energy.pretty('1280')
  end

  def test_custom_field
    field = IssueCustomField.new(:name => 'Value', :field_format => 'energy_wh')
    assert_equal '1200', field.format.set_custom_field_value(field, nil, '100 Ah 12 V')
    assert_empty field.format.validate_single_value(field, '1200')
    assert_equal '1200 Wh (100 Ah at 12 V)', field.format.formatted_value(nil, field, '1200')
    assert_equal '', field.format.formatted_value(nil, field, '')
  end

  def test_issue_stores_the_number_and_filter_finds_it
    field = IssueCustomField.generate!(:name => 'Value', :field_format => 'energy_wh', :is_for_all => true,
                                       :is_filter => true, :trackers => Tracker.all)
    issue = Issue.generate!(:project_id => 1, :tracker_id => 1, :custom_field_values => { field.id => '100 Ah 12 V' })
    assert_equal '1200', issue.reload.custom_field_value(field)

    issue.custom_field_values = { field.id => '100 Ah' }
    assert_not issue.valid?

    query = IssueQuery.new(:name => '_', :filters => {})
    query.add_filter("cf_#{field.id}", '><', ['1100', '1300'])
    assert_includes query.issues.map(&:id), issue.id
  end
end
