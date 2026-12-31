-- letgo: take the houses down again. A tree needs light and headroom.
-- Setup: same spot as plant.lua.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local grove = require("lib.grove")
log.start("letgo")

if not miner.fuel(130) then
  log.write("Not enough fuel. Coal or charcoal, please.")
  return
end

local RING = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 } }
for i, name in ipairs(grove.names) do
  for layer = 2, 1, -1 do -- roof first, then the walls
    if layer == 2 then
      nav.level(2)
      nav.go(grove.x[i], grove.z)
      turtle.digDown() -- the middle of the roof, never the sapling
    end
    for _, c in ipairs(RING) do
      nav.go(grove.x[i] + c[1], grove.z + c[2])
      nav.level(layer)
      local ok, block = turtle.inspectDown()
      if ok and block.name == grove.wall then
        turtle.digDown()
      end
    end
  end
  nav.level(2)
  log.write("Goodbye, house. Good luck, " .. name .. ".")
end
nav.go(0, 0)
nav.level(0)
nav.face(0)
turtle.select(1)
log.write("Now we wait. I do not like this part.")
