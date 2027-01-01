-- comeback: the mining program that comes back.
-- Before every step it counts the way home. If the fuel would not cover it,
-- it turns around. It also remembers where an earlier trip stopped.
-- Setup: at the bottom of the stairs like mine.lua, or wherever mine.lua
-- ran dry, with some charcoal on board.
-- Usage:  comeback [iron | redstone | deepslate]

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local tunnel = require("lib.tunnel")
log.start("comeback")

local LENGTH, EVERY, ARM = 32, 4, 8 -- main tunnel, gap between side tunnels, side tunnel
local TRIPS = {
  iron = { ["minecraft:coal"] = 32, ["minecraft:raw_iron"] = 24 },
  redstone = { ["minecraft:redstone"] = 32 },
  deepslate = { ["minecraft:cobbled_deepslate"] = 64 },
}
local trip = (...) or "iron"
local GOAL = TRIPS[trip]
if not GOAL then
  log.write("Mine what? Try: comeback iron, comeback redstone, or comeback deepslate.")
  return
end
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
    if item and not GOAL[item.name] and JUNK[(item.name:gsub("minecraft:", ""))] then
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
  local found = {}
  for name, want in pairs(GOAL) do
    found[#found + 1] = ("%s %d of %d"):format((name:gsub("minecraft:", ""):gsub("_", " ")), miner.count(name), want)
  end
  table.sort(found)
  log.write(("%d steps out. %s. Fuel %d."):format(nav.x, table.concat(found, ", "), turtle.getFuelLevel()))
end

local SPARE = 12 -- steps kept in the pocket, just in case

-- Charcoal first. Coal only when there is more than the quest needs, or when
-- the other choice is living down here.
local function feed(need)
  for pass = 1, 2 do
    for slot = 1, 16 do
      local item = turtle.getItemDetail(slot)
      local extra = item and item.name == "minecraft:coal" and miner.count(item.name) > (GOAL[item.name] or 0)
      if item and (item.name == "minecraft:charcoal" or extra or (pass == 2 and item.name == "minecraft:coal")) then
        turtle.select(slot)
        while turtle.getFuelLevel() < need and turtle.refuel(1) do
          if item.name == "minecraft:coal" and pass == 1 and miner.count(item.name) <= (GOAL[item.name] or 0) then
            break
          end
        end
      end
    end
    if turtle.getFuelLevel() >= need then
      break
    end
    if pass == 1 and turtle.getFuelLevel() >= tunnel.stepsHome() + 2 then
      break -- enough to walk home. The coal is safe.
    end
  end
  turtle.select(1)
  return turtle.getFuelLevel() >= need
end

local before = tunnel.load()
if before then
  log.write(("I remember this place. %d steps from home."):format(tunnel.stepsHome()))
else
  if turtle.detectDown() and turtle.getFuelLevel() > 0 and turtle.up() then
    turtle.turnRight() -- same start as mine.lua
  end
  tunnel.save({ arms = 0 })
end
if not feed(tunnel.stepsHome() + SPARE + 20) then
  log.write(("I need %d fuel just to be safe. I have %d."):format(tunnel.stepsHome() + SPARE + 20, turtle.getFuelLevel()))
  return
end

local turnBack = false
local function may()
  if turnBack or done() then
    return false
  end
  local need = tunnel.stepsHome() + SPARE
  if turtle.getFuelLevel() <= need and not feed(need + 60) and turtle.getFuelLevel() <= need then
    turnBack = true
    log.write("That is far enough. Turning around.")
    return false
  end
  return true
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

-- Back to the middle of the main tunnel first.
if before then
  local x = nav.x
  nav.x = 0
  tunnel.home()
  nav.x = x
  tunnel.face(0)
  tunnel.save()
end

while may() do
  local arms = tunnel.extra and tunnel.extra.arms or 0
  if nav.x >= LENGTH and arms >= LENGTH then
    break
  end
  if nav.x % EVERY == 0 and nav.x > arms then
    branch(3)
    branch(1)
    tunnel.save({ arms = nav.x })
    report()
  elseif not slice() then
    break
  end
  tidy()
end

log.write(done() and "Got everything. Going home." or "Going home.")
local ok, why = tunnel.home()
if ok then
  tunnel.face(0)
  tunnel.forget()
  log.write("I came back!")
  report()
else
  log.write("Something is in my way: " .. tostring(why))
end
