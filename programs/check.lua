-- check: open a wall, look at each sapling, close the wall again.
-- Usage:  check [rounds, default 1] [seconds to wait between rounds]
-- Works with or without the houses.

local log = require("lib.log")
local miner = require("lib.miner")
local nav = require("lib.nav")
local grove = require("lib.grove")
log.start("check")

local rounds, pause = tonumber((...)) or 1, tonumber((select(2, ...))) or 1

for round = 1, rounds do
  if not miner.fuel(40) then
    log.write("Not enough fuel to keep worrying.")
    return
  end
  local trees = 0
  for i, name in ipairs(grove.names) do
    nav.go(grove.x[i], 1)
    nav.face(1)
    -- A house has a wall here. Take one block out and lean in.
    local ok, block = turtle.inspect()
    local house = ok and block.name == grove.wall
    if house then
      miner.selectItem(grove.wall)
      turtle.dig()
    end
    if not ok or house then
      nav.forward()
    end
    ok, block = turtle.inspect()
    if ok and block.tags and block.tags["minecraft:logs"] then
      trees = trees + 1
      log.write(name .. " IS A TREE!")
    elseif ok and block.name == grove.sapling then
      log.write(name .. ": still a stick.")
    else
      log.write(name .. " is gone?!")
    end
    sleep(0.5)
    if nav.z == 2 then
      nav.back()
    end
    if house then
      miner.selectItem(grove.wall)
      turtle.place()
    end
  end
  nav.go(0, 0)
  nav.face(0)
  if trees == #grove.names then
    log.write("Everyone is a tree.")
    return
  end
  if round < rounds then
    sleep(pause)
  end
end
turtle.select(1)
