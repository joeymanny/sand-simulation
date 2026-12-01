#let code = content => box(text(font: "DejaVu Sans Mono", size: 0.8em)[#content])
#let inline_code = content => text(font: "DejaVu Sans Mono", size: 0.8em)[#content]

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

#show heading.where(level: 1): underline

#align(center + horizon)[
	#title()

	\

	#show link: underline
	#show link: set text(fill: blue);
	#link("https://github.com/joeymanny/sand-simulation")

	\

	#context for a in document.author [
		#par(a)
	]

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

#outline(title: smallcaps[List of Figures], target: figure)

#pagebreak()

#counter(page).update(1)
#set page(numbering: "1 of 1")

#show heading.where(level: 1): set text(size: 16pt, weight: "bold")
#show heading.where(level: 1): smallcaps
#show heading.where(level: 2): set text(size: 14pt, weight: "semibold")
#show heading.where(level: 2): smallcaps

= Introduction
	The project helps solve the problem of accurately simulating sand particles with a computer. This could serve a practical purpose, but more realistically it is simply entertaining to watch. This project aims to create an accurate, performant simulation of sand particles falling and piling in the middle of the screen, in a fashion reminiscent of an hourglass. We didn't want this to be a command-line project, we wanted to open a window and display our simulation to it. We also wanted the program to be reasonably user-friendly, i.e. no command-line knowledge required.

#divider()

= Design and Methodology

#columns(2)[
	#v(.2cm)
	== Structuring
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
	#show figure: set align(center)
	#show box: set align(left)

	== Algorithms <algo>

	=== Detecting Collisions

	The relative position and velocity of the particles is $arrow(p)$ and $arrow(v)$ given by the equations $ arrow(p) = arrow(p)_a - arrow(p)_b $$ arrow(v) = arrow(v)_a - arrow(v)_b $
	where $p(x,y)_a$ is the current position of the first particle as a point, and $v(x,y)_a$ is a vector giving the change in position of the first particle. The equation for the movement of the particles are
	#align(center)[$|arrow(p) + arrow(v)(t)| = 0$]

	To give the object a radius we set
	#align(center)[$|arrow(p) + arrow(v)(t)| = 2r$]

	Then we square both sides to make the quadratic function
	#align(center)[$(|arrow(p) + arrow(v)(t)|)^2 = 4r^2$]

	Using the quadratic formula we finally end up with the values
	#align(center)[$A = arrow(v)(t) dot.op arrow(v)(t)$

	$B = 2 times arrow(p) dot.op arrow(v)(t)$

	$C = arrow(p) dot.op arrow(p) - 4r^2$
	]

	and the quadratic equation solving for time. Some important distinctions are that:

- $B$ gives the speed at which they are moving towards eachother, if $B < 0$ they are approaching eachother, if $B > 0$ they are moving away, and we don't need to check time for collision.

- $C$ gives the overlap between the objects, if $C < 0$ they are overlapping, if $C > 0$ they are not touching, and if $C = 0$ they are currently touching. Each of these need their own special case.

- The quadratic gives two possible solutions, the lesser of these solutions gives the time at which the particles first touch, whereas the greater gives the time at which they would fully pass though eachother. Only the negative case needs to be considered.

Normalizing $t$ to the frame time, we check if the time is between $[0,1]$ which would tell us at what percent of the frame the two collided, then move the particles to that location.

=== Particle Collisions

Once we have the time at which the two particles collide, and the positions that they will be at that time, we can find the velocity vector by reflecting, then simply scale down the velocity by the remaining time left in the frame to find the partial velocity.

To do this, first we have to find the unit normal vector between the two objects with $ arrow(n) = (arrow(p)_a - arrow(p)_b)/(|arrow(p)_a - arrow(p)_b|) $ where $arrow(p)_a$ is the position of the particle after collision, we then apply this velocity to $arrow(v)$ to get a relative normal velocity. This velocity is scaled by $-(1+2epsilon)/2$, the modifier for elasticity, to find $ arrow(I) = -(1+2epsilon)/2 times arrow(n) dot.op arrow(v) $ where I is the impulse, or new velocity. This is then added to the velocities with
$ arrow(v)_a = arrow(v)_a + arrow(I) $
$ arrow(v)_b = arrow(v)_b - arrow(I) $
to get our final velocities, these are then simply scaled down by $1 - t$ to find the remaining values
$ arrow(v)_p_a = arrow(v)_a times (1-t) $
$ arrow(v)_p_b = arrow(v)_b times (1-t) $
for our final partial velocities.

	=== Wall and Floor Collisions
	Detecting the collision between a particle and any part of the wall, floor, or ceiling is much easier than any other collision as the wall and floor are assumed to have infinite thickness. No matter how far the velocity of a particle stretches, a simple inequality will always detect it. Particles have radius though, and we don't want half the particle to reach the edge of the screen.

	Let $r$ be the particle radius, $arrow(p)$ be the particle position, $arrow(v)$ be the particle velocity, $W$ be the screen width, and $H$ be the screen height. The truth values $T$, $B$, $L$, and $R$ represent if the particle collided with the top, bottom, left, or right of the screen respectively. Let the final position $arrow(p)_f = arrow(p) + arrow(v)$, and $arrow(p)_f = vec(x, y, delim: "[")$ Therefore:

	$
		T := y < r \
		B := y > H - r \
		L := x < r \
		R := x > W - r
	$

	If any of these truth values are true, the particle collided with the screen. If the particle collided with the left or right side of the screen, we just reflect the $x$-component of $arrow(p)_f$. If the particle collided with the right side of the screen, we just reflect the $y$-component of $arrow(p)_f$. Anything after this is just just involves absorption and optimization, such as incorporating "partial velocity," which is mentioned in the next section.


	== Algorithm Optimization <opt>
	We knew from the start that collisions would be calculation-heavy, especially with multiple particles. The naive way to test particle interactions would be to test every particle with every other particle to see if they collide. This method would result in about $n^2$ tests where $n$ is the number of particles, while also sometimes testing the same particles twice.

	The first optimization we used was to test two particles' interactions, then each iteration adds one particle to test with the particles that have already been tested. This would result in no repeat tests, and an algorithm that performs $binom(n, 2)$ tests. This method would require some sort of new trajectory however, because what if two particles collided and then the third particle we test also collides with one of the first two? This is where June came up with "Partial Velocity." (See @pv1) Lets say a particle has initial position $arrow(p)_i$ and initial velocity $arrow(v)_i$. Lets say a collision happens with said particle and another obstacle particle when the first particle is at position $arrow(p)_c$. Normally what you would do is redirect the velocity because of the collision, creating a new velocity $arrow(v)_p$, and update the particle's final position to $arrow(p)_f$ by doing $arrow(p)_c + arrow(v)_p$. We call "Partial Velocity" the $arrow(v)_p$ vector, and what we do instead is assign $arrow(v)_p$ as a member value of the sand particle, and update its position to $arrow(p)_c$.

	This allows us to calculate further collisions between other particles considering using $arrow(p)_c$ as our initial position and $arrow(v)_p$ as our initial velocity, as seen in @pv2, and even further it allows us to repeat this entire process all over again until no collisions were found in an iteration, or until $arrow(v)_p$ is low enough. Lastly, regular velocity is still considered, because we don't want a single collision to upright stop a particle. During collisions, we would simply redirect the particle's velocity, and shorten it based on absorption or friction, and only meaningfully shorten the partial velocity. At the beginning of every frame, we would refresh partial velocity to be equal to the regular velocity.

	The second optimization was to split the screen space into grids, and arrange the particles into grids. This would allow us, when considering a particle, index into the grids nearby to the particle's own grid and test collisions between only the particles in nearby grids.

	#colbreak()

	This speeds up collision detection tenfold. The amount of grids you index into relative to the current particle's grid is dependent on the highest velocity of any one particle observed in the collision detection loop.


]
#place(float: true, top)[
	#grid(columns: 2, column-gutter: 2%)[
		#figure(
			image("partialvelocity1.png"),
			caption: "Partial velocity visualized."
		) <pv1>
	][
		#figure(
			image("partialvelocity2.png"),
			caption: "Second collision for this frame"
		) <pv2>
	]
]

#divider()

= Implementation
#columns(2)[
	#v(.2cm)
	== Rendering
	We originally wanted to simply draw directly to an SDL canvas using #code[SDL_RenderPoint()]. However, since we required pixel-precise, we would have been calling this function many thousands of times every frame. To avoid this, we opted to use textures instead. This means we had a large array of every pixel on the screen we could update, then send to SDL in one go. The color of the pixels was stored as an #code[unsigned int]. The array of pixels was 1-dimensional, with each row having a length equal to the width of the screen. To abstract this complexity, we created a function #code[setPixel] which takes in x- and y-coordinates and modifies a given array of pixels to a given color.

	== The Vec2 Class
    The Vec2 class, found under the #code[math.h] header file is a class which defines our particles and vectors. A constructor allows the initialization of an object to be given by it's position, and many standard mathematical operations accosicated with vectors make up the public functions. Because it is a user defined class, operations do not work and had to be refactored into functions like #code[.add()] for addition and #code[.scale()] for multiplication. There are other functions which allow the modification of the object defined, such as #code[.addAsign()] which not only performs the addition operation, but sets the value of the object equal to the resulting value, similar to the native C++ operation #code[a += b]. Given that this class is used for every object in the simulation, it was critical that no unexpected behaviors arose from it, for example, the function #code[.unit()] gave the unit vector of the inside vector by dividing the values by its magnitude, unfortunately it did not check if this magnitude was zero, causing a NaN value with undefined behavior and a lot of pain in debugging.

	== Individual Sand Grains
		Each sand grain is stored as a #code[SandGrain] object. Every sand grain has #code[Vec2] variables #code[position], #code[frameStartPosition], #code[velocity], and #code[partialVelocity]. Most of these are self-explanatory assuming you read through the #link(<algo>)[Algorithms] section. The new introduction here is #code[frameStartPosition], which is the position of a particle at the start of a frame and is used in #link(<settling>)[Particle Settling]. These fields cannot be directly modified outside of the #code[SandGrain] class, they are only modifiable through public functions like #code[updateVelocity()] or friend functions like #code[collideParticles()] talked about in #link(<coll>)[Sand Grain Collisions], and can only be obtained through getter functions like #code[getVelocity()].

		Each sand grain object also has member values #code[stationary], #code[comfortablyStationary], #code[stationaryParticleCollided], and lastly #code[identifier]. The first three control particle settling and are more explained in the #link(<settling>)[Particle Settling] section. The last one assigns a unique number to each particle so that collisions don't test the exact same particle as particles a and b.

		These #code[SandGrain] objects are stored in a three-dimensional vector wrapper class #code[SandGrid]. This is the grid mentioned at the last paragraph of #link(<opt>)[Algorithm Optimizations]. The first layer of this vector is the rows, the second layer is the columns, and the third layer represents a cell that holds the #code[SandGrain]s.

		Of course, the member functions described for #code[SandGrain] are not the only member functions. The other ones are either described somewhere else or are just trivial. in the end, #code[SandGrain] makes it incredibly easy to keep track of particle states, and allows us to have multiple particles without having incredibly messy code.

	== Sand Grain Collisions <coll>
    General Collisions followed very closely to the given ideal conditions with a few minor changes. The detection for $A<=0, B<=0$ and $C<=0$ had to be changed to small ranges to account for minor floating point errors and there needed to be an overlap condition for the case where one particle was pushed into another. The new overlapping function had the form of a check of  #code[if(c < 0)] which would then impliment a "pushing" function #code[collision.add(correction)]where the correction is half the value in the normal direction of the overlap. This can inadvertently push particles into eachother causing phasing and jittering, but this was generally minimized by the particle settling function. Also, in our implimentation of stationary particles we needed to add a check for being fully or partially stationary, which was a simple binary #code[if] statement.

    == Particle Settling <settling>
    Full particle settling was a function that was not exepcted to be necessary, given that in the real world it arises naturally from base principals. Unfortunately we found that in our code the collisions were inconsistant,especially when stacked, that a dedicated function was warrented. The settling function works by finding the positions and velocities of all particles after all collision calculations had been done, and normalizing their positions. It does this by finding the ammount inside an object each particle was, then moving it out but only by a percent, then, iterated multiple times, this allows each particle to find a normal "middle" to each of the surrounding objects this is then done in a seperate step to all grids adjacent to the particle. When this is done over all particles, it allows the program to find an ideal state at which the particles will be most at rest.

	== Putting Everything Together
	Everything gets used in the main loop function #code[loop], and it follows a six-step process:
	1. *Process user input* \ This step just involves a while loop of polling an `SDL_Event` named `e` to see if any user input events need to be handled, like the user closing the window, dragging a slider, or pressing R to reset the simulation.
	2. *Update sand velocities from acceleration* \ This just loops over all particles and updates the velocity
	3. *Calculate and enact collisions* \ This loops over all particles, and then loops over the particles again using the method described in #link(<opt>)[Optimizing Algorithms]. Inside the deepest nest of this loop, it calls `collideParticles()`. After this loop finishes, it adds the pointer to the current particle to a second grid of particles that have already been collision-calculated, so that future particles can test against that particle. The next part of the loop is to test the particle's collision against the screen, which happens exactly as outlined before. Lastly, all of these loops are inside one big loop that runs until there is a single iteration with no collisions.
	4. *Update the positions of particles* \ The particles positions are updated through `partialVelocity`, rather than regular velocity. The changes also need to be scaled by `dt` ("Delta time") so that particle movements are consistent no matter the FPS. Other than that, this is basic high school physics.
	5. *Change the grid placements of particles* \ This must happen after all positions have been updated, or else positions will update multiple times per particle. This will change the orderings of the particles in the grids for the gridding optimization.
	6. *Render* \ By far this is the easiest step. For each particle, render a circle using `circle()` at that position to update the raw pixel data vector, then finally update the screen texture with that data and render that texture.

	The loop itself is contained inside a while loop in the `main()` function, and it is used as the conditional itself. After it runs, some code runs to wait the remaining amount of time required to achieve 60 FPS.
]

#divider()

= User Interfacing
#columns(2)[
	Allowing the user to communicate their desires is an important part of the program, and is done primarily via sliders. Sliders were chosen because of their versatility, ease of use, and relative ease of implementation with the tools available to us.

	The sliders are simply a rectangle with a circle placed overtop it at a certain position along its width. The #inline_code[Slider] class contains #inline_code[int xPos], #inline_code[int yPos], #inline_code[float minVal], #inline_code[float maxVal], #inline_code[float value], and #inline_code[char label]. The #inline_code[xPos] and #inline_code[yPos] give the position of the upper left corner of the slider and is used when drawing the slider and determining if a click is within the circle of the slider. The min and max values determine how far along the slider a certain value of #inline_code[value] will place the circle of the slider. For example, if a slider has a #inline_code[minVal] of $100$ and a #inline_code[maxVal] of $200$, moving the slider's circle to the middle of the slider indicates a #inline_code[value] of $150$. In several places we want to know the value of the slider as a percentage, which we get from the expression #inline_code[(value - minVal) / (maxVal - minVal)]. By subtracting #inline_code[minVal] from the #inline_code[value] and #inline_code[maxVal] we are able to compare them as a ratio, by dividing them. This gives us a value in the range $[0, 1]$, which is useful for various scaling operations and is effectively the percentage along the range #inline_code[value] is. For example, when deciding where to place the circle of the slider in the x direction we use the expression #inline_code[xPos + (SLIDER_WIDTH \* (value - minVal) / (maxVal - minVal))]. This takes the "percentage" term, scales it by the width of the slider, and displaces it by the x position of the slider. This means if the slider is $50%$ full, it will place the circle half of the slider's width to the right of the slider's position.

	One of the major advantages of sliders is they have perfect input validation. Due to the limited range of possible inputs (the slider can be moved left or right, and it stops at the ends) the user cannot possibly input invalid data. This makes the input validation very simple: the only measure we have to take is to stop considering the mouse's movement when it moves too far to the right or left of the slider.

	The sliders are also reasonably flexible. They work with floating point numbers, which can can be cast reasonably into any other number type. The minimum and maximum of the slider simply must be set to the minimum and maximum values of the number type.

]

#divider()

= Testing and Results
#columns(2)[
	#v(0.2cm)
	== Running
	To compile the program, we used the Clang compiler. Since we are using SDL3, we need to install the library itself on our machine and tell Clang to tell the linker to link against SDL3 using the `-lSDL3` flag. All three of us compiled under Linux, so the installing and compiling part was streamlined, especially with June creating a Makefile to automate the command-line flags. Under Linux, since this program is dynamically linked, SDL3 would need to be installed on the end user's machine, although people using Linux would likely know how to use their package manager, especially when installing and/or compiling a project like this.
	Unfortunately, Microsoft Windows is a thing. We did not want to touch Windows with our bare hands, so we touched it with a ten-foot pole by cross-compiling from Linux to Windows. We did not want a Windows end-user to need to carry a large DLL file everywhere the program is, so June decided to go through the effort of statically compiling the SDL3 library to statically compile our program. This allows the Windows binary to be truly portable. The methods of this static compilation were made simple through the Makefile.

	== Debugging
	=== Methods
	Our methods of debugging differed greatly depending on what the issue exactly was, for bugs in the UI generally visual debugging, ie. looking at the screen was good enough, but for the physics simulations we needed a combination of print debugging using #code[SDL_Log()] which is a function analagous to #code[printf()] from C or #code[cout<< ] from C++, real debuggers like _CodeLLDB_ and _gdb_ and visual debugging via showing things on the UI, an example would be printing dots on collision.
	=== Floating Point Errors
	One bug which was identified as a problem early, but stayed through the project throughout was trying to find when a value is exactly zero. A seemily simple thing that can fail if not given a tolerence, we had to change a lot of our code to accomodate these errors.
	=== Unit Vector
	One large bug that we did not solve until the end of the project was out unit vector calculation for the Vec2 class. In the code #code[.unit()] the only calculation was #code[a.x() / a.magnitude()] which did not include the option for if the particles were in the same position. While this was incredibly rare, there were times up until the final days where our project would just crash without a seeming reason, this was that reason.
	=== Collision Interactions
	Interactions between the wall and particle collisions were very difficult to debug because two seemily incompatable things had to be true: we both needed the particles to be able to move freely and "settle" into the most ideal positions, and we needed the walls collision to have priority, so that particles could not phase through the walls. Our final solution was to limit the ammount of "settling" which a particle could do, leaving part of the bug but eliminating the crashes.
	=== Particle Phasing
	Because we were modifying position instead of velocity when moving overlapping particles (to stop particles from gaining near $inf$ velocity) particles had the ability to "correct" inside of another particle. This was solved by the settling program #code[settleCollisions()].
	=== FPS related Undefined Behavior
	An unknown bug would cause our particles to gain substantial velocity when fps was low, which would in turn lower fps, and make these reactions worse until the program crashed. While we never completely solved this bug, we were able to tighten up our code so that these "catalyst" fps drops are rare if not non-existent.
	== Results
	We created a working, somewhat-accurate simulation of sand, which displays to the screen and runs efficiently. The particle simulation is perfect for small numbers of particles, but becomes less stable with a large number of particles that stack. The simulation worked well up to around 300 particles, but became much more unstable with more. The project compiles and runs on multiple targets. The code we created is well-separated into multiple files.
]

#divider()

= Conclusions
	While the project was not a "success" by technicality, as a group we learned many skills which will almost certainly be useful for future projects. None of us had used git as a means of collaboration before this project, amd now we are all semi-proficient with at least the basics. We also learned many common issues in code, such as our bugs mainly stemming from dividing by zero, off-by-one errors, out of bounds indexing, floating point errors, and other undefined behavior which we will later be able to impliment in other coding projects.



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
