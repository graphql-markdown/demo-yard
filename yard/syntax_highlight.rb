# frozen_string_literal: true

require 'strscan'

# GraphQL and JSON syntax highlighting for code blocks.
#
# YARD highlights a ```` ```lang ```` block with `html_syntax_highlight_<lang>`
# when the helper exists, and prints plain text otherwise (it only ships Ruby).
# Loaded from `.yardopts` (`--load`); colors are in css/gqlmd.css (`.token-*`).
return if defined?(GqlmdSyntaxHighlight)

module GqlmdSyntaxHighlight
  GRAPHQL_KEYWORDS = %w[
    type interface union enum input scalar directive schema extend implements
    on query mutation subscription fragment repeatable
  ].freeze

  GRAPHQL_RULES = [
    [/#[^\n]*/, 'comment'],
    [/"""(?:.|\n)*?"""|"(?:\\.|[^"\\])*"/, 'string'],
    [/@[_A-Za-z]\w*/, 'directive'],
    [/\$[_A-Za-z]\w*/, 'variable'],
    [/\b(?:true|false|null)\b/, 'keyword'],
    [/\b(?:#{GRAPHQL_KEYWORDS.join('|')})\b(?=\s|\{|$)/, 'keyword'],
    [/-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?/, 'number'],
    [/[A-Z]\w*/, 'type'],
    [/[_a-z]\w*(?=\s*[:(])/, 'field'],
    # any other name: consumed whole so `createdAt` does not color `At`
    [/[_A-Za-z]\w*/, nil]
  ].freeze

  JSON_RULES = [
    [/"(?:\\.|[^"\\])*"(?=\s*:)/, 'field'],
    [/"(?:\\.|[^"\\])*"/, 'string'],
    [/\b(?:true|false|null)\b/, 'keyword'],
    [/-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?/, 'number']
  ].freeze

  def html_syntax_highlight_graphql(source)
    gqlmd_tokenize(source, GRAPHQL_RULES)
  end

  def html_syntax_highlight_json(source)
    gqlmd_tokenize(source, JSON_RULES)
  end

  private

  def gqlmd_tokenize(source, rules)
    scanner = StringScanner.new(source)
    out = +''
    until scanner.eos?
      rule = rules.find { |pattern, _| scanner.scan(pattern) }
      if rule&.last
        out << %(<span class="token-#{rule.last}">#{h(scanner.matched)}</span>)
      elsif rule
        out << h(scanner.matched)
      else
        out << h(scanner.getch)
      end
    end
    out
  end
end

YARD::Templates::Helpers::HtmlHelper.prepend(GqlmdSyntaxHighlight)
