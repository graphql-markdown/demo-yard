# frozen_string_literal: true

# The kind of a generated GraphQL page, read from its file name prefix
# (`objects-project.md`, the flat hierarchy of the YARD preset): shared by the sidebar
# (fulldoc/html/full_list_file.erb) and the page title (layout/html/setup.rb).
# Loaded from `.yardopts` (`--load`).
return if defined?(GqlmdNav)

module GqlmdNav
  # File name prefixes, in sidebar order.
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
    KINDS[section(file)]
  end

  # @return [Boolean] whether the file is a generated GraphQL page
  def api_page?(file)
    file.respond_to?(:filename) && file.filename.include?('docs/graphql/')
  end

  # @return [CodeObjects::ExtraFileObject, nil] the GraphQL reference home page
  def api_index(files)
    files.find { |file| file.filename.end_with?('docs/graphql/index.md') }
  end

  # @return [String, nil] the file name prefix of a GraphQL page, such as "objects"
  def section(file)
    return unless api_page?(file)

    File.basename(file.filename, '.md')[/\A(#{GROUPS.keys.join('|')})-/, 1]
  end

  # @return [String, nil] the kind of the page, such as "Objects"
  def group_title(file)
    GROUPS[section(file)]
  end
end
