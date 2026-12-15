// 页眉、页脚、审核版水印
#import "/theme.typ": *

// 页眉：左边公司名，右边自动显示当前分类
#let page-header(info) = context {
  let pg = here().page()
  let cats = query(<category>).filter(m => m.location().page() <= pg)
  let current = if cats.len() > 0 { cats.last().value }
  set text(size: sizes.small, fill: colors.muted, tracking: 0.6pt)
  grid(columns: (1fr, auto), upper(info.company), if current != none { upper(current) })
  v(-3pt)
  line(length: 100%, stroke: 0.5pt + colors.line)
}

#let page-footer(info) = context {
  set text(size: sizes.small, fill: colors.muted)
  grid(columns: (1fr, auto),
    [#info.title · #info.edition],
    counter(page).display(),
  )
}

// 审核版每页都有水印，避免误发给客户
#let review-watermark() = place(center + horizon,
  rotate(-35deg,
    text(size: 64pt, weight: "bold", fill: colors.draft.transparentize(88%))[REVIEW COPY]))
