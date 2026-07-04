#import "/lib/tufte.typ": tufte-page
#import "/lib/posts.typ": posts, post-list

// How many posts the home page shows before deferring to /blog.html.
#let recent-count = 3

#show: tufte-page.with(
  title: "Lucas de Sousa Rosa",
  subtitle: "Doctorate student @ IME/USP",
  description: "Homepage of Lucas' website.",
)

Hi, I'm Lucas.

I'm a doctorate student in the Computer Science program working with the #link("https://softsys.ime.usp.br/")[Software Systems Research Group] at the Institute of Mathematics, Statistics and Computer Science (IME) of the University of São Paulo (USP). I did part of my doctorate with the #link("https://team.inria.fr/datamove/")[DATAMOVE] team at the University Grenoble Alpes (UGA). I'm trying to understand and reduce the environmental impacts of High-Performance Computing (HPC).

= Recent posts

#post-list(posts.slice(0, calc.min(recent-count, posts.len())))

All posts are on the #link("/blog.html")[blog page].

= Projects

- #link("https://www.ime.usp.br/~gold/new/")[Alfredo Goldman] and I are writing a book for teaching people with no background in computer science how to program (using Julia). The book is still under development, but you can preview it #link("https://firilisinof.github.io/livro-intro-comp-julia/")[here].
