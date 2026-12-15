// ==================================================
// catalog.typ — 主文件：把各个模块拼成一本手册
//
// 平时不需要改这个文件：
//   改内容 → catalog.yaml 和 products/*.yaml
//   改样式 → theme.typ 和 components/*.typ
// ==================================================

#import "/theme.typ": *
#import "/components/page-frame.typ": page-header, page-footer, review-watermark
#import "/components/cover.typ": cover, back-cover
#import "/components/contents.typ": contents-page
#import "/components/category-page.typ": category-page
#import "/components/product-page.typ": product-page

// 正式版 / 审核版（./build.sh review）
#let review = sys.inputs.at("mode", default: "final") == "review"

#let info = yaml("/catalog.yaml")


// ---------- 读取产品，并自动检查常见错误 ----------

#let statuses = ("active", "draft", "retired")
#let required = ("model", "name", "specs")

#let load-product(id) = {
  let p = yaml("/products/" + id + ".yaml")
  let status = p.at("status", default: none)
  assert(status in statuses,
    message: "products/" + id + ".yaml：status 只能是 active / draft / retired，现在是 " + repr(status))
  if status != "retired" {
    for key in required {
      assert(p.at(key, default: none) != none,
        message: "products/" + id + ".yaml：缺少必填项 " + key)
    }
  }
  p.insert("id", id)
  p
}

#let ids-of(c) = {
  let ids = c.at("products", default: none)
  if ids == none { () } else { ids }
}

// 同一个产品不能在清单里出现两次
#let all-ids = info.categories.map(ids-of).flatten()
#for id in all-ids {
  assert(all-ids.filter(x => x == id).len() == 1,
    message: "catalog.yaml：" + id + " 出现了不止一次")
}

// 哪些产品显示：正式版只显示 active；审核版再加上 draft；retired 永远不显示
#let shown(p) = p.status == "active" or (review and p.status == "draft")

#let categories = info.categories.map(c => {
  let products = ids-of(c).map(load-product)
  (..c, items: products.filter(shown), hidden: products.filter(p => not shown(p)))
})

#let skipped = categories.map(c => c.hidden).flatten()

// 某个分类的产品全部淘汰后，这个分类自动不出现
#let categories = categories.filter(c => c.items.len() > 0)


// ---------- 全局版式 ----------

#set document(title: info.title + " " + str(info.edition))
#set text(font: fonts, size: sizes.body, fill: colors.text, lang: "en")
#set par(leading: 0.7em)
#set page(
  paper: "a4",
  margin: page-margin,
  header: page-header(info),
  footer: page-footer(info),
  background: if review { review-watermark() },
)

// 标题只用于 PDF 书签；版面上的标题由各模块自己画
#show heading: none

#let compact-category-page(c) = {
  pagebreak(weak: true)
  [#metadata(c.name) <category>]
  heading(level: 1, c.name)
  text(size: sizes.h1 + 4pt, weight: "bold", fill: colors.primary, c.name)
  let intro = c.at("intro", default: none)
  if intro != none {
    v(2mm)
    text(size: 10.5pt, fill: colors.muted, intro)
  }
  v(4mm)
  for p in c.items {
    let img = p.at("image", default: none)
    let tagline = p.at("tagline", default: none)
    let specs = p.at("specs", default: ())
    block(
      below: 7mm,
      stroke: 0.5pt + colors.line,
      radius: 2pt,
      inset: 8pt,
      width: 100%,
      grid(
        columns: (50mm, 1fr),
        column-gutter: 4mm,
        if img != none {
          image("/" + img, width: 100%, height: 42mm, fit: "contain")
        } else {
          rect(width: 100%, height: 42mm, fill: colors.soft)
        },
        [
          #text(weight: "bold", size: 11pt, fill: colors.primary)[#p.model] #h(4pt) #text(weight: "medium", size: 10.5pt)[#p.name]
          #if tagline != none [
            #v(1mm)
            #text(size: 9pt, fill: colors.muted)[#tagline]
          ]
          #if specs.len() > 0 [
            #v(1.5mm)
            #for row in specs.slice(0, calc.min(5, specs.len())) [
              #text(size: 8pt)[*#row.at(0):* #row.at(1)] \
            ]
          ]
        ]
      )
    )
  }
}
#let experimental-category-page(c) = {
  pagebreak(weak: true)
  [#metadata(c.name) <category>]
  heading(level: 1, c.name)
  text(size: sizes.h1 + 4pt, weight: "bold", fill: colors.primary, c.name)
  let intro = c.at("intro", default: none)
  if intro != none {
    v(2mm)
    text(size: 10pt, fill: colors.muted, intro)
  }
  v(4mm)
  for p in c.items {
    let img = p.at("image", default: none)
    let tagline = p.at("tagline", default: none)
    let specs = p.at("specs", default: ())
    block(
      below: 7.5mm,
      stroke: 0.5pt + colors.line,
      radius: 2pt,
      inset: 6pt,
      width: 100%,
            if p.model == "ZCY195LB/D-80" {
        grid(
          columns: (70mm, 1fr),
          column-gutter: 5mm,
          if img != none {
            image("/" + img, width: 100%, height: 76mm, fit: "contain")
          } else {
            rect(width: 100%, height: 76mm, fill: colors.soft)
          },
          [
            #text(weight: "bold", size: 12pt, fill: colors.primary)[#p.model] #h(4pt) #text(weight: "medium", size: 11pt)[#p.name]
            #if tagline != none [
              #v(1.5mm)
              #text(size: 9pt, fill: colors.muted)[#tagline]
            ]
            #if specs.len() > 0 [
              #v(2mm)
              #for row in specs.slice(0, calc.min(6, specs.len())) [
                #text(size: 9pt)[*#row.at(0):* #row.at(1)] \
              ]
            ]
          ]
        )
      } else {
        [
          #if img != none {
            align(center, image("/" + img, width: 92%, height: 52mm, fit: "contain"))
          } else {
            rect(width: 100%, height: 52mm, fill: colors.soft)
          }
          #v(3mm)
          #text(weight: "bold", size: 11.5pt, fill: colors.primary)[#p.model] #h(4pt) #text(weight: "medium", size: 10.5pt)[#p.name]
          #if tagline != none [
            #v(1.5mm)
            #text(size: 9pt, fill: colors.muted)[#tagline]
          ]
          #if specs.len() > 0 [
            #v(2mm)
            #for row in specs.slice(0, calc.min(5, specs.len())) [
              #text(size: 8.5pt)[*#row.at(0):* #row.at(1)] \
            ]
          ]
        ]
      }

    )
  }
}

// ---------- 拼装 ----------

#cover(info)
#contents-page(categories, review: review, skipped: skipped)
  #for c in categories {
       if c.name == "Experimental Series" {
      experimental-category-page(c)
    } else if c.name == "Mass-Production Hydrogen Decrepitation Furnaces" {
      compact-category-page(c)
    } else {

      category-page(c)
      for p in c.items { product-page(p) }
    }
  }

#back-cover(info)
