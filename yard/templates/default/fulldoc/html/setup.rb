# frozen_string_literal: true

# Sidebar overrides (YARD docs/Templates.md: "Adding a Custom Stylesheet" and
# "Adding Additional Search Menus").

def stylesheets_full_list
  super + %w(css/gqlmd_list.css)
end

def generate_file_list
  @file_list = true
  @items = options.files
  @list_title = 'GraphQL-Markdown × YARD'
  @list_type = 'file'
  generate_list_contents
  @file_list = nil
end

# @return [Array<CodeObjects::ExtraFileObject>] files outside the GraphQL reference
def gqlmd_guides
  @items.reject { |file| gqlmd_page?(file) }
end

# @return [CodeObjects::ExtraFileObject, nil] the GraphQL reference home page
def gqlmd_api_index
  GqlmdNav.api_index(@items)
end

# @return [Array<Array(String, Array<CodeObjects::ExtraFileObject>)>] GraphQL
#   pages grouped by kind, in {GqlmdNav::GROUPS} order, sorted by title
def gqlmd_api_groups
  pages = @items.select { |file| gqlmd_page?(file) } - [gqlmd_api_index]
  groups = pages.group_by { |file| file.filename.split('/')[-2] }
  GqlmdNav::GROUPS.filter_map do |folder, title|
    next unless groups[folder]

    [title, groups[folder].sort_by { |file| file.title.downcase }]
  end
end

# @return [Array<CodeObjects::NamespaceObject>] documented Ruby classes and modules
def gqlmd_ruby_objects
  run_verifier(Registry.all(:module, :class)).sort_by(&:path)
end

def gqlmd_page?(file)
  GqlmdNav.api_page?(file)
end
