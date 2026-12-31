-- plant: put three saplings in the ground and introduce them.
-- Setup: on flat grass with open space 12 forward and 4 to the right,
-- with 3 oak saplings on board.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local grove = require("lib.grove")
log.start("plant")

if miner.count(grove.sapling) < 3 then
  log.write("Three saplings, please.")
  return
end
if not miner.fuel(40) then
  log.write("Not enough fuel. Coal or charcoal, please.")
  return
end

nav.level(1)
for i, name in ipairs(grove.names) do
  nav.go(grove.x[i], grove.z)
  miner.selectItem(grove.sapling)
  if turtle.placeDown() then
    log.write("This is " .. name .. ".")
  else
    log.write(name .. " does not like the ground here.")
  end
  sleep(2) -- a moment for each of them
end
nav.go(0, 0)
nav.level(0)
nav.face(0)
turtle.select(1)
log.write("They are sticks. For now.")
