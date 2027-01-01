-- tunnel: digging moves that remember the way home.
-- Built on nav (x = forward, z = right, y = up), but this one goes through
-- rock, and it writes its position to disk after every step, so a turtle that
-- stops half way still knows where it is when it wakes up.

local miner = require("lib.miner")
local nav = require("lib.nav")
local tunnel = {}
local FILE = "logs/mine.pos"
local DX, DZ = { [0] = 1, 0, -1, 0 }, { [0] = 0, 1, 0, -1 }

function tunnel.save(extra)
  if extra then
    tunnel.extra = extra
  end
  local f = fs.open(FILE, "w")
  f.write(textutils.serialize({ x = nav.x, y = nav.y, z = nav.z, dir = nav.dir, extra = tunnel.extra }))
  f.close()
end

function tunnel.load()
  if not fs.exists(FILE) then
    return nil
  end
  local f = fs.open(FILE, "r")
  local p = textutils.unserialize(f.readAll())
  f.close()
  if p then
    nav.x, nav.y, nav.z, nav.dir, tunnel.extra = p.x, p.y, p.z, p.dir, p.extra
  end
  return p
end

function tunnel.forget()
  fs.delete(FILE)
end

-- Steps to the start if I turned around now: over to the main tunnel, then out.
function tunnel.stepsHome()
  return math.abs(nav.x) + math.abs(nav.y) + math.abs(nav.z)
end

function tunnel.forward()
  local ok, why = miner.go(turtle.dig, turtle.forward, turtle.detect)
  if ok then
    nav.x, nav.z = nav.x + DX[nav.dir], nav.z + DZ[nav.dir]
    tunnel.save()
  end
  return ok, why
end

function tunnel.up()
  local ok, why = miner.go(turtle.digUp, turtle.up, turtle.detectUp)
  if ok then
    nav.y = nav.y + 1
    tunnel.save()
  end
  return ok, why
end

function tunnel.down()
  local ok, why = miner.go(turtle.digDown, turtle.down, turtle.detectDown)
  if ok then
    nav.y = nav.y - 1
    tunnel.save()
  end
  return ok, why
end

-- Turning counts too. Waking up facing the wrong way is how you get lost.
function tunnel.face(dir)
  nav.face(dir)
  tunnel.save()
end

local function isOre(ok, block)
  return ok and block.tags and block.tags["forge:ores"] == true
end

-- Follow a vein of ore, one block at a time, and come back to where it began.
-- `may` is asked before every step. If it says no, we just turn back.
-- `sides` saves time: 0 is ahead, 1 right, 2 behind, 3 left.
function tunnel.vein(may, depth, sides)
  depth = depth or 0
  if depth > 24 then
    return
  end
  if isOre(turtle.inspectUp()) and may() and tunnel.up() then
    tunnel.vein(may, depth + 1)
    tunnel.down()
  end
  if isOre(turtle.inspectDown()) and may() and tunnel.down() then
    tunnel.vein(may, depth + 1)
    tunnel.up()
  end
  local home = nav.dir
  for _, i in ipairs(sides or { 0, 1, 3 }) do
    tunnel.face(home + i)
    if isOre(turtle.inspect()) and may() and tunnel.forward() then
      tunnel.vein(may, depth + 1)
      tunnel.face(home + i + 2)
      tunnel.forward()
    end
  end
  tunnel.face(home)
end

-- All the way out: sideways to the main tunnel first, then along it.
function tunnel.home()
  local function run(dir, n)
    tunnel.face(dir)
    for _ = 1, n do
      local ok, why = tunnel.forward()
      if not ok then
        return false, why
      end
    end
    return true
  end
  local ok, why = run(nav.z > 0 and 3 or 1, math.abs(nav.z))
  while ok and nav.y > 0 do
    ok, why = tunnel.down()
  end
  while ok and nav.y < 0 do
    ok, why = tunnel.up()
  end
  if ok then
    ok, why = run(nav.x > 0 and 2 or 0, math.abs(nav.x))
  end
  return ok, why
end

return tunnel
