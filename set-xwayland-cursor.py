import argparse
import ctypes as c


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("theme")
    parser.add_argument("size", type=int)
    args = parser.parse_args()
    if not args.theme or not 1 <= args.size <= 1024:
        parser.error("Expected a theme and a cursor size between 1 and 1024")

    try:
        x = c.CDLL("libX11.so.6")
        u = c.CDLL("libXcursor.so.1")
    except OSError as error:
        raise SystemExit(str(error)) from None
    x.XOpenDisplay.argtypes = [c.c_char_p]
    x.XOpenDisplay.restype = c.c_void_p
    x.XDefaultRootWindow.argtypes = [c.c_void_p]
    x.XDefaultRootWindow.restype = c.c_ulong
    x.XDefineCursor.argtypes = [c.c_void_p, c.c_ulong, c.c_ulong]
    x.XFreeCursor.argtypes = [c.c_void_p, c.c_ulong]
    x.XSync.argtypes = [c.c_void_p, c.c_int]
    x.XCloseDisplay.argtypes = [c.c_void_p]
    u.XcursorSetTheme.argtypes = [c.c_void_p, c.c_char_p]
    u.XcursorSetTheme.restype = c.c_int
    u.XcursorSetDefaultSize.argtypes = [c.c_void_p, c.c_int]
    u.XcursorSetDefaultSize.restype = c.c_int
    u.XcursorLibraryLoadCursor.argtypes = [c.c_void_p, c.c_char_p]
    u.XcursorLibraryLoadCursor.restype = c.c_ulong

    display = x.XOpenDisplay(None)
    if not display:
        raise SystemExit("Cannot open XWayland display")
    try:
        if not u.XcursorSetTheme(display, args.theme.encode()):
            raise SystemExit("Cannot set Xcursor theme")
        if not u.XcursorSetDefaultSize(display, args.size):
            raise SystemExit("Cannot set Xcursor size")
        cursor = u.XcursorLibraryLoadCursor(display, b"left_ptr")
        if not cursor:
            raise SystemExit("Cannot load left_ptr cursor")
        try:
            x.XDefineCursor(display, x.XDefaultRootWindow(display), cursor)
            x.XSync(display, 0)
        finally:
            x.XFreeCursor(display, cursor)
    finally:
        x.XCloseDisplay(display)


if __name__ == "__main__":
    main()
