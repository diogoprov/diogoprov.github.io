-- Previous/next links at the end of each lesson (teaching/<course>/aula-*/).
-- Neighbours come from the folder names and their titles from each page, so
-- adding, removing or renaming a lesson needs no edit here.
-- Pages without `order` (the moved MFC course) are skipped.
local path = pandoc.path

local function read_title(file)
  local handle = io.open(file, "r")
  if not handle then return nil end
  local text = handle:read("a")
  handle:close()
  return pandoc.read(text, "markdown").meta.title
end

local function link(folder, course, label, class)
  local title = read_title(path.join({course, folder, "index.qmd"}))
  local content = pandoc.Inlines({pandoc.Span(label, {class = "lesson-nav-label"}), pandoc.Space()})
  content:extend(pandoc.Inlines(title))
  return pandoc.Link(content, "../" .. folder .. "/index.qmd", "", {class = class})
end

function Pandoc(doc)
  local here = path.directory(quarto.doc.input_file)
  local current = path.filename(here)
  if not current:match("^aula%-") or not doc.meta.order then return nil end

  local course = path.directory(here)
  local lessons = {}
  for _, name in ipairs(pandoc.system.list_directory(course)) do
    if name:match("^aula%-") and read_title(path.join({course, name, "index.qmd"})) then
      table.insert(lessons, name)
    end
  end
  table.sort(lessons)

  local links = pandoc.Inlines({})
  for i, name in ipairs(lessons) do
    if name == current then
      if lessons[i - 1] then links:insert(link(lessons[i - 1], course, "← Aula anterior", "lesson-prev")) end
      if lessons[i + 1] then links:insert(link(lessons[i + 1], course, "Próxima aula →", "lesson-next")) end
    end
  end
  if #links == 0 then return nil end

  -- Keep the "Volta para o índice do curso" line last.
  local at = #doc.blocks + 1
  for i, block in ipairs(doc.blocks) do
    if block.t == "Para" and pandoc.utils.stringify(block):match("^Volta para") then at = i end
  end
  doc.blocks:insert(at, pandoc.Div({pandoc.Plain(links)},
    {class = "lesson-nav", role = "navigation", ["aria-label"] = "Navegação entre aulas"}))
  return doc
end
