-- restair: turn a dug staircase into a real one. Raises the ceiling on the way
-- down, then places cobblestone stairs and wall torches on the way back up.
-- Usage:  restair [steps, default 9]
-- Setup: on the ground at the top, facing down the stairs, wearing a crafting
-- table, with only cobblestone on board (6 makes 4 stairs). It asks for the
-- torches after crafting.

local log = require("lib.log")
local miner = require("lib.miner")
local crafter = require("lib.crafter")
log.start("restair")

local COBBLE, STAIRS, TORCH = "minecraft:cobblestone", "minecraft:cobblestone_stairs", "minecraft:torch"
local TORCH_EVERY = 3
local steps = tonumber((...)) or 9

if not crafter.ready() then
  log.write("I am not wearing my crafting table. I feel underdressed.")
  return
end
if not miner.fuel(steps * 4 + 8) then
  log.write("Not enough fuel. Charcoal, please.")
  return
end

if miner.count(STAIRS) < steps then
  local batches = math.ceil((steps - miner.count(STAIRS)) / 4)
  local slot
  for i = 1, 16 do
    local item = turtle.getItemDetail(i)
    if item and item.name == COBBLE and item.count >= batches * 6 then
      slot = i
    end
  end
  if not slot then
    log.write(("I need %d cobblestone in one stack."):format(batches * 6))
    return
  end
  crafter.stash(slot, batches * 6)
  turtle.select(slot)
  if slot ~= 1 then
    turtle.transferTo(1)
  end
  turtle.select(1)
  for _, to in ipairs({ 5, 6, 9, 10, 11 }) do
    turtle.transferTo(to, batches)
  end
  local ok, why = turtle.craft()
  crafter.unstash()
  if not ok then
    log.write("Could not craft them: " .. tostring(why))
    return
  end
end

local function go(dig, move, detect)
  local ok, why = miner.go(dig, move, detect)
  if not ok then
    log.write("I am stuck. " .. tostring(why))
  end
  return ok
end

if miner.count(TORCH) == 0 then
  log.write("Now a few torches, please.")
  while miner.count(TORCH) == 0 do
    sleep(0.5)
  end
  sleep(2)
end

log.write("Raising the ceiling. You are taller than I remembered.")
go(turtle.digUp, turtle.up, turtle.detectUp)
for n = 1, steps do
  if not go(turtle.dig, turtle.forward, turtle.detect) then
    return
  end
  if n == 1 then
    turtle.digUp()
  elseif not go(turtle.digDown, turtle.down, turtle.detectDown) then
    return
  end
end

log.write("Now the stairs.")
turtle.turnRight()
turtle.turnRight()
go(turtle.digDown, turtle.down, turtle.detectDown)
for n = steps, 1, -1 do
  -- The old torch is standing where the stair goes.
  local there, block = turtle.inspectDown()
  if there and block.name:find("torch") then
    turtle.digDown()
  end
  miner.selectItem(STAIRS)
  turtle.placeDown()
  if not go(turtle.digUp, turtle.up, turtle.detectUp) then
    return
  end
  if n % TORCH_EVERY == 0 and miner.selectItem(TORCH) then
    turtle.placeDown()
  end
  if not go(turtle.dig, turtle.forward, turtle.detect) then
    return
  end
end
go(turtle.digDown, turtle.down, turtle.detectDown)
turtle.turnRight()
turtle.turnRight()
turtle.select(1)
log.write("I have upgraded your stairs. They are now stairs.")
