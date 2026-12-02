module ApplicationHelper
  def badge(kind, value)
    return if value.blank?

    tag.span(value.to_s.humanize(capitalize: false), class: "badge #{kind} #{kind}-#{value}")
  end

  def avatar(user)
    return tag.span("–", class: "avatar avatar-empty", title: "Unassigned") unless user

    tag.span(user.initials, class: "avatar", title: user.name)
  end

  def filter_link(label, overrides, count: nil)
    target = @filters.merge(overrides.stringify_keys).compact_blank
    current = overrides.all? { |key, value| @filters[key.to_s].to_s == value.to_s }
    link_to issues_path(target), class: [ "chip", ("chip-on" if current) ] do
      safe_join([ label, (tag.span(count, class: "chip-count") if count) ].compact, " ")
    end
  end

  # An agent's reply as HTML: paragraphs and line breaks, plus the **bold** a
  # model reaches for even when asked for plain text.
  def agent_reply(text)
    simple_format(agent_inline(text), {}, sanitize: false)
  end

  # A line of agent-written text as safe HTML: escaped, with **bold** kept
  # and issue numbers such as #14 turned into links to the issue.
  def agent_inline(text)
    h(text.to_s).gsub(/\*\*(.+?)\*\*/, '<strong>\1</strong>')
                .gsub(/(?<![\w&])#(\d+)\b/) { link_to("##{$1}", issue_path($1)) }.html_safe
  end

  # A number as a share of the largest in its series, for a bar's width.
  def bar_width(value, max)
    max.to_f.positive? ? (value.to_f / max.to_f * 100).clamp(0, 100).round(1) : 0
  end
end
