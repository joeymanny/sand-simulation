# Unnamed Sand Simulation
it simulates sand

## Running On Linux
In order to build (and probably also run), you need SDL3 installed. On linux, install it through whatever package manager you use. For Pacman, the package is `sdl3`. For APT (but not on linux mint for some reason), the package is `libsdl3-dev`. For DNF, the package is `SDL3-devel`.

First step is to clone the repository: `git clone https://github.com/joeymanny/sand-simulation`, `cd sand-simulation`

Run `make` to build the project

Run `make run` to build AND run the project in one command

Run `make release` to build the project with optimizations

Run `make run-release` to build AND run the project with optimizations in one command

## Running On Windows
Good luck because we can't bother learning CMake at this time... [Maybe this would be helpful](https://www.lazyfoo.net/tutorials/SDL3/01-hello-sdl3/windows/index.php).

If you don't want to deal with building on your own system, I have provided a [pre-compiled binary](https://github.com/joeymanny/sand-simulation/releases/tag/v1) in the Releases tab.

### How did we compile it?
We cross-compiled from linux to windows as a static binary. We don't want you to have the burden of carrying a fat SDL3.dll everywhere you put your sandsim.exe, and we don't want you to have the burden of even cross-compiling sandsim.exe.

SDL3's repository does not provide a static library in the releases tab, so we had to compile it ourselves. For your convenience, even though it is a bad practice, we embedded the libSDL3.a static library into the bin folder. We had to clone the SDL3 git repository, make a cross-compile toolchain file for cmake, and compile it with the static option, and the instructions that we followed to pull this off probably isn't going to work on everyone's machine.

If you want to cross-compile the Sand Simulaton yourself, install `mingw-w64-binutils`, `mingw-w64-headers`, and `mingw-w64-gcc` (or whatever the non-arch-linux equivalents are). After that, download the [SDL3 tarball](https://github.com/libsdl-org/SDL/releases/download/release-3.4.20/SDL3-devel-3.4.20-mingw.tar.gz), unzip it, and copy the contents of the `SDL3-ver/x86_64-w64-mingw32/include` folder to `/usr/x86_64-w64-mingw32/include`, and then run `make win` to build the .exe with optimizations, or `make run-win` to also run it if you have wine.

# How To Use
On the top left of the screen are four sliders. The F slider controls friction, the R slider controls air resistance, the G slider controls gravity, and the A slider controls absorption.

Press R on your keyboard to reset the simulation with the current slider values.

Other than that, just watch the sand fall and settle!
