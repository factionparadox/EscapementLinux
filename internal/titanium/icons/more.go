package icons

// more.go is the rest of the theme: the symbolic icons GTK 4 and
// libadwaita draw their own widgets with (the arrow in a drop-down, the
// eye in a password box, a check's tick), the symbolic places, devices
// and file types that file choosers and sidebars use, and the other names
// the same drawings answer to. Anything still missing comes from Adwaita,
// which the theme inherits, so nothing is ever drawn as a broken image.

func init() {
	Full = append(Full, moreFull...)
	Symbolic = append(Symbolic, moreSymbolic...)
}

// sc is a symbolic icon in a context of its own.
func sc(ctx, name, body string) Icon {
	return Icon{Context: ctx, Name: name, Body: body, Symbolic: true}
}

// moreFull are full icons the first set didn't have.
var moreFull = []Icon{
	{"places", "folder-templates", folder(rect(17, 21, 14, 14, Ink) + rect(20, 24, 8, 8, Titanium) + rect(20, 24, 4, 4, Red)), false},
	{"places", "folder-publicshare", folder(circle(18, 28, 3, Ink) + circle(30, 23, 3, Ink) + circle(30, 33, 3, Red) + poly("18,27 30,22 30,24 18,29", Ink) + poly("18,27 30,32 30,34 18,29", Ink)), false},
	{"places", "user-bookmarks", folder(poly("19,20 29,20 29,36 24,32 19,36", Red)), false},
	{"places", "folder-saved-search", folder(ring(23, 27, 5, 2, Ink) + path("M26 30l5 5-1.5 1.5-5-5z", Red)), false},
	{"devices", "phone", rrect(15, 4, 18, 40, 3, Ink) + rect(17, 8, 14, 28, Titanium) + rect(21, 39, 6, 2, Steel), false},
	{"devices", "audio-speakers", rrect(12, 5, 24, 38, 2, Titanium) + circle(24, 28, 8, Ink) + circle(24, 28, 3, Steel) + circle(24, 13, 3.5, Ink) + circle(24, 13, 1.2, Red), false},
	{"devices", "video-display", rect(5, 8, 38, 25, Titanium) + rect(8, 11, 32, 19, Ink) + rect(21, 33, 6, 4, Steel) + rect(14, 37, 20, 3, Steel), false},
	{"devices", "network-wired", rect(10, 12, 28, 24, Titanium) + rect(15, 17, 18, 11, Ink) + rect(19, 28, 10, 4, Ink) + rect(18, 17, 2, 4, Titanium) + rect(23, 17, 2, 4, Titanium) + rect(28, 17, 2, 4, Titanium), false},
	{"status", "image-missing", rect(8, 8, 32, 32, Light) + rect(8, 8, 32, 3, Steel) + rect(8, 37, 32, 3, Steel) + rect(8, 8, 3, 32, Steel) + rect(37, 8, 3, 32, Steel) + path("M16 14l18 18-2 2-18-18z", Red), false},
}

// moreSymbolic are the symbolic icons GTK and libadwaita draw with.
var moreSymbolic = []Icon{
	// ── the arrows in drop-downs, expanders and menus ──
	s("pan-down", poly("3,5.5 13,5.5 8,11", ink)),
	s("pan-up", poly("3,10.5 13,10.5 8,5", ink)),
	s("pan-end", poly("5.5,3 5.5,13 11,8", ink)),
	s("pan-start", poly("10.5,3 10.5,13 5,8", ink)),
	s("go-first", arrow(180)+rect(1.5, 2, 2, 12, ink)),
	s("go-last", arrow(0)+rect(12.5, 2, 2, 12, ink)),
	s("go-home", poly("8,1.5 15,8 13,8 13,14.5 9.5,14.5 9.5,10 6.5,10 6.5,14.5 3,14.5 3,8 1,8", ink)),
	s("go-jump", path("M2 13V8a4 4 0 0 1 4-4h5V1.5L15 5.5 11 9.5V7H6a1.5 1.5 0 0 0-1.5 1.5V13z", ink)),

	// ── what widgets draw ──
	s("media-record", circle(8, 8, 4, ink)), // a radio's dot
	s("checkbox-checked", poly("2,8.5 3.5,7 6.5,10 12.5,3.5 14,5 6.5,13", ink)),
	s("view-more", rect(6.5, 2, 3, 3, ink)+rect(6.5, 6.5, 3, 3, ink)+rect(6.5, 11, 3, 3, ink)),
	s("view-more-horizontal", rect(2, 6.5, 3, 3, ink)+rect(6.5, 6.5, 3, 3, ink)+rect(11, 6.5, 3, 3, ink)),
	s("view-reveal", holed("M8 3C4 3 1.5 6 0.5 8c1 2 3.5 5 7.5 5s6.5-3 7.5-5c-1-2-3.5-5-7.5-5zM8 5a3 3 0 1 1 0 6a3 3 0 1 1 0-6z")+circle(8, 8, 1.5, ink)),
	s("view-conceal", holed("M8 3C4 3 1.5 6 0.5 8c1 2 3.5 5 7.5 5s6.5-3 7.5-5c-1-2-3.5-5-7.5-5zM8 5a3 3 0 1 1 0 6a3 3 0 1 1 0-6z")+path("M2 1l13 13-1 1L1 2z", ink)),
	s("edit-clear", holed("M5 2h10v12H5L0.5 8zM7.5 5L6.5 6 8.5 8 6.5 10l1 1 2-2 2 2 1-1-2-2 2-2-1-1-2 2z")),
	s("list-drag-handle", rect(5, 3, 2, 2, ink)+rect(9, 3, 2, 2, ink)+rect(5, 7, 2, 2, ink)+rect(9, 7, 2, 2, ink)+rect(5, 11, 2, 2, ink)+rect(9, 11, 2, 2, ink)),
	s("window-new", path("M1 2h14v12H1zm1.5 3v7.5h11V5z", ink)+rect(7, 6.5, 2, 5, ink)+rect(5.5, 8, 5, 2, ink)),
	s("tab-new", path("M1 4h5l1-2h8v12H1zm1.5 1.5v7h11v-7z", ink)+rect(7, 7, 2, 4, ink)+rect(6, 8, 4, 2, ink)),
	s("sidebar-show", path("M1 2h14v12H1zm1.5 1.5v9H5v-9zm4 0v9h7v-9z", ink)),
	s("view-dual", path("M1 2h6v12H1zm8 0h6v12H9z", ink)),
	s("view-sort-ascending", rect(2, 3, 4, 2, ink)+rect(2, 7, 7, 2, ink)+rect(2, 11, 10, 2, ink)),
	s("view-sort-descending", rect(2, 3, 10, 2, ink)+rect(2, 7, 7, 2, ink)+rect(2, 11, 4, 2, ink)),
	s("view-app-grid", grid(1.5, 1.5, 3, 3, 4.5, ink)),
	s("view-paged", path("M2 1h12v14H2zm1.5 1.5v11h9v-11z", ink)+rect(5, 5, 6, 2, ink)+rect(5, 9, 6, 2, ink)),
	s("view-fullscreen", path("M1 1h5v2H3v3H1zm9 0h5v5h-2V3h-3zM1 10h2v3h3v2H1zm12 0h2v5h-5v-2h3z", ink)),
	s("view-restore", path("M4 1h2v5H1V4h3zm6 0h2v3h3v2h-5zM1 10h5v5H4v-3H1zm9 0h5v2h-3v3h-2z", ink)),
	s("zoom-in", ring(6.5, 6.5, 5, 1.75, ink)+path("M9.5 10.75l1.25-1.25 4 4-1.25 1.25z", ink)+rect(5.75, 4, 1.5, 5, ink)+rect(4, 5.75, 5, 1.5, ink)),
	s("zoom-out", ring(6.5, 6.5, 5, 1.75, ink)+path("M9.5 10.75l1.25-1.25 4 4-1.25 1.25z", ink)+rect(4, 5.75, 5, 1.5, ink)),
	s("zoom-original", path("M1 1h14v14H1zm1.5 1.5v11h11v-11z", ink)+rect(5, 5, 2, 6, ink)+rect(9, 5, 2, 6, ink)),
	s("zoom-fit-best", path("M1 1h5v2H3v3H1zm9 0h5v5h-2V3h-3zM1 10h2v3h3v2H1zm12 0h2v5h-5v-2h3z", ink)+rect(6, 6, 4, 4, ink)),

	// ── editing ──
	s("edit-undo", path("M5 2L1 6l4 4V7h5a3 3 0 0 1 0 6H6v2h4a5 5 0 0 0 0-10H5z", ink)),
	s("edit-redo", path("M11 2l4 4-4 4V7H6a3 3 0 0 0 0 6h4v2H6a5 5 0 0 1 0-10h5z", ink)),
	s("edit-select-all", path("M1 1h3v1.5H2.5V4H1zm5 0h4v1.5H6zm6 0h3v3h-1.5V2.5H12zM1 6h1.5v4H1zm12.5 0H15v4h-1.5zM1 12h1.5v1.5H4V15H1zm5 1.5h4V15H6zm7.5-1.5H15v3h-3v-1.5h1.5z", ink)+rect(4.5, 4.5, 7, 7, ink)),
	s("document-edit", path("M10.5 1.5l4 4-9 9H1.5v-4z", ink)+path("M10.5 1.5l4 4 1-1-4-4z", ink)),
	s("document-print", rect(4, 1, 8, 4, ink)+path("M1 5h14v7h-3v-2H4v2H1z", ink)+rect(4, 11, 8, 4, ink)),
	s("document-properties", path("M3 1h7l3 3v11H3zm1.5 1.5v11h7V5H9V2.5z", ink)+rect(6, 7, 4, 1.5, ink)+rect(6, 10, 4, 1.5, ink)),
	s("document-save-as", path("M2 2h10l2 2v4h-1.5V4.6L11.4 3.5H11V7H4V3.5H3.5v9H7V14H2zm3.5 1.5V5.5h4V3.5z", ink)+path("M12 8.5l3 3-4 4H8v-3z", ink)),
	s("document-open-recent", ring(8, 8, 7, 1.75, ink)+rect(7.25, 4, 1.5, 4.75, ink)+rect(7.25, 7.25, 4, 1.5, ink)),
	s("folder-new", holed("M1 3h5l1.5 2H15v9H1zM7 7.5h2V9h1.5v2H9v1.5H7V11H5.5V9H7z")),
	s("bookmark-new", poly("3,1 13,1 13,15 8,11 3,15", ink)),
	s("starred", poly("8,1 10,6 15,6 11,9.5 12.5,15 8,11.5 3.5,15 5,9.5 1,6 6,6", ink)),
	s("non-starred", holed("M8 1l2 5h5l-4 3.5 1.5 5.5L8 11.5 3.5 15 5 9.5 1 6h5zM8 5.5l-1 2.5H4.5l2 1.75-.75 2.75L8 10.75l2.25 1.75-.75-2.75 2-1.75H9z")),
	s("list-remove-all", rect(2, 4, 12, 2, ink)+rect(2, 10, 12, 2, ink)),
	s("mail-send", poly("1,7 15,1 10,15 7.5,9", ink)),
	s("mail-unread", holed("M1 3h14v10H1zM2.5 5v6.5h11V5L8 9z")),
	s("insert-image", holed("M1 2h14v12H1zM2.5 3.5v9h11v-9z")+poly("3.5,11.5 6.5,7 8.5,9.5 10,8 12.5,11.5", ink)),
	s("insert-link", path("M7 4.5h-2.5a3.5 3.5 0 0 0 0 7H7V10H4.5a2 2 0 0 1 0-4H7zm2 0h2.5a3.5 3.5 0 0 1 0 7H9V10h2.5a2 2 0 0 0 0-4H9z", ink)+rect(5, 7.25, 6, 1.5, ink)),
	s("format-text-bold", path("M3 2h6a3 3 0 0 1 1.8 5.4A3.3 3.3 0 0 1 9.5 14H3zm2.5 2v3h3a1.5 1.5 0 0 0 0-3zm0 5v3h3.5a1.5 1.5 0 0 0 0-3z", ink)),
	s("format-text-italic", poly("6,2 13,2 12.5,4 10.5,4 8,12 10,12 9.5,14 2.5,14 3,12 5,12 7.5,4 5.5,4", ink)),
	s("format-text-underline", path("M4 1h2v6a2 2 0 0 0 4 0V1h2v6a4 4 0 0 1-8 0z", ink)+rect(3, 13, 10, 2, ink)),
	s("format-justify-left", rect(1, 2, 14, 2, ink)+rect(1, 6, 9, 2, ink)+rect(1, 10, 14, 2, ink)+rect(1, 14, 9, 1.5, ink)),
	s("format-justify-center", rect(1, 2, 14, 2, ink)+rect(3.5, 6, 9, 2, ink)+rect(1, 10, 14, 2, ink)+rect(3.5, 14, 9, 1.5, ink)),
	s("format-justify-right", rect(1, 2, 14, 2, ink)+rect(6, 6, 9, 2, ink)+rect(1, 10, 14, 2, ink)+rect(6, 14, 9, 1.5, ink)),
	s("format-justify-fill", rect(1, 2, 14, 2, ink)+rect(1, 6, 14, 2, ink)+rect(1, 10, 14, 2, ink)+rect(1, 14, 14, 1.5, ink)),

	// ── the system ──
	s("emblem-system", gear()),
	s("preferences-system", gear()),
	s("avatar-default", circle(8, 5, 3.5, ink)+path("M1.5 15a6.5 5.5 0 0 1 13 0z", ink)),
	s("system-users", circle(5.5, 5, 2.75, ink)+path("M0.5 14a5 4.5 0 0 1 10 0z", ink)+circle(11.5, 5.5, 2.25, ink)+path("M11 9.5a4 4 0 0 1 4.5 4.5h-3.5a6 6 0 0 0-1.5-4.4z", ink)),
	s("help-about", holed("M1 8a7 7 0 1 0 14 0a7 7 0 1 0-14 0zM7 6.5v6h2v-6zM7 3.5v2h2v-2z")),
	s("help-browser", holed("M1 8a7 7 0 1 0 14 0a7 7 0 1 0-14 0zM5.5 4v2h3.5v1.25H7V10h2V9h2V4zM7 11v2h2v-2z")),
	s("dialog-password", holed("M1 5h14v6H1zM3.5 7v2h2V7zm3.5 0v2h2V7zm3.5 0v2h2V7z")),
	s("changes-prevent", path("M4 7V5a4 4 0 0 1 8 0v2h-1.75V5a2.25 2.25 0 0 0-4.5 0v2z", ink)+rect(2.5, 7, 11, 8, ink)),
	s("changes-allow", path("M4 7V5a4 4 0 0 1 7.8-1.2l-1.7.5A2.25 2.25 0 0 0 5.75 5v2z", ink)+rect(2.5, 7, 11, 8, ink)),
	s("system-log-out", path("M1 1h8v4H7.5V2.5h-5v11h5V11H9v4H1z", ink)+poly("15,8 11,4.5 11,7 5,7 5,9 11,9 11,11.5", ink)),
	s("system-reboot", ring(8, 8.5, 6, 1.75, ink)+poly("8,0.5 12,3 8,5.5", ink)),
	s("weather-clear-night", path("M9 1a7 7 0 1 0 6 10.5A5.5 5.5 0 0 1 9 1z", ink)),
	s("display-brightness", circle(8, 8, 3.5, ink)+rect(7.25, 0.5, 1.5, 2.5, ink)+rect(7.25, 13, 1.5, 2.5, ink)+rect(0.5, 7.25, 2.5, 1.5, ink)+rect(13, 7.25, 2.5, 1.5, ink)),
	s("find-location", poly("1,7.5 15,1 8.5,15 7.5,8.5", ink)),
	s("mark-location", holed("M8 1a5 5 0 0 0-5 5c0 4 5 9 5 9s5-5 5-9a5 5 0 0 0-5-5zM8 4a2 2 0 1 1 0 4a2 2 0 1 1 0-4z")),
	s("network-wired", rect(5, 1, 6, 5, ink)+rect(7.25, 6, 1.5, 4, ink)+rect(2, 9, 12, 1.5, ink)+rect(2, 9, 1.5, 3, ink)+rect(12.5, 9, 1.5, 3, ink)+rect(0.5, 12, 4.5, 3.5, ink)+rect(11, 12, 4.5, 3.5, ink)),
	s("network-offline", holed("M1 1h14v14H1zM4 7v2h8V7z")),
	s("bluetooth", path("M7 1h1.5l4 3.5L9 8l3.5 3.5-4 3.5H7V9.5L4 12l-1-1 4-3-4-3 1-1 3 2.5zm1.5 2.6v3.2L10.5 5zm0 5.6v3.2l2-1.6z", ink)),
	s("airplane-mode", poly("8,0.5 9.5,2 9.5,6 15,9 15,10.5 9.5,9 9.5,12.5 11,14 11,15.5 8,14.5 5,15.5 5,14 6.5,12.5 6.5,9 1,10.5 1,9 6.5,6 6.5,2", ink)),
	s("camera-web", ring(8, 7, 6, 1.75, ink)+circle(8, 7, 2, ink)+rect(4, 13.5, 8, 2, ink)),
	s("microphone-sensitivity-high", rrect(5.5, 1, 5, 9, 2.5, ink)+path("M3 7h1.5a3.5 3.5 0 0 0 7 0H13a5 5 0 0 1-4.25 4.95V14H11v1.5H5V14h2.25v-2.05A5 5 0 0 1 3 7z", ink)),
	s("microphone-disabled", rrect(5.5, 1, 5, 9, 2.5, ink)+path("M3 7h1.5a3.5 3.5 0 0 0 7 0H13a5 5 0 0 1-4.25 4.95V14H11v1.5H5V14h2.25v-2.05A5 5 0 0 1 3 7z", ink)+path("M1 2l1-1 13 13-1 1z", ink)),

	// ── places ──
	sc("places", "folder", path("M1 3h5l1.5 2H15v9H1z", ink)),
	sc("places", "folder-open", path("M1 3h5l1.5 2H14v2H4L1 13z", ink)+poly("4.5,8 16,8 13,14 1.5,14", ink)),
	sc("places", "user-home", poly("8,1.5 15,8 13,8 13,14.5 9.5,14.5 9.5,10 6.5,10 6.5,14.5 3,14.5 3,8 1,8", ink)),
	sc("places", "user-desktop", path("M1 2h14v10H9v1.5h2V15H5v-1.5h2V12H1zm1.5 1.5v7h11v-7z", ink)),
	sc("places", "folder-documents", holed("M3 1h7l3 3v11H3zM5 6v1.5h6V6zm0 3v1.5h6V9zm0 3v1.5h4V12z")),
	sc("places", "folder-download", rect(7, 1, 2, 7, ink)+poly("3.5,7 12.5,7 8,12", ink)+rect(1, 13, 14, 2, ink)),
	sc("places", "folder-pictures", holed("M1 2h14v12H1zM2.5 3.5v9h11v-9z")+poly("3.5,11.5 6.5,7 8.5,9.5 10,8 12.5,11.5", ink)+circle(11, 5.5, 1.25, ink)),
	sc("places", "folder-music", rect(10, 1, 2, 10, ink)+circle(8, 11.5, 3, ink)+rect(10, 1, 4.5, 2.5, ink)),
	sc("places", "folder-videos", holed("M1 2h14v12H1zM6 5v6l5-3z")),
	sc("places", "folder-remote", holed("M8 1a7 7 0 1 0 0 14A7 7 0 1 0 8 1zM6.5 3a10 10 0 0 0-1.4 4.25H2.6A5.5 5.5 0 0 1 6.5 3zm3 0a5.5 5.5 0 0 1 3.9 4.25h-2.5A10 10 0 0 0 9.5 3zM6.6 7.25A8.5 8.5 0 0 1 8 3.2a8.5 8.5 0 0 1 1.4 4.05zm-4 1.5h2.5A10 10 0 0 0 6.5 13a5.5 5.5 0 0 1-3.9-4.25zm4 0h2.8A8.5 8.5 0 0 1 8 12.8a8.5 8.5 0 0 1-1.4-4.05zm4.3 0h2.5A5.5 5.5 0 0 1 9.5 13a10 10 0 0 0 1.4-4.25z")),
	sc("places", "folder-templates", holed("M1 1h14v14H1zM2.5 2.5v11h11v-11zM4 4h4v4H4z")),
	sc("places", "folder-publicshare", circle(4, 8, 2.5, ink)+circle(12, 3.5, 2.5, ink)+circle(12, 12.5, 2.5, ink)+poly("4,7 12,2.5 12,4.5 4,9", ink)+poly("4,7 12,11.5 12,13.5 4,9", ink)),
	sc("places", "user-trash", rect(4, 4, 8, 11, ink)+rect(2, 2, 12, 1.5, ink)+rect(6, 0.5, 4, 2, ink)),
	sc("places", "user-trash-full", rect(4, 4, 8, 11, ink)+rect(2, 2, 12, 1.5, ink)+rect(6, 0.5, 4, 2, ink)+rect(1, 6, 2, 2, ink)),
	sc("places", "user-bookmarks", poly("3,1 13,1 13,15 8,11 3,15", ink)),
	sc("places", "network-workgroup", path("M1 2h14v9H9v1.5h3V14H4v-1.5h3V11H1zm1.5 1.5v6h11v-6z", ink)),
	sc("places", "network-server", rect(2, 1, 12, 4, ink)+rect(2, 6, 12, 4, ink)+rect(2, 11, 12, 4, ink)),

	// ── devices ──
	sc("devices", "computer", path("M1 2h14v10H9v1.5h2V15H5v-1.5h2V12H1zm1.5 1.5v7h11v-7z", ink)),
	sc("devices", "computer-laptop", path("M2.5 2h11v8h-11zm1.5 1.5v5h8v-5z", ink)+rect(0.5, 11, 15, 2.5, ink)),
	sc("devices", "drive-harddisk", holed("M1 4h14v8H1zM2.5 9v1.5h7V9zM12 9v1.5h1.5V9z")),
	sc("devices", "drive-removable-media", holed("M4 1h8v4H4zM5.5 2.5v1h1v-1zm4 0v1h1v-1z")+holed("M3 5h10v10H3zM7 10v2h2v-2z")),
	sc("devices", "media-optical", holed("M8 1a7 7 0 1 0 0 14A7 7 0 1 0 8 1zM8 6.5a1.5 1.5 0 1 1 0 3a1.5 1.5 0 1 1 0-3z")),
	sc("devices", "media-flash", holed("M4 1h7l2 2v12H3V2zM6 2.5v2.5h1.25V2.5zm2.5 0v2.5h1.25V2.5z")),
	sc("devices", "phone", holed("M4 1h8v14H4zM5.5 2.5v9h5v-9zM7 12.5v1h2v-1z")),
	sc("devices", "input-keyboard", holed("M0.5 3.5h15v9H0.5zM2 5v1.5h1.5V5zm3 0v1.5h1.5V5zm3 0v1.5h1.5V5zm3 0v1.5h1.5V5zM2 8v1.5h1.5V8zm3 0v1.5h1.5V8zm3 0v1.5h1.5V8zm3 0v1.5h3V8zM4 10.5V11h8v-.5z")),
	sc("devices", "input-mouse", holed("M8 1a4.5 4.5 0 0 0-4.5 4.5v5a4.5 4.5 0 0 0 9 0v-5A4.5 4.5 0 0 0 8 1zM7.25 3v3h1.5V3z")),
	sc("devices", "input-gaming", holed("M3 4h10a3 3 0 0 1 3 3v3a2.5 2.5 0 0 1-4.5 1.5L10.5 10h-5l-1 1.5A2.5 2.5 0 0 1 0 10V7a3 3 0 0 1 3-3zM3.5 6.25v1H2.5v1.5h1v1h1.5v-1h1v-1.5H5v-1zM11 6.5a.9.9 0 1 0 0 1.8a.9.9 0 1 0 0-1.8zm1.75 1.5a.9.9 0 1 0 0 1.8a.9.9 0 1 0 0-1.8z")),
	sc("devices", "audio-headphones", path("M2 10V8a6 6 0 0 1 12 0v2h-1.5V8a4.5 4.5 0 0 0-9 0v2z", ink)+rect(1, 9, 4, 6, ink)+rect(11, 9, 4, 6, ink)),
	sc("devices", "audio-speakers", holed("M3 1h10v14H3zM8 7a2.75 2.75 0 1 0 0 5.5A2.75 2.75 0 1 0 8 7zM8 2.5a1.5 1.5 0 1 0 0 3a1.5 1.5 0 1 0 0-3z")),
	sc("devices", "camera-photo", holed("M5.5 2h5l1 2H15v10H1V4h3.5zM8 6a3 3 0 1 0 0 6a3 3 0 1 0 0-6z")),
	sc("devices", "printer", rect(4, 1, 8, 4, ink)+path("M1 5h14v7h-3v-2H4v2H1z", ink)+rect(4, 11, 8, 4, ink)),
	sc("devices", "video-display", path("M1 2h14v10H9v1.5h2V15H5v-1.5h2V12H1zm1.5 1.5v7h11v-7z", ink)),
	sc("devices", "battery", path("M1 4h12v8H1zM2.5 5.5v5h9v-5z", ink)+rect(13, 6, 2, 4, ink)+rect(3.5, 6.5, 7, 3, ink)),

	// ── file types ──
	sc("mimetypes", "text-x-generic", holed("M3 1h7l3 3v11H3zM5 6v1.5h6V6zm0 3v1.5h6V9zm0 3v1.5h4V12z")),
	sc("mimetypes", "x-office-document", holed("M3 1h7l3 3v11H3zM5 5v2h4V5zm0 4v1.5h6V9zm0 3v1.5h4V12z")),
	sc("mimetypes", "x-office-spreadsheet", holed("M1 2h14v12H1zM2.5 3.5V6h3V3.5zm4.5 0V6h6.5V3.5zM2.5 7.5V10h3V7.5zm4.5 0V10h6.5V7.5zM2.5 11.5v1h3v-1zm4.5 0v1h6.5v-1z")),
	sc("mimetypes", "x-office-presentation", holed("M1 2h14v10H9v1.5h2V15H5v-1.5h2V12H1zM2.5 3.5v7h11v-7zM4 5v4h4V5z")),
	sc("mimetypes", "image-x-generic", holed("M1 2h14v12H1zM2.5 3.5v9h11v-9z")+poly("3.5,11.5 6.5,7 8.5,9.5 10,8 12.5,11.5", ink)),
	sc("mimetypes", "audio-x-generic", rect(10, 1, 2, 10, ink)+circle(8, 11.5, 3, ink)+rect(10, 1, 4.5, 2.5, ink)),
	sc("mimetypes", "video-x-generic", holed("M1 2h14v12H1zM6 5v6l5-3z")),
	sc("mimetypes", "package-x-generic", holed("M1 3h14v12H1zM6.5 3v5h3V3z")+rect(0, 1, 16, 2.5, ink)),
	sc("mimetypes", "application-x-executable", holed("M1 1h14v14H1zM3.5 4.5L3 5.5 5.5 7.5 3 9.5l.5 1L7 7.5zM7.5 10v1.5h5V10z")),
	sc("mimetypes", "text-x-script", holed("M1 1h14v14H1zM3.5 4.5L3 5.5 5.5 7.5 3 9.5l.5 1L7 7.5zM7.5 10v1.5h5V10z")),
	sc("mimetypes", "font-x-generic", holed("M6.5 1h3L14 15h-2.5l-1-3.5h-5l-1 3.5H2zM8 4.5L6.25 9.5h3.5z")),
	sc("mimetypes", "application-x-addon", rect(2, 5, 9, 9, ink)+rect(5, 1.5, 3, 3.5, ink)+rect(11, 8, 3.5, 3, ink)),
	sc("mimetypes", "text-html", poly("5,4 1,8 5,12 5,10 3,8 5,6", ink)+poly("11,4 15,8 11,12 11,10 13,8 11,6", ink)+poly("9,2 10.5,2 7,14 5.5,14", ink)),
	s("image-missing", holed("M1 1h14v14H1zM2.5 2.5v11h11v-11z")+path("M3.5 4.5l1-1 8 8-1 1z", ink)),
}

// gear is a cog: a ring with eight square teeth round it, as separate
// filled shapes (they overlap the ring, which a single even-odd shape
// would turn into holes).
func gear() string {
	teeth := rect(6.75, 0.5, 2.5, 3, ink) + rect(6.75, 12.5, 2.5, 3, ink) + rect(0.5, 6.75, 3, 2.5, ink) + rect(12.5, 6.75, 3, 2.5, ink)
	return ring(8, 8, 5.25, 2.75, ink) + teeth + `<g transform="rotate(45 8 8)">` + teeth + `</g>`
}

// Aliases are other names the same drawings are known by, as each name
// to the icon it is (in the same theme folder).
var Aliases = map[string]string{
	// full
	"scalable/mimetypes/inode-directory":              "scalable/places/folder",
	"scalable/mimetypes/application-x-archive":        "scalable/mimetypes/package-x-generic",
	"scalable/mimetypes/application-zip":              "scalable/mimetypes/package-x-generic",
	"scalable/mimetypes/application-x-tar":            "scalable/mimetypes/package-x-generic",
	"scalable/mimetypes/application-x-compressed-tar": "scalable/mimetypes/package-x-generic",
	"scalable/mimetypes/text-plain":                   "scalable/mimetypes/text-x-generic",
	"scalable/mimetypes/application-x-shellscript":    "scalable/mimetypes/text-x-script",
	"scalable/mimetypes/text-x-python":                "scalable/mimetypes/text-x-script",
	"scalable/mimetypes/text-x-go":                    "scalable/mimetypes/text-x-script",
	"scalable/mimetypes/application-json":             "scalable/mimetypes/text-x-script",
	"scalable/mimetypes/text-markdown":                "scalable/mimetypes/x-office-document",
	"scalable/devices/drive-harddisk-solidstate":      "scalable/devices/drive-harddisk",
	"scalable/devices/drive-harddisk-system":          "scalable/devices/drive-harddisk",
	"scalable/devices/drive-removable-media-usb":      "scalable/devices/drive-removable-media",
	"scalable/apps/org.gnome.Settings":                "scalable/apps/preferences-system",
	// symbolic
	"symbolic/actions/application-menu-symbolic":          "symbolic/actions/open-menu-symbolic",
	"symbolic/actions/system-run-symbolic":                "symbolic/mimetypes/application-x-executable-symbolic",
	"symbolic/actions/applications-system-symbolic":       "symbolic/actions/emblem-system-symbolic",
	"symbolic/actions/emblem-ok-symbolic":                 "symbolic/actions/object-select-symbolic",
	"symbolic/actions/edit-find-replace-symbolic":         "symbolic/actions/edit-find-symbolic",
	"symbolic/mimetypes/inode-directory-symbolic":         "symbolic/places/folder-symbolic",
	"symbolic/status/network-wireless-symbolic":           "symbolic/status/network-wireless-signal-excellent-symbolic",
	"symbolic/status/network-wireless-connected-symbolic": "symbolic/status/network-wireless-signal-excellent-symbolic",
	"symbolic/status/network-wireless-disabled-symbolic":  "symbolic/status/network-wireless-offline-symbolic",
	"symbolic/status/battery-missing-symbolic":            "symbolic/status/battery-empty-symbolic",
	"symbolic/status/audio-volume-overamplified-symbolic": "symbolic/status/audio-volume-high-symbolic",
	"symbolic/devices/drive-harddisk-solidstate-symbolic": "symbolic/devices/drive-harddisk-symbolic",
	"symbolic/devices/drive-removable-media-usb-symbolic": "symbolic/devices/drive-removable-media-symbolic",
	"symbolic/devices/drive-optical-symbolic":             "symbolic/devices/media-optical-symbolic",
}
