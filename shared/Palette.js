.pragma library
var card = "#28292c", high = "#333538", higher = "#414347", text = "#e9e9eb", dim = "#afb0b4", accent = "#afc1d2", onAccent = "#202124", warn = "#e6a5a1"
var font = "Google Sans Flex Rounded"
var paths = {
    prev: '<path d="M18 7v10l-7.500-5z" stroke="C" stroke-width="2.400" stroke-linejoin="round"/><rect x="5" y="5.500" width="3" height="13" rx="1.500"/>',
    next: '<path d="M6 7v10l7.500-5z" stroke="C" stroke-width="2.400" stroke-linejoin="round"/><rect x="16" y="5.500" width="3" height="13" rx="1.500"/>',
    pause: '<rect x="6" y="5" width="4.500" height="14" rx="2"/><rect x="13.500" y="5" width="4.500" height="14" rx="2"/>',
    play: '<path d="M8.500 6.500v11l9-5.500z" stroke="C" stroke-width="3" stroke-linejoin="round"/>',
    note: '<path d="M10 17V6.500l8-1.700V15" fill="none" stroke="C" stroke-width="2.200" stroke-linecap="round" stroke-linejoin="round"/><circle cx="7.500" cy="17" r="3"/><circle cx="15.500" cy="15" r="3"/>',
    peek: '<rect x="3" y="4" width="18" height="13" rx="4" fill="none" stroke="C" stroke-width="2.200"/><rect x="8" y="19" width="8" height="2.400" rx="1.200"/>',
    left: '<path d="M14.500 6.500 9 12l5.500 5.500" fill="none" stroke="C" stroke-width="2.400" stroke-linecap="round" stroke-linejoin="round"/>',
    right: '<path d="M9.500 6.500 15 12l-5.500 5.500" fill="none" stroke="C" stroke-width="2.400" stroke-linecap="round" stroke-linejoin="round"/>',
    sun: '<circle cx="12" cy="12" r="5.500"/><path d="M12 1.800v1.700M12 20.500v1.700M1.800 12h1.700M20.500 12h1.700M4.800 4.800 6 6M18 18l1.200 1.200M4.800 19.200 6 18M18 6l1.200-1.200" stroke="C" stroke-width="2" stroke-linecap="round"/>',
    moon: '<path d="M20 14.500A8.700 8.700 0 1 1 10 3.600a7 7 0 0 0 10 10.900z"/>',
    part: '<circle cx="16.200" cy="8" r="5" opacity=".6"/><path d="M7 20.500a5 5 0 0 1-.4-10A6 6 0 0 1 18 12.500a4 4 0 0 1 0 8z"/>',
    cloud: '<path d="M7 19a5 5 0 0 1-.4-10A6 6 0 0 1 18 11a4 4 0 0 1 0 8z"/>',
    fog: '<path d="M4 8h13M7 12h13M4 16h11" stroke="C" stroke-width="2.600" stroke-linecap="round"/>',
    rain: '<path d="M7 15a4.500 4.500 0 0 1-.4-9A5.600 5.600 0 0 1 17.600 7.800 3.700 3.700 0 0 1 18 15z"/><path d="M8.500 18.500 7.700 21M13 18.500l-.8 2.500M17.500 18.500l-.8 2.500" stroke="C" stroke-width="2" stroke-linecap="round" opacity=".7"/>',
    snow: '<path d="M7 15a4.500 4.500 0 0 1-.4-9A5.600 5.600 0 0 1 17.600 7.800 3.700 3.700 0 0 1 18 15z"/><circle cx="8" cy="19.500" r="1.300"/><circle cx="12.500" cy="19.500" r="1.300"/><circle cx="17" cy="19.500" r="1.300"/>',
    storm: '<path d="M7 15a4.500 4.500 0 0 1-.4-9A5.600 5.600 0 0 1 17.600 7.800 3.700 3.700 0 0 1 18 15z"/><path d="m13 14-3 4.500h3.500L11.500 22" fill="none" stroke="C" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" opacity=".75"/>'
}
function icon(name, color) {
    return "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="' + color + '">' + (paths[name] || "").replace(/"C"/g, '"' + color + '"') + "</svg>")
}
