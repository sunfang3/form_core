# frozen_string_literal: true

module Fields
  TYPE_NAMES = %w[
    text boolean decimal integer
    date datetime
    choice multiple_choice
    select multiple_select
    integer_range decimal_range date_range datetime_range
    nested_form multiple_nested_form
    attachment multiple_attachment
    resource_select multiple_resource_select
    resource multiple_resource
  ].freeze

  def self.types
    TYPE_NAMES.map { |type| const_get("#{type.camelize}Field") }
  end

  def self.fetch(type_key)
    class_name = type_key.to_s.camelize
    class_name = "#{class_name}Field" unless class_name.end_with?("Field")
    const_get(class_name)
  end
end
