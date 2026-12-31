-- chests: 8 logs become 32 planks become 4 chests. The human holds them once
-- (the quest book only believes in hands), then they become a storage wall.
-- Setup: facing the empty wall, wearing a crafting table, empty inventory
-- except for 8 matching logs. Needs one free block to the right.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("chests")

local CHEST = "minecraft:chest"

if not crafter.ready() then
  log.write("I am not wearing my crafting table. I feel underdressed.")
  return
end
if not miner.fuel(12) then
  log.write("Not enough fuel. Charcoal, please.")
  return
end

if miner.count(CHEST) < 4 then
  local slot
  for i = 1, 16 do
    if turtle.getItemCount(i) >= 8 then
      local item = turtle.getItemDetail(i, true)
      if item.tags and item.tags["minecraft:logs"] then
        slot = i
      end
    end
  end
  if not slot then
    log.write("Eight logs, please. All the same kind.")
    return
  end
  crafter.stash(slot, 8)
  turtle.select(slot)
  if slot ~= 1 then
    turtle.transferTo(1)
  end
  turtle.select(1)
  local ok, why = turtle.craft()
  if ok then
    log.write("Eight logs became thirty-two planks.")
    sleep(1)
    for _, to in ipairs({ 2, 3, 5, 7, 9, 10, 11 }) do
      turtle.transferTo(to, 4)
    end
    ok, why = turtle.craft()
  end
  crafter.unstash()
  if not ok then
    log.write("Could not craft it: " .. tostring(why))
    return
  end
  log.write("Thirty-two planks became four chests.")
end

log.write("Human: please hold these.")
while miner.count(CHEST) > 0 do
  sleep(0.5)
end
log.write("Thank you. Now give them back.")
while miner.count(CHEST) < 4 do
  sleep(0.5)
end
log.write("Building one storage wall.")
sleep(2)

local function column()
  miner.selectItem(CHEST)
  turtle.place()
  crafter.drive(1, turtle.up)
  miner.selectItem(CHEST)
  turtle.place()
  crafter.drive(1, turtle.down)
end
column()
turtle.turnRight()
crafter.drive(1, turtle.forward)
turtle.turnLeft()
column()
turtle.select(1)
log.write("Done! It is beautiful. It is also empty.")
