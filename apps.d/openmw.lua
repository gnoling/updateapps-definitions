-- Master builds are GitLab CI artifacts: the Almalinux_Generic job packages the same
-- portable tarball as the releases. Take it from the newest master pipeline that has it.
local api = "https://gitlab.com/api/v4/projects/OpenMW%2Fopenmw/"
local job_name = "Almalinux_Generic"

local body, status = http.get(api .. "pipelines?ref=master&status=success&per_page=10")
if status ~= 200 then error("pipeline listing returned HTTP " .. status) end
for _, p in ipairs(json.decode(body)) do
  local jobs, jstatus = http.get(api .. "pipelines/" .. p.id .. "/jobs?scope=success&per_page=100")
  if jstatus ~= 200 then error("job listing returned HTTP " .. jstatus) end
  for _, j in ipairs(json.decode(jobs)) do
    if j.name == job_name and j.artifacts_file then
      local file = "build/OpenMW-master-Linux-x86_64.tar.xz"
      return { version = p.sha, display = "master@" .. p.sha:sub(1, 7),
               url = api .. "jobs/" .. j.id .. "/artifacts/" .. file,
               filename = "OpenMW-master-" .. p.sha:sub(1, 7) .. "-Linux-x86_64.tar.xz" }
    end
  end
end
return nil, "no recent master pipeline with a " .. job_name .. " package"
