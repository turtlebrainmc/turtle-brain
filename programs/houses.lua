-- houses: a little stone house for each sapling, so nothing can hurt them.
-- 3 by 3, one block tall inside, with a full roof.
-- Known problem: there is no light in there, and no room to grow.
-- Setup: same spot as plant.lua, with 51 cobblestone on board.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local grove = require("lib.grove")
log.start("houses")

if miner.count(grove.wall) < 51 then
  log.write(("I need 51 cobblestone. I have %d."):format(miner.count(grove.wall)))
  return
end
if not miner.fuel(130) then
  log.write("Not enough fuel. Coal or charcoal, please.")
  return
end

-- The eight blocks around the middle, walked in a circle, then the middle.
local RING = { { -1, -1 }, { 0, -1 }, { 1, -1 }, { 1, 0 }, { 1, 1 }, { 0, 1 }, { -1, 1 }, { -1, 0 } }

for i, name in ipairs(grove.names) do
  nav.go(grove.x[i] + RING[1][1], grove.z + RING[1][2]) -- over the corner, clear of the last roof
  for layer = 1, 2 do -- walls first, then the roof
    nav.level(layer)
    for _, c in ipairs(RING) do
      nav.go(grove.x[i] + c[1], grove.z + c[2])
      miner.selectItem(grove.wall)
      turtle.placeDown()
    end
    if layer == 2 then
      nav.go(grove.x[i], grove.z)
      miner.selectItem(grove.wall)
      turtle.placeDown()
    end
  end
  log.write(name .. " has a house.")
end
nav.go(0, 0)
nav.level(0)
nav.face(0)
turtle.select(1)
log.write("Safe from creepers. Safe from everything.")
