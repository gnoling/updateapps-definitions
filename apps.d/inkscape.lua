-- Inkscape's development AppImages are GitLab CI artifacts of master. Take the newest
-- push pipeline whose appimage:linux job succeeded; scheduled pipelines don't build it.
local api = "https://gitlab.com/api/v4/projects/inkscape%2Finkscape/"

local body, status = http.get(api .. "pipelines?ref=master&source=push&status=success&per_page=10")
if status ~= 200 then error("pipeline listing returned HTTP " .. status) end
for _, p in ipairs(json.decode(body)) do
  local jobs, jstatus = http.get(api .. "pipelines/" .. p.id .. "/jobs?scope=success&per_page=100")
  if jstatus ~= 200 then error("job listing returned HTTP " .. jstatus) end
  for _, j in ipairs(json.decode(jobs)) do
    if j.name == "appimage:linux" and j.artifacts_file then
      return { version = p.sha, display = "master@" .. p.sha:sub(1, 7),
               url = api .. "jobs/" .. j.id .. "/artifacts", filename = "inkscape-" .. p.sha:sub(1, 7) .. ".zip" }
    end
  end
end
return nil, "no recent master pipeline with an AppImage"
