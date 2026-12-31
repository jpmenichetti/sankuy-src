extends RefCounted
## What is underfoot at a spot of a map, for the sound of a step.

const Ground := preload("res://scripts/props/ground.gd")

const KINDS := ["grass", "earth", "stone", "wood"]
const EARTH_TILES := [">", ":", "=", "%"]
## A stepping stone in the water.
const STONE_TILE := "o"
## A worn patch fades out, so only this share of its radius sounds bare.
const WORN_SHARE := 0.7


## One of KINDS at `point` (in tiles). `overrides` are the tiles the story has
## changed, `patches` the map's bare earth, as Ground.worn_patches gives it.
static func at(point: Vector2, grid: RefCounted, overrides: Dictionary, companion: RefCounted, patches: Array) -> String:
	if companion.is_house():
		return "wood"
	if companion.is_ancient():
		return "stone"
	var cell := Vector2i(point.floor())
	var tile: String = overrides.get(cell, grid.tile_at(cell.x, cell.y))
	if tile == STONE_TILE:
		return "stone"
	if tile in EARTH_TILES:
		return "earth"
	var grey: Dictionary = companion.grey_ground
	if not grey.is_empty() and Ground.grey_distance(point, grey) <= grey["radius"]:
		return "earth"
	for patch: Dictionary in patches:
		if point.distance_to(patch["at"]) <= patch["radius"] * WORN_SHARE:
			return "earth"
	return "grass"
