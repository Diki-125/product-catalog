// 封面、封底：文字全部来自 catalog.yaml
#import "/theme.typ": *

#let cover(info) = page(margin: 0pt, header: none, footer: none, fill: colors.primary)[
  #set text(fill: white)
  #place(top + left, dx: 18mm, dy: 22mm,
    text(size: 10pt, weight: "medium", tracking: 1.5pt, upper(info.company)))
  #place(left + horizon, dx: 18mm)[
    #block(width: 160mm)[
      #rect(width: 22mm, height: 3pt, fill: colors.accent, stroke: none)
      #v(6mm)
      #text(size: 42pt, weight: "bold", info.title)
      #v(1mm)
      #text(size: 15pt, weight: "light", info.subtitle)
    ]
  ]
  #place(bottom + left, dx: 18mm, dy: -20mm,
    text(size: 10pt)[#info.edition Edition])
]

#let back-cover(info) = page(margin: 18mm, header: none, footer: none, fill: colors.primary)[
  #set text(fill: white)
  #align(bottom + left)[
    #rect(width: 22mm, height: 3pt, fill: colors.accent, stroke: none)
    #v(5mm)
    #text(size: 16pt, weight: "bold", info.company)
    #v(6mm)
    #let contact = info.at("contact", default: none)
    #if contact != none {
            grid(columns: (30mm, 1fr), row-gutter: 8pt, column-gutter: 4mm, align: (left + top, left + top),
        ..contact.pairs().map(((k, v)) => (
          text(size: 10.5pt, weight: "bold", fill: white, k),
          text(size: 9.5pt, fill: white.transparentize(12%), str(v)),
        )).flatten())

    }
  ]
]
