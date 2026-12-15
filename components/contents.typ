// 产品总览（兼目录）：按分类自动列出所有产品和页码
#import "/theme.typ": *
#import "/components/product-page.typ": status-tag

// 自动查某个产品在第几页
#let page-of(id) = context {
  let hits = query(<product>).filter(m => m.value == id)
  if hits.len() > 0 { str(counter(page).at(hits.first().location()).first()) }
}

#let contents-page(categories, review: false, skipped: ()) = {
  pagebreak(weak: true)
  text(size: sizes.h1, weight: "bold", fill: colors.primary)[Product Overview]
  v(8mm)

  for c in categories {
    block(above: 14pt, below: 6pt,
      text(size: 9pt, weight: "bold", fill: colors.primary, tracking: 1pt, upper(c.name)))
    table(
      columns: (46mm, 1fr, auto),
      align: (left, left, right),
      stroke: (x, y) => (bottom: 0.5pt + colors.line, top: if y == 0 { 1pt + colors.primary }),
      inset: (x: 4pt, y: 7pt),
      ..c.items.map(p => (
        text(weight: "bold", p.model),
        [#p.name #h(4pt) #status-tag(p)],
        page-of(p.id),
      )).flatten(),
    )
  }

  // 审核版专用：说明哪些产品没有放进来
  if review {
    v(12mm)
    block(fill: colors.soft, inset: 12pt, radius: 3pt, width: 100%)[
      #text(weight: "bold", fill: colors.draft)[审核说明 · Review notes]
      #v(2pt)
      - 红色 DRAFT 标记的产品只出现在审核版，正式版不显示。
      - 已淘汰、未收录：#if skipped.len() > 0 { skipped.map(p => p.model).join(", ") } else [无]
    ]
  }
}
