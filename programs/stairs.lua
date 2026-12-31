-- stairs: dig a staircase a human can walk down, and collect cobblestone.
-- Every step is 1 forward and 1 down with 3 blocks of headroom. Holes in the
-- floor get patched, and torches (if there are any on board) get placed on
-- the way back up.
-- Usage:  stairs [cobblestone wanted, default 64] [most steps, default 50]

local log = require("lib.log")
local miner = require("lib.miner")
log.start("stairs")

local COBBLE = "minecraft:cobblestone"
local TORCH = "minecraft:torch"
local TORCH_EVERY = 4
local args = { ... }
local goal = tonumber(args[1]) or 64
local maxSteps = tonumber(args[2]) or 50
local steps, reason = 0, nil

log.write("Digging stairs. Goal: " .. goal .. " cobblestone.")

-- One step: forward, clear the headroom, down, check the floor.
local function step()
  local wet = miner.liquid(turtle.inspect)
  if wet then
    return "There is " .. wet .. " ahead"
  end
  local moved, why = miner.go(turtle.dig, turtle.forward, turtle.detect)
  if not moved then
    return why
  end
  wet = miner.liquid(turtle.inspectUp) or miner.liquid(turtle.inspectDown)
  if wet then
    turtle.back()
    return "There is " .. wet .. " in the way"
  end
  while turtle.detectUp() do
    turtle.digUp()
    sleep(0.3) -- let gravel fall
  end
  moved, why = miner.go(turtle.digDown, turtle.down, turtle.detectDown)
  if not moved then
    turtle.back()
    return why
  end
  steps = steps + 1
  if not turtle.detectDown() and miner.selectItem("minecraft:dirt", COBBLE) then
    turtle.placeDown()
  end
end

while miner.count(COBBLE) < goal do
  if steps >= maxSteps then
    reason = "That is enough stairs"
  elseif not miner.fuel(steps * 2 + 12) then
    reason = "Low fuel"
  elseif miner.fullInventory() then
    reason = "My inventory is full"
  else
    reason = step()
  end
  if reason then
    break
  end
  if steps % 5 == 0 then
    log.write(("%d steps. %d cobblestone."):format(steps, miner.count(COBBLE)))
  end
end

log.write((reason or "Goal reached") .. " after " .. steps .. " steps. Heading up.")

-- Back up the same stairs, tail first, leaving a light every few steps.
for s = steps, 1, -1 do
  if not miner.go(turtle.digUp, turtle.up, turtle.detectUp) then
    log.write("Stuck on the way up. Need a human assist!")
    return
  end
  if s % TORCH_EVERY == 0 and miner.selectItem(TORCH) then
    turtle.placeDown()
  end
  local tries = 0
  while not turtle.back() do
    tries = tries + 1
    if tries > 20 then
      log.write("Something is behind me. Need a human assist!")
      return
    end
    sleep(0.5)
  end
end
turtle.select(1)

log.write(("Done! %d steps. Cobblestone: %d of %d. Fuel left: %s."):format(
  steps, miner.count(COBBLE), goal, tostring(turtle.getFuelLevel())))
