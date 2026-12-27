--[[
tufte-margin.lua  (HTML and PDF)

Tufte-style layout for The Physics Teaching Sourcebook.

1. Each collapsible "Practical Info" callout becomes a short margin note,
   placed beside the start of its demonstration (just after its heading):

     Equipment: a; b; c.
     KS3 ●●○○○  KS4 ●●●●○  KS5 ●○○○○ · ages 11-16

2. Small diagrams (local images with width <= 50%, except old clipboard
   pictures) are moved into the margin beside the text; large ones
   (width >= 70%) span the text and the margin together.

3. "⚠ Check" notes ([...]{.unverified}) still become orange boxes in the PDF.

Runs at the pre-ast stage, before Quarto turns callouts into boxes and
before shortcodes are expanded. To go back to the old layout, point
_quarto.yml at filters/compact-practical.lua instead.
]]

local stringify = pandoc.utils.stringify
local is_latex = FORMAT:match("latex") ~= nil

---------------------------------------------------------------- helpers
local function flatten(blocks, out)
  out = out or {}
  for _, b in ipairs(blocks) do
    if b.t == "Div" then flatten(b.content, out) else out[#out + 1] = b end
  end
  return out
end

local function is_practical(div)
  if div.t ~= "Div" or not div.classes:includes("callout-note") then return false end
  for _, b in ipairs(div.content) do
    if b.t == "Header" and stringify(b):match("^%s*Practical Info") then return true end
  end
  return false
end

-- Count the {{< fa star >}} shortcodes in a KS paragraph. Depending on the Quarto
-- version these arrive as plain text, raw inlines or Quarto shortcode spans.
local function count_stars_in(inlines)
  local n = 0
  for _, il in ipairs(inlines) do
    if il.t == "Span" and (il.classes:includes("quarto-shortcode__") or il.attributes["data-is-shortcode"]) then
      local raw = il.attributes["data-raw"] or stringify(il)
      if raw:match("star") then n = n + 1 end
    elseif il.t == "Str" and il.text:match("^star") then n = n + 1
    elseif il.t == "RawInline" and il.text:match("[Ss]tar") then n = n + 1
    elseif il.content and type(il.content) == "table" then n = n + count_stars_in(il.content)
    end
  end
  return n
end

local function count_stars(para)
  return math.min(count_stars_in(para.content), 5)
end

local function item_inlines(item)
  local ils = pandoc.Inlines{}
  for _, b in ipairs(item) do
    if b.t == "Plain" or b.t == "Para" then
      if #ils > 0 then ils:insert(pandoc.Space()) end
      ils:extend(b.content)
    end
  end
  local last = ils[#ils]
  if last and last.t == "Str" then last.text = last.text:gsub("[%.;,]$", "") end
  return ils
end

local function join(items)
  local out = pandoc.Inlines{}
  for i, it in ipairs(items) do
    if i > 1 then out:insert(pandoc.Str(";")); out:insert(pandoc.Space()) end
    out:extend(it)
  end
  return out
end

local function dots(n)
  if is_latex then
    return pandoc.RawInline("latex",
      "{\\color{ptstar}\\tiny" .. string.rep("\\faCircle", n) ..
      string.rep("\\faCircle[regular]", 5 - n) .. "}")
  else
    return pandoc.Span({ pandoc.Str(string.rep("●", n) .. string.rep("○", 5 - n)) },
      pandoc.Attr("", { "ks-dots" }))
  end
end

------------------------------------------------- practical info -> margin
local function practical_note(div)
  local mode, equip, opt, ks, age = nil, {}, {}, {}, nil
  for _, b in ipairs(flatten(div.content)) do
    if b.t == "Para" or b.t == "Plain" then
      local s = stringify(b)
      local k = s:match("^%s*KS(%d)")
      if k then
        ks[#ks + 1] = { k, count_stars(b) }; mode = nil
      elseif s:match("^%s*Equipment") then mode = "eq"
      elseif s:lower():match("^%s*optional") then mode = "opt"
      elseif s:match("Age range:") then
        age = s:match("Age range:%s*(.-)%s*$"); mode = nil
      elseif s:match("Keystage") then mode = nil
      elseif mode and #s > 0 then
        local t = (mode == "eq") and equip or opt
        t[#t + 1] = pandoc.Inlines(b.content)
      end
    elseif b.t == "BulletList" or b.t == "OrderedList" then
      local t = (mode == "opt") and opt or equip
      for _, item in ipairs(b.content) do
        local ils = item_inlines(item)
        if #ils > 0 and stringify(ils) ~= "Not listed" then t[#t + 1] = ils end
      end
    end
  end

  local blocks = {}
  local eq = pandoc.Inlines{}
  if #equip > 0 then
    eq:insert(pandoc.Strong{ pandoc.Str("Equipment:") }); eq:insert(pandoc.Space())
    eq:extend(join(equip)); eq:insert(pandoc.Str("."))
  end
  if #opt > 0 then
    if #eq > 0 then eq:insert(pandoc.Space()) end
    eq:insert(pandoc.Emph{ pandoc.Str("Optional:") }); eq:insert(pandoc.Space())
    eq:extend(join(opt)); eq:insert(pandoc.Str("."))
  end
  if #eq > 0 then blocks[#blocks + 1] = pandoc.Para(eq) end

  local lv = pandoc.Inlines{}
  for i, p in ipairs(ks) do
    if i > 1 then lv:insert(pandoc.Space()) end
    lv:insert(pandoc.Str("KS" .. p[1])); lv:insert(pandoc.Str(" ")); lv:insert(dots(p[2]))
  end
  -- (The age range is read but no longer shown: the Key Stage dots are enough.)
  if #lv > 0 then blocks[#blocks + 1] = pandoc.Para(lv) end
  if #blocks == 0 then return nil end

  if is_latex then
    table.insert(blocks, 1, pandoc.RawBlock("latex", "\\practicalmargin"))
  end
  return pandoc.Div(blocks, pandoc.Attr("", { "column-margin", "practical-margin" }))
end

------------------------------------------------------ small figures -> margin
local function pct(w)
  if not w then return nil end
  local n = w:match("^(%d+)%%$")
  return n and tonumber(n) or nil
end

-- "margin" for small diagrams (<= 50%), "wide" for big ones (>= 70%), else nil
local function placement(img)
  if not img.src:match("^images/") or img.src:match("clipboard%-") then return nil end
  local w = pct(img.attributes["width"])
  if not w then return nil end
  if w <= 50 then return "column-margin" end
  if w >= 70 then return "column-page-right" end
  return nil
end

local function to_margin(block)
  -- Pandoc 3: Figure block; older: Para with a single Image
  local img
  if block.t == "Figure" then
    pandoc.walk_block(block, { Image = function(i) img = img or i end })
  elseif (block.t == "Para" or block.t == "Plain") and #block.content == 1 and block.content[1].t == "Image" then
    img = block.content[1]
  end
  local where = img and placement(img)
  if not where then return nil end
  -- Quarto wants the column class on the figure itself, not on a wrapping div
  return pandoc.walk_block(block, { Image = function(i)
    i.attributes["width"] = nil
    i.attributes["fig-align"] = nil
    if not i.classes:includes(where) then i.classes:insert(where) end
    return i
  end })
end

------------------------------------------------------------ whole document
function Pandoc(doc)
  local out = {}
  local last_header = nil   -- index in `out` of the most recent demo heading
  for _, b in ipairs(doc.blocks) do
    if b.t == "Header" then
      out[#out + 1] = b
      last_header = (b.level >= 3) and #out or nil
    elseif is_practical(b) then
      local note = practical_note(b)
      if note then
        if last_header then
          -- HTML: put the note after the first block of text under the heading. The page is a
          -- CSS grid, and a margin note shares the grid row of the block before it, so placed
          -- straight after the heading it would line up with the heading's top margin (too high).
          -- After the first paragraph it lines up with the top of that paragraph instead.
          -- PDF: keep it straight after the heading.
          local pos = last_header + 1
          if FORMAT:match("html") and out[pos] and out[pos].t ~= "Header" then pos = pos + 1 end
          table.insert(out, pos, note)
          last_header = pos
        else
          out[#out + 1] = note
        end
      end
    else
      out[#out + 1] = to_margin(b) or b
    end
  end
  doc.blocks = out
  return doc
end

------------------------------------------- "⚠ Check" notes (PDF only)
local function is_flag(el) return el.t == "Span" and el.classes:includes("unverified") end

local function Para(p)
  if not is_latex then return nil end
  local inl = {}
  for _, x in ipairs(p.content) do if x.t ~= "Space" and x.t ~= "SoftBreak" then inl[#inl + 1] = x end end
  if #inl == 1 and is_flag(inl[1]) then
    local out = { pandoc.RawInline("latex", "\\begin{checknote}\\faExclamationTriangle\\ ") }
    for _, x in ipairs(inl[1].content) do
      if not (x.t == "Str" and x.text:match("^⚠")) then out[#out + 1] = x end
    end
    out[#out + 1] = pandoc.RawInline("latex", "\\end{checknote}")
    return pandoc.Para(out)
  end
end

local function Span(s)
  if not is_latex or not is_flag(s) then return nil end
  local out = { pandoc.RawInline("latex", "{\\color{ptcheck}\\bfseries\\faExclamationTriangle\\ ") }
  for _, x in ipairs(s.content) do
    if not (x.t == "Str" and x.text:match("^⚠")) then out[#out + 1] = x end
  end
  out[#out + 1] = pandoc.RawInline("latex", "}")
  return out
end

-- any Practical Info callout not at the top level (e.g. inside a column) is converted in place
local function Div(d) if is_practical(d) then return practical_note(d) end end

return { { Pandoc = Pandoc }, { Div = Div }, { Para = Para }, { Span = Span } }
