# frozen_string_literal: true

module RuboCop
  module Cop
    module EvenBetterSpecs
      # Examples do not call methods defined in the spec file. Keep each example self-contained.
      #
      # @example
      #   # bad
      #   def build_user
      #     build(:user)
      #   end
      #
      #   it 'returns the full name' do
      #     user = build_user
      #   end
      #
      #   # good
      #   it 'returns the full name' do
      #     user = build(:user)
      #   end
      class NoHelperMethods < RuboCop::Cop::RSpec::Base
        MSG = "Do not call `%<method>s`, defined in this spec file. Write the code inside the example."

        def on_new_investigation
          super
          ast = processed_source.ast
          @helpers = ast ? ast.each_node(:def, :defs).to_set(&:method_name) : Set.new
        end

        def on_send(node)
          return unless node.receiver.nil? && @helpers.include?(node.method_name)
          return unless node.each_ancestor(:block).any? { |ancestor| example?(ancestor) }

          add_offense(node, message: format(MSG, method: node.method_name))
        end
      end
    end
  end
end
