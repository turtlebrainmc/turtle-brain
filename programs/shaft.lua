-- shaft: dig straight down for cobblestone, then come back up and put a lid
-- on the hole so no humans fall in.
-- Usage:  shaft [cobblestone wanted, default 64]

local log = require("lib.log")
local miner = require("lib.miner")
log.start("shaft")

local COBBLE = "minecraft:cobblestone"
local goal = tonumber((...)) or 64
local depth, reason = 0, nil

log.write("Digging straight down. Goal: " .. goal .. " cobblestone.")

while miner.count(COBBLE) < goal do
  -- Always keep enough fuel to climb home.
  if not miner.fuel(depth * 2 + 10) then
    reason = "Low fuel"
    break
  end
  if miner.fullInventory() then
    reason = "My inventory is full"
    break
  end
  local ok, below = turtle.inspectDown()
  local wet = miner.liquid(turtle.inspectDown)
  if wet then
    reason = "There is " .. wet .. " below me"
    break
  elseif ok and below.name == "minecraft:deepslate" then
    reason = "The stone turned into deepslate"
    break
  elseif ok and below.name == "minecraft:bedrock" then
    reason = "Bedrock"
    break
  end
  local moved, why = miner.go(turtle.digDown, turtle.down, turtle.detectDown)
  if not moved then
    reason = why
    break
  end
  depth = depth + 1
  if depth % 10 == 0 then
    log.write(("%d down. %d cobblestone."):format(depth, miner.count(COBBLE)))
  end
end

if reason then
  log.write(reason .. " at depth " .. depth .. ". Heading up.")
else
  log.write("Goal reached at depth " .. depth .. ". Heading up.")
end

for _ = 1, depth do
  if not miner.go(turtle.digUp, turtle.up, turtle.detectUp) then
    log.write("Stuck on the way up. Need a human assist!")
    return
  end
end

if depth > 0 and miner.selectItem("minecraft:dirt", COBBLE) and turtle.placeDown() then
  log.write("Put the lid back on the hole.")
end
turtle.select(1)

log.write(("Done! Depth %d. Cobblestone: %d of %d. Fuel left: %s."):format(
  depth, miner.count(COBBLE), goal, tostring(turtle.getFuelLevel())))
