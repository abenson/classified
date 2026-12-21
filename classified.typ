// A paper or report with classification banners.
// SPDX-License Identifier: Unlicense

//Pick a color based on the classification string
#let Color(
  classification,
  sci: false,
  disableColor: false,
) = {
  let classcolor = black
  if disableColor == false and classification != none {
    if sci {
      classcolor = rgb("#d5b60a") // Yellow for any SCI (CLASS//SC,I//ETC)
    } else if regex("\bCUI\b|\bCONTROLLED\b") in classification {
       classcolor = rgb("#502b85") // Purple for C(ontrolled) U(Unclass) I(nfo)
    } else if regex("\bU\b|\bUNCLASSIFIED\b") in classification {
       classcolor = rgb("#007a33") // Green for UNCLASSIFIED[//FOUO]
    } else if regex("\bCLASSIFIED\b") in classification {
       classcolor = rgb("#c1a7e2") // Indetermined classified data, ca.1988
    } else if regex("\bC\b|\bCONFIDENTIAL\b") in classification {
       classcolor = rgb("#0033a0") // Blue for CONFIDENTIAL
    } else if regex("\bTS\b|\bTOP SECRET\b") in classification {
       classcolor = rgb("#ff8c00") // Orange for Collateral TS
    } else if regex("\bS\b|\bSECRET\b") in classification {
       classcolor = rgb("#c8102e") // Red for SECRET
    } // else, black because we don't know
  }
  classcolor
}

// Like the above, but return the content with the color applied.
#let Colorize(
  classification,
  sci: false
) = {
  text(
    weight: "bold",
    fill: Color(classification, sci: sci),
    classification
  )
}

// Wrapper for tables. Adds a banner and formats the headers.
#let Table(
  columns: none,
  caption: none,
  banner: none,
  sci: false,
  header: none,
  banded: false,
  label: none,
  breakable: false,
  ..fields
 ) = {
  let footer = none
  let cols = columns
  if(columns == none and header != none) {
    columns = header.len()
    cols = columns
  }
  fields = fields.pos()
  if(type(cols) == array) {
    cols = cols.len()
  }
  if(banner != none) {
    banner = table.cell(colspan: cols, Colorize(banner, sci: sci), fill: white)
    footer = table.footer(banner)
  }
  if(header != none) {
    header = header.map(
      it => {
        table.cell(fill: rgb("#1f3864"), text(weight: "bold", fill: white, it))
      }
    )
    if(banner != none) {
      header = table.header(repeat: true, banner, ..header)
    } else {
      header = table.header(repeat: true, ..header)
    }
    fields = (header,) + fields
  } else {
    if(banner != none) {
      fields = (banner,) + fields
    }
  }
  if(footer != none) {
    fields = fields + (footer,)
  }
  show figure: set block(breakable: breakable)
  set text(size: 11pt)
  set table(
    fill: (_, y) => if banded and calc.odd(y) { rgb("DDEAEF")},
  )
  [#figure(caption: caption,
    table(
      columns: columns,
      ..fields.flatten()
    )
  ) #label]
}

// Wrapper for figures to add a banner.
#let Figure(
  caption: none,
  banner: none,
  label: none,
  sci: false,
  content) = {
  set par(justify: false)
  if banner != none {
    content = (table.cell(stroke: (top: none, bottom: none), content),)
    content = (table.header(table.cell(stroke: (bottom: none), Colorize(banner, sci: sci))),) + content
    content = content + (table.footer(table.cell(stroke: (top: none), Colorize(banner))),)
  } else {
    content = (table.cell(content),)
  }
  [#figure(caption: caption, kind: image,
    table(columns: 1, stroke: 1pt,
      ..content.flatten()
    )
  ) #label]
}

#let Callout(body) = {
  v(4pt)
  align(center, rect(inset: 0pt, fill: gray, move(
    dx: -4pt, dy: -4pt,
    rect(
      width: 80%,
      inset: 8pt,
      fill: white,
      stroke: black,
      align(left, body)
    )
  )))
}

// Draw CUI and DCA/OCA Blocks
#let AuthorityBlock(
  // Fields for DCA Block
  // Required fields:
  //   - by: Person who conducted marking review
  // Optional Fields:
  //   - source: (Derivative classification) Name of SCG used; if multiple, leave blank and
  //     include at the end of the document.
  //      OR
  //   - reason: (Original classification) From 1.4, E.O. 13526
  //   - downgradeto: If the document will be downgraded, what class?
  //   - downgradeon: The date downgrade on which the downgrade can happen
  //   - until: Document will be declassified on this date or condition
  classified,
) = {
  let dcablock = none

  if classified != none and regex("SECRET|CONFIDENTIAL|\bCLASSIFIED") in classified.overall {
    dcablock = rect(stroke: none)[
      #set text(size: 10pt)
      #set align(left)
      *Classified By:* #classified.at("by", default: "MISSING!") \
      #if classified.at("reason", default: none) != none {
        [*Reason:* #classified.at("reason") \ ]
      } else {
        [*Derived From:* #classified.at("source", default: "Multiple Sources") \ ]
      }
      #if classified.at("downgradeto", default: none) != none {
         [*Downgrade To:* #classified.downgradeto \ ]
      }
      #if classified.at("downgradeon", default: none) != none {
         [*Downgrade On:* #classified.downgradeon \ ]
      }
      #if classified.at("until", default: none) != none {
         [*Declassify On:* #classified.until \ ]
      }
    ]
  }
  dcablock
}

#let CUIDesignatorBlock(
  // Fields for CUI Block
  // Required Fields:
  //   - controlledby: Array of controllers, ("Division 2", "Office 3")
  //   - categories: Categories ("OPSEC, PRVCY")
  //   - dissemination: Approved dissemination list ("FEDCON")
  //   - poc: POC Name/Contact ("Mr. John Smith, (555) 867-5309")
  cui,
) = {
  let cuiblock = none
  set text(size: 10pt)
  if cui != none {
    let conby = cui.at("controlledby", default: "MISSING!")
    if type(conby) == array {
      conby = conby.join(strong("\nControlled By: "))
    }
    let cats = cui.at("categories", default: "MISSING!")
    if type(cats) == array {
      cats = cats.join(", ")
    }
    cuiblock = rect(stroke: none)[
      #set align(left)
      *Controlled By:* #conby \
      *Categories:* #cats \
      *Dissemination:* #cui.at("dissemination", default: "MISSING!") \
      *POC:* #cui.at("poc", default: "MISSING!")
    ]
  }
  cuiblock
}

// Show the bibliography, if one is attached.
#let Bibliography(
  // Print a bilbiography if given one.
  // This behavior is necessary due to the way typst handles paths.
  // This will likely be updated to use the new path object when added. Issue #971
  biblio,
  title_page: false,
) = {
  if biblio != none {
    set bibliography(title: "References", style: "ieee", full: true)
    show bibliography: set text(1em)
    show bibliography: set par(first-line-indent: 0em)
    if title_page {
      // If this is the only Appendix, make sure we count from 'A'
      context {
        if query(heading.where(supplement: [Appendix])).len() == 1 {
          counter(heading).update(0)
        }
      }

      show bibliography: set heading(
        numbering: (first, ..other) =>
          if other.pos().len() == 0 {
            return "Appendix " + numbering("A", first) + ":"
          } else {
            numbering("1.", ..other)
          },
        supplement: "Appendix"
      )
      pagebreak()
      biblio
    } else {
      show bibliography: set heading(numbering: "1.")
      biblio
    }
  }
}

// Draw the titles on the page. Only used in report?
#let Titles(
  // Introduction for the title, i.e. "Trip Report \ for"
  title_intro: none,
  // The actual title: "Operation Drunken Gambler"
  title: none,
  // A subtitle, if needed: "... or, How I Spent My Summer Vacation"
  subtitle: none,
  // The location...
  location: none,
  // A version string if the document may have multiple versions
  version: none,
  // The author of the document
  authors: (),
  // A publication date
  date: none,
) = {
  set text(hyphenate: false)
  if title_intro != none {
    align(center, text(14pt, title_intro))
  }
  if title != none {
    align(center, text(24pt, strong(title)))
  }
  if subtitle != none {
    align(center, text(18pt, strong(subtitle)))
  }
  if location != none {
    align(center, text(18pt, location))
  }
  if version != none {
    align(center, text(version))
  }
  if authors != () {
    align(center, text(14pt, authors.join(", ")))
  }
  if date != none {
    align(center, text(16pt, date))
  }
  set text(hyphenate: true)
}

#let Logos(logo, height: 3in, width: 100%) = {
    // 3in provides a decent logo or a decent size gap
    // If we have more than one logo, resize them by y-0.25in each, then
    // wrap with a rect to preserve the 3in height
    align(center,
      if type(logo) == content {
        set image(height: height, fit: "contain")
        logo
      } else if type(logo) == array {
        set image(height: height - (0.25in * logo.len()))
        table(columns: logo.len(), stroke: none, inset: (x:10%), ..logo.flatten())
      } else if type(logo) == dictionary {
        // Keeping with the array of 2 logos, height is 3in-(0.25in*2)
        set image(height: (height - 0.25in*2), fit: "contain")
        table(columns: 2, stroke: none, inset: (x:10%), logo.left, logo.right)
      }
    )}
}

#let _resize_text(body) = layout(size => {
  let font_size = text.size
  let (height,) = measure(
    block(width: size.width, text(size: font_size)[#body]),
  )
  let max_height = size.height;

  while height > max_height {
      font_size -= 0.2pt
      height = measure(
        block(width: size.width, text(size: font_size)[#body]),
      ).height
  }

  block(
      height: height,
      width: 100%,
      text(size: font_size)[#body]
  )
})

// A full report format.
#let Report(
  title_intro: none,
  title: none,
  subtitle: none,
  location: none,
  authors: (),
  date: none,
  classified: none,
  cui: none,
  version: none,
  logo: none,
  border: true,
  title_page: false,
  bib: none,
  paper: "us-letter",
  front: none,
  abstract: none,
  keywords: (),
  body
) = {

  let meta_title = title

  if title_intro != none { meta_title = title_intro + " - " + meta_title }
  if subtitle != none { meta_title = meta_title + " - " + subtitle }

  set document(
    title: meta_title,
    author: authors,
    keywords: keywords,
  )

  set text(size: 12pt)
  show raw: set text(size: 9pt)
  show link: underline

  show heading: set text(12pt, weight: "bold")

  set enum(indent: 0.25in)
  set list(indent: 0.25in)

  let classification = none

  // Set the classification for the document.
  // If there is no classification, but a CUI block exists, then the document is CUI.
  // There should be no CUI without a CUI block, but if the document is UNCLASSIFIED,
  // then it should be set in `classified.overall`.
  if type(classified) == str {
    classification = classified
    classified = (overall: classified)
  } else if classified != none {
    classification = classified.overall
  } else if cui != none {
    classification = "CUI"
  }

  if type(authors) == str {
    authors = (authors,)
  }

  if classified != none and classified.at("by", default: none) == none and authors != () {
    classified.insert("by", authors.at(0))
  }

  let comment = none
  let sci = false
  if classified != none {
    if ("comment" in classified) {
      comment = [ \ ] + classified.comment
    }
    if ("sci" in classified) {
      sci = classified.sci
    }
  }

  let classcolor = Color(classification, sci: sci)
  if classified != none and classified.at("color", default: none) != none {
    classcolor = classified.color
  }
  if title_page {
    set page(footer: none, header: none)
    let binding = 0in
    if sys.inputs.at("bound", default: "false") == "true" {
      binding = 0.5in
    }
    if border == true or type(border) == color {
      let border_color = classcolor
      if type(border) == color {
        border_color = border
      }
      if border_color == color.black {
        border = rect(
            width: 100%-1in,
            height: 100%-1in,
            stroke: 6pt+border_color
        )
      } else {
        border = layout(size => {
          rect(
            width: 100%-1in-(binding/2),
            height: 100%-1in,
            stroke: (size.width * 5%) + border_color
          )
        })
      }
    } else {
      border = none
    }

    set page(paper: paper, margin: (left: 1in+binding), background: move(dx: binding/2, border))
    set align(horizon)

    Titles(
      title_intro: title_intro,
      title: title,
      subtitle: subtitle,
      location: location,
      version: version,
      authors: authors,
      date: date)

    Logos(logo)

    if classification != none {
      {
        set text(size: 24pt)
        place(top+center, box(height: 24pt,
        _resize_text(Colorize(classification))))
      }
      if classified != none and classified.at("comment", default: none) != none {
        align(center, classified.comment)
      }
    }

    if(abstract != none) {
      align(center, rect(stroke: none, align(left,abstract)))
    }

    place(bottom, float: true,
      grid(columns: (1fr,)*2,
       AuthorityBlock(classified),
       align(right,CUIDesignatorBlock(cui))
      )
    )
  }

  let header = align(center, text(size: 12pt, fill: classcolor, strong(classification)) + comment)

  if title_page {
    // The outline and other "front matter" pages should use Roman numerals.
    let footer = grid(columns: (1fr,auto,1fr),
      context {
        if(calc.even(counter(page).get().at(0))) {
          text(size: 12pt, counter(page).display("i"))
        }
      },
      align(center, text(size: 12pt, fill: classcolor, strong(classification))),
      align(right,
        context {
          if(calc.odd(counter(page).get().at(0))) {
            text(size: 12pt, counter(page).display("i"))
          }
        }
      ),
    )

    page(paper,
      footer: none,
      header: none,
      background: none,
      align(center+horizon,"This page intentionally left blank.")
    )
    
    set page(
      paper: paper,
      header: header,
      footer: footer,
      background: none
    )
    set align(top)
    set page(numbering: "i")
    counter(page).update(1)

    front

    pagebreak()
    counter(heading).update(0)
    outline(target: heading.where(supplement: [Section]))
    outline(target: heading.where(supplement: [Appendix]), title: none, depth: 1)
    pagebreak()
    context {
      if calc.even(counter(page).get().at(0)) {
        align(center+horizon)[This page intentionally left blank.]
        pagebreak()
      }
    }
  }

  set heading(numbering: "1.1.1. ")

  // Body pages should be numbered with standard Arabic numerals.
  let footer = grid(columns: (1fr,auto,1fr),
    context {
      if(calc.even(counter(page).get().at(0))) {
        text(size: 12pt, counter(page).display("1"))
      }
    },
    align(center, text(size: 12pt, fill: classcolor, strong(classification))),
    align(right,
      context {
        if (not title_page and counter(page).get().at(0) > 1) or title_page {
          if(calc.odd(counter(page).get().at(0))) {
            text(size: 12pt, counter(page).display("1"))
          }
        }
      }
    )
  )

  set page(
    paper: paper,
    header: header,
    footer: footer
  )
  counter(page).update(1)

  if not title_page {
    // A 1in logo works well for the top left corner.
    {
      set image(height: 1in)
      if type(logo) == content {
        place(top+left, dy: -0.5in, dx: -0.5in, logo)
      } else if type(logo) == array {
        if logo.len() > 0 {
          place(top+left, dy: -0.5in, dx: -0.5in, logo.at(0, default: none))
        }
        if logo.len() > 1 {
          place(top+right, dy: -0.5in, dx: 0.5in, logo.at(1, default: none))
        }
      } else if type(logo) == dictionary {
        place(top+left, dy: -0.5in, dx: -0.5in, logo.at("left", default: none))
        place(top+right, dy: -0.5in, dx: 0.5in, logo.at("right", default: none))
      }
    }
    Titles(
      title_intro: title_intro,
      title: title,
      subtitle: subtitle,
      version: version,
      authors: authors,
      date: date)

    if(abstract != none) {
      abstract
    }

    place(bottom, float: true,
      grid(columns: (1fr,)*2,
       AuthorityBlock(classified),
       align(right,CUIDesignatorBlock(cui))
      )
    )
  }

  set figure(numbering: (..num) =>
    numbering("1-1", counter(heading).get().first(), num.pos().first())
  )

  show heading.where(level: 1): it => {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: raw)).update(0)
    it
  }

  set text(costs: (hyphenation: 50%))
  set par(
    justify: true,
    justification-limits: (
      tracking: (min: -0.01em, max: 0.01em),
      spacing: ( min: 47%, max: 150%),
    )
  )

  body

  set par(justify: false)
  Bibliography(bib, title_page: title_page)
  set par(justify: true)

  if title_page {
    set page(footer: none, header: none)
    let binding = 0in
    if sys.inputs.at("bound", default: "false") == "true" {
      binding = 0.5in
    }
    context {
      if calc.odd(counter(page).get().at(0)) {
        align(center+horizon)[This page intentionally left blank.]
      }
    }
    set page(margin: (right: 1in+binding), background: move(dx: -binding/2, border))
    pagebreak()
    {
      set text(size: 24pt)
      place(top+center, box(height: 24pt,
      _resize_text(Colorize(classification))))
    }
  }
}

// The appendixes are for information that does not belong in the main document.
// Do not include other documents here, they should be included as attachments
// or enclosures to the document.

#let Appendix(body) = {
  set heading(
    numbering: (first, ..other) =>
      if other.pos().len() == 0 {
        return "Appendix " + numbering("A", first) + ":"
      } else {
        numbering("1.", ..other)
      },
    supplement: "Appendix"
  )
  set figure(numbering: (..num) =>
    numbering("A-1", counter(heading).get().first(), num.pos().first())
  )
  show heading.where(level: 1): it => {
    pagebreak(weak:true)
    it
  }
  counter(heading).update(0)
  body
}

// A brief

#let Slide(
  title: [~],
  banner: none,
  outlined: true,
  body
) = {
  set heading(offset: 1)
  show heading.where(level: 2): underline
  if banner != none {
    banner = text(14pt, Colorize(banner))
  }

  let slideHeader = rect(width: 100%, stroke: none)[
    #set align(center)

    #banner

    #heading(level: 1, title, outlined: false)

    #line(length: 100%, stroke: 6pt+gradient.linear(color.blue, color.black))
  ]

  set page(
    margin: (top: 1.75in),
    header-ascent: 0.25in,
    footer-descent: 0.5in,
    header: slideHeader,
    footer: grid(columns: (1fr, auto, 1fr),
      [],
      banner,
      align(right, context { text(size: 14pt, counter(page).display("1"))})
    )
  )
  place(top, float: false, hide(heading(level: 1, title, outlined: outlined)))
  body
}

#let Brief(
  title: none,
  subtitle: none,
  location: none,
  authors: (),
  date: none,
  classified: none,
  cui: none,
  version: none,
  logo: none,
  border: true,
  bib: none,
  wide: true,
  tocslide: true,
  keywords: (),
  body
) = {

  let meta_title = title

  if subtitle != none { meta_title = meta_title + " - " + subtitle }

  set document(
    title: meta_title,
    author: authors,
    keywords: keywords,
  )

  show footnote.entry: set text(size: 14pt)

  show heading: set text(32pt, weight: "bold")

  set enum(indent: 0.25in)
  set list(indent: 0.25in)

  let classification = none

  // Set the classification for the document.
  // If there is no classification, but a CUI block exists, then the document is CUI.
  // There should be no CUI without a CUI block, but if the document is UNCLASSIFIED,
  // then it should be set in `classified.overall`.
  if type(classified) == str {
    classification = classified
    classified = (overall: classified)
  } else if classified != none {
    classification = classified.overall
  } else if cui != none {
    classification = "CUI"
  }

  if type(authors) == str {
    authors = (authors,)
  }

  if classified != none and classified.at("by", default: none) == none and authors != () {
    classified.insert("by", authors.at(0))
  }

  let comment = none
  let sci = false
  if classified != none {
    if ("comment" in classified) {
      comment = [ \ ] + classified.comment
    }
    if ("sci" in classified) {
      sci = classified.sci
    }
  }

  let classcolor = Color(classification, sci: sci)
  if classified != none and classified.at("color", default: none) != none {
    classcolor = classified.color
  }

  let paper = "presentation-4-3"
  if(wide) {
    paper = "presentation-16-9"
  }
  set page(
    paper: paper,
  )

  if classified != none and classified.at("title", default: none) != none {
    let banner = Colorize(classified.title)
    place(top, dy: -0.5in, rect(width: 100%, stroke: none, align(center, banner)))
    place(bottom, dy: 0.5in, rect(width: 100%, stroke: none, align(center, banner)))
  }

  block(text(36pt, title))
  text(18pt, subtitle)

  Logos(logo, height: 2in, width: 50%)

  align(center, text(18pt, authors.join(", ")))
  align(center, text(18pt, date))

  if classification != none {
    align(center,
      [OVERALL CLASSIFICATION:\ ] +
      text(size: 20pt, Colorize(classification)) +
      [ \ ] +
      comment)
  }


  place(bottom+left, AuthorityBlock(classified))
  place(bottom+right, CUIDesignatorBlock(cui))

  set text(size: 22pt)

  let logos = {
    set image(height: 1in)
    if type(logo) == content {
      place(top+left, dx: 0.5in, dy: 0.25in, logo)
    } else if type(logo) == array {
      place(top+left,  dx: 0.5in, dy: 0.25in, logo.at(0, default: none))
      place(top+right, dx: -0.5in, dy: 0.25in, logo.at(1, default: none))
    } else if type(logo) == dictionary {
      place(top+left,  dx: 0.5in, dy: 0.25in, logo.at("left", default: none))
      place(top+right, dx: -0.5in, dy: 0.25in, logo.at("right", default: none))
    }
  }

  set align(top)

  set page(
    background: logos,
  )

  show outline.entry: it => link(
    it.element.location(),
    it.indented(it.prefix(), it.body())
  )

  if tocslide {
    Slide(
      title: "Outline",
      banner: classification,
      outlined: false,
      outline(
        title: none,
        depth: 1,
      )
    )
  }

  show link: underline

  body

  if bib != none {
    set bibliography(title: none, style: "ieee")
    set par(justify: false)
    show bibliography: set text(1em)
    show bibliography: set par(first-line-indent: 0em)
    Slide(title: "Sources", banner: classification, outlined: false, bib)
  }
}
