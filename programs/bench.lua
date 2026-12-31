-- bench: craft a crafting table from one log, carry it through the turtle
-- hatch into Mission Control, place it in the corner of the launch bay, and
-- drive back out.
--
-- A turtle can only craft with a crafting table built into it, so the very
-- first table has to come from a human. The turtle wears that one and makes
-- its own from then on.
--
-- Setup: on the yellow pad outside, 3 blocks from the hatch and facing it,
-- with one crafting table (first time only) and one log on board.

local log = require("lib.log")
local miner = require("lib.miner")
log.start("bench")

local TABLE = "minecraft:crafting_table"
-- The route: a number means that many blocks forward.
local ROUTE = { 4, "left", 2 }

local function find(test)
  for slot = 1, 16 do
    local item = turtle.getItemDetail(slot, true)
    if item and test(item) then
      return slot, item
    end
  end
end
local function isLog(item)
  return item.tags ~= nil and item.tags["minecraft:logs"] == true
end
local function isPlanks(item)
  return item.tags ~= nil and item.tags["minecraft:planks"] == true
end
local function isTable(item)
  return item.name == TABLE
end
local function canCraft()
  return peripheral.getType("left") == "workbench" or peripheral.getType("right") == "workbench"
end

-- Crafting only works when nothing else is in the inventory, so everything we are
-- not using waits on top of the turtle's head.
local stashed = false
local function stashExcept(keepSlot)
  for slot = 1, 16 do
    if turtle.getItemCount(slot) > 0 then
      turtle.select(slot)
      if slot ~= keepSlot then
        turtle.dropUp()
        stashed = true
      elseif turtle.getItemCount(slot) > 1 then
        turtle.dropUp(turtle.getItemCount(slot) - 1)
        stashed = true
      end
    end
  end
end
local function unstash()
  if stashed then
    for _ = 1, 16 do
      if not turtle.suckUp() then
        break
      end
    end
  end
end

local function craftTable()
  if not canCraft() then
    local slot = find(isTable)
    if not slot then
      log.write("I need one crafting table to wear. After that I make my own.")
      return false
    end
    turtle.select(slot)
    turtle.equipLeft()
    log.write("Wearing the crafting table. I am a workbench now.")
  end
  local slot = find(isLog)
  if not slot then
    log.write("One log, please.")
    return false
  end

  stashExcept(slot)
  turtle.select(slot)
  turtle.transferTo(1)
  turtle.select(1)
  if not turtle.craft() then
    log.write("Could not turn the log into planks.")
    return false
  end
  slot = find(isPlanks)
  log.write("One log became " .. turtle.getItemCount(slot) .. " planks.")

  -- A crafting table is a 2 x 2 square of planks: slots 1, 2, 5 and 6.
  turtle.select(slot)
  turtle.transferTo(1)
  turtle.select(1)
  for _, to in ipairs({ 2, 5, 6 }) do
    turtle.transferTo(to, 1)
  end
  if not turtle.craft() then
    log.write("Could not turn the planks into a table.")
    return false
  end
  log.write("Four planks became one crafting table.")
  return true
end

local function drive(n, move)
  for _ = 1, n do
    local tries = 0
    local ok, why = move()
    while not ok do -- never dig in here: these are our own walls
      tries = tries + 1
      if tries == 1 then
        log.write("Excuse me. Coming through. (" .. tostring(why) .. ")")
      elseif tries > 40 then
        return false
      end
      sleep(0.5)
      ok, why = move()
    end
  end
  return true
end

if not miner.fuel(20) then
  log.write("Not enough fuel. Coal, please.")
  return
end
local made = craftTable()
unstash()
if not made then
  return
end

log.write("Delivering one crafting table.")
for _, leg in ipairs(ROUTE) do
  if leg == "left" then
    turtle.turnLeft()
  elseif leg == "right" then
    turtle.turnRight()
  elseif not drive(leg, turtle.forward) then
    log.write("The way is blocked. Stopping here.")
    return
  end
end

miner.selectItem(TABLE)
if turtle.place() then
  log.write("Workbench placed. By a turtle.")
else
  log.write("I could not place it. Is something already there?")
end

-- Reverse the route to get back outside.
for i = #ROUTE, 1, -1 do
  local leg = ROUTE[i]
  if leg == "left" then
    turtle.turnRight()
  elseif leg == "right" then
    turtle.turnLeft()
  elseif not drive(leg, turtle.back) then
    log.write("The way back is blocked.")
    return
  end
end
turtle.select(1)
log.write("Done! Fuel left: " .. tostring(turtle.getFuelLevel()) .. ".")
