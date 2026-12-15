// 技术参数表：数据来自产品文件里的 specs 列表
#import "/theme.typ": *

#let spec-table(specs) = table(
  columns: (42%, 1fr),
  stroke: (x, y) => (bottom: 0.5pt + colors.line, top: if y == 0 { 1pt + colors.primary }),
  inset: (x: 0pt, y: 6.5pt),
  ..specs.map(((name, value)) => (
    text(fill: colors.muted, str(name)),
    text(weight: "medium", str(value)),
  )).flatten(),
)
