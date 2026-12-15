// 产品页：所有产品共用这一个版式，改这里，全册产品页一起变
#import "/theme.typ": *
#import "/components/spec-table.typ": spec-table

// 取值：没写或留空，都当作“没有”
#let field(p, key) = p.at(key, default: none)

// 审核版里待审核产品的红色标记
#let status-tag(p) = if p.status == "draft" {
  box(fill: colors.draft, inset: (x: 4pt, y: 2.5pt), radius: 2pt, baseline: 2.5pt,
    text(fill: white, size: 7pt, weight: "bold")[DRAFT · 待审核])
}

// 产品图：支持自定义高度
#let product-image(p, img-height: 58mm) = {
  let img = field(p, "image")
  if img != none {
    image("/" + img, width: 100%, height: img-height, fit: "contain")
  } else {
    rect(width: 100%, height: img-height, fill: colors.soft, stroke: none, radius: 2pt,
      align(center + horizon,
        text(size: sizes.small, fill: colors.muted)[Product image · #p.model]))
  }
}

#let product-page(p) = {
  let is-compact = field(p, "layout") == "compact"
  let is-continue = field(p, "continue-page") == true

  if not is-continue {
    pagebreak(weak: true)
  } else {
    v(5mm)
    line(length: 100%, stroke: 0.5pt + colors.muted.lighten(50%))
    v(4mm)
  }

  [#metadata(p.id) <product>]
  heading(level: 2, p.model + "  " + p.name)

  if is-compact {
    // ================= 紧凑双产品版式（上下同页） =================
    text(size: sizes.small, weight: "bold", fill: colors.accent, tracking: 1.2pt, p.model)
    h(6pt)
    status-tag(p)
    block(above: 2pt, below: 3pt, text(size: 13pt, weight: "bold", p.name))
    if field(p, "tagline") != none {
      text(size: 9.5pt, fill: colors.muted, p.tagline)
    }
    v(4mm)

    // 左图 + 右侧精简参数表（还原你参考图的左右对照布局）
    grid(
      columns: (0.85fr, 1.35fr),
      column-gutter: 5mm,
      product-image(p, img-height: 48mm),
      text(size: 8.8pt, spec-table(p.specs)),
    )
    v(3.5mm)
    if field(p, "description") != none {
      text(size: 9.2pt, p.description)
    }
  } else {
    // ================= 标准单页大图版式（保持原样） =================
    text(size: sizes.small, weight: "bold", fill: colors.accent, tracking: 1.2pt, p.model)
    h(6pt)
    status-tag(p)
    block(above: 5pt, below: 8pt, text(size: sizes.h2, weight: "bold", p.name))
    if field(p, "tagline") != none {
      text(size: 11pt, fill: colors.muted, p.tagline)
    }
    v(4mm)

    grid(
      columns: (1.1fr, 1fr),
      column-gutter: 8mm,
      product-image(p, img-height: 72mm),
      {
        if field(p, "description") != none { p.description }
        let features = field(p, "features")
        if features != none and features.len() > 0 {
          v(5mm)
          text(weight: "bold", fill: colors.primary)[Key Features]
          v(1mm)
          list(
            marker: text(size: 6pt, fill: colors.accent, baseline: -1pt)[■],
            spacing: 7pt,
            ..features,
          )
        }
      },
    )
    v(5mm)

    text(size: 11pt, weight: "bold", fill: colors.primary)[Technical Specifications]
    v(1mm)
    spec-table(p.specs)
  }
}
