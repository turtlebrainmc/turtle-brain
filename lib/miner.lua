-- Turtle Brain mining helpers, shared by shaft and stairs.

local miner = {}

-- Only burn coal and charcoal. Logs, planks and the crafting table would
-- also work as fuel, and we would very much like to keep those.
local FUEL = { ["minecraft:coal"] = true, ["minecraft:charcoal"] = true }

function miner.fuel(need)
  local level = turtle.getFuelLevel()
  if level == "unlimited" then
    return true
  end
  local keep = turtle.getSelectedSlot()
  for slot = 1, 16 do
    local item = turtle.getItemDetail(slot)
    if item and FUEL[item.name] then
      turtle.select(slot)
      while turtle.getFuelLevel() < need and turtle.refuel(1) do end
    end
  end
  turtle.select(keep)
  return turtle.getFuelLevel() >= need
end

function miner.count(name)
  local total = 0
  for slot = 1, 16 do
    local item = turtle.getItemDetail(slot)
    if item and item.name == name then
      total = total + item.count
    end
  end
  return total
end

function miner.selectItem(...)
  for _, name in ipairs({ ... }) do
    for slot = 1, 16 do
      local item = turtle.getItemDetail(slot)
      if item and item.name == name then
        turtle.select(slot)
        return true
      end
    end
  end
  return false
end

function miner.fullInventory()
  for slot = 1, 16 do
    if turtle.getItemCount(slot) == 0 then
      return false
    end
  end
  return true
end

-- "lava", "water", or nil for the block an inspect function sees.
function miner.liquid(inspect)
  local ok, data = inspect()
  if ok and data.name:find("lava") then
    return "lava"
  elseif ok and data.name:find("water") then
    return "water"
  end
end

-- Dig until the way is clear (gravel and sand keep falling in), then move.
-- Returns false and the game's own reason when it can't.
function miner.go(dig, move, detect)
  local why
  for _ = 1, 30 do
    if detect() then
      dig()
    end
    local ok, err = move()
    if ok then
      return true
    end
    why = err
    sleep(0.3)
  end
  return false, why or "Blocked"
end

return miner
