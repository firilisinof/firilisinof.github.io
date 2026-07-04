// Two-column CV entry tables: the period on the left, a three-line
// hierarchy (bold title, italic subtitle, plain description) on the
// right. tufte.css sizes `section > table` to the text measure but has
// no cell typography rules, so each cell wraps its text in a <p>.

// entry is a dictionary with period and title, plus optional subtitle
// and description. All values are content.
#let cv-entry(entry) = html.elem("tr", {
  // valign and nowrap are presentational HTML attributes. Kept
  // because the no-custom-CSS rule leaves no other way to top-align
  // the cells (the default middle alignment floats the period when
  // the right cell wraps) or to stop periods breaking at the en dash
  // on narrow screens.
  html.elem("td", attrs: (valign: "top", nowrap: ""), html.elem(
    "p",
    // The trailing em space holds the columns apart: the default
    // border-spacing is 2px and tufte.css adds no cell padding.
    entry.period + "\u{2003}",
  ))
  html.elem("td", attrs: (valign: "top"), html.elem("p", {
    html.elem("strong", entry.title)
    if "subtitle" in entry {
      html.elem("br")
      html.elem("em", entry.subtitle)
    }
    if "description" in entry {
      html.elem("br")
      entry.description
    }
  }))
})

#let cv-table(entries) = html.elem(
  "table",
  html.elem("tbody", entries.map(cv-entry).join()),
)
