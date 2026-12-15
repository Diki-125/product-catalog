// ==================================================
// theme.typ — 品牌设定
// 颜色、字体、字号只在这里定义，其他文件都引用这里。
// 换主色、换字体，只改这一个文件，全册自动生效。
// ==================================================

#let colors = (
  primary: rgb("#0B4F8A"),   // 主色：封面、标题
  accent:  rgb("#E8A33D"),   // 强调色：型号、装饰线
  text:    rgb("#1F2933"),   // 正文
  muted:   rgb("#6B7785"),   // 次要文字：参数名、页眉页脚
  line:    rgb("#D9DEE4"),   // 分隔线
  soft:    rgb("#F2F4F7"),   // 浅底色：图片占位框
  draft:   rgb("#C62828"),   // 审核版标记
)

// 按顺序尝试，前一个没有就用下一个
// （Mac 没装 Inter 时自动用 Helvetica Neue；中文用苹方）
#let fonts = ("Inter", "Helvetica Neue", "Arial", "PingFang SC", "Noto Sans CJK SC")

#let sizes = (
  body:  9.5pt,
  small: 8pt,
  h1:    28pt,   // 分类、目录标题
  h2:    22pt,   // 产品名称
)

#let page-margin = (x: 18mm, top: 24mm, bottom: 20mm)
