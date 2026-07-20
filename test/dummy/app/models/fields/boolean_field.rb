# frozen_string_literal: true

module Fields
  class BooleanField < Field
    serialize :validations, coder: Validations::BooleanField
    serialize :options, coder: NonConfigurable

    def stored_type
      :boolean
    end
  end
end
