# frozen_string_literal: true

module DataSources
  TYPE_NAMES = %w[empty dictionary].freeze

  def self.types
    TYPE_NAMES.map do |type|
      const_get(type.camelize)
    end
  end
end
