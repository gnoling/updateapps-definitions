-- Betas, when there are any, are linked from /beta/; between cycles its links are
-- commented out and the front page's release is the newest. Links use backslashes.
local function linux_link(page)
  local body, status = http.get(page)
  if status ~= 200 then error(page .. " returned HTTP " .. status) end
  for _, href in ipairs(html.select(body, 'a[href*="linux-x64"]', "href")) do
    return url.resolve(page, (href:gsub("\\", "/")))
  end
end

local link = linux_link("https://dreamm.aarongiles.com/beta/")
  or linux_link("https://dreamm.aarongiles.com/")
if not link then error("no linux-x64 link on the beta or front page") end
return { version = url.basename(link), url = link }
