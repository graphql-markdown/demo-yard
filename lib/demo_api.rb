# frozen_string_literal: true

require_relative 'demo_api/client'

# Ruby client for the demo GraphQL API.
#
# The Ruby API is documented with YARD tags; the GraphQL schema it talks to is
# documented in the {file:docs/graphql/index.md GraphQL API Reference}, generated
# by GraphQL-Markdown and rendered by YARD on the same site.
#
# @example List active projects
#   client = DemoApi::Client.new(endpoint: 'https://api.example.com/graphql')
#   client.projects(status: :active).each { |project| puts project['name'] }
module DemoApi
  # Version of the client library.
  VERSION = '0.1.0'
end
