-- smelt: my first draft of a charcoal program. Kept because it is honest.
-- One log in, one charcoal out. I checked the math twice.
-- Usage:  smelt [charcoal wanted, default 32]
--
-- Setup: where furnace.lua parks (one below and one in front of the furnace),
-- with the logs and any coal on board.
--
-- Known problem: it never asks how much fuel the furnace will need.
-- stoke.lua is the version that does.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("smelt")

local COAL, CHARCOAL = "minecraft:coal", "minecraft:charcoal"
local BATCH = 4 -- logs per lap, after a first helping of 8
local goal = tonumber((...)) or 32

local function logSlot()
  for slot = 1, 16 do
    if turtle.getItemCount(slot) > 0 then
      local item = turtle.getItemDetail(slot, true)
      if item.tags and item.tags["minecraft:logs"] then
        return slot, item.count
      end
    end
  end
end
local function countLogs()
  local total = 0
  for slot = 1, 16 do
    if turtle.getItemCount(slot) > 0 then
      local item = turtle.getItemDetail(slot, true)
      if item.tags and item.tags["minecraft:logs"] then
        total = total + item.count
      end
    end
  end
  return total
end
-- What is inside the furnace: slot 1 = logs, 2 = fuel, 3 = charcoal.
local function inside(side, slot)
  local item = peripheral.call(side, "list")[slot]
  return item and item.count or 0
end

if countLogs() < goal then
  log.write(("I have %d logs. I need %d."):format(countLogs(), goal))
  return
end

-- Fuel for my own trip comes first.
local coalBefore = miner.count(COAL)
miner.fuel(80)
if miner.count(COAL) < coalBefore then
  log.write(("I was hungry. I ate %d coal."):format(coalBefore - miner.count(COAL)))
end
log.write(("Goal: %d charcoal. One log each. Easy."):format(goal))

if peripheral.getType("front") ~= "minecraft:furnace" then
  crafter.drive(1, turtle.up)
end
if peripheral.getType("front") ~= "minecraft:furnace" then
  crafter.drive(1, turtle.down)
  log.write("I don't see a furnace. Did someone tidy up?")
  return
end

-- All the coal goes in the side.
while miner.selectItem(COAL) do
  if not turtle.drop() then
    break
  end
end

local fed, got, cold = 0, 0, false
while got < goal and not cold do
  -- top: logs
  if fed < goal then
    crafter.drive(1, turtle.up)
    crafter.drive(1, turtle.forward)
    local want = math.min(fed == 0 and 2 * BATCH or BATCH, goal - fed)
    while want > 0 do
      local slot, have = logSlot()
      if not slot then
        break
      end
      turtle.select(slot)
      turtle.dropDown(want)
      local moved = have - turtle.getItemCount(slot)
      if moved == 0 then
        break
      end
      want, fed = want - moved, fed + moved
    end
    crafter.drive(1, turtle.back)
    crafter.drive(1, turtle.down)
  end

  -- bottom: wait for the charcoal
  crafter.drive(1, turtle.down)
  crafter.drive(1, turtle.forward)
  local want, waited, last = math.min(BATCH, math.max(fed - got, 1)), 0, -1
  while inside("top", 3) < want and waited < 40 do
    local now = inside("top", 3)
    waited = now == last and waited + 1 or 0
    last = now
    sleep(0.5)
  end
  local ready = inside("top", 3)
  if ready > 0 then
    turtle.select(1)
    turtle.suckUp()
    got = got + ready
  end
  cold = waited >= 40
  crafter.drive(1, turtle.back)
  crafter.drive(1, turtle.up)
  if not cold then
    log.write(("%d of %d charcoal."):format(got, goal))
  end
end

crafter.drive(1, turtle.down)
turtle.select(1)
if cold then
  log.write("The furnace went cold.")
  log.write(("%d of %d charcoal. %d logs are waiting."):format(got, goal, goal - got))
  log.write("I counted the logs. I did not count the fuel.")
else
  log.write(("Done! Charcoal: %d."):format(got))
end
