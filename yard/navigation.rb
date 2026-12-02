# frozen_string_literal: true

# Where a generated GraphQL page sits in the docs: shared by the sidebar
# (fulldoc/html/full_list_file.erb) and the page title (layout/html/setup.rb).
# Loaded from `.yardopts` (`--load`).
return if defined?(GqlmdNav)

module GqlmdNav
  # Page folders (docs/graphql/<section>/<folder>/), in sidebar order.
  GROUPS = {
    'queries' => 'Queries',
    'mutations' => 'Mutations',
    'subscriptions' => 'Subscriptions',
    'objects' => 'Objects',
    'interfaces' => 'Interfaces',
    'unions' => 'Unions',
    'inputs' => 'Inputs',
    'enums' => 'Enums',
    'scalars' => 'Scalars',
    'directives' => 'Directives'
  }.freeze

  # Singular kind shown in the breadcrumb, like YARD's "Class: DemoApi::Client".
  KINDS = {
    'queries' => 'Query',
    'mutations' => 'Mutation',
    'subscriptions' => 'Subscription',
    'objects' => 'Object',
    'interfaces' => 'Interface',
    'unions' => 'Union',
    'inputs' => 'Input',
    'enums' => 'Enum',
    'scalars' => 'Scalar',
    'directives' => 'Directive'
  }.freeze

  module_function

  # @return [String, nil] the kind of the page, such as "Object"
  def kind(file)
    KINDS[file.filename.split('/')[-2]] if api_page?(file)
  end

  # @return [Boolean] whether the file is a generated GraphQL page
  def api_page?(file)
    file.respond_to?(:filename) && file.filename.include?('docs/graphql/')
  end

  # @return [CodeObjects::ExtraFileObject, nil] the GraphQL reference home page
  def api_index(files)
    files.find { |file| file.filename.end_with?('docs/graphql/index.md') }
  end

  # @return [String, nil] the kind of the page, such as "Objects"
  def group_title(file)
    GROUPS[file.filename.split('/')[-2]] if api_page?(file)
  end
end
