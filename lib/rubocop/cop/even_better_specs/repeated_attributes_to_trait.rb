# frozen_string_literal: true

module RuboCop
  module Cop
    module EvenBetterSpecs
      # Move attributes repeated across a spec file into a factory trait. Flags a literal attribute
      # passed to the same factory at least `Min` times in one file.
      #
      # @example Min: 3 (default)
      #   # bad
      #   create(:company, time_zone: 'America/New_York')
      #   create(:company, time_zone: 'America/New_York')
      #   create(:company, time_zone: 'America/New_York')
      #
      #   # good
      #   create(:company, :new_york)
      class RepeatedAttributesToTrait < Base
        MSG = "`%<attribute>s` is passed to `:%<factory>s` %<count>d times in this file: " \
              "make it a trait, e.g. `%<method>s(:%<factory>s, :<name>)`."
        RESTRICT_ON_SEND = %i[
          create build build_stubbed attributes_for create_list build_list build_stubbed_list attributes_for_list
        ].freeze

        def_node_matcher :factory_call, "(send {nil? (const {nil? cbase} :FactoryBot)} _ (sym $_) ...)"

        def on_new_investigation
          super
          ast = processed_source.ast
          calls = ast ? ast.each_node(:send).select { |node| RESTRICT_ON_SEND.include?(node.method_name) } : []
          @counts = calls.flat_map { |node| literal_attributes(node) }.tally
        end

        def on_send(node)
          literal_attributes(node).each do |factory, pair|
            count = @counts[[factory, pair]]
            next if count < cop_config.fetch("Min", 3)

            message = format(MSG, attribute: pair.source, factory: factory, count: count, method: node.method_name)
            add_offense(pair, message: message)
          end
        end

        private

        # Pairs compare by structure, so `'a'` and `"a"` count as the same value.
        def literal_attributes(node)
          factory = factory_call(node)
          return [] unless factory

          node.arguments.select(&:hash_type?).flat_map(&:pairs)
              .select { |pair| pair.key.sym_type? && pair.value.recursive_basic_literal? }
              .map { |pair| [factory, pair] }
        end
      end
    end
  end
end
