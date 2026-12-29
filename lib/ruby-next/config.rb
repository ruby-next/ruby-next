# frozen_string_literal: true

module RubyNext
  # Mininum Ruby version supported by RubyNext
  MIN_SUPPORTED_VERSION = Gem::Version.new("2.2.0")

  # Where to store transpiled files (relative from the project LOAD_PATH, usually `lib/`)
  RUBY_NEXT_DIR = ".rbnext"

  # Defines last minor version for every major version
  LAST_MINOR_VERSIONS = {
    2 => 8, # 2.8 is required for backward compatibility: some gems already uses it
    3 => 4,
    4 => 1
  }.freeze

  LATEST_VERSION = [4, 1].freeze

  # A virtual version number used for proposed features
  NEXT_VERSION = "1995.next.0"

  class << self
    # TruffleRuby claims its RUBY_VERSION to be X.Y while not supporting all the features
    # Currently (23.x), it still doesn't support pattern matching, although claims to be "like 3.1".
    # So, we fallback to 2.6.5 (since we cannot use 2.7).
    # TruffleRuby 24.x seems to support pattern matching.
    if defined?(TruffleRuby)
      def current_ruby_version
        if RUBY_ENGINE_VERSION >= "24.0.0"
          "3.1.0"
        else
          "2.6.5"
        end
      end
    else
      def current_ruby_version
        ::RUBY_VERSION
      end
    end

    # Returns true if we want to use edge syntax
    def edge_syntax?
      %w[y true 1].include?(ENV["RUBY_NEXT_EDGE"])
    end

    def proposed_syntax?
      %w[y true 1].include?(ENV["RUBY_NEXT_PROPOSED"])
    end

    def next_ruby_version(version = current_ruby_version)
      return if version == Gem::Version.new(NEXT_VERSION)

      major, minor = Gem::Version.new(version).segments.map(&:to_i)

      return Gem::Version.new(NEXT_VERSION) if ([major, minor] <=> LATEST_VERSION) >= 0

      nxt =
        if LAST_MINOR_VERSIONS[major] == minor
          "#{major + 1}.0.0"
        else
          "#{major}.#{minor + 1}.0"
        end

      Gem::Version.new(nxt)
    end

    def rc_args(command, path = ".rbnextrc")
      return [] unless File.file?(path)

      require "yaml"

      config = YAML.safe_load(File.read(path, mode: "r:bom|utf-8"))
      return [] if config.nil?
      raise ArgumentError, "Expected a mapping in #{path}" unless config.is_a?(Hash)

      options = config[command]
      return [] if options.nil?
      raise ArgumentError, "Expected a string for #{command} in #{path}" unless options.is_a?(String)

      options.split
    end

    # Load transpile settings from the RC file (nextify command flags)
    def load_from_rc(path = ".rbnextrc")
      args = rc_args("nextify", path)

      ENV["RUBY_NEXT_EDGE"] ||= "true" if args.delete("--edge")
      ENV["RUBY_NEXT_PROPOSED"] ||= "true" if args.delete("--proposed")
      ENV["RUBY_NEXT_TRANSPILE_MODE"] ||= "rewrite" if args.delete("--transpile-mode=rewrite")
      ENV["RUBY_NEXT_TRANSPILE_MODE"] ||= "ast" if args.delete("--transpile-mode=ast")
    end
  end

  load_from_rc
end
