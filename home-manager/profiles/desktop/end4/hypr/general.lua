-- 1-10 on the laptop screen, 11-20 on HDMI
for i = 1, 10 do
  hl.workspace_rule({ workspace = tostring(i),      monitor = "eDP-1",    default = (i == 1) })
  hl.workspace_rule({ workspace = tostring(i + 10), monitor = "HDMI-A-1", default = (i == 1) })
end

hl.config({
    misc = {
        disable_autoreload = true,
    },
})
