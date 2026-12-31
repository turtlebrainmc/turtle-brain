-- Turtle Brain crafting and driving helpers, shared by furnace and stoke.

local log = require("lib.log")
local crafter = {}

-- Crafting only works while wearing a crafting table.
function crafter.ready()
  return peripheral.getType("left") == "workbench" or peripheral.getType("right") == "workbench"
end

-- Crafting also needs an otherwise empty inventory, so everything we are not using
-- waits on top of the turtle's head. Keeps only `count` items in `keepSlot`.
-- Best to start with an empty inventory: dropped things can roll off.
local stashed = 0
function crafter.stash(keepSlot, count)
  stashed = 0
  for slot = 1, 16 do
    local have = turtle.getItemCount(slot)
    local extra = slot == keepSlot and have - count or have
    if extra > 0 then
      turtle.select(slot)
      turtle.dropUp(extra)
      stashed = stashed + extra
    end
  end
end

local function carried()
  local total = 0
  for slot = 1, 16 do
    total = total + turtle.getItemCount(slot)
  end
  return total
end

function crafter.unstash()
  if stashed == 0 then
    return
  end
  local want = carried() + stashed
  for _ = 1, 24 do
    if carried() >= want then
      break
    end
    if not turtle.suckUp() then
      sleep(0.25) -- still in the air
    end
  end
  if carried() < want then
    log.write("I dropped something. It is on the floor next to me.")
  end
end

-- Move without digging: these are our own walls. If someone is in the way,
-- ask nicely and wait about 20 seconds.
function crafter.drive(n, move)
  for _ = 1, n do
    local tries = 0
    local ok, why = move()
    while not ok do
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

return crafter
