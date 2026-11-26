ToME Tips
=========

Auto-generated web-based spoilers for [ToME](http://te4.org/).

Development instructions:

1. Make sure that you have the prerequisites installed:
 * LuaJIT - although Lua 5.1.x should also work if you edit the Makefile.
 * Additional Lua libraries - currently, [LPeg](http://www.inf.puc-rio.br/~roberto/lpeg/)
 * [make](https://www.gnu.org/software/make/)
 * The Git command-line client
 * [ImageMagick](http://www.imagemagick.org/)
 * [Pngcrush](http://pmt.sourceforge.net/pngcrush/)
 * [Node.js](http://nodejs.org/) and `npm` (Handlebars 4.0.6 is run via `npx`; set `HANDLEBARS` to use another compiler).
 * The current build system uses symlinks and so requires a Unix-like operating system or Cygwin.
2. Run `make`.  This will use an existing `../t-engine4` checkout if present, or automatically clone the [ToME repository](http://git.net-core.org/tome/t-engine4), and generate spoilers from the most recent ToME release.  Set `TOME_SRC=/path/to/t-engine4` to use a checkout elsewhere.
3. Check the Makefile for  pretty-printing JSON spoiler information for debugging and more.

