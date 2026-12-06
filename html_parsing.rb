# frozen_string_literal: true

require "cgi"
require "uri"

# Converts the HTML used in Advent of Code puzzle descriptions to Markdown.
module HtmlParsing
  # Quoted attributes may contain > characters, so match them as a unit.
  TAG_ATTRIBUTES = /(?:[^<>"']|"[^"]*"|'[^']*')*/.freeze
  ATTRIBUTE = /([\w:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'=<>`]+))/.freeze
  TAG = %r{</?[a-z][\w:-]*\b#{TAG_ATTRIBUTES}>}i.freeze

  module_function

  def parse(html)
    html.scan(element_pattern("article")).map do |_, article|
      "#{render_article(article)}\n"
    end.join("\n")
  end

  def element_pattern(name)
    %r{<#{name}\b(#{TAG_ATTRIBUTES})>(.*?)</#{name}\s*>}mi
  end

  def attributes(text)
    text.scan(ATTRIBUTE).to_h do |name, double_quoted, single_quoted, unquoted|
      [name.downcase, double_quoted || single_quoted || unquoted]
    end
  end

  def replace_elements(text, name)
    text.gsub(element_pattern(name)) do
      match = Regexp.last_match
      yield match[2], attributes(match[1])
    end
  end

  # Keep examples separate so formatting and whitespace cleanup cannot alter them.
  def render_article(text)
    text = text.gsub(/<!--.*?-->/m, "")
    text, code_blocks = extract_code_blocks(text)
    text = render_markup(text)
    text = CGI.unescapeHTML(text.gsub(TAG, "")).gsub(/\n[ \t]*\n(?:[ \t]*\n)+/, "\n\n").strip
    text.gsub(/\x01(\d+)\x02/) { code_blocks[Regexp.last_match(1).to_i] }
  end

  def render_markup(text)
    text = render_headings(text)
    text = render_inline_formatting(text)
    text = render_links(text)
    text = render_list(text, "ul", "-")
    text = render_list(text, "ol", "1.")
    text = replace_elements(text, "p") { |content| "#{content.strip}\n\n" }
    text.gsub(/<br\b#{TAG_ATTRIBUTES}>/i, "  \n")
  end

  def extract_code_blocks(text)
    blocks = []
    text = replace_elements(text, "pre") do |content|
      blocks << render_code_block(CGI.unescapeHTML(content.gsub(TAG, "")))
      "\n\n\x01#{blocks.length - 1}\x02\n\n"
    end
    [text, blocks]
  end

  def render_headings(text)
    replace_elements(text, "h2") do |content, attrs|
      level = attrs["id"] == "part2" ? "##" : "#"
      title = content.strip.sub(/\A---\s*/, "").sub(/\s*---\z/, "")
      "#{level} #{title}\n\n"
    end
  end

  def render_inline_formatting(text)
    text = replace_elements(text, "code") do |content|
      content.match?(/<em\b/i) ? content : "`#{content}`"
    end
    %w[em strong].each do |name|
      text = replace_elements(text, name) { |content| "**#{content}**" }
    end
    text
  end

  def render_links(text)
    replace_elements(text, "a") do |label, attrs|
      href = attrs["href"]
      next label unless href

      href = URI.join("https://adventofcode.com", href).to_s if href.start_with?("/")
      "[#{label}](#{href})"
    end
  end

  def render_list(text, name, marker)
    replace_elements(text, name) do |content|
      items = content.scan(element_pattern("li")).map { |_, item| "#{marker} #{item.strip}" }
      "\n\n#{items.join("\n")}\n\n"
    end
  end

  def render_code_block(text)
    fence = "`" * [3, (text.scan(/`+/).map(&:length).max || 0) + 1].max
    newline = text.end_with?("\n") ? "" : "\n"
    "#{fence}text\n#{text}#{newline}#{fence}"
  end
end

def parse_html(text)
  HtmlParsing.parse(text)
end
