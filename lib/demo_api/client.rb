# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module DemoApi
  # Raised when the GraphQL API answers with errors.
  class Error < StandardError
    # @return [Array<Hash>] the `errors` entries of the GraphQL response
    attr_reader :errors

    # @param errors [Array<Hash>] the `errors` entries of the GraphQL response
    def initialize(errors)
      @errors = errors
      super(errors.map { |error| error['message'] }.join(', '))
    end
  end

  # Thin client over the demo GraphQL API.
  #
  # Each method sends one operation and returns the plain `data` hash. The
  # shapes are documented in the GraphQL reference, linked from every method.
  class Client
    # @return [URI::HTTP] the GraphQL endpoint
    attr_reader :endpoint

    # @param endpoint [String] URL of the GraphQL endpoint
    # @param token [String, nil] bearer token sent in the `Authorization` header
    def initialize(endpoint:, token: nil)
      @endpoint = URI(endpoint)
      @token = token
    end

    # Lists projects, optionally filtered by lifecycle stage.
    #
    # Sends the {file:docs/graphql/queries-projects.md projects} query.
    #
    # @param status [Symbol, nil] a
    #   {file:docs/graphql/enums-project-status.md ProjectStatus} value,
    #   such as `:active`
    # @param limit [Integer] maximum number of projects to return
    # @return [Array<Hash>] the `nodes` of the
    #   {file:docs/graphql/objects-project-connection.md ProjectConnection}
    def projects(status: nil, limit: 20)
      query = <<~GRAPHQL
        query Projects($status: ProjectStatus, $limit: Int) {
          projects(status: $status, limit: $limit) {
            nodes { id name status updatedAt }
          }
        }
      GRAPHQL
      variables = { status: status&.to_s&.upcase, limit: limit }
      execute(query, variables).dig('projects', 'nodes')
    end

    # Fetches a folder by id.
    #
    # Sends the {file:docs/graphql/queries-folder.md folder} query,
    # which returns a {file:docs/graphql/objects-folder.md Folder}. Both
    # have their own page: the flat hierarchy prefixes the kind to each name.
    #
    # @param id [String] the folder's `ID`
    # @return [Hash, nil] the folder, or `nil` when it does not exist
    def folder(id)
      query = <<~GRAPHQL
        query Folder($id: ID!) {
          folder(id: $id) { id name parent createdAt }
        }
      GRAPHQL
      execute(query, { id: id })['folder']
    end

    # Creates a project.
    #
    # Sends the {file:docs/graphql/mutations-create-project.md createProject}
    # mutation.
    #
    # @param input [Hash] the
    #   {file:docs/graphql/inputs-create-project-input.md CreateProjectInput}
    #   attributes (`name:`, `ownerId:`, …)
    # @return [Hash] the created {file:docs/graphql/objects-project.md Project}
    # @raise [Error] when the API rejects the input
    def create_project(input)
      query = <<~GRAPHQL
        mutation CreateProject($input: CreateProjectInput!) {
          createProject(input: $input) { id name status }
        }
      GRAPHQL
      execute(query, { input: input })['createProject']
    end

    private

    # @param query [String] the GraphQL document
    # @param variables [Hash] the operation variables
    # @return [Hash] the `data` of the response
    # @raise [Error] when the response carries `errors`
    def execute(query, variables)
      request = Net::HTTP::Post.new(endpoint, 'Content-Type' => 'application/json')
      request['Authorization'] = "Bearer #{@token}" if @token
      request.body = JSON.generate(query: query, variables: variables)

      response = Net::HTTP.start(endpoint.host, endpoint.port, use_ssl: endpoint.scheme == 'https') do |http|
        http.request(request)
      end
      body = JSON.parse(response.body)
      raise Error, body['errors'] if body['errors']

      body['data']
    end
  end
end
