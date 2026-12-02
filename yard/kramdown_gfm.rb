# frozen_string_literal: true

# Renders Markdown with kramdown's GFM parser (fenced code blocks, tables).
#
# YARD calls `Kramdown::Document.new(text)`, which uses kramdown's own syntax:
# ```` ```graphql ```` fences then render as inline code. Loaded from
# `.yardopts` (`--load`).
return if defined?(KramdownGFM)

require 'kramdown'
require 'kramdown-parser-gfm'

module KramdownGFM
  # Element ids of YARD's page layout. A heading with the same text (the
  # `search` query page title gets `id="search"`) would take YARD's styles and
  # scripts: `#search` is hidden on wide screens.
  LAYOUT_IDS = %w[
    content filecontents footer full_list header listing main main_progress
    menu nav resizer search toc
  ].freeze

  def html_markup_markdown(text)
    return super unless markup_class(:markdown).to_s == 'Kramdown::Document'

    html = Kramdown::Document.new(text, input: 'GFM', hard_wrap: false).to_html
    html = html.gsub(/<(h[1-6]) id="(#{LAYOUT_IDS.join('|')})"/, '<\1 id="\2-section"')
    # `language-graphql` → `graphql`, the name YARD uses to pick
    # `html_syntax_highlight_graphql` (see yard/syntax_highlight.rb).
    html.gsub('<code class="language-', '<code class="')
  end
end

YARD::Templates::Helpers::HtmlHelper.prepend(KramdownGFM)
