-- furnace: craft a furnace from 8 cobblestone, let the human hold it once
-- (that is what the quest book wants to see), then drive it into Mission
-- Control and hang it in mid-air over the launch bay.
--
-- Why in mid-air? A furnace takes logs through the top, fuel through the
-- side, and gives charcoal out of the bottom. A turtle has to reach all three.
--
-- Setup: on the yellow pad outside, 3 blocks from the hatch and facing it,
-- wearing a crafting table, with 8 cobblestone on board.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("furnace")

local COBBLE = "minecraft:cobblestone"
local FURNACE = "minecraft:furnace"

if not crafter.ready() then
  log.write("I am not wearing my crafting table. I feel underdressed.")
  return
end
if not miner.fuel(12) then
  log.write("Not enough fuel. Coal, please.")
  return
end

if miner.count(FURNACE) == 0 then
  local slot
  for i = 1, 16 do
    local item = turtle.getItemDetail(i)
    if item and item.name == COBBLE and item.count >= 8 then
      slot = i
    end
  end
  if not slot then
    log.write("Eight cobblestone, please.")
    return
  end

  -- A furnace is a ring of cobblestone with a hole in the middle.
  crafter.stash(slot, 8)
  turtle.select(slot)
  if slot ~= 1 then
    turtle.transferTo(1)
  end
  turtle.select(1)
  for _, to in ipairs({ 2, 3, 5, 7, 9, 10, 11 }) do
    turtle.transferTo(to, 1)
  end
  local ok, why = turtle.craft()
  crafter.unstash()
  if not ok then
    log.write("Could not craft it: " .. tostring(why))
    return
  end
  log.write("Eight cobblestone became one furnace.")
end

log.write("Human: please hold this furnace.")
while miner.count(FURNACE) > 0 do
  sleep(0.5)
end
log.write("Thank you. Now give it back.")
while miner.count(FURNACE) == 0 do
  sleep(0.5)
end
log.write("Delivering one furnace.")
sleep(2)

local arrived = crafter.drive(4, turtle.forward)
if arrived then
  turtle.turnLeft()
  arrived = crafter.drive(1, turtle.forward) and crafter.drive(1, turtle.up)
end
if not arrived then
  log.write("The way is blocked. Stopping here.")
  return
end

miner.selectItem(FURNACE)
if turtle.place() then
  log.write("Furnace placed. It floats. This is on purpose.")
else
  log.write("I could not place it. Is something already there?")
end
crafter.drive(1, turtle.down)
turtle.select(1)
log.write("Next: put logs in me and run stoke. Fuel left: " .. tostring(turtle.getFuelLevel()) .. ".")
