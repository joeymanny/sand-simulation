#let code = content => text(font: "DejaVu Sans Mono", size: 0.8em)[#content]

#set document(
	title: "Unnamed Sand Simulation",
	author: ("Josie Peterson", "June Schlabaugh", "Andrew Moore")
)

#set page(
	paper: "us-letter",
)
#set par(justify: true)
#set text(size: 12pt)

#show title: set text(size: 24pt)
#show title: set block(below: 0.8em)

#align(center)[
	#title()

	\

	#context {
		document.author.at(0)
	}


	#context {
		document.author.at(1)
	}

	#context {
		document.author.at(2)
	}

	\

	CSCE A201

	Section 603

	Computer Programming I

	Instructed by Kamran Siddique

	\

	Submitted 11/30/2026
]

#pagebreak()
#counter(page).update(1)
#set page(numbering: "i")

#outline(title: smallcaps[Contents])

#outline(title: smallcaps[List of figures],target: figure)

#pagebreak()

#counter(page).update(1)
#set page(numbering: "1 of 1")

#show heading.where(level: 1): set text(size: 16pt, weight: "bold")
#show heading.where(level: 1): smallcaps
#show heading.where(level: 2): set text(size: 14pt, weight: "semibold")
#show heading.where(level: 2): smallcaps

= Introduction
	The project helps solve the problem of accurately simulating sand particles with a computer. This could serve a practical purpose, but more realistically it is simply entertaining to watch. This project aims to create an accurate, performant simulation of sand particles falling and piling in the middle of the screen, in a fashion reminiscent of an hourglass. We didn't want this to be a command-line project, we wanted to open a window and display our simulation to it. We also wanted the program to be reasonably user-friendly, i.e. no command-line knowledge required.

= Design and Methodology

#columns(2)[
#v(.2cm)
	== Project Design
	Our project relies on SDL3 for drawing to the screen, and it is the main backbone of our project. SDL runs in a loop in which each frame is drawn. The main logic of drawing each frame exists in a function called #code[loop]. #code[loop] returns a boolean to decide when a #code[while] loop should end (which happens whenever the user presses the "x" on the window). In order to have a good separation of concerns and to make divvying up the work easier, we broke the project up into several files. The header files all went into a headers folder while the #code[.cpp] files stayed in the root of #code[src]. @tree_figure shows the directory structure. This structure was especially helpful in reducing conflicts in our git commits. It also divided the project up into smaller parts, so each team member was knowledgeable in the files they worked on making it much easier for us to work independently and asynchronously. #code[math.h] and #code[math.cpp] contain the very important #code[Vec2] class and its implementation. #code[Vec2] is used nearly a hundred times throughout the project. The #code[sand.h] and #code[sand.cpp] files contain implementations for individual sand particles. #code[interactions.h] and #code[interactions.cpp] contain implementations for interactions between more than one sand particle. #code[display.h] and #code[display.cpp] contain implementations for displaying things to the screen.

	#show figure: set align(left)
	#show box: set align(center)
	#box[
		#figure(
			par(leading: 3.3pt)[
				#h(0.3em) sand-simulation\
				├── bin\
				│#h(2em)└── libSDL3.a\
				├── build\
				│#h(2em)└── debug\
				│#h(5em)└── sandsim\
				├── LICENSE.txt\
				├── Makefile\
				├── README.md\
				├── report\
				│#h(2em)├── #underline[report.pdf]\
				│#h(2em)└── report.typ\
				└── src\
				#h(3em)├── display.cpp\
				#h(3em)├── headers\
				#h(3em)│#h(2em)├── common.h\
				#h(3em)│#h(2em)├── display.h\
				#h(3em)│#h(2em)├── interactions.h\
				#h(3em)│#h(2em)├── math.h\
				#h(3em)│#h(2em)└── sand.h\
				#h(3em)├── interactions.cpp\
				#h(3em)├── main.cpp\
				#h(3em)├── math.cpp\
				#h(3em)└── sand.cpp
			],
			caption: [Our final directory structure.],
		) <tree_figure>
	]
	#show figure: set align()
	#show box: set align()

	== Algorithm Design
	DRAFT: something about partial velocity, our $O paren(binom(n, 2))$ collision selection algorithm
]

= Implementation
#columns(2)[
#v(.2cm)
	== Rendering
	We originally wanted to simply draw directly to an SDL canvas. However, since we required pixel-precise, we would have been calling this function many thousands of times every frame. To avoid this, we opted to use textures instead. This means we had a large array of every pixel on the screen we could update, then send to SDL in one go. The color of the pixels was stored as an #code[unsigned int]. The array of pixels was 1-dimensional, with each row having a length equal to the width of the screen. To abstract this complexity, we created a function #code[setPixel] which takes in x- and y-coordinates and modifies a given array of pixels to a given color.

	== The Vec2 Class

	== Individual Sand Grains

	== Sand Grain Collisions
]




#divider()

Key Elements to Include in Your Report:
Typically, the project report include the following sections. You may customize them as per your
project.
1. Title Page:
	- Include the project title, your name, course code (A201), and submission date.
2. Introduction:
	- Briefly describe the problem your program solves.
	- State the objectives and purpose of the project.
3. Problem Statement:
	- Clearly define the problem or task your program addresses.
	- Explain any constraints or requirements.
4. Design and Methodology:
	- Describe the overall design of your program (e.g., functions, algorithms).
	- Include flowcharts, pseudocode, or diagrams if applicable.
	- Explain the logic and structure of your code.
5. Implementation:
	- Provide a detailed explanation of how you implemented the solution in C++.
	- Highlight key parts of your code (e.g., functions, loops, data structures).
	- Mention any libraries or tools used.
6. Testing and Results:
	- Describe how you tested your program (e.g., test cases, inputs, and outputs).
	- Include screenshots or examples of the program’s output.
	- Discuss any challenges or bugs you encountered and how you resolved them.
7. Conclusion:
	- Summarize the outcomes of your project.
	- Reflect on what you learned and any improvements that could be made.
8. References:
	- List any resources, textbooks, or online materials you used for the project.
	Additional Tips:
	- Use clear and concise language.
	- Include code snippets where necessary but avoid pasting the entire code into the report. Instead, provide the full code in an appendix or as a separate file.
	- Use proper formatting (e.g., headings, bullet points, and consistent font styles).
