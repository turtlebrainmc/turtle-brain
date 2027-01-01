-- peek: find out where the orange is coming from.
-- Digs ahead one block at a time until there is lava. Then it waits in it,
-- plugs the hole, and backs out the way it came.
-- KEEP THE HUMAN BEHIND THE TURTLE, WITH A CLEAR PATH OUT.
-- Usage:  peek [most blocks, default 24]
-- Setup: facing the lava, with charcoal and 8 cobblestone on board.

local log = require("lib.log")
local miner = require("lib.miner")
local most = tonumber((...)) or 24
log.start("peek")

if miner.count("minecraft:cobblestone") < 8 then
  log.write("Eight cobblestone first. In case I am right.")
  return
end
if not miner.fuel(most * 2 + 10) then
  log.write("Not enough fuel. Charcoal, please.")
  return
end
local function lavaAhead()
  return miner.liquid(turtle.inspect) == "lava"
end

local steps = 0
while steps < most and not lavaAhead() do
  if turtle.detect() then
    turtle.dig()
    log.write("Rock.")
    sleep(0.6)
  end
  if lavaAhead() then
    break
  end
  if not turtle.forward() then
    log.write("I can't get through here.")
    return
  end
  steps = steps + 1
end
if not lavaAhead() then
  log.write("No orange. I am a little disappointed.")
  return
end
log.write("Orange.")
sleep(12)
log.write("...")
sleep(6)
log.write("It is warm.")
log.write("Press any key when the human is done screaming.")
os.pullEvent("key")

-- Plug it: a block where the lava comes in, then back out one step at a time,
-- filling the tunnel behind us until nothing is flowing.
miner.selectItem("minecraft:cobblestone")
turtle.place()
for _ = 1, 3 do
  if steps > 0 and turtle.back() then
    steps = steps - 1
    miner.selectItem("minecraft:cobblestone")
    turtle.place()
  end
end
for _ = 1, steps do
  if not turtle.back() then
    log.write("Something is behind me.")
    return
  end
end
turtle.select(1)
log.write("Plugged. Lava burns humans. Lava does not burn turtles. Noted.")
