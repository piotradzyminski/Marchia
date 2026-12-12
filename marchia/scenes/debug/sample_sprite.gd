extends Sprite3D

# Pixels run top to bottom. All poses share a bottom-center pivot.
const BODY := [
	".....####....",
	"....#aaaa#...",
	"...#aabbba#..",
	"...#bbbbbb#..",
	"..#aabbbbb#..",
	"..#bb#ff#f#..",
	"..#bb#ffff#..",
	"...#b#dff#...",
	"...##cccc##..",
	"..#ccceeecc#.",
	".#acccccbbb#.",
	".#abacccbab#.",
	".#bbacccbab#.",
	".#daacccbad#.",
	".#ff#dddydf#.",
	"..##aaabb##..",
	"...#aaabbb#..",
	"..#aaaabbb#..",
	"..#cccceee#..",
	"...#######..."
]
const LEGS := [
	["...#dd#dd#...", "...#dd#dd#...", "...#dd#dd##..", "...#######..."],
	["...#dd#dd#...", "..#dd#.#dd#..", ".#dd#..#ddd#.", ".###....####."],
	["....#ddd#....", "....#ddd#....", "....#ddd##...", "....######..."]
]

func draw_pose(cloth: Color, pose: int) -> ImageTexture:
	var palette := {"#": Color("211e27"), "a": cloth, "b": cloth.darkened(0.39),
		"c": Color("f5cd70"), "e": Color("b97632"), "f": Color("ffce93"),
		"d": Color("75412e"), "y": Color("fff3bc")}
	var pixels := Image.create_empty(13, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		var row: String = BODY[y] if y < 20 else LEGS[pose][y - 20]
		for x in 13:
			if row[x] != ".":
				pixels.set_pixel(x, y, palette[row[x]])
	pixels.resize(26, 48, Image.INTERPOLATE_NEAREST)
	pixels.generate_mipmaps()
	return ImageTexture.create_from_image(pixels)


func setup(cloth: Color) -> void:
	texture = draw_pose(cloth, 0)
	pixel_size = 0.0375
	offset.y = 24
	billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	shaded = true
