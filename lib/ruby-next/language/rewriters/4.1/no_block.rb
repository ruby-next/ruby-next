# frozen_string_literal: true

module RubyNext
  module Language
    module Rewriters
      class NoBlock < Base
        NAME = "no-block"
        SYNTAX_PROBE = "def (Object.new).call(&nil); end"
        MIN_SUPPORTED_VERSION = Gem::Version.new("4.1.0")

        def on_def(node)
          reject_block(super)
        end

        def on_defs(node)
          reject_block(super)
        end

        def on_block(node)
          reject_block(super)
        end

        private

        def reject_block(node)
          args, body = node.children.last(2)
          param = args.children.find { |arg| arg.type == :blocknilarg }
          return node unless param

          context.track! self
          name = "__ruby_next_block__"
          name += "_" while node.loc.expression.source.include?(name)
          replace(param.loc.name, name)
          args = args.updated(nil, args.children.map { |arg| arg.equal?(param) ? s(:blockarg, name.to_sym) : arg })

          guard = s(:and, s(:lvar, name.to_sym),
            s(:send, s(:const, s(:cbase), :Kernel), :raise,
              s(:const, s(:cbase), :ArgumentError), s(:str, "no block accepted")))

          handlers = body && %i[rescue ensure].include?(body.type)
          rewrite_guard(node, args, unparse(guard), handlers)
          body = s(:kwbegin, body) if handlers
          node.updated(nil, [*node.children[0...-2], args, s(:begin, *[guard, body].compact)])
        end

        def rewrite_guard(node, args, guard, handlers)
          if node.loc.end.nil?
            insert_after(node.loc.assignment, " (#{guard}; ")
            insert_after(node.loc.expression, ")")
            return
          end

          # Lambda parameters precede the opening brace, block parameters follow it.
          header = args.loc.expression
          header = node.loc.begin if node.type == :block && node.loc.begin.begin_pos >= header.end_pos

          # The method's own handlers must not catch a rejected block.
          if handlers
            insert_after(header, "; #{guard}; begin; ")
            insert_before(node.loc.end, "; end; ")
          else
            insert_after(header, "; #{guard}; ")
          end
        end
      end
    end
  end
end
