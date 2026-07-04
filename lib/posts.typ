// Post metadata shared by the home and blog pages. Each post declares
// its own `meta` dict (the same one it passes to `tufte-page`); this
// file only maps post modules to their URLs. Importing a post module
// evaluates its definitions without rendering the page. `posts` is
// sorted by date, newest first.
#import "/lib/tufte.typ": format-date
#import "/content/posts/typst-to-html.typ" as typst-to-html

#let entries = (
  (href: "/posts/typst-to-html.html", ..typst-to-html.meta),
)

#let posts = entries.sorted(key: entry => entry.date).rev()

// The list format used by both the home and blog pages: a two-column
// table with the date on the left and the linked title over the
// subtitle (when the post has one) on the right. Same markup pattern
// as cv-table in
// lib/cv.typ (tufte.css sizes `section > table` but not cells, hence
// the <p> wrappers; valign/nowrap/em space for the same reasons as
// there).
#let post-list(posts) = html.elem(
  "table",
  html.elem("tbody", posts
    .map(post => html.elem("tr", {
      html.elem("td", attrs: (valign: "top", nowrap: ""), html.elem(
        "p",
        format-date(post.date) + "\u{2003}",
      ))
      html.elem("td", attrs: (valign: "top"), html.elem("p", {
        html.elem("strong", link(post.href, post.title))
        if "subtitle" in post {
          html.elem("br")
          post.subtitle
        }
      }))
    }))
    .join()),
)
