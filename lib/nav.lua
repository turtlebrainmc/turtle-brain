-- nav: remember where I am, so I can always get back.
-- x = forward, z = right, y = up, all counted from where the program started.
-- Never digs. If something is in the way it waits and asks nicely.

local crafter = require("lib.crafter")
local nav = { x = 0, y = 0, z = 0, dir = 0 }
local DX, DZ = { [0] = 1, 0, -1, 0 }, { [0] = 0, 1, 0, -1 }

function nav.face(dir)
  local turn = (dir - nav.dir) % 4
  if turn == 3 then
    turtle.turnLeft()
  else
    for _ = 1, turn do
      turtle.turnRight()
    end
  end
  nav.dir = dir % 4
end

function nav.forward()
  if not crafter.drive(1, turtle.forward) then
    return false
  end
  nav.x, nav.z = nav.x + DX[nav.dir], nav.z + DZ[nav.dir]
  return true
end

function nav.back()
  if not crafter.drive(1, turtle.back) then
    return false
  end
  nav.x, nav.z = nav.x - DX[nav.dir], nav.z - DZ[nav.dir]
  return true
end

function nav.level(y)
  while nav.y ~= y do
    local step = nav.y < y and 1 or -1
    if not crafter.drive(1, step == 1 and turtle.up or turtle.down) then
      return false
    end
    nav.y = nav.y + step
  end
  return true
end

-- Straight line, right first and then forward.
function nav.go(x, z)
  if nav.z ~= z then
    nav.face(nav.z < z and 1 or 3)
    while nav.z ~= z do
      if not nav.forward() then
        return false
      end
    end
  end
  if nav.x ~= x then
    nav.face(nav.x < x and 0 or 2)
    while nav.x ~= x do
      if not nav.forward() then
        return false
      end
    end
  end
  return true
end

return nav
