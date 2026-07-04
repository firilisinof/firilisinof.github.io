#import "/lib/tufte.typ": tufte-page

// GitHub Pages serves /404.html for any missing path.
#show: tufte-page.with(
  title: "404",
  subtitle: "Page not found",
  description: "Page not found.",
)

There is nothing at this address. Try the #link("/")[home page], the
#link("/blog.html")[blog], or the #link("/about.html")[about page].
