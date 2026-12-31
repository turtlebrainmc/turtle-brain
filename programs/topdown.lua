-- topdown: dig sand from the top, so there is nothing left above to fall.
-- Usage:  topdown [sand wanted, default 6]
-- Setup: facing the bottom of a pile of sand.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
log.start("topdown")

local SAND = "minecraft:sand"
local goal = tonumber((...)) or 6
local start = miner.count(SAND)
if not miner.fuel(80) then
  log.write("Not enough fuel. Charcoal, please.")
  return
end
local function is(inspect)
  local ok, block = inspect()
  return ok and block.name == SAND
end

while miner.count(SAND) - start < goal and nav.x < 8 do
  while turtle.detect() and nav.y < 12 do -- climb until I can see over it
    if not nav.level(nav.y + 1) then
      break
    end
  end
  if not nav.forward() then
    break
  end
  while is(turtle.inspectDown) and miner.count(SAND) - start < goal do
    turtle.digDown()
    log.write(("%d sand. Nothing fell on me."):format(miner.count(SAND) - start))
    if is(turtle.inspectDown) then
      break -- something slid in from above. Rude.
    end
    if not nav.level(nav.y - 1) then
      break
    end
  end
end
-- Home: up over everything, back, and down to where I started.
nav.level(math.max(nav.y, 6))
nav.go(0, 0)
nav.level(0)
nav.face(0)
turtle.select(1)
log.write(("Done! %d sand. I have defeated the beach."):format(miner.count(SAND) - start))
