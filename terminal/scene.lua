-- scene: play a scripted conversation on the Turtle Brain monitor, timed to the voice track.
-- Usage:  scene <name>     e.g.  scene ep1
-- Downloads terminal/scenes/<name>.txt from GitHub. Each cue line:  start|seconds|face|text
--   start   = seconds after the sync point (the screen going blank)
--   seconds = how long the line is spoken (the mouth moves that long)
--   face    = normal, happy, thinking, worried, error, or "listen" (the human is talking)
local name = ...
if not name then
  print("Usage: scene <name>   (example: scene ep1)")
  return
end

local url = "https://api.github.com/repos/turtlebrainmc/turtle-brain/contents/terminal/scenes/" .. name .. ".txt"
local r = http.get(url, { ["Accept"] = "application/vnd.github.raw", ["User-Agent"] = "TurtleBrain" })
if not r then
  print("Couldn't download the scene '" .. name .. "'.")
  return
end
local cues = {}
for line in r.readAll():gmatch("[^\n]+") do
  if not line:match("^%s*#") then
    local s, d, face, text = line:match("^%s*([%d%.]+)|([%d%.]+)|(%a+)|(.*)$")
    if s then
      cues[#cues + 1] = { t = tonumber(s), d = tonumber(d), face = face, text = text:gsub("\\n", "\n") }
    end
  end
end
r.close()
if #cues == 0 then
  print("That scene has no cues.")
  return
end

print(name .. ": " .. #cues .. " cues. Step back and face the monitor!")
for i = 3, 1, -1 do
  os.queueEvent("tb_say", "Scene starts in " .. i .. "...", "normal", 0, true)
  sleep(1)
end
os.queueEvent("tb_say", " ", "normal", 0, true) -- the sync point: time 0 of the voice track
local t0 = os.epoch("utc")
local lastText = " "

for _, c in ipairs(cues) do
  local wait = c.t - (os.epoch("utc") - t0) / 1000
  if wait > 0 then
    sleep(wait)
  end
  if c.face == "listen" then
    os.queueEvent("tb_say", lastText, "normal", 0, true) -- mouth closed while the human talks
  else
    lastText = c.text
    os.queueEvent("tb_say", c.text, c.face, c.d, true)
  end
end
print("Scene done.")
