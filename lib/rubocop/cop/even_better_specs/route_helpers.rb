# frozen_string_literal: true

module RuboCop
  module Cop
    module EvenBetterSpecs
      # Request specs call route helpers instead of hardcoding path strings.
      # A spec is a request spec when it lives under `spec/requests` or declares `type: :request`.
      #
      # @example
      #   # bad
      #   get '/users'
      #   get "/users/#{user.id}"
      #
      #   # good
      #   get users_path
      #   get user_path(user)
      class RouteHelpers < Base
        MSG = "Prefer a route helper (e.g. `users_path`) over a path string when one exists. " \
              "In a Rails project, find it with `bin/rails routes -g <path>`, " \
              "passing the full path with sample ids (e.g. `-g /users/1/posts/2`). " \
              "If the route has no name (Rails names none whose path has a dynamic segment, " \
              "e.g. `post 'users/:id/activate' => 'users#activate'`), give it one with `as:` to get a helper."
        RESTRICT_ON_SEND = %i[get post put patch delete head].freeze

        def_node_search :request_type?, "(pair (sym :type) (sym :request))"
        # Route definitions and rswag `path` blocks, where `get 'List users'` describes an operation.
        def_node_matcher :skipped_block?, "{(block (send _ {:draw :with_routing}) ...) (block (send nil? :path ...) ...)}"

        def on_new_investigation
          super
          ast = processed_source.ast
          @request_spec = processed_source.file_path.to_s.include?("spec/requests/") || (ast && request_type?(ast))
        end

        def on_send(node)
          return unless @request_spec && node.receiver.nil? && node.first_argument&.type?(:str, :dstr)
          return if node.each_ancestor(:block).any? { |ancestor| skipped_block?(ancestor) }

          add_offense(node.first_argument)
        end
      end
    end
  end
end
