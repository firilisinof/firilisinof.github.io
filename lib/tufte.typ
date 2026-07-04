// Tufte CSS page template for Typst's HTML export.
//
// Every function here emits markup that tufte.css selects on. That
// contract is documented in CLAUDE.md; keep the two in sync.

// Identity shown in the footer of every page. Placeholder values;
// edit here to change them site-wide.
#let site-author = "Lucas"
#let site-github = "https://github.com/firilisinof"
#let site-scholar = "https://scholar.google.com/citations?user=4qi_SXkAAAAJ"
#let site-linkedin = "https://www.linkedin.com/in/islsrosa"
#let site-email = "roses.lucas404@gmail.com"
#let site-url = "https://firilisinof.github.io"

// Counters only provide unique ids for the label/checkbox pairs.
// The visible sidenote numbers come from a CSS counter in tufte.css.
#let sidenote-count = counter("tufte-sidenote")
#let marginnote-count = counter("tufte-marginnote")

// Label + hidden checkbox that toggle margin material on narrow screens,
// where the margin is hidden by default.
#let margin-toggle(id, class: "margin-toggle", symbol: none) = {
  html.elem("label", attrs: ("for": id, class: class), symbol)
  html.elem("input", attrs: (type: "checkbox", id: id, class: "margin-toggle"))
}

// A margin note without a number. Use inside a paragraph.
#let marginnote(body) = {
  marginnote-count.step()
  context {
    let id = "mn-" + str(marginnote-count.get().first())
    margin-toggle(id, symbol: [⊕])
    html.elem("span", attrs: (class: "marginnote"), body)
  }
}

// Start a section's opening sentence in small caps.
#let newthought(body) = html.elem("span", attrs: (class: "newthought"), body)

// Chapter epigraph: an italicized quote set off from the body, with an
// optional attribution. author is the person; work is the title of the
// piece, rendered as <cite> (which tufte.css re-italicizes against the
// upright footer). body must be a single paragraph.
#let epigraph(body, author: none, work: none) = html.elem(
  "div",
  attrs: (class: "epigraph"),
  html.elem("blockquote", {
    html.elem("p", body)
    if author != none or work != none {
      html.elem("footer", {
        if author != none { author }
        if author != none and work != none { [, ] }
        if work != none { html.elem("cite", work) }
      })
    }
  }),
)

// Main-column figure with an optional caption in the margin.
// src is a URL path into the built site (e.g. "/img/foo.svg"), not a
// Typst file path: images are copied from static/, not embedded.
#let tufte-figure(src, alt: "", caption: none) = html.elem("figure", {
  if caption != none { marginnote(caption) }
  html.elem("img", attrs: (src: src, alt: alt))
})

// Figure spanning the full page width, edge to edge.
#let fullwidth-figure(src, alt: "") = html.elem(
  "figure",
  attrs: (class: "fullwidth"),
  html.elem("img", attrs: (src: src, alt: alt)),
)

// Small figure placed in the margin, caption below the image.
#let margin-figure(src, alt: "", caption: none) = marginnote({
  html.elem("img", attrs: (src: src, alt: alt))
  if caption != none { caption }
})

// Marks its body as full-width. Read by the show rules in tufte-page
// that render display math and code blocks, which are the only
// elements this affects. Figures have their own fullwidth-figure.
#let fullwidth-flag = state("tufte-fullwidth", false)
#let fullwidth(body) = {
  fullwidth-flag.update(true)
  body
  fullwidth-flag.update(false)
}

#let format-date(date) = if type(date) == datetime {
  date.display("[month repr:long] [day padding:none], [year]")
} else {
  date
}

// Group body content into one <section> per top-level heading, with
// everything before the first heading forming a leading section.
// Works on the content tree, so it runs before any show rules.
#let split-into-sections(body) = {
  let children = if body.has("children") { body.children } else { (body,) }
  let groups = ((),)
  for child in children {
    if child.func() == heading and child.at("depth", default: 1) == 1 {
      groups.push((child,))
    } else {
      let current = groups.pop()
      current.push(child)
      groups.push(current)
    }
  }
  // Whitespace-only groups happen when a page starts directly with a
  // heading; emitting them would add empty <section> elements.
  // The space element has no global name in Typst 0.15, so match by repr.
  let visible(child) = repr(child.func()) != "space" and child.func() != parbreak
  groups.filter(group => group.filter(visible).len() > 0)
}

// Page template. Use as: #show: tufte-page.with(title: "...", ...)
// Generic over page kind: posts pass date, other pages need not.
// description feeds <meta name="description"> and og:description, so
// it is a plain string, not content.
#let tufte-page(title: "", subtitle: none, date: none, description: none, body) = {
  // One highlight palette must be readable on both tufte.css
  // backgrounds, because Typst emits the colors as fixed inline
  // styles. See lib/code-theme.tmTheme.
  set raw(theme: "/lib/code-theme.tmTheme")

  // build.sh passes the page's URL path via --input; a bare
  // `typst compile` without it just loses canonical and og:url.
  let page-path = sys.inputs.at("path", default: none)
  let canonical = if page-path == "/index.html" {
    site-url + "/"
  } else if page-path != none {
    site-url + page-path
  }

  // Footnotes become Tufte sidenotes. Only content footnotes are
  // supported; footnote references to labels are not.
  show footnote: it => {
    sidenote-count.step()
    context {
      let id = "sn-" + str(sidenote-count.get().first())
      margin-toggle(id, class: "margin-toggle sidenote-number")
      html.elem("span", attrs: (class: "sidenote"), it.body)
    }
  }

  // Display math has no rules in tufte.css, so bare <math> would span
  // the whole article. Wrap it in <p> to give it the text measure, or
  // in div.fullwidth when marked by the fullwidth helper.
  show math.equation.where(block: true): it => context {
    if fullwidth-flag.get() {
      html.elem("div", attrs: (class: "fullwidth"), it)
    } else {
      html.elem("p", it)
    }
  }

  // The export's native <pre><code> is already the regular width in
  // tufte.css. Full-width needs the class on the <pre>, so rebuild the
  // block from its highlighted lines.
  show raw.where(block: true): it => context {
    if fullwidth-flag.get() {
      let attrs = if it.lang != none { ("data-lang": it.lang) } else { (:) }
      html.elem("pre", attrs: (class: "fullwidth"), html.elem(
        "code",
        attrs: attrs,
        // linebreak() joins, not "\n": the emitter prints stray extra
        // newlines around text nodes containing only "\n" inside <pre>.
        it.lines.map(line => line.body).join(linebreak()),
      ))
    } else {
      it
    }
  }

  html.elem("html", attrs: (lang: "en"), {
    html.elem("head", {
      html.elem("meta", attrs: (charset: "utf-8"))
      html.elem("meta", attrs: (
        name: "viewport",
        content: "width=device-width, initial-scale=1",
      ))
      html.elem("title", title)
      // Lets the browser render its own UI (scrollbars, form controls)
      // dark when tufte.css switches to the dark background.
      html.elem("meta", attrs: (name: "color-scheme", content: "light dark"))
      if description != none {
        html.elem("meta", attrs: (name: "description", content: description))
      }
      if canonical != none {
        html.elem("link", attrs: (rel: "canonical", href: canonical))
      }
      html.elem("link", attrs: (
        rel: "icon",
        href: "/favicon.svg",
        type: "image/svg+xml",
      ))
      html.elem("link", attrs: (rel: "stylesheet", href: "/tufte.css"))
      html.elem("meta", attrs: (property: "og:title", content: title))
      html.elem("meta", attrs: (
        property: "og:type",
        content: if date != none { "article" } else { "website" },
      ))
      if description != none {
        html.elem("meta", attrs: (property: "og:description", content: description))
      }
      if canonical != none {
        html.elem("meta", attrs: (property: "og:url", content: canonical))
      }
      html.elem("meta", attrs: (property: "og:site_name", content: site-author))
    })
    html.elem("body", {
      // tufte.css has no nav or footer rules. The inner <p> is what
      // gives both the body text size (tufte.css sizes p, not body).
      html.elem("header", html.elem("nav", html.elem("p", {
        html.elem("a", attrs: (href: "/"), "Home")
        [ · ]
        html.elem("a", attrs: (href: "/blog.html"), "Blog")
        [ · ]
        html.elem("a", attrs: (href: "/cv.html"), "CV")
      })))
      html.elem("article", {
        html.elem("h1", title)
        if subtitle != none {
          html.elem("p", attrs: (class: "subtitle"), subtitle)
        }
        if date != none {
          html.elem("p", attrs: (class: "subtitle"), format-date(date))
        }
        for group in split-into-sections(body) {
          html.elem("section", group.join())
        }
      })
      html.elem("footer", html.elem("p", {
        [Made by #site-author · ]
        html.elem("a", attrs: (href: site-github), "GitHub")
        [ · ]
        html.elem("a", attrs: (href: site-scholar), "Scholar")
        [ · ]
        html.elem("a", attrs: (href: site-linkedin), "LinkedIn")
        [ · ]
        html.elem("a", attrs: (href: "mailto:" + site-email), "Email")
      }))
    })
  })
}
