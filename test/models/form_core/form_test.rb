# frozen_string_literal: true

require "test_helper"

module FormCore
  class FormTest < ActiveSupport::TestCase
    setup do
      @form = ::Form.create!(title: "Runtime form")
      @section = @form.sections.first
    end

    test "builds a typed model with validations from persisted field definitions" do
      field = create_field(::Fields::TextField, name: "full_name")
      field.validations.presence = true
      field.validations.length.minimum = 3
      field.save!

      model = @form.reload.to_virtual_model(model_name: "RuntimeProfile")
      invalid = model.new(full_name: "ab")
      valid = model.new(full_name: "Ruby")

      assert_equal [ "full_name" ], model.attribute_names
      assert_not invalid.valid?
      assert_includes invalid.errors[:full_name], "is too short (minimum is 3 characters)"
      assert_predicate valid, :valid?
      assert_equal({ "full_name" => "Ruby" }, model.load(model.dump(valid)).serializable_hash)
    end

    test "enforces readonly and hidden field accessibility" do
      create_field(::Fields::TextField, name: "immutable", accessibility: :readonly)
      create_field(::Fields::TextField, name: "secret", accessibility: :hidden)

      model = @form.reload.to_virtual_model
      instance = model.new(immutable: "initial")
      instance.immutable = "changed"

      assert_equal "initial", instance.immutable
      assert_not_includes model.attribute_names, "secret"
      assert_raises(ActiveModel::UnknownAttributeError) { model.new(secret: "value") }
    end

    test "casts array fields and validates selected choices" do
      field = create_field(::Fields::MultipleChoiceField, name: "choices")
      first = field.choices.create!(label: "First")
      second = field.choices.create!(label: "Second")

      model = @form.reload.to_virtual_model
      valid = model.new(choices: [ "", first.id.to_s, second.id.to_s ])
      invalid = model.new(choices: [ "999999" ])

      assert_equal [ first.id, second.id ], valid.choices
      assert_predicate valid, :valid?
      assert_not invalid.valid?
      assert_includes invalid.errors[:choices], "is not subset of the given list"
    end

    test "builds and validates nested range fields" do
      create_field(::Fields::IntegerRangeField, name: "score_range")

      model = @form.reload.to_virtual_model
      valid = model.new(score_range_attributes: { begin: "1", end: "3" })
      invalid = model.new(score_range_attributes: { begin: "3", end: "1" })
      blank = model.new(score_range_attributes: { begin: "", end: "" })

      assert_equal 1, valid.score_range.begin
      assert_equal 3, valid.score_range.end
      assert_predicate valid, :valid?
      assert_not invalid.valid?
      assert_nil blank.score_range
      assert_equal(
        { "score_range" => { "begin" => 1, "end" => 3 } },
        valid.serializable_hash
      )
    end

    test "the complete demo field catalog generates a working model" do
      random_form = ::Form.create_random_form!

      model = random_form.reload.to_virtual_model(model_name: "CompleteDemo")
      instance = model.new

      assert_equal 14, random_form.fields.count
      assert_equal 10, model.attribute_names.count
      assert_equal 4, model._embeds_reflections.count
      assert_predicate instance, :valid?
    end

    private

      def create_field(field_class, name:, accessibility: :read_and_write)
        field_class.create!(
          form: @form,
          section: @section,
          name: name,
          label: name.humanize,
          accessibility: accessibility
        )
      end
  end
end
