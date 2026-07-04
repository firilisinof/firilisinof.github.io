#import "/lib/tufte.typ": (
  tufte-page, newthought, marginnote,
  tufte-figure, fullwidth-figure, margin-figure, fullwidth,
)

// Also read by lib/posts.typ for the home and blog page lists.
#let meta = (
  title: "Using Typst to build this website",
  subtitle: "Under construction...",
  date: datetime(year: 2026, month: 7, day: 4),
  description: "",
)

#show: tufte-page.with(..meta)

#newthought[This post exists] to exercise every feature of the site
template: sidenotes, margin notes, figures in three widths, math, and
code. If something here looks wrong, the template or the Typst HTML
export has drifted from what tufte.css expects#footnote[Sidenotes like
this one are Typst footnotes, restyled by a show rule in
`lib/tufte.typ`. On wide screens they sit in the margin; on narrow
screens, tap the number to reveal them.].

= Sidenotes and margin notes

Sidenotes are the signature Tufte device#footnote[A second sidenote, to
check that the checkbox ids stay unique and the CSS counter keeps
counting.]. Margin notes are the unnumbered variant.
#marginnote[This is a margin note. No number, and on small screens the
⊕ symbol toggles it.] They share the margin with sidenotes and figure
captions, in document order.

= Figures

A regular figure occupies the main column, with its caption in the
margin:

#tufte-figure(
  "/img/example-chart.svg",
  alt: "A line chart with two series rising from 2020 to 2026",
  caption: [Two made-up series. The caption lives in the margin, like a
    margin note.],
)

A margin figure is small and lives entirely in the margin.
#margin-figure(
  "/img/example-chart.svg",
  alt: "The same line chart, small, in the margin",
  caption: [The same chart as a margin figure.],
) Body text flows past it as if it were a margin note, which, in
markup terms, it is.

And a full-width figure spans the entire page:

#fullwidth-figure(
  "/img/example-chart.svg",
  alt: "The same line chart, spanning the full page width",
)

= Math

Typst exports math as MathML. Inline math like $e^(i pi) + 1 = 0$
should sit on the text baseline, and display math is centered in the
text column:

$ integral_0^oo e^(-x^2) dif x = sqrt(pi) / 2 $

Wide equations can take the full page width instead, like full-width
figures:

#fullwidth[
  $ sum_(k=1)^n k = (n(n+1)) / 2, quad
    sum_(k=1)^n k^2 = (n(n+1)(2n+1)) / 6, quad
    sum_(k=1)^n k^3 = ((n(n+1)) / 2)^2 $
]

= Code

Code blocks are `pre > code`, which tufte.css sets in a monospace face
at the text measure:

```rust
fn main() {
    let greeting = "hello, tufte";
    println!("{greeting}");
}
```

Long lines fit better in a full-width block:

#fullwidth[
  ```sh
  find content -name '*.typ' -print0 | while IFS= read -r -d '' src; do typst compile --features html --format html --root . "$src" "out/${src#content/}"; done
  ```
]

Inline code like `typst compile` works too.
