-- bench: carry a crafting table through the turtle hatch into Mission Control
-- and place it in the corner of the launch bay, then drive back out.
-- Setup: on the yellow pad outside, 3 blocks from the hatch and facing it,
-- with a crafting table on board.

local log = require("lib.log")
local miner = require("lib.miner")
log.start("bench")

local ITEM = "minecraft:crafting_table"
-- The route: a number means that many blocks forward.
local ROUTE = { 4, "left", 2 }

if not miner.selectItem(ITEM) then
  log.write("I have no crafting table. Humans craft, turtles place. Those are the rules.")
  return
end
if not miner.fuel(20) then
  log.write("Not enough fuel. Coal, please.")
  return
end

local function drive(n, move)
  for i = 1, n do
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

miner.selectItem(ITEM)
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
