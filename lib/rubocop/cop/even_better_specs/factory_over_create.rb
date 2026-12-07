# frozen_string_literal: true

module RuboCop
  module Cop
    module EvenBetterSpecs
      # Use factories to build records. Flags records created directly from a model constant.
      # The described class is skipped: its own `create!` is the code under test. So are constants under
      # `AllowedNamespaces`, for libraries whose `create` is not a model's (`Stripe::Customer.create`).
      #
      # @example
      #   # bad
      #   TransactionRecord.create!(user_id: user.id, amount: 10)
      #   Product.new(name: 'Shirt').save!
      #
      #   # good
      #   create(:transaction_record, user: user, amount: 10)
      class FactoryOverCreate < RuboCop::Cop::RSpec::Base
        MSG = "Use a factory (`create(:%<factory>s, ...)`) instead of `%<call>s`."
        RESTRICT_ON_SEND = %i[create create! find_or_create_by find_or_create_by! save save!].freeze

        def_node_matcher :model_create, "(send $const {:create :create! :find_or_create_by :find_or_create_by!} ...)"
        def_node_matcher :model_new_save, "(send (send $const :new ...) {:save :save!})"

        def on_send(node)
          if (const = model_create(node))
            call = "#{const.source}.#{node.method_name}"
          elsif (const = model_new_save(node))
            call = "#{const.source}.new.#{node.method_name}"
          end
          return if const.nil? || allowed?(const) || described_class?(node, const)

          add_offense(node, message: format(MSG, factory: underscore(const.short_name), call: call))
        end

        private

        def allowed?(const)
          cop_config.fetch("AllowedNamespaces", []).include?(const.source.delete_prefix("::").split("::").first)
        end

        def described_class?(node, const)
          node.each_ancestor(:block).any? { |block| example_group?(block) && block.send_node.first_argument == const }
        end

        def underscore(name)
          name.to_s.gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2').gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
        end
      end
    end
  end
end
