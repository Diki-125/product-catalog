// 分类扉页：分类名、简介，加上本分类的产品清单（自动生成）
#import "/theme.typ": *

#let category-page(c) = {
  pagebreak(weak: true)
  [#metadata(c.name) <category>]
  heading(level: 1, c.name)

  v(45mm)
  rect(width: 22mm, height: 3pt, fill: colors.accent, stroke: none)
  v(4mm)
  text(size: sizes.h1 + 6pt, weight: "bold", fill: colors.primary, c.name)

  let intro = c.at("intro", default: none)
  if intro != none {
    v(3mm)
    block(width: 80%, text(size: 12pt, fill: colors.muted, intro))
  }

  v(16mm)
  for p in c.items {
    let tagline = p.at("tagline", default: none)
    block(below: 9pt, grid(columns: (46mm, 1fr),
      text(weight: "bold", fill: colors.primary, p.model),
      [#text(weight: "medium", p.name)#if tagline != none [ — #text(fill: colors.muted, tagline)]],
    ))
  }
}
