#import "/lib/tufte.typ": tufte-page
#import "/lib/posts.typ": posts, post-list

#show: tufte-page.with(
  title: "Blog",
  subtitle: "Some ideas and thoughts that I had.",
  description: "Lucas' blog posts.",
)

#post-list(posts)
