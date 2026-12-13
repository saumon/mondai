module ApplicationHelper
  # Writes 1 to 999 in Japanese numerals (一, 十一, 二十, 百…) for the decorative
  # rank of a problem. Larger numbers keep their Arabic digits.
  def kanji_numeral(number)
    return number.to_s unless number.between?(1, 999)

    digits = [ nil, *t("decor.digits") ]
    hundreds, rest = number.divmod(100)
    tens, ones = rest.divmod(10)

    [
      kanji_place(hundreds, digits, t("decor.hundred")),
      kanji_place(tens, digits, t("decor.ten")),
      digits[ones]
    ].join
  end

  # A heading whose letters ink in one after the other. The text stays plain
  # text inside the heading: only inline spans are added around each letter.
  def ink_heading(text, level: 1, **options)
    index = -1
    words = text.split(" ").map do |word|
      letters = word.each_char.map do |letter|
        index += 1
        tag.span(letter, class: "ink__letter", style: "--i: #{index}")
      end
      index += 1
      tag.span(safe_join(letters), class: "ink__word")
    end

    content_tag("h#{level}", safe_join(words, " "), **options, class: [ "ink", options[:class] ])
  end

  # The section of the signed-in navigation the current page belongs to.
  def navigation_section
    case [ controller_name, action_name ]
    in [ "problems", "index" ] then params[:sort] == "recent" ? :recent : :top
    in [ "problems", "new" | "create" ] then :new
    in [ "spaces", _ ] then :space
    else nil
    end
  end

  def navigation_link(label, path, section)
    link_to label, path, class: "navigation__link", aria: { current: ("page" if navigation_section == section) }
  end

  def tabbar_link(label, path, section, glyph)
    link_to path, class: "tabbar__link", aria: { current: ("page" if navigation_section == section) } do
      tag.span(glyph, class: "tabbar__glyph brush", aria: { hidden: true }) + tag.span(label)
    end
  end

  private
    def kanji_place(count, digits, unit)
      return "" if count.zero?

      "#{digits[count] if count > 1}#{unit}"
    end
end
