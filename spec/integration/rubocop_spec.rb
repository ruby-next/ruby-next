# frozen_string_literal: true

require_relative "../spec_helper"
require_relative "../support/command_testing"

describe "rubocop compatibility" do
  it "parses code for the next Ruby version" do
    next skip unless Gem.loaded_specs.key?("rubocop")

    run_ruby(
      "-r rubocop -r ruby-next/rubocop " \
      "-e 'puts RuboCop::ProcessedSource.new(%q(foo = 1), RuboCop::RUBY_NEXT_VERSION).valid_syntax?'"
    ) do |_status, output, _err|
      output.should include("true")
    end
  end
end
