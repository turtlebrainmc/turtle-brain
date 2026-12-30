-- stoke: keep a floating furnace running until there is enough charcoal.
-- The turtle flies laps around it: fuel in the side, logs in the top,
-- charcoal out of the bottom. The furnace's own charcoal becomes its fuel.
-- Usage:  stoke [charcoal wanted, default 32]
--
-- Setup: where furnace.lua parks (one below and one in front of the furnace),
-- or level with it, with the logs and any coal on board.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("stoke")

local COAL, CHARCOAL = "minecraft:coal", "minecraft:charcoal"
local PER_FUEL = 8 -- one coal or charcoal smelts 8 logs
local BATCH = 4 -- logs per lap, after a first helping of 8
local goal = tonumber((...)) or 32

local function isLog(item)
  return item ~= nil and item.tags ~= nil and item.tags["minecraft:logs"] == true
end
local function logSlot()
  for slot = 1, 16 do
    if turtle.getItemCount(slot) > 0 and isLog(turtle.getItemDetail(slot, true)) then
      return slot
    end
  end
end
local function countLogs()
  local total = 0
  for slot = 1, 16 do
    if turtle.getItemCount(slot) > 0 and isLog(turtle.getItemDetail(slot, true)) then
      total = total + turtle.getItemCount(slot)
    end
  end
  return total
end
local function isFurnace(side)
  return peripheral.getType(side) == "minecraft:furnace"
end
-- What is inside: slot 1 = logs, 2 = fuel, 3 = charcoal.
local function inside(side, slot)
  local item = peripheral.call(side, "list")[slot]
  return item and item.count or 0
end

-- 1. Get level with the furnace.
if not isFurnace("front") then
  crafter.drive(1, turtle.up)
end
if not isFurnace("front") then
  crafter.drive(1, turtle.down)
  log.write("I don't see a furnace. Did someone tidy up?")
  return
end

-- 2. Work out the shopping list.
local function plan()
  local spare = miner.count(COAL) + inside("front", 2)
  local need = goal - miner.count(CHARCOAL) - inside("front", 3)
  local n = math.max(need, 0)
  while n - math.max(0, math.ceil(n / PER_FUEL) - spare) < need do
    n = n + 1
  end
  return n, math.ceil(n / PER_FUEL)
end
local function moves(n)
  return (math.ceil(math.max(n - 2 * BATCH, 0) / BATCH) + 3) * 8
end
miner.fuel(moves((plan())))
local total, fuelTotal = plan()
-- Logs left in the furnace by an earlier try still count.
local waiting = inside("front", 1)
local logs = countLogs() + waiting
if logs < total then
  log.write(("I have %d logs. I need %d."):format(logs, total))
  log.write(("%d more logs, please."):format(total - logs))
  crafter.drive(1, turtle.down)
  return
end
if waiting > 0 then
  log.write(("%d logs were already inside."):format(waiting))
end
log.write(("This takes %d logs. The furnace eats too."):format(total))

-- 3. Fly laps.
local fed, got, fuelGiven = waiting, -inside("front", 3), inside("front", 2)
while got < total do
  -- side: one fuel, always one step ahead
  if fuelGiven < fuelTotal and inside("front", 2) == 0 and miner.selectItem(COAL, CHARCOAL) then
    local slot = turtle.getItemDetail()
    turtle.drop(1)
    fuelGiven = fuelGiven + 1
    if slot.name == CHARCOAL then
      log.write("Feeding the furnace its own charcoal.")
    end
  end

  -- top: logs
  if fed < total then
    crafter.drive(1, turtle.up)
    crafter.drive(1, turtle.forward)
    local want = math.min(fed == 0 and 2 * BATCH or BATCH, total - fed)
    while want > 0 do
      local slot = logSlot()
      if not slot then
        break
      end
      turtle.select(slot)
      local before = turtle.getItemCount(slot)
      turtle.dropDown(want)
      local moved = before - turtle.getItemCount(slot)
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
  -- (oak and birch do not mix in there, so some laps are short)
  local want, stuck = math.min(BATCH, math.max(fed - got, 1)), 0
  local last = -1
  while inside("top", 3) < want and stuck < 60 do
    local now = inside("top", 3)
    stuck = now == last and stuck + 1 or 0
    last = now
    sleep(0.5)
  end
  local ready = inside("top", 3)
  if ready > 0 then
    turtle.select(1)
    turtle.suckUp()
    got = got + ready
  end
  crafter.drive(1, turtle.back)
  crafter.drive(1, turtle.up)
  if stuck >= 60 and ready == 0 and inside("front", 2) == 0 and fuelGiven >= fuelTotal then
    fuelTotal = fuelTotal + 1 -- it went cold: give it one more
  end
  log.write(("%d of %d charcoal. %d logs left."):format(miner.count(CHARCOAL), goal, countLogs() + fed - got))
end

crafter.drive(1, turtle.down)
turtle.select(1)
log.write(("Done! Charcoal: %d. Logs burned: %d. Logs left: %d. Fuel left: %s."):format(
  miner.count(CHARCOAL), total, countLogs(), tostring(turtle.getFuelLevel())))
