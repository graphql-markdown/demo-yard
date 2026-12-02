# frozen_string_literal: true

# Layout overrides (YARD docs/Templates.md: "Adding a Custom Stylesheet").

# Page and breadcrumb titles: "Object: ProjectEvent" for GraphQL pages (like
# YARD's "Class: DemoApi::Client"), and the plain title for other docs, instead
# of YARD's "File: ProjectEvent".
def init
  super
  return unless defined?(@file) && @file

  kind = GqlmdNav.kind(@file)
  @breadcrumb_title = kind ? "#{kind}: #{@file.title}" : @file.title
  @page_title = @breadcrumb_title
end

def stylesheets
  super + %w(css/gqlmd.css)
end

# Moves the table of contents under the page title (one line).
def javascripts
  super + %w(js/gqlmd.js)
end

# The docs list (guides, GraphQL API, Ruby client) comes first in the sidebar
# links, as it is the navigation of every page.
def menu_lists
  lists = super
  docs = lists.find { |list| list[:type] == 'file' }
  [docs.merge(title: 'Docs', search_title: 'Docs')] + (lists - [docs])
end

# Same as YARD's `layout`, except that the sidebar always shows the docs list:
# YARD shows the class list on the home page and on class pages, and the
# docs list holds the Ruby classes too (see fulldoc/html/full_list_file.erb).
def layout
  @nav_url = url_for_list('file')

  @path =
    if !object || object.is_a?(String)
      nil
    elsif defined?(@file) && @file
      @file.path
    elsif !object.is_a?(YARD::CodeObjects::NamespaceObject)
      object.parent.path
    else
      object.path
    end

  erb(:layout)
end
