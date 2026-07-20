# frozen_string_literal: true

require "test_helper"

class FormCore::Test < ActiveSupport::TestCase
  test "hash coder round trips known attributes and ignores unknown keys" do
    model = FormCore::VirtualModel.build("Profile")
    model.attribute :name, :string
    model.attribute :age, :integer
    model.coder = FormCore::HashCoder

    loaded = model.load("name" => "Ruby", "age" => "4", "ignored" => true)

    assert_equal "Ruby", loaded.name
    assert_equal 4, loaded.age
    assert_equal({ "name" => "Ruby", "age" => 4 }, model.dump(loaded))
  end

  test "yaml coder uses the Ruby 4 Psych API and rejects malformed input" do
    model = FormCore::VirtualModel.build("Profile")
    model.attribute :name, :string
    model.coder = FormCore::YAMLCoder

    loaded = model.load(model.dump(model.new(name: "Ruby")))

    assert_equal "Ruby", loaded.name
    assert_nil model.load("not yaml").name
  end
end
