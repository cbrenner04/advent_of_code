# frozen_string_literal: true

require_relative "../html_parsing"

class HtmlParsingTest
  def assert_equal(expected, actual)
    return if expected == actual

    raise "Expected #{expected.inspect}, got #{actual.inspect}"
  end

  def parse_article(html)
    parse_html(%(<article class="day-desc">#{html}</article>))
  end

  def test_day_three_keeps_adjacent_links_separate
    html = <<~HTML
      <p><a href="https://en.wikipedia.org/wiki/Old-growth_forest" target="_blank">natural</a> or <a href="https://en.wikipedia.org/wiki/Tree_plantation" target="_blank">artificial</a>.</p>
    HTML

    assert_equal "[natural](https://en.wikipedia.org/wiki/Old-growth_forest) or " \
                 "[artificial](https://en.wikipedia.org/wiki/Tree_plantation).\n", parse_article(html)
  end

  def test_day_four_renders_a_link_containing_a_tooltip_span
    html = <<~HTML
      <p><a href="https://en.wikipedia.org/wiki/Container_port" target="_blank"><span title="The docks all point the same direction, so presumably this is a parallel port.">port</span></a></p>
    HTML

    assert_equal "[port](https://en.wikipedia.org/wiki/Container_port)\n", parse_article(html)
  end

  def test_link_attributes_can_use_any_order_or_quoting
    links = [
      '<a target="_blank" href="https://example.com">x</a>',
      '<a href="https://example.com" target="_blank">x</a>',
      "<a title='x > y' rel='noopener' href='https://example.com'>x</a>",
      "<a href=https://example.com>x</a>"
    ]

    links.each do |link|
      assert_equal "[x](https://example.com)\n", parse_article("<p>#{link}</p>")
    end
  end

  def test_link_labels_keep_nested_formatting
    html = '<p><a href="https://example.com"><em>bold</em> and <code>code</code></a></p>'

    assert_equal "[**bold** and `code`](https://example.com)\n", parse_article(html)
  end

  def test_root_relative_links_point_to_advent_of_code
    html = '<p><a href="/2026/day/3">yesterday</a> <a href="/2026/day/4">today</a></p>'

    assert_equal "[yesterday](https://adventofcode.com/2026/day/3) " \
                 "[today](https://adventofcode.com/2026/day/4)\n", parse_article(html)
  end

  def test_protocol_relative_links_keep_their_host
    assert_equal "[x](https://example.com/x)\n", parse_article('<a href="//example.com/x">x</a>')
  end

  def test_anchor_without_a_destination_keeps_its_text
    assert_equal "**here**\n", parse_article('<a id="example"><em>here</em></a>')
  end

  def test_multiple_articles_have_headings_and_ignore_surrounding_page_content
    html = <<~HTML
      <nav><a href="/">Home</a></nav>
      <article class="day-desc">
        <h2>--- Day 4: A---B ---</h2><p>First part.</p>
      </article>
      <p>Your puzzle answer was 42.</p>
      <article id="second" class="day-desc"><h2 id="part2">--- Part Two ---</h2><p>Second part.</p></article>
      <footer>Footer</footer>
    HTML

    assert_equal "# Day 4: A---B\n\nFirst part.\n\n## Part Two\n\nSecond part.\n", parse_html(html)
  end

  def test_unordered_and_ordered_lists
    html = "<ul><li>first</li><li><em>second</em></li></ul><ol><li>third</li><li>fourth</li></ol>"

    assert_equal "- first\n- **second**\n\n1. third\n1. fourth\n", parse_article(html)
  end

  def test_code_blocks_preserve_whitespace_and_remove_html_emphasis
    html = "<pre><code>  #<em>#</em>\n\n .&lt;&amp;&gt;  \n</code></pre>"

    assert_equal "```text\n  ##\n\n .<&>  \n```\n", parse_article(html)
  end

  def test_code_blocks_without_a_final_newline
    assert_equal "```text\nx\n```\n", parse_article("<pre><code>x</code></pre>")
  end

  def test_multiple_code_blocks_keep_their_content_and_spacing
    first = "\n\n\n  first\n"
    html = "<p>before</p><pre><code>#{first}</code></pre><p>between</p>" \
           "<pre><code>second</code></pre><p>after</p>"

    assert_equal "before\n\n```text\n#{first}```\n\nbetween\n\n" \
                 "```text\nsecond\n```\n\nafter\n", parse_article(html)
  end

  def test_encoded_html_in_code_stays_literal
    html = '<pre><code>&lt;a href="/2026/day/3"&gt;example&lt;/a&gt;</code></pre>'

    assert_equal "```text\n<a href=\"/2026/day/3\">example</a>\n```\n", parse_article(html)
  end

  def test_code_fences_are_longer_than_backticks_in_the_example
    assert_equal "````text\n```\n````\n", parse_article("<pre><code>```</code></pre>")
  end

  def test_inline_code_emphasis_and_spans
    html = '<p><code>x</code> <code><em>42</em></code> <em class="star">gold</em> <span>plain</span></p>'

    assert_equal "`x` **42** **gold** plain\n", parse_article(html)
  end

  def test_entities_are_decoded_once_in_text_and_links
    html = '<p>&lt; &gt; &amp; &quot; &#39; &amp;lt; <a href="https://example.com/?x=1&amp;y=2">A &amp; B</a></p>'

    assert_equal "< > & \" ' &lt; [A & B](https://example.com/?x=1&y=2)\n", parse_article(html)
  end

  def test_html_comments_are_ignored
    assert_equal "beforeafter\n", parse_article("<p>before<!-- secret -->after</p>")
  end

  def test_pages_without_articles_are_empty
    assert_equal "", parse_html("<p>Please log in.</p>")
  end
end

suite = HtmlParsingTest.new
tests = suite.public_methods.grep(/\Atest_/).sort
tests.each { |test| suite.public_send(test) }
puts "#{tests.length} parser tests passed"
