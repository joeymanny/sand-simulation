#set document(
	title: "Unnamed Sand Simulation",
	author: ("Josie Peterson", "June Schlabaugh", "Andrew Moore")
)

#set page(
	paper: "us-letter",
	header: align(right + horizon, context document.title),
	numbering: "1"
)
#set par(justify: true)
#set text(size: 12pt)

#show title: set text(size: 24pt)
#show title: set block(below: 0.8em)

#align(center)[
	#title()
	#context grid(columns: 3, column-gutter: 2em, ..document.author)
]

#show heading.where(level: 1): set text(size: 16pt, weight: "bold")
#show heading.where(level: 1): smallcaps
#show heading.where(level: 2): set text(size: 14pt, weight: "semibold")
#show heading.where(level: 2): smallcaps

= Introduction
#columns(2)[
	#lorem(50)
	#colbreak()
	#lorem(50)
]

== Related Work
#columns(2)[
	#lorem(100)
	#colbreak()
	#lorem(100)
]
