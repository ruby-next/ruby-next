# frozen_string_literal: true

lib = File.expand_path("../lib", __FILE__)
$LOAD_PATH.unshift(lib) unless $LOAD_PATH.include?(lib)

if defined?(Warning) && Warning.respond_to?(:[]=)
  Warning[:experimental] = false
end

begin
  # On Ruby 2.7, including Kernel in Pry::BasicObject invalidates existing
  # Kernel#eval refinements. Load Pry before defining them.
  require "pry" if RUBY_VERSION.start_with?("2.7.")
  require "pry-byebug"
rescue LoadError, NameError
end

class MSpecScript
  # Language features specs
  set :language, %w[spec/language]

  # Core library specs
  set :core, %w[spec/core]

  # Integration specs
  set :integration, %w[spec/integration]

  # Command line specs
  set :cli, %w[spec/cli]

  # Latest stable Ruby release specs
  set :stable, get(:cli) + get(:language) + get(:core) + get(:integration)
end

ENV["RUBY_NEXT_EDGE"] = "1"

unless ENV["STABLE_RUBY"] == "true"
  ENV["RUBY_NEXT_PROPOSED"] = "1"
end

require "backports/2.5" if ENV["CORE_EXT"] == "backports"

require "ruby-next/language"
require_relative "spec/support/eval_binding_rewriter"

require "ruby-next/language/runtime" unless ENV["DISABLE_REQUIRE_HOOKS"] == "true"

if ENV["CORE_EXT"] == "gem"
  require "ruby-next/core_ext"
elsif ENV["CORE_EXT"] == "generated"
  require "ruby-next/cli"
  RubyNext::CLI.new.run(["core_ext", "--min-version", RUBY_VERSION, "-o", File.join(__dir__, "tmp", "core_ext.rb")])
  require_relative "tmp/core_ext"
  RubyNext::Core.strategy = :core_ext
elsif ENV["CORE_EXT"] == "backports"
  require "ruby-next/core_ext"
  RubyNext::Core.strategy = :backports
else
  require "ruby-next/core/runtime"
end

RequireHooks.print_warnings = true if defined?(RequireHooks)

$stdout.puts "Module refinements support: #{RubyNext::Utils.refine_modules?}"
$stdout.puts "Ruby Next core strategy: #{RubyNext::Core.strategy}"
$stdout.puts "Ruby Next transpile mode: #{RubyNext::Language.mode}"
$stdout.puts "Parser class: #{RubyNext::Language.parser_class}"
