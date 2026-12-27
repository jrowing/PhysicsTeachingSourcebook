--[[
PDF index (LaTeX only).

For every section of the book (each demo, story and theory heading), looks for the
terms below in the section's text and adds one \index{} entry per term at the start
of the section, so the index points to the page where that section begins.
Edit TERMS to add or change entries: the key is how the entry appears in the index,
and the list holds lower-case phrases that count as a mention.
\printindex is called from pdf-index-end.tex at the very end of the book.
]]

if not FORMAT:match("latex") then return {} end

local TERMS = {
  -- mechanics
  ["air resistance"] = {"air resistance", "drag"},
  ["air track"] = {"air track"},
  ["angular momentum"] = {"angular momentum"},
  ["Archimedes' principle"] = {"archimedes~", "upthrust", "buoyan~"},
  ["Bernoulli effect"] = {"bernoulli~"},
  ["centre of mass"] = {"centre of mass", "centre of gravity", "center of mass"},
  ["centripetal force"] = {"centripetal", "circular motion"},
  ["collisions"] = {"collision", "collide"},
  ["Coriolis effect"] = {"coriolis~"},
  ["efficiency"] = {"efficiency"},
  ["elastic potential energy"] = {"elastic potential", "energy stored in the spring", "stored in the spring"},
  ["equilibrium"] = {"equilibrium"},
  ["free fall"] = {"free fall", "freely falling", "weightless"},
  ["friction"] = {"friction"},
  ["gravitational field strength"] = {"field strength $g$", "gravitational field strength"},
  ["Hooke's law"] = {"hooke~"},
  ["impulse"] = {"impulse"},
  ["inertia"] = {"inertia"},
  ["kinetic energy"] = {"kinetic energy"},
  ["Magnus effect"] = {"magnus~"},
  ["mass and weight"] = {"mass and weight", "weight is"},
  ["moment of inertia"] = {"moment of inertia"},
  ["momentum"] = {"momentum"},
  ["Newton's first law"] = {"first law"},
  ["Newton's second law"] = {"second law", "f = ma", "$f = ma$"},
  ["Newton's third law"] = {"third law", "equal and opposite"},
  ["potential energy"] = {"potential energy"},
  ["pressure"] = {"pressure"},
  ["projectiles"] = {"projectile", "parabola"},
  ["pulleys"] = {"pulley"},
  ["rockets"] = {"rocket"},
  ["simple harmonic motion"] = {"simple harmonic", "shm", "oscillat~"},
  ["stability"] = {"stability", "stable", "topple"},
  ["surface tension"] = {"surface tension"},
  ["terminal velocity"] = {"terminal velocity", "terminal speed"},
  ["vectors"] = {"vector", "component"},
  ["viscosity"] = {"viscosity", "viscous"},
  ["work done"] = {"work done", "does work"},
  ["Young modulus"] = {"young modulus", "young's modulus"},
  ["stress and strain"] = {"stress", "strain"},
  ["elastic and plastic behaviour"] = {"plastic deformation", "plastically", "behaves plastically", "elastic limit", "hysteresis", "permanently deformed"},
  -- thermal
  ["absolute zero"] = {"absolute zero"},
  ["Boyle's law"] = {"boyle~"},
  ["Charles's law"] = {"charles~"},
  ["conduction (thermal)"] = {"conductor of heat", "thermal conductiv~", "conducts heat", "conduction"},
  ["convection"] = {"convection"},
  ["diffusion"] = {"diffus~"},
  ["evaporation"] = {"evaporat~"},
  ["gas laws"] = {"gas law", "ideal gas", "pv ="},
  ["kinetic theory"] = {"kinetic theory", "brownian~", "molecules"},
  ["latent heat"] = {"latent heat"},
  ["Newton's law of cooling"] = {"law of cooling", "cooling curve"},
  ["specific heat capacity"] = {"specific heat"},
  ["thermal expansion"] = {"expansion", "expands"},
  ["thermal radiation"] = {"infrared", "thermal radiation", "black body", "blackbody"},
  ["adiabatic change"] = {"adiabatic"},
  ["heat engines"] = {"heat engine", "stirling~", "steam engine"},
  -- electricity and magnetism
  ["alternating current"] = {"a.c.", "alternating current", "mains"},
  ["capacitors"] = {"capacitor", "capacitance"},
  ["circuit breakers and fuses"] = {"fuse", "circuit breaker"},
  ["eddy currents"] = {"eddy current"},
  ["electric field"] = {"electric field"},
  ["electromagnetic induction"] = {"induction", "induced", "faraday's law"},
  ["electromagnets"] = {"electromagnet", "solenoid"},
  ["electrostatics"] = {"static", "van de graaff", "electroscope", "electrophorus"},
  ["generators"] = {"dynamo", "hand generator", "hand-crank", "a.c. generator", "ac generator", "generator effect", "bike generator", "bicycle generator"},
  ["Lenz's law"] = {"lenz~"},
  ["magnetic domains"] = {"domain"},
  ["magnetic fields"] = {"magnetic field", "flux"},
  ["motor effect"] = {"motor effect", "fleming~", "bil", "electric motor", "homopolar~"},
  ["Ohm's law"] = {"ohm's law"},
  ["potential difference"] = {"potential difference", "p.d.", "voltage"},
  ["resistance"] = {"resistance", "resistor", "resistivity"},
  ["semiconductors"] = {"semiconductor", "led", "diode", "thermistor"},
  ["series and parallel circuits"] = {"in series", "in parallel", "series and parallel"},
  ["thermocouples"] = {"thermocouple", "seebeck~", "peltier~"},
  ["transformers"] = {"transformer"},
  ["piezoelectric effect"] = {"piezo~"},
  ["superconductors"] = {"superconduct~", "meissner~"},
  -- waves, sound and light
  ["beats"] = {"beats"},
  ["diffraction"] = {"diffract~"},
  ["Doppler effect"] = {"doppler~"},
  ["interference"] = {"interfer~"},
  ["polarisation"] = {"polaris~", "polaroid"},
  ["refraction"] = {"refract~", "refractive index"},
  ["resonance"] = {"resonan~"},
  ["scattering"] = {"scatter~"},
  ["speed of light"] = {"speed of light"},
  ["speed of sound"] = {"speed of sound", "velocity of sound"},
  ["standing waves"] = {"standing wave", "stationary wave", "node"},
  ["total internal reflection"] = {"total internal reflection", "critical angle"},
  ["microwaves"] = {"microwave"},
  ["lasers"] = {"laser"},
  ["the eye"] = {"retina", "the eye", "your eye", "pupil of"},
  -- modern physics
  ["atomic structure"] = {"nucleus", "rutherford~", "plum pudding"},
  ["energy levels"] = {"energy level", "fluoresc~", "phosphoresc~"},
  ["half-life"] = {"half-life", "half life"},
  ["nuclear fission"] = {"fission", "chain reaction"},
  ["nuclear fusion"] = {"fusion"},
  ["photoelectric effect"] = {"photoelectric"},
  ["photons"] = {"photon", "planck~"},
  ["radioactivity"] = {"radioactiv~", "geiger", "alpha particle", "beta particle", "gamma ray", "gamma radiation"},
  ["spectra"] = {"spectra", "spectral line", "absorption line", "emission line", "spectroscop~"},
  ["quantum tunnelling"] = {"tunnelling", "tunneling", "evanescent"},
  -- astronomy
  ["moments"] = {"moment of a force", "moments", "torque", "pivot", "principle of moments"},
  ["wavelength and wave speed"] = {"wavelength", "wave speed", "transverse wave", "longitudinal wave"},
  ["reflection"] = {"reflect~"},
  ["the Moon"] = {"the moon"},
  ["the Sun"] = {"the sun"},
  ["orbits"] = {"orbit~"},
  -- skills
  ["exponential decay"] = {"exponential"},
  ["iterative modelling"] = {"iterative", "spreadsheet", "numerical model"},
  ["uncertainty and measurement"] = {"uncertainty", "error", "precision"},
  ["video analysis"] = {"tracker", "slow motion", "slow-motion", "video analysis"},
  ["phyphox"] = {"phyphox"},
}

-- whole-word-ish match: phrase must not be glued to letters on its left
-- A phrase ending in "~" is a stem (any ending allowed); otherwise it must be a
-- whole word, optionally followed by "s" or "es".
local function mentions(text, phrase)
  local stem = phrase:sub(-1) == "~"
  if stem then phrase = phrase:sub(1, -2) end
  local s = 1
  while true do
    local i, j = text:find(phrase, s, true)
    if not i then return false end
    local before = i > 1 and text:sub(i - 1, i - 1) or " "
    local rest = text:sub(j + 1, j + 3)
    local after_ok = stem or not rest:match("^%a") or rest:match("^s%A") or rest:match("^es%A")
                     or rest:match("^s$") or rest:match("^es$")
    if not before:match("%a") and after_ok then return true end
    s = j + 1
  end
end

local function terms_in(text)
  local found = {}
  for key, phrases in pairs(TERMS) do
    for _, p in ipairs(phrases) do
      if mentions(text, p) then found[#found + 1] = key; break end
    end
  end
  table.sort(found)
  return found
end

local function index_block(keys)
  if #keys == 0 then return nil end
  local parts = {}
  for _, k in ipairs(keys) do
    local e = k:gsub("'", "\\textquoteright{}")
    parts[#parts + 1] = "\\index{" .. k:gsub("['\\]", "") .. "@" .. e .. "}"
  end
  return pandoc.RawBlock("latex", table.concat(parts, ""))
end

local function text_of(blocks)
  return pandoc.utils.stringify(pandoc.Div(blocks)):lower()
end

function Pandoc(doc)
  local out, section, sec_head = {}, {}, nil
  local function flush()
    if sec_head then
      out[#out + 1] = sec_head
      local text = pandoc.utils.stringify(sec_head):lower() .. " " .. text_of(section)
      local ib = index_block(terms_in(text))
      if ib then out[#out + 1] = ib end
    end
    for _, b in ipairs(section) do out[#out + 1] = b end
    section, sec_head = {}, nil
  end
  for _, b in ipairs(doc.blocks) do
    if b.t == "Header" and b.level >= 2 then
      flush()
      sec_head = b
    else
      section[#section + 1] = b
    end
  end
  flush()
  doc.blocks = out
  return doc
end

return { { Pandoc = Pandoc } }
