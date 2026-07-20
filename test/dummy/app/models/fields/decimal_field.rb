# frozen_string_literal: true

module Fields
  class DecimalField < Field
    serialize :validations, coder: Validations::DecimalField
    serialize :options, coder: Options::DecimalField

    def stored_type
      :decimal
    end
  end
end
