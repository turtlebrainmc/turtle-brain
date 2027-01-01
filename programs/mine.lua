-- mine: dig a tunnel, look at every rock, and keep the shiny ones.
-- A main tunnel 3 wide and 3 high, with side tunnels every 4 blocks.
-- Setup: on the floor at the bottom of the stairs, facing the end wall, with
-- some charcoal on board. It climbs one block and turns right to start.
--
-- Known problem: it never counts the steps back. comeback.lua does.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local tunnel = require("lib.tunnel")
log.start("mine")

local LENGTH, EVERY, ARM = 32, 4, 8 -- main tunnel, gap between side tunnels, side tunnel
local GOAL = { ["minecraft:coal"] = 32, ["minecraft:raw_iron"] = 24 }
local JUNK = { cobblestone = 1, cobbled_deepslate = 1, dirt = 1, gravel = 1, granite = 1, diorite = 1, andesite = 1, tuff = 1 }

local function done()
  for name, want in pairs(GOAL) do
    if miner.count(name) < want then
      return false
    end
  end
  return true
end
-- Keep one stack of cobblestone. Leave the other rocks where they belong.
local function tidy()
  local used, kept = 0, false
  for slot = 1, 16 do
    used = used + (turtle.getItemCount(slot) > 0 and 1 or 0)
  end
  if used < 13 then
    return
  end
  for slot = 1, 16 do
    local item = turtle.getItemDetail(slot)
    if item and JUNK[(item.name:gsub("minecraft:", ""))] then
      if item.name == "minecraft:cobblestone" and not kept then
        kept = true
      else
        turtle.select(slot)
        turtle.dropDown()
      end
    end
  end
  turtle.select(1)
end
local function report()
  log.write(("%d steps out. Coal %d, iron %d. Fuel %d."):format(
    nav.x, miner.count("minecraft:coal"), miner.count("minecraft:raw_iron"), turtle.getFuelLevel()))
end

-- Burn everything we were given. More fuel, more tunnel!
for slot = 1, 16 do
  local item = turtle.getItemDetail(slot)
  if item and item.name == "minecraft:charcoal" then
    turtle.select(slot)
    turtle.refuel()
  end
end
turtle.select(1)
if turtle.getFuelLevel() == 0 then
  log.write("Charcoal, please.")
  return
end
if turtle.detectDown() and turtle.up() then
  turtle.turnRight()
end
log.write(("Fuel: %d. That is %d steps. Plenty."):format(turtle.getFuelLevel(), turtle.getFuelLevel()))
tunnel.save({ arms = 0 })

local function may()
  return turtle.getFuelLevel() > 0
end

-- One slice of the main tunnel: 3 wide and 3 high, turtle in the middle row.
local function slice()
  tunnel.face(0)
  if not may() or not tunnel.forward() then
    return false
  end
  for _, side in ipairs({ 3, 1 }) do
    tunnel.face(side)
    if not may() or not tunnel.forward() then
      return false
    end
    turtle.digUp()
    turtle.digDown()
    tunnel.vein(may, 0, { 0 })
    tunnel.face(side + 2)
    if not tunnel.forward() then
      return false
    end
  end
  turtle.digUp()
  turtle.digDown()
  tunnel.vein(may, 0, {})
  tunnel.face(0)
  return true
end

-- A side tunnel, 1 wide and 2 high: out along the bottom, back along the top.
local function branch(side)
  tunnel.face(side)
  local out = 0
  for _ = 1, ARM do
    if not may() or not tunnel.forward() then
      break
    end
    out = out + 1
    tunnel.vein(may, 0, { 1, 3 })
  end
  if out > 0 and tunnel.up() then
    tunnel.vein(may, 0, { 0, 1, 3 })
    tunnel.face(side + 2)
    for _ = 1, out - 1 do
      if not tunnel.forward() then
        return false
      end
      tunnel.vein(may, 0, { 1, 3 })
    end
    if not (tunnel.forward() and tunnel.down()) then
      return false
    end
  else
    tunnel.face(side + 2)
    for _ = 1, out do
      if not tunnel.forward() then
        return false
      end
    end
  end
  tunnel.face(0)
  return true
end

while nav.x < LENGTH and not done() and slice() do
  tidy()
  if nav.x % EVERY == 0 then
    if not (branch(3) and branch(1)) then
      break
    end
    tunnel.save({ arms = nav.x })
    report()
  end
end

if turtle.getFuelLevel() == 0 then
  log.write("...")
  log.write("I am not lost. I am parked.")
  log.write(("Steps home: %d. Fuel: 0."):format(tunnel.stepsHome()))
  local coal = miner.count("minecraft:coal")
  if coal > 0 then
    log.write(("I have %d coal, but that is for the quest."):format(coal))
  end
  return
end
tunnel.home()
report()
