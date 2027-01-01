-- tut.lua -- leitura de questões de outro documento (usado por \\questionsfrom)
local tut = {}

local function read(name)
  local lines = {}
  for line in io.lines(kpse.find_file(name, "tex") or name) do
    lines[#lines + 1] = line:gsub("\r$", "")
  end
  return lines
end

-- Tipo do documento de origem: worksheet, guide ou list
function tut.kind(name)
  for _, line in ipairs(read(name)) do
    local options = line:match("^%s*\\documentclass%s*%[(.-)%]%s*{tut}")
    if options and options:find("worksheet") then tex.sprint("worksheet") return end
  end
end

-- Devolve ao TeX cada bloco \\begin{question} ... \\end{question}.
-- Os dois comandos precisam estar no começo da linha (espaços antes, pode).
function tut.questions(name)
  local inside = false
  for _, line in ipairs(read(name)) do
    if line:find("^%s*\\begin{question}") then inside = true end
    if inside then tex.print(line) end
    if line:find("^%s*\\end{question}") then inside = false end
  end
end

return tut
