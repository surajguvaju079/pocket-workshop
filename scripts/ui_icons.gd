extends RefCounted
const Art = preload("res://scripts/game_art.gd")
# Small, code-native SVG icons keep navigation crisp at every screen density.
const GOLD = Color("e7b63f")
const PATHS = {
 "star_filled": '<path d="m12 2 3 6 7 1-5 5 1 8-6-4-6 4 1-8-5-5 7-1Z" fill="currentColor"/>',
 "paint": '<path d="M4 3h13v7H4zM17 5h3v8h-8v4M10 17h4v5h-4z"/>',
 "star": '<path d="m12 2 3 6 7 1-5 5 1 8-6-4-6 4 1-8-5-5 7-1Z"/>',
 "hand": '<path d="M9 12V4a2 2 0 0 1 4 0v7-4a2 2 0 0 1 4 0v5-2a2 2 0 0 1 4 0v5c0 4-3 7-7 7h-2c-3 0-5-2-7-5l-3-5a2 2 0 0 1 3-2l4 4"/>',
 "coin": '<circle cx="12" cy="12" r="8"/><path d="M14.5 8.5h-4a2 2 0 0 0 0 4h3a2 2 0 0 1 0 4h-4M12 6v12"/>',
 "town": '<path d="m3 11 9-8 9 8M5 10v11h14V10M10 21v-7h4v7"/>',
 "repairs": '<rect x="3" y="4" width="7" height="7" rx="2"/><rect x="14" y="4" width="7" height="7" rx="2"/><rect x="3" y="15" width="7" height="7" rx="2"/><path d="m15 18 2 2 4-5"/>',
 "flower": '<path d="M12 14v8M12 19c-5 0-6-3-6-3 5-1 6 3 6 3M12 20c5 0 6-3 6-3-5-1-6 3-6 3"/><path d="M12 4c-5-5-8 2-4 4-6 1-3 8 2 5 1 5 7 4 6-1 6 1 7-6 2-6 0-5-5-6-6-2Z"/><circle cx="12" cy="9" r="2"/>',
 "settings": '<path d="M4 7h16M4 17h16"/><circle cx="9" cy="7" r="3" fill="#f7f3e9"/><circle cx="15" cy="17" r="3" fill="#f7f3e9"/>',
 "help": '<circle cx="12" cy="12" r="9"/><path d="M9 9a3 3 0 0 1 6 0c0 2-3 2-3 5M12 17h.01"/>',
 "calendar": '<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M7 3v5M17 3v5M3 11h18m-13 5 3 3 5-5"/>',
 "play": '<path d="m8 4 12 8-12 8Z"/>',
 "undo": '<path d="m8 4-5 5 5 5M3 9h10a7 7 0 0 1 0 14"/>',
 "reset": '<path d="M4 9a8 8 0 1 1 0 7M4 3v6h6"/>',
 "erase": '<path d="m14 3 7 7-11 11H6l-5-5L14 3Zm-8 8 8 8M10 21h11"/>',
 "hint": '<path d="M8 16c0-3-3-4-3-7a7 7 0 0 1 14 0c0 3-3 4-3 7ZM8 19h8M10 22h4M10 7l-1 3"/>',
 "check": '<path d="m5 12 4 4L20 5"/>',
 "lock": '<rect x="5" y="10" width="14" height="11" rx="3"/><path d="M8 10V7a4 4 0 0 1 8 0v3M12 14v3"/>',
 "eye": '<path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7-10-7-10-7Z"/><circle cx="12" cy="12" r="3"/>',
 "hidden": '<path d="m3 3 18 18M10 5c7-1 12 7 12 7l-3 4M6 6c-3 2-4 6-4 6s4 7 10 7c2 0 4-1 5-2M10 10a3 3 0 0 0 4 4"/>',
 "bag": '<path d="M5 7h14l2 14H3L5 7ZM8 7V6a4 4 0 0 1 8 0v1"/>',
 "back": '<path d="m14 5-7 7 7 7"/>',
 "sound": '<path d="M4 9h4l5-5v16l-5-5H4ZM17 8c2 2 2 6 0 8M20 5c4 4 4 10 0 14"/>',
 "haptics": '<rect x="7" y="3" width="10" height="18" rx="2"/><path d="m3 6-1 3 1 3-1 3 1 3m18-12 1 3-1 3 1 3-1 3M11 18h2"/>',
 "motion": '<path d="M3 8h7M1 12h6M3 16h7"/><circle cx="15" cy="12" r="7"/><path d="M15 8v4l3 2"/>',
 "contrast": '<circle cx="12" cy="12" r="9"/><path d="M12 3v18M12 5l5 3m-5 0 7 4m-7 0 6 4m-6 0 3 2"/>',
 "shield": '<path d="m12 2 8 3v6c0 6-8 11-8 11S4 17 4 11V5l8-3Z"/><path d="m8 11 3 3 5-6"/>',
 "spark": '<path d="m12 2 3 7 7 3-7 3-3 7-3-7-7-3 7-3Z"/>',
 "saw": '<path d="m3 16 11-11 7 7-3 3-2-1-1 3-3-1-1 3-3-1-2 3-3-5Z"/><path d="m15 8 3 3"/>',
 "bike": '<circle cx="5" cy="17" r="4"/><circle cx="19" cy="17" r="4"/><path d="m5 17 5-9 5 9H5m10 0 3-12h-3M8 6h4"/>',
 "route": '<circle cx="5" cy="5" r="2"/><circle cx="19" cy="19" r="2"/><path d="M5 7v8a4 4 0 0 0 4 4h2a4 4 0 0 0 4-4V9a4 4 0 0 1 4-4h2"/>',
 "video": '<rect x="2" y="5" width="20" height="14" rx="3"/><path d="m10 9 5 3-5 3Z"/>',
}
static var cache: Dictionary = {}
static func get_icon(name: String, color: Color=Color("234b44")) -> Texture2D:
 if name=="star_filled" and color==GOLD: return Art.texture("star")
 var key=name+color.to_html()
 if cache.has(key): return cache[key]
 var source='<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#%s" color="#%s" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">%s</svg>'%[color.to_html(false),color.to_html(false),PATHS.get(name,PATHS.help)]
 var bitmap=Image.new()
 bitmap.load_svg_from_string(source,2.0)
 var texture=ImageTexture.create_from_image(bitmap)
 cache[key]=texture
 return texture
