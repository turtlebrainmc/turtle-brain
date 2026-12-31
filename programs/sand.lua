-- sand: dig the sand in front of me until it is gone.
-- Known problem: sand falls. Take the bottom one and the next one moves in.
-- Setup: facing the bottom of a pile of sand.

local log = require("lib.log")
log.start("sand")

local function sandAhead()
  local ok, block = turtle.inspect()
  return ok and block.name == "minecraft:sand"
end

if not sandAhead() then
  log.write("That is not sand.")
  return
end
local digs = 0
while sandAhead() and digs < 20 do
  turtle.dig()
  digs = digs + 1
  log.write(digs == 1 and "I dug the sand." or ("I dug it again. That is %d times."):format(digs))
  sleep(1.5)
  if sandAhead() then
    log.write("The sand is still there.")
    sleep(1.5)
  end
end
log.write("It gave up first. I win.")
