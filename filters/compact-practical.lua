--[[
compact-practical.lua  (PDF only)

Replaces each collapsible "Practical Info" callout with a slim box:
  Equipment: a; b; c.   Optional: d.            KS3 ★★★☆☆  KS4 ★★★★★  KS5 ★★☆☆☆
HTML output is left untouched. Runs at the pre-ast stage, before Quarto turns
callouts into boxes and before shortcodes are expanded.
]]

if not FORMAT:match("latex") then
  return {}
end

local stringify = pandoc.utils.stringify

local function flatten(blocks, out)
  out = out or {}
  for _, b in ipairs(blocks) do
    if b.t == "Div" then
      flatten(b.content, out)
    else
      out[#out + 1] = b
    end
  end
  return out
end

local function is_practical(div)
  if not div.classes:includes("callout-note") then return false end
  for _, b in ipairs(div.content) do
    if b.t == "Header" and stringify(b):match("^%s*Practical Info") then return true end
  end
  return false
end

-- count {{< fa star >}} shortcodes in a KS paragraph
local function count_stars(para)
  local n = 0
  for _, il in ipairs(para.content) do
    if il.t == "Str" and il.text == "star" then n = n + 1 end
    if il.t == "RawInline" and il.text:match("[Ss]tar") then n = n + 1 end
  end
  return n
end

local function item_inlines(item)
  local ils = pandoc.Inlines{}
  for _, b in ipairs(item) do
    if b.t == "Plain" or b.t == "Para" then
      if #ils > 0 then ils:insert(pandoc.Space()) end
      ils:extend(b.content)
    end
  end
  -- drop trailing full stop so we can join cleanly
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

local function stars(n)
  if n > 5 then n = 5 end
  return string.rep("\\faStar", n) .. string.rep("\\faStar[regular]", 5 - n)
end

function Div(div)
  if not is_practical(div) then return nil end
  local mode, equip, opt, ks = nil, {}, {}, {}
  for _, b in ipairs(flatten(div.content)) do
    if b.t == "Para" or b.t == "Plain" then
      local s = stringify(b)
      local k = s:match("^%s*KS(%d)")
      if k then
        ks[#ks + 1] = { k, count_stars(b) }
        mode = nil
      elseif s:match("^%s*Equipment") then mode = "eq"
      elseif s:lower():match("^%s*optional") then mode = "opt"
      elseif s:match("Age range") or s:match("Keystage") then mode = nil
      elseif mode and #s > 0 then
        -- loose text inside the equipment column, treat as an item
        local t = (mode == "eq") and equip or opt
        t[#t + 1] = pandoc.Inlines(b.content)
      end
    elseif b.t == "BulletList" or b.t == "OrderedList" then
      local t = (mode == "opt") and opt or equip
      for _, item in ipairs(b.content) do
        local ils = item_inlines(item)
        if #ils > 0 then t[#t + 1] = ils end
      end
    end
  end

  local para = pandoc.Inlines{}
  if #equip > 0 then
    para:insert(pandoc.Strong{ pandoc.Str("Equipment:") })
    para:insert(pandoc.Space())
    para:extend(join(equip))
    para:insert(pandoc.Str("."))
  end
  if #opt > 0 then
    para:insert(pandoc.Space())
    para:insert(pandoc.Emph{ pandoc.Str("Optional:") })
    para:insert(pandoc.Space())
    para:extend(join(opt))
    para:insert(pandoc.Str("."))
  end
  if #ks > 0 then
    local raw = (#para > 0 and "\\par\\vspace{1pt}" or "") .. "\\hfill\\mbox{"
    for i, p in ipairs(ks) do
      if i > 1 then raw = raw .. "\\quad " end
      raw = raw .. "KS" .. p[1] .. "\\,{\\color{ptstar}\\scriptsize " .. stars(p[2]) .. "}"
    end
    raw = raw .. "}"
    para:insert(pandoc.RawInline("latex", raw))
  end
  if #para == 0 then return nil end

  return {
    pandoc.RawBlock("latex", "\\begin{practicalinfo}"),
    pandoc.Para(para),
    pandoc.RawBlock("latex", "\\end{practicalinfo}"),
  }
end

-- "⚠ Check" notes ([...]{.unverified}) -> orange box in the PDF
local function is_flag(el) return el.t == "Span" and el.classes:includes("unverified") end

function Para(p)
  local inl = {}
  for _, x in ipairs(p.content) do if x.t ~= "Space" and x.t ~= "SoftBreak" then inl[#inl+1] = x end end
  if #inl == 1 and is_flag(inl[1]) then
    local out = { pandoc.RawInline("latex", "\\begin{checknote}\\faExclamationTriangle\\ ") }
    for _, x in ipairs(inl[1].content) do
      if not (x.t == "Str" and x.text:match("^⚠")) then out[#out+1] = x end
    end
    out[#out+1] = pandoc.RawInline("latex", "\\end{checknote}")
    return pandoc.Para(out)
  end
end

function Span(s)
  if is_flag(s) then
    local out = { pandoc.RawInline("latex", "{\\color{ptcheck}\\bfseries\\faExclamationTriangle\\ ") }
    for _, x in ipairs(s.content) do
      if not (x.t == "Str" and x.text:match("^⚠")) then out[#out+1] = x end
    end
    out[#out+1] = pandoc.RawInline("latex", "}")
    return out
  end
end

return { { Div = Div, Para = Para }, { Span = Span } }
