--[[
tufte-margin.lua  (HTML and PDF)

Tufte-style layout for The Physics Teaching Sourcebook.

1. Each collapsible "Practical Info" callout becomes a small coloured box in the
   margin, level with the heading of its demonstration:

     Equipment: a; b; c.
     KS3 ●●○○○  KS4 ●●●●○  KS5 ●○○○○

   (PDF: colours and size are set by \ptequipbox in pdf-header.tex.
    Web: .equipment-box in styles.scss.)

1b. References. All of them are printed from references.json, in one style, in a grey box
   in the margin under the equipment box:
     - credits at the end of a demonstration, which are lifted out of the text:
         **Idea from:** [@sutton1938, demonstration M-52]. **See also:** [@kagan2010].
       ("**Adapted from:**" works in the same way. Anything after the comma is printed after
       the reference. Ordinary words are printed too: "**Idea from:** a colleague.")
     - works cited in the text, [@key], for the section they are in.
   Everything cited is listed in the References chapter. For a new source, add an entry to
   references.json and cite its key.

2. Small diagrams (local images with width <= 50%, except old clipboard
   pictures) are moved into the margin beside the text.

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
  return blocks
end

-- Equipment box as it goes in the margin, when it can't be tied to a heading
local function box_in_place(blocks)
  if is_latex then
    blocks = pandoc.Blocks(blocks)
    blocks:insert(1, pandoc.RawBlock("latex", "\\begin{ptequipbox}"))
    blocks:insert(pandoc.RawBlock("latex", "\\end{ptequipbox}"))
    return pandoc.Div(blocks, pandoc.Attr("", { "column-margin" }))
  end
  return pandoc.Div(blocks, pandoc.Attr("", { "column-margin", "equipment-box" }))
end

--------------------------------------------------------------- references
-- Every reference in the margin is printed here, in one style, from references.json.
local bib                 -- key -> entry, as pandoc metadata
local cited = {}          -- everything cited in this document...
local cited_order = {}    -- ...in order
local letter = {}         -- key -> "a", "b"... where the text says (Wikipedia 2025b)

local function load_bib()
  if bib then return bib end
  bib = {}
  local dir = (quarto and quarto.project and quarto.project.directory) or "."
  local fh = io.open(dir .. "/references.json", "r") or io.open("references.json", "r")
  if fh then
    local doc = pandoc.read(fh:read("a"), "csljson")
    fh:close()
    for _, r in ipairs(doc.meta.references or {}) do bib[stringify(r.id)] = r end
  end
  return bib
end

-- does this text already end a sentence? ("...", ?, !, perhaps then a closing quote or bracket)
local function ended(ils)
  local t = stringify(ils):gsub("%s+$", "")
  local before = t:gsub("”$", ""):gsub("%)$", "")
  return before:match("[%.%?!]$") ~= nil
end

local function note(key)
  if not cited[key] then cited[key] = true; cited_order[#cited_order + 1] = key end
end

local function make_list(keys)
  local refs, ils = {}, pandoc.Inlines{}
  for _, k in ipairs(keys) do
    if load_bib()[k] then
      refs[#refs + 1] = bib[k]
      ils:insert(pandoc.Cite({ pandoc.Str("@" .. k) }, { pandoc.Citation(k, "AuthorInText") }))
      ils:insert(pandoc.Space())
    end
  end
  return pandoc.utils.citeproc(pandoc.Pandoc({},
    pandoc.Meta{ references = refs, nocite = pandoc.MetaInlines(ils) }))
end

-- One entry in the book's reference style. The web address is left out, to keep the margin
-- short: the title is a link, and the address is printed in the References chapter.
local formatted = {}
local function reference(key)
  if formatted[key] then return pandoc.Inlines(formatted[key]):clone() end
  local entry = load_bib()[key]
  if not entry then return nil end
  local ils
  make_list({ key }).blocks:walk({ Div = function(d)
    if d.identifier == "ref-" .. key and d.content[1] then ils = d.content[1].content end
  end })
  if not ils then return nil end
  local target = entry.DOI and ("https://doi.org/" .. stringify(entry.DOI)) or (entry.URL and stringify(entry.URL))
  local out, linked, year_seen = pandoc.Inlines{}, false, {}
  for _, x in ipairs(ils) do
    if x.t == "Link" and stringify(x):match("^https?:") then
      -- skipped, with the full stop after it
    elseif target and not linked and (x.t == "Quoted" or x.t == "Emph" or x.t == "Span"
        or (x.t == "Str" and x.text:match("^“"))) then
      linked = true
      out:insert(x.t == "Str" and x or pandoc.Link({ x }, target))
      if x.t == "Str" then linked = "open" end
    elseif x.t == "Str" and x.text:match("^%d%d%d%d%.$") and year_seen[x.text] then
      -- web pages: the year is given twice
    else
      if x.t == "Str" and x.text:match("^%d%d%d%d%.$") then year_seen[x.text] = true end
      out:insert(x)
    end
  end
  if linked == "open" then          -- a title in plain curly quotes: link all of it
    local a, z
    for i, x in ipairs(out) do
      if x.t == "Str" then
        if not a and x.text:match("^“") then a = i end
        if a and not z and x.text:match("”") then z = i end
      end
    end
    if a and z then
      local title = pandoc.Inlines{}
      for i = a, z do title:insert(out[i]) end
      for _ = a, z do out:remove(a) end
      out:insert(a, pandoc.Link(title, target))
    end
  end
  while #out > 0 and (out[#out].t == "Space" or out[#out].t == "SoftBreak"
      or (out[#out].t == "Str" and out[#out].text == ".")) do out:remove(#out) end
  if not ended(out) then out:insert(pandoc.Str(".")) end
  formatted[key] = out
  return pandoc.Inlines(out):clone()
end

local function with_letter(ils, key)
  local l = letter[key]
  if not l then return ils end
  for _, x in ipairs(ils) do
    if x.t == "Str" then
      local new, n = x.text:gsub("^(%d%d%d%d)%.$", "%1" .. l .. ".")
      if n == 0 then new, n = x.text:gsub("^(n%.d%.)$", "%1" .. l .. ".") end
      if n > 0 then x.text = new; break end
    end
  end
  return ils
end

-- "...Demonstration M-52."
local function add_locator(ils, suffix)
  local s = pandoc.Inlines(suffix or {})
  while #s > 0 and (s[1].t == "Space" or (s[1].t == "Str" and s[1].text:match("^,?$"))) do s:remove(1) end
  if #s == 0 then return ils end
  if s[1].t == "Str" then
    s[1].text = s[1].text:gsub("^,%s*", ""):gsub("^%l", string.upper)
  end
  ils:insert(pandoc.Space()); ils:extend(s)
  if not ended(s) then ils:insert(pandoc.Str(".")) end
  return ils
end

--------------------------------------------------------------- credit lines
local LABELS = { ["Idea from"] = "", ["Adapted from"] = "Adapted from", ["See also"] = "See also" }
local function label_of(il)
  if il.t ~= "Strong" then return nil end
  local s = stringify(il):gsub("%s*:%s*$", "")
  return LABELS[s] and s or nil
end

local function is_credit(b)
  return (b.t == "Para" or b.t == "Plain") and b.content[1] ~= nil and label_of(b.content[1]) ~= nil
end

-- the words between citations, without the joining words
local JOIN = { [""] = 1, [","] = 1, [";"] = 1, ["."] = 1, [":"] = 1, ["and"] = 1, ["see"] = 1, ["also"] = 1,
               ["the"] = 1, ["a"] = 1, ["See"] = 1, [".,"] = 1, [",."] = 1 }
local function tidy(ils)
  ils = pandoc.Inlines(ils)
  local function joining(x)
    return x.t == "Space" or x.t == "SoftBreak" or (x.t == "Str" and JOIN[(x.text:gsub("[;,%.]$", ""))])
  end
  while #ils > 0 and joining(ils[#ils]) do ils:remove(#ils) end
  local start = pandoc.Inlines(ils)
  while #ils > 0 and (ils[1].t == "Space" or ils[1].t == "SoftBreak"
      or (ils[1].t == "Str" and ils[1].text:match("^[%.,;:]*$"))) do ils:remove(1) end
  if not stringify(ils):match("%w") then return nil end
  local f, l = ils[1], ils[#ils]
  if f.t == "Str" and f.text ~= "phyphox" then f.text = f.text:gsub("^%l", string.upper) end
  if l.t == "Str" then l.text = l.text:gsub("[;,:]$", "") end
  if not ended(ils) then ils:insert(pandoc.Str(".")) end
  return ils
end

-- a credit -> one paragraph for each work; `keys` collects the works named
local function credit_references(b, keys)
  local out, words, lead = {}, pandoc.Inlines{}, nil
  local function put(ils)
    if lead then
      local x = pandoc.Inlines{ pandoc.Emph{ pandoc.Str(lead) }, pandoc.Space() }
      x:extend(ils); ils = x; lead = nil
    end
    out[#out + 1] = pandoc.Para(ils)
  end
  local function flush()
    local t = tidy(words); words = pandoc.Inlines{}
    if t then put(t) end
  end
  for _, il in ipairs(b.content) do
    local l = label_of(il)
    if l then
      flush(); lead = LABELS[l] ~= "" and LABELS[l] or nil
    elseif il.t == "Cite" then
      flush()
      for _, c in ipairs(il.citations) do
        local ref = reference(c.id)
        if ref then
          keys[c.id] = true; note(c.id)
          put(add_locator(with_letter(ref, c.id), c.suffix))
        end
      end
    elseif not (il.t == "Str" and il.text == ":" and #words == 0) then
      words:insert(il)
    end
  end
  flush()
  return out
end

-- works cited in the text itself
local function text_citations(b, found)
  local el = pandoc.Blocks{ b }
  el:walk({ Cite = function(c)
    for _, x in ipairs(c.citations) do
      if load_bib()[x.id] and not found[x.id] then found[x.id] = true; found[#found + 1] = x.id end
    end
  end })
end

-- Quarto builds the web References page from the citation tags it finds in the pages
local function tag(blocks, keys)
  if is_latex or #blocks == 0 then return blocks end
  local ids = {}
  for k in pairs(keys) do if type(k) == "string" then ids[#ids + 1] = k end end
  table.sort(ids)
  if #ids > 0 then
    blocks[#blocks].content:insert(pandoc.RawInline("html",
      '<span class="citation" data-cites="' .. table.concat(ids, " ") .. '" hidden></span>'))
  end
  return blocks
end

local function references_in_place(blocks)
  if is_latex then
    table.insert(blocks, 1, pandoc.RawBlock("latex", "\\ptreferences\\begin{ptrefbox}"))
    table.insert(blocks, pandoc.RawBlock("latex", "\\end{ptrefbox}"))
  end
  return pandoc.Div(blocks, pandoc.Attr("", { "column-margin", "margin-references" }))
end

------------------------------------------------------ small figures -> margin
local function pct(w)
  if not w then return nil end
  local n = w:match("^(%d+)%%$")
  return n and tonumber(n) or nil
end

-- Small diagrams (<= 50%) go in the margin. Bigger ones stay in the text column: when they ran
-- across the margin as well they covered the equipment and reference boxes.
local function placement(img)
  if not img.src:match("^images/") or img.src:match("clipboard%-") then return nil end
  if img.classes:includes("in-text") then return nil end   -- {.in-text} keeps a picture in the text
  local w = pct(img.attributes["width"])
  if not w then return nil end
  if w <= 50 then return "column-margin" end
  return nil
end

-- The story pictures are fetched by tools/get-story-images.sh. Until they have been, leave
-- them out, so that the book still builds.
local function not_fetched(block)
  if block.t ~= "Figure" and block.t ~= "Para" then return false end
  local src
  pandoc.walk_block(block, { Image = function(i) src = src or i.src end })
  if not src or not src:match("^images/stories/") then return false end
  local f = io.open(src, "rb")
  if f then f:close() return false end
  return true
end

-- PDF: Quarto keeps captioned figures in the text column, so story pictures meant for the margin
-- are set there with \\ptmarginpicture (pdf-header.tex), called from the paragraph that follows.
local function story_in_margin(block)
  if not is_latex or block.t ~= "Figure" then return nil end
  local img
  pandoc.walk_block(block, { Image = function(i) img = img or i end })
  if not img or not img.classes:includes("story-picture") or img.classes:includes("in-text") then return nil end
  local w = (pct(img.attributes["margin-width"]) or 100) / 100
  local cap = pandoc.write(pandoc.Pandoc(block.caption.long), "latex"):gsub("%s+$", "")
  return pandoc.RawInline("latex", string.format("\\ptmarginpicture{%.2f}{%s}{%s}", w, img.src, cap))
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
    i.attributes["width"] = i.attributes["margin-width"]   -- how much of the margin's width to fill
    i.attributes["margin-width"] = nil
    i.attributes["fig-align"] = nil
    if not i.classes:includes(where) then i.classes:insert(where) end
    return i
  end })
end

------------------------------------------------------------ whole document
-- Works demonstration by demonstration: collects the equipment and the credits found
-- under a heading, then puts the box level with the heading and the references below it.
function Pandoc(doc)
  local out = {}
  local head, equip, refs = nil, {}, {}   -- head: index in `out` of the current heading
  local credited, found = {}, {}          -- works named in credits / cited in the text

  -- the letters in "2025b" depend on everything cited, so work them out first
  local everything = {}
  if is_latex then
    text_citations(pandoc.Div(doc.blocks), everything)
  else
    for _, b in ipairs(doc.blocks) do if not is_credit(b) then text_citations(b, everything) end end
  end
  local in_text = {}
  for _, b in ipairs(doc.blocks) do if not is_credit(b) then text_citations(b, in_text) end end
  if #everything > 0 then
    make_list(everything).blocks:walk({ Div = function(d)
      local k = d.identifier:match("^ref%-(.+)$")
      if k and in_text[k] then
        local t = stringify(d)
        letter[k] = t:match("%f[%d]%d%d%d%d(%l)%.") or t:match("n%.d%.(%l)%.")
      end
    end })
  end

  local function finish()
    for _, k in ipairs(found) do
      note(k)
      if not credited[k] then
        local r = reference(k)
        if r then credited[k] = true; refs[#refs + 1] = pandoc.Para(with_letter(r, k)) end
      end
    end
    refs = tag(refs, credited)
    credited, found = {}, {}
    if head then
      if is_latex then
        if #refs > 0 and #equip == 0 then       -- no equipment: the references go level with the heading
          table.insert(out, head, pandoc.RawBlock("latex", "\\ptheadingbox{\\begin{ptrefbox}\n" ..
            pandoc.write(pandoc.Pandoc(refs), "latex") .. "\n\\end{ptrefbox}}"))
        elseif #refs > 0 then
          table.insert(out, head + 1, references_in_place(refs))
        end
        if #equip > 0 then
          -- handed over as ready-made LaTeX so that the index filter doesn't read it as
          -- part of the demonstration before; the heading then sets it in the margin
          local tex = pandoc.write(pandoc.Pandoc(equip), "latex")
          table.insert(out, head, pandoc.RawBlock("latex",
            "\\ptheadingbox{\\begin{ptequipbox}\n" .. tex .. "\n\\end{ptequipbox}}"))
        end
      elseif #equip > 0 or #refs > 0 then
        local inner = {}
        if #equip > 0 then inner[1] = pandoc.Div(equip, pandoc.Attr("", { "equipment-box" })) end
        if #refs > 0 then inner[#inner + 1] = pandoc.Div(refs, pandoc.Attr("", { "margin-references" })) end
        table.insert(out, head + 1, pandoc.Div(inner,
          pandoc.Attr("", { "column-margin", "demo-margin", "beside-h" .. out[head].level })))
      end
    end
    head, equip, refs = nil, {}, {}
  end

  local picture                           -- a story picture waiting for the next paragraph
  for _, b in ipairs(doc.blocks) do
    if picture and b.t == "Para" then
      b = b:clone(); table.insert(b.content, 1, picture); picture = nil
    end
    local story = not not_fetched(b) and story_in_margin(b)
    if story then
      picture = story
    elseif not_fetched(b) then
      -- nothing to show yet
    elseif b.t == "Header" then
      finish()
      out[#out + 1] = b
      head = (b.level >= 2) and #out or nil
    elseif is_practical(b) then
      local note = practical_note(b)
      if note then
        if head then for _, x in ipairs(note) do equip[#equip + 1] = x end
        else out[#out + 1] = box_in_place(note) end
      end
    elseif is_credit(b) then
      if head then
        for _, x in ipairs(credit_references(b, credited)) do refs[#refs + 1] = x end
      else
        local keys = {}
        local r = credit_references(b, keys)
        if #r > 0 then out[#out + 1] = references_in_place(tag(r, keys)) end
      end
    else
      if head then
        text_citations(b, found)
        out[#out + 1] = to_margin(b) or b
      else                                    -- before the first heading: straight after the text
        local mine, r = {}, {}
        text_citations(b, mine)
        for _, k in ipairs(mine) do
          note(k)
          local x = reference(k)
          if x then r[#r + 1] = pandoc.Para(with_letter(x, k)) end
        end
        out[#out + 1] = to_margin(b) or b
        if #r > 0 then out[#out + 1] = references_in_place(tag(r, mine)) end
      end
    end
  end
  finish()
  if is_latex and doc.meta["book-version"] then   -- for the page headers in the PDF
    table.insert(out, 1, pandoc.RawBlock("latex",
      "\\gdef\\ptversion{" .. stringify(doc.meta["book-version"]) .. "}"))
  end
  doc.blocks = out
  return doc
end

-- PDF: the References chapter. (On the web Quarto makes it, from the tags left by tag().)
local function reference_list(doc)
  if not is_latex or #cited_order == 0 then return nil end
  local at
  for i, b in ipairs(doc.blocks) do
    if b.t == "Div" and b.identifier == "refs" then at = i end
  end
  if not at then return nil end
  local list = pandoc.Blocks{ pandoc.RawBlock("latex",
    "\\begingroup\\csname @nobreakfalse\\endcsname\\everypar{}\\small\\raggedright\\setlength{\\parindent}{-1.2em}\\setlength{\\leftskip}{1.2em}\\setlength{\\parskip}{3pt}") }
  make_list(cited_order).blocks:walk({ Div = function(d)
    if d.identifier:match("^ref%-") and d.content[1] then
      d.content[1].content:insert(1, pandoc.RawInline("latex", "\\phantomsection\\label{" .. d.identifier .. "}"))
      list:extend(d.content)
    end
  end })
  list:insert(pandoc.RawBlock("latex", "\\par\\endgroup"))
  doc.blocks:remove(at)
  for i, b in ipairs(list) do doc.blocks:insert(at + i - 1, b) end
  -- Full-width pages for the list, with a heading (Quarto drops the one in references.qmd)
  local h = doc.blocks[at - 1]
  if h and h.t == "Header" and stringify(h):match("^References") then doc.blocks:remove(at - 1); at = at - 1 end
  doc.blocks:insert(at, pandoc.RawBlock("latex", "\\ptfullwidthlayout\n\\addchap{References}"))
  -- so that (Wikipedia 2025b) in the text means the same as in the list
  local ils = pandoc.Inlines{}
  for _, k in ipairs(cited_order) do
    ils:insert(pandoc.Cite({ pandoc.Str("@" .. k) }, { pandoc.Citation(k, "AuthorInText") }))
    ils:insert(pandoc.Space())
  end
  doc.meta.nocite = pandoc.MetaInlines(ils)
  doc.meta["suppress-bibliography"] = true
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

-- anything not at the top level (e.g. inside a column) is converted in place
local function Div(d)
  if not is_practical(d) then return nil end
  local note = practical_note(d)
  return note and box_in_place(note)
end
local function Credit(p)
  if not is_credit(p) then return nil end
  local keys = {}
  local r = credit_references(p, keys)
  if #r > 0 then return references_in_place(tag(r, keys)) end
end

return { { Pandoc = Pandoc }, { Div = Div }, { Para = Credit }, { Para = Para }, { Span = Span },
         { Pandoc = reference_list } }
