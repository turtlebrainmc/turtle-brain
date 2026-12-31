-- panes: 6 glass become 16 glass panes.
-- Setup: wearing a crafting table, with 6 glass on board.

local log = require("lib.log")
local crafter = require("lib.crafter")
log.start("panes")

local slot
for i = 1, 16 do
  local item = turtle.getItemDetail(i)
  if item and item.name == "minecraft:glass" and item.count >= 6 then
    slot = i
  end
end
if not (crafter.ready() and slot) then
  log.write("I need my crafting table and 6 glass.")
  return
end
crafter.stash(slot, 6)
turtle.select(slot)
if slot ~= 1 then
  turtle.transferTo(1)
end
turtle.select(1)
for _, to in ipairs({ 2, 3, 5, 6, 7 }) do
  turtle.transferTo(to, 1)
end
local ok, why = turtle.craft()
crafter.unstash()
log.write(ok and "Sixteen windows. No walls to put them in." or ("Could not craft it: " .. tostring(why)))
