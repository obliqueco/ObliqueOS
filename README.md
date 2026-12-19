# Oblique

A custom Debian desktop shell built as one Qt Quick application on Wayfire.

## Build

Install Qt 6 Quick, Qt 6 Quick Controls, CMake, and a C++ compiler, then run `scripts/build.sh`.

The shell is a Wayland client. Wayfire owns windows, input, blur, and layer behavior. Qt Quick owns the Oblique panel and dock.
