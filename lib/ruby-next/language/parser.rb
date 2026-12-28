# frozen_string_literal: true

begin
  require "prism"
  require "prism/translation/parser"
rescue LoadError
  require "parser/ruby34"
end

module RubyNext
  module Language
    module BuilderExt
      def match_pattern(lhs, match_t, rhs)
        n(:match_pattern, [lhs, rhs],
          binary_op_map(lhs, match_t, rhs))
      end

      def match_pattern_p(lhs, match_t, rhs)
        n(:match_pattern_p, [lhs, rhs],
          binary_op_map(lhs, match_t, rhs))
      end
    end

    class Builder < ::Parser::Builders::Default
      modernize

      unless method_defined?(:match_pattern_p)
        include BuilderExt
      end

      def check_reserved_for_numparam(name, loc)
        # We don't want to raise SyntaxError, 'cause we want to use _x vars for older Rubies.
        # The exception should be raised by Ruby itself for versions supporting numbered parameters
      end
    end

    if defined?(::Prism::Translation::Parser::Builder)
      class PrismBuilder < ::Prism::Translation::Parser::Builder
        modernize

        unless method_defined?(:match_pattern_p)
          include BuilderExt
        end

        def check_reserved_for_numparam(name, loc)
          # We don't want to raise SyntaxError, 'cause we want to use _x vars for older Rubies.
          # The exception should be raised by Ruby itself for versions supporting numbered parameters
        end
      end
    end

    class << self
      attr_accessor :parser_class, :parser_syntax_errors, :builder_class

      def parser
        parser_class.new(builder_class.new).tap do |prs|
          prs.diagnostics.tap do |diagnostics|
            diagnostics.all_errors_are_fatal = true
          end
        end
      end

      def parse(source, file = "(string)")
        buffer = ::Parser::Source::Buffer.new(file).tap do |buffer|
          buffer.source = source
        end

        parser.parse(buffer)
      rescue *parser_syntax_errors => e
        raise ::SyntaxError, e.message, e.backtrace
      end

      def parse_with_comments(source, file = "(string)")
        buffer = ::Parser::Source::Buffer.new(file).tap do |buffer|
          buffer.source = source
        end

        parser.parse_with_comments(buffer)
      rescue *parser_syntax_errors => e
        raise ::SyntaxError, e.message, e.backtrace
      end
    end

    self.parser_syntax_errors = [::Parser::SyntaxError]
    self.builder_class = Builder

    # Set up default parser
    unless parser_class
      self.parser_class = if defined?(::Parser::RubyNext)
        ::Parser::RubyNext
      elsif defined?(::Prism::Translation::Parser)
        Class.new(::Prism::Translation::Parser) do
          private

          # Prism checks result.success? after reporting diagnostics. Ignored
          # errors must also leave the AST available to subsequent rewriters.
          def unwrap(result, offset_cache)
            result.errors.select! { |error| valid_error?(error) }
            super
          end

          # Use this callback to ignore some parse-level errors, such as parsing numbered parameters
          # when transpiling for older Ruby versions
          def valid_error?(error)
            !error.message.include?("is reserved for numbered parameters") &&
              !error.message.include?("ordinary parameter is defined")
          end
        end.tap do |clazz|
          Language.const_set(:PrismParser, clazz)

          self.builder_class = PrismBuilder
        end
      else
        ::Parser::Ruby34
      end
    end
  end
end
