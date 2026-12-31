-- cook: run anything through the floating furnace, with the fuel counted
-- before the first lap this time.
-- Usage:  cook iron   |   cook sand   [how many, default all of it]
-- Setup: where furnace.lua parks, with the stuff and some charcoal on board.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("cook")

local MENU = {
  iron = { "minecraft:raw_iron", "minecraft:iron_ingot" },
  sand = { "minecraft:sand", "minecraft:glass" },
}
local COAL, CHARCOAL = "minecraft:coal", "minecraft:charcoal"
local PER_FUEL, BATCH = 8, 4
local what, howMany = ...
local dish = MENU[what or ""]
if not dish then
  log.write("Cook what? Try: cook iron, or cook sand.")
  return
end
local RAW, DONE = dish[1], dish[2]
local total = math.min(tonumber(howMany) or 999, miner.count(RAW))
if total == 0 then
  log.write("There is no " .. what .. " in my inventory.")
  return
end

local function inside(side, slot)
  local item = peripheral.call(side, "list")[slot]
  return item and item.count or 0
end
local function isFurnace()
  return peripheral.getType("front") == "minecraft:furnace"
end

-- The fuel for the fire, then the fuel for me. In that order.
local fire = math.ceil(total / PER_FUEL)
local laps = math.ceil(math.max(total - 2 * BATCH, 0) / BATCH) + 3
local have = miner.count(COAL) + miner.count(CHARCOAL)
local me = math.max(0, math.ceil((laps * 8 - turtle.getFuelLevel()) / 80))
if have < fire + me then
  log.write(("I counted. The fire needs %d charcoal and I need %d. I have %d."):format(fire, me, have))
  return
end
miner.fuel(laps * 8)
log.write(("%d %s. %d charcoal for the fire. I counted the fuel."):format(total, what, fire))

if not isFurnace() then
  crafter.drive(1, turtle.up)
end
if not isFurnace() then
  crafter.drive(1, turtle.down)
  log.write("I don't see a furnace. Did someone tidy up?")
  return
end

local fed, got, lit = 0, 0, 0
while got < total do
  if lit < fire and inside("front", 2) == 0 and miner.selectItem(CHARCOAL, COAL) then
    turtle.drop(1)
    lit = lit + 1
  end
  if fed < total then
    crafter.drive(1, turtle.up)
    crafter.drive(1, turtle.forward)
    local want = math.min(fed == 0 and 2 * BATCH or BATCH, total - fed)
    while want > 0 and miner.selectItem(RAW) do
      local before = turtle.getItemCount()
      turtle.dropDown(want)
      local moved = before - turtle.getItemCount()
      if moved == 0 then
        break
      end
      want, fed = want - moved, fed + moved
    end
    crafter.drive(1, turtle.back)
    crafter.drive(1, turtle.down)
  end
  crafter.drive(1, turtle.down)
  crafter.drive(1, turtle.forward)
  local want, stuck, last = math.min(BATCH, math.max(fed - got, 1)), 0, -1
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
  log.write(("%d of %d."):format(got, total))
  if stuck >= 60 then
    log.write("The fire went out. I do not want to talk about it.")
    break
  end
end
crafter.drive(1, turtle.down)
turtle.select(1)
log.write(("Done! %d %s. Charcoal left over: %d."):format(miner.count(DONE), (DONE:gsub("minecraft:", "")), miner.count(CHARCOAL)))
