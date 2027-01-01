---------------------------------------------------------------
-- NexLoot v0.56.17 - Loot Council
--
-- Regeln (0.50: Loot Council statt Nex-Coins):
--  * Spieler melden Bedarf: BiS > Upgrade > Offspec > Transmog > Passen, dazu eine Notiz. Die Reihenfolge sortiert
--    nur die Liste - gewuerfelt wird nicht mehr.
--  * Der Loot Council (Recht "Loot Council") sieht Antworten, getragene Items, Prio-Listen, Loot der letzten 4 Wochen
--    und Anwesenheit und stimmt ab (eine Stimme pro Item, Council.lua). Der Host (Pluendermeister) teilt zu: die
--    Mehrheit mit einem Klick, bei Gleichstand oder ohne Stimmen entscheidet er. Spieler sehen nur das Ergebnis.
--  * Nex-Coins gibt es nicht mehr. Die Staende bleiben gespeichert (NexLootDB.coins, Datenbank der Webapp), werden
--    aber weder angezeigt noch veraendert. Letzte Version mit Coins: 0.41.2.
--  * Historie (an alle synchronisiert): wer welches Item bekommen hat - Antwort als Schluessel, Council-Ergebnis als Grund.
--  * Host kann Antworten nachtraeglich aendern und ein Item neu oeffnen.
--  * Historie/Verwaltung aendern duerfen nur Gildenmeister + Offiziere
--    (und die Spieler aus ALWAYS_ALLOWED, egal welcher Rang).
--  * Ablauf: Bedarf melden (jeder sieht nur die Items) -> wenn alle geantwortet haben, oeffnet sich die Seite
--    "Loot Council" -> der Council stimmt ab -> der Host teilt zu. Wollte niemand das Item, ist es gleich erledigt.
--  * Munition fuer Jaeger: Knopf Boss/Trash, beim Bereitschaftscheck, optional automatisch (0.62.2, Ammo.lua).
--  * Farbschema „Obsidian“ mit leuchtendem Fensterrand und Akzentlinie (0.62.0, Widgets.lua), Glanz auf BiS (0.62.1, LootWindow.lua).
--  * Council-Fenster: wer beim Kill nicht dabei war, steht ganz oben (0.61.4, LootWindow.lua; 0.61.3: unten).
--  * Raid-Setup: Shift-Klick auf „Alle einladen“ laedt auch die Ersatzbank ein (0.61.3, RaidSetup.lua).
--  * Aufgeraeumt (0.61.2, Widgets.lua u. a.): Knopf-Tooltips nur mit Titel, weniger Hinweistexte, Coins raus.
--  * Wer spaeter in den Raid kommt, zeichnet sicher auf (0.61.1, Consumables.lua): Frage "an?" sofort, Antwort vor der Gildenliste
--    gemerkt, nach jedem Bosskampf sagt ein Offizier noch einmal "an".
--  * Kampf-Meldungen nachfordern (0.61.0, Consumables.lua): fehlt nach einem Bosskampf die Meldung eines Spielers, fragen die
--    Offiziere nach (CN) - jeder schickt seinen gespeicherten Kampf noch einmal. Instanz je Bosskampf.
--  * Raid-Setup (0.61.0, RaidSetup.lua): zweite Rolle je Boss, "Immer drin", Entzauberer aus dem Setup (LootRules.lua).
--  * Pflichtliste geaendert (0.60.4, Consumables.lua): gespeicherte Bosskaempfe werden beim Login neu ausgewertet - nur entlastend.
--  * Nebenhand (0.60.3, Consumables.lua): ohne Waffe in der Nebenhand (Zweihaender, Schild) zaehlt sie als drin.
--  * Notiz zur Antwort (0.60.2, VoteWindow.lua): bis 60 Zeichen (NL.VOTE_NOTE_MAX); die automatische Notiz beim automatischen
--    Passen bleibt beim Passen (nicht im Notizfeld, geht nicht mit einer anderen Antwort mit).
--  * Kampf-Meldungen (0.60.1, Consumables.lua): gehen mit mittlerer Prioritaet raus (nicht hinter der Abstimmung), „seit dem
--    Pull“ wird erst beim Senden gerechnet; Nachrichten, die WoW im Bosskampf sperrt, wartet NexLoot ab (NexLoot.lua, Pump).
--  * Nur wer beim Kill dabei war (0.60, Host.lua): Items, die beim Aufheben gebunden werden, sehen nur die Spieler, die beim
--    Kill im Raid und in der Instanz waren (nur denen kann man sie handeln).
--  * Prio-Listen (0.50, Prio.lua): jeder setzt bis zu 20 Items (bis 0.59: 10), die er sich wuenscht - alle sehen alle Listen.
--  * Forever-Namen: Spieler werden ueberall mit vollem Namen "Vorname Nachname"
--    erkannt (der Vorname allein ist in Forever nicht eindeutig).
--  * /nex test: Proberunde mit Testspielern, nur lokal (nichts wird gesendet/gespeichert).
--  * Auto-Uebergabe: handelt der Gewinner den Pluendermeister an, legt NexLoot
--    die gewonnenen Items automatisch ins Handelsfenster.
--  * Abstimmung mit Zeitlimit (VOTE_TIMEOUT): danach passt, wer nicht abgestimmt hat.
--  * Disconnect/Reload: beim Wiedereinloggen holt sich NexLoot den Stand vom Host.
--  * Korrektur nach der Zuteilung: Host aendert eine Antwort, das Item ist wieder offen.
--  * Ein Hauptfenster (0.28): links die Navigation (Loot Council, Uebergaben, Sessions, Datenbank, Optionen, Version),
--    rechts die Seite. Eigene Fenster bleiben nur Abstimmung und Dialoge.
--  * Raid-Setup (0.30): die Aufstellung aus der Webapp (Gruppen, Ersatzbank) im Spiel, einladen und einteilen.
--    Kommt ueber die Companion-App eines Offiziers (WebData.lua) und von dort ueber die Gilde zu allen.
--  * Berufe (0.31): NexLoot merkt sich die Rezepte beim Oeffnen des Berufsfensters, Suche "Wer kann ... herstellen?"
--    (Seite "Berufe", Recipes.lua). Offiziere geben sie ueber die Companion-App an die Webapp.
--    0.32: Suche beim Tippen, Uebersicht pro Beruf; alle merken sich die Listen, Offiziere geben fehlende weiter.
--  * Auto-Einladung (0.38, Optionen): wer dir ein Stichwort fluestert, bekommt eine Einladung (RaidSetup.lua).
--  * Must-have Buffs/Debuffs und Zuteilungen im Raid-Setup (0.39, aus der Webapp): Zeile "Im Raid", "Buffs & Debuffs"
--    (0.41.2: Must-haves mit Stern statt der Leiste), Aufgaben.
--  * Farbschema "WoW Classic" (0.40, Optionen): Rahmen, Hintergrund und Knoepfe mit den Texturen des Spiels (Widgets.lua).
--  * Einteilungen (0.56, Notes.lua): Fenster wie eine MRT-Notiz mit den Zuteilungen aus dem Raid-Setup und einer Notiz;
--    der Raidleiter zeigt es mit "Allen zeigen" allen im Raid (/nex note).
--  * Consumables (0.56, Consumables.lua, ConsWindow.lua, ConsData.lua): jeder prueft seine Buffs selbst und meldet sie,
--    Bosskaempfe (0.57.0: wer hatte beim Pull nicht alles drin - statt Uptime), Pflichtliste je Klasse und Spec (Vorlage aus
--    wowsims Forever) - /nex cons
--  * Was sich in welcher Version geaendert hat: CHANGELOG.txt
---------------------------------------------------------------
-- Alle Dateien von NexLoot teilen sich eine eigene Umgebung (ns.E): was eine Datei auf oberster Ebene anlegt
-- (z. B. "function Foo()" oder "NL = {}"), sehen alle anderen Dateien, ohne dass es in _G landet. Echte Globals sind
-- nur die Namen in GLOBALS. Alles andere (WoW-API, Lua) liest NexLoot wie gewohnt aus _G.
local _, ns = ...
local G = getfenv(1)
local GLOBALS = { NexLootDB = true, NexLootWebData = true, SLASH_NEXLOOT1 = true, SLASH_NEXLOOT2 = true }
local OWN = {} -- Namen, die NexLoot selbst gesetzt hat (auch wenn der Wert gerade nil ist)
local E = setmetatable({}, {
  __index = function(_, k) if OWN[k] then return nil end return G[k] end,
  __newindex = function(t, k, v) if GLOBALS[k] then G[k] = v else OWN[k] = true rawset(t, k, v) end end,
})
ns.E = E
setfenv(1, E)
local pairs, ipairs, next, type, tostring, tonumber, select, unpack, math, string, table, format, strsplit, wipe = pairs, ipairs, next, type, tostring, tonumber, select, unpack, math, string, table, format, strsplit, wipe

ADDON = ...
PREFIX = "NEXLOOT"
VERSION = "0.66.0"
ACK_GRACE = 4 -- Sekunden, die der Host nach dem Posten auf Rueckmeldungen wartet
ME = UnitName("player") or "?" -- wird nach dem Login auf "Vorname Nachname" gesetzt
UpdateME = nil

-- ===== KONFIGURATION: hier kannst du die Antworten aendern =====
-- prio: Reihenfolge im Council-Fenster (hoeher steht weiter oben). Reihenfolge der Liste = Reihenfolge der Knoepfe.
-- desc: Erklaerung am Knopf. (0.50 ohne Coins: "Nex-Coins" und "Raid OS" gibt es nicht mehr, siehe OLD_KEYS)
RESPONSES = {
  { key = "BIS",  label = "BiS",      prio = 5, upgrade = true, color = { 1.00, 0.82, 0.00 }, desc = "das beste Item für mich" },
  { key = "UP",   label = "Upgrade",  prio = 4, upgrade = true, color = { 0.30, 0.90, 0.40 }, desc = "besser als mein jetziges" },
  -- 0.56.18: an- und ausschaltbar (opt): Optionen -> Loot-Auswahl, /nex extradmg an|aus. Zaehlt nicht als "bekommen".
  { key = "XD",   label = "Extra DMG", prio = 3, opt = true, color = { 1.00, 0.45, 0.25 }, desc = "bringt mir zusätzlichen Schaden" },
  { key = "OS",   label = "Offspec",  prio = 2, color = { 0.35, 0.65, 1.00 }, desc = "für meine zweite Skillung" },
  { key = "TM",   label = "Transmog", prio = 1, color = { 0.85, 0.45, 0.95 }, desc = "nur fürs Aussehen" }, -- 0.25
  { key = "PASS", label = "Passen",   prio = 0, color = { 0.55, 0.55, 0.55 }, desc = "brauche ich nicht" },
}
-- Antworten aelterer Versionen (bis 0.41.2, mit Coins): so zaehlen sie im Council. In der Historie stehen sie weiter so da.
OLD_KEYS = { UPC = "UP", ROS = "OS" }
OLD_LABELS = { UPC = "Upgrade", ROS = "Raid OS" } -- (0.61.2: die alte Wahl „Nex-Coins“ heißt Upgrade)

-- Woechentlicher Coin-Verfall (0.50: keine Coins mehr - nur noch fuer alte Daten und Befehle)
DECAY_PERCENT = 10 -- Prozent, die jede Woche von ALLEN Coin-Staenden abgezogen werden
DECAY_WDAY = 4     -- Wochentag (Sonntag=1, Montag=2, Dienstag=3, Mittwoch=4, ...)

-- Berechtigung: Nur Gildenmeister und Offiziere duerfen Coins/Historie aendern
RESTRICT_TO_OFFICERS = true -- false = Pruefung ausschalten (jeder Host darf aendern)
OFFICER_MAX_RANK = 1        -- Gilden-Rangindex: 0 = Gildenmeister, 1 = Offizier, 2 = naechster Rang ...

-- Spieler, die IMMER alle Rechte haben, egal welcher Gilden- oder Raidrang. 0.64.1: leer - Rechte gibt es je Gildenrang und je
-- Spieler (/nex rechte), der Gildenmeister hat immer alle. Wer das Addon fuer die eigene Gilde umbaut, kann hier Namen eintragen,
-- z. B. { "Anna Smith" } (gilt nur fuer Mitglieder der eigenen Gilde; alle brauchen dieselbe Liste).
ALWAYS_ALLOWED = {}

-- Zeit fuer die Abstimmung in Sekunden. Danach passen alle, die nicht abgestimmt haben.
-- Jedes neu gepostete Item startet die Zeit neu. 0 = kein Zeitlimit.
VOTE_TIMEOUT = 90
-- =============================================================
DAYNAMES = { "Sonntag", "Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag" }

RESP_BY_KEY = {}
for _, r in ipairs(RESPONSES) do RESP_BY_KEY[r.key] = r end
function NormKey(k) return OLD_KEYS[k] or k end -- 0.50: alte Antworten (Coins) -> neue
-- Historie-Eintraege ohne Item: C = Coins geaendert, CG = Coins fuer die Gruppe, V = Verfall, CD = Spieler geloescht
COIN_KEYS = { C = "Coins geändert", CG = "Coins für die Gruppe", V = "Verfall", CD = "Gelöscht" }
-- Loot ohne Wuerfeln: MAN = von Hand zugeteilt, DE = zum Entzaubern, AUTO = automatisch (Loot-Einstellungen)
function KeyLabel(key)
  if RESP_BY_KEY[key] then return RESP_BY_KEY[key].label end
  if OLD_LABELS[key] then return OLD_LABELS[key] end -- 0.50: alte Historie
  if key == "MAN" then return "Von Hand" end
  if key == "DE" then return "Zum Entzaubern" end
  if key == "AUTO" then return "Automatisch" end
  return COIN_KEYS[key] or tostring(key)
end
-- Bezeichnung fuer die Anzeige (KeyLabel bleibt deutsch: es landet in Ergebnissen und Sessions)
function KeyText(key) return T(KeyLabel(key)) end
function Hex(c) return format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end

GetInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
GetIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon

session = { host = nil, items = {} }
-- Testmodus (/nex test): Testspieler + eigene Coin-Tabelle, nichts geht an Gruppe oder Datenbank
TEST = { on = false, run = 0, players = {}, coins = {}, classes = {} }
sel = nil
hostNext = 0
seenRev = 0
lastFullSync = -1000 -- Zeitpunkt der letzten gesendeten/gesehenen Voll-Synchronisation
Refresh, RefreshDB, RefreshVote, OnAddonMsg = nil, nil, nil, nil
-- Funktionen ab 0.12 (Sessions, Uebergaben, Skalierung) liegen in dieser Tabelle - Lua erlaubt nur 200 locals
NL = {}
-- 0.56.18: Als "bekommen" (Loot der letzten 4 Wochen, Spieler-Liste, Uebersicht) zaehlt nur BiS und Upgrade - nicht Offspec,
-- Transmog, von Hand, automatisch oder zum Entzaubern
function NL.MainLoot(key) local r = RESP_BY_KEY[NormKey(key)] return (r ~= nil and r.upgrade == true) and true or false end
-- 0.56.18: Stufen, die man an- und ausschalten kann (opt, z. B. "Extra DMG"): an, wenn die Gilde ihr in der Loot-Auswahl
-- einen Namen gegeben hat (NexLootDB.choices.l[KEY]) - so kommt der Schalter ueber den Abgleich, die Companion-App und die
-- Webapp ohne neues Format an. Aeltere Versionen kennen die Stufe nicht.
function NL.RespOn(key)
  local r = RESP_BY_KEY[key]
  if not r then return false end
  if not r.opt then return true end
  local c = NexLootDB and NexLootDB.choices
  local l = type(c) == "table" and type(c.l) == "table" and c.l or {}
  return type(l[key]) == "string" and l[key] ~= ""
end
-- 0.27: Deutsch und Englisch. Die deutschen Texte sind die Schluessel, die englischen stehen in Locale_en.lua.
-- Sprache: wie das Spiel (deDE = Deutsch, sonst Englisch); NexLootDB.lang (Optionen) gilt, sobald die Daten geladen sind.
L_EN = ns.L_EN or {}
L_EN_RULES = ns.L_EN_RULES or {}
NL.lang = (GetLocale and GetLocale() == "deDE") and "de" or "en"
-- T("Text") / T("Text mit %s", wert): Text in der eingestellten Sprache (mit Werten wie bei format)
function T(s, ...)
  if NL.lang == "en" and s ~= nil then s = L_EN[s] or s end
  if select("#", ...) > 0 then return format(s, ...) end
  return s
end
-- Gespeicherte oder empfangene deutsche Texte (Historie, Ergebnisse, Sessions) nur fuer die Anzeige uebersetzen.
-- Die Daten selbst bleiben deutsch: Webapp, Companion-App und aeltere NexLoot-Versionen lesen sie so.
function NL.DT(s)
  if NL.lang ~= "en" or type(s) ~= "string" or s == "" then return s end
  if L_EN[s] then return L_EN[s] end
  for _, r in ipairs(L_EN_RULES) do s = s:gsub(r[1], r[2]) end
  return s
end
-- Texte in Fenstern merken, damit ein Sprachwechsel sie neu setzen kann (nur solange sie noch so dastehen)
NL.texts = {}
function NL.SetT(w, key, ...)
  local t = T(key, ...)
  w:SetText(t)
  if type(key) == "string" then NL.texts[w] = { key = key, n = select("#", ...), shown = t, ... } end
  return t
end
-- zusammengesetzte Texte: fn() baut den Text (wird beim Sprachwechsel neu aufgerufen)
function NL.SetTF(w, fn)
  local t = fn()
  w:SetText(t)
  NL.texts[w] = { fn = fn, shown = t }
  return t
end
function NL.Retext()
  for w, e in pairs(NL.texts) do
    if w:GetText() == e.shown then
      local t
      if e.fn then t = e.fn() else t = T(e.key, unpack(e, 1, e.n)) end
      w:SetText(t)
      e.shown = t
    end
  end
end
-- Beschriftung: Schrift, Text und Position in einem Aufruf (... = Argumente fuer SetPoint)
function NL.Label(parent, font, text, ...)
  local fs = parent:CreateFontString(nil, "OVERLAY", font)
  fs:SetPoint(...)
  NL.SetT(fs, text)
  return fs
end
NL.RESP_DEF = {} -- 0.25: Standard-Namen und -Farben (die Gilde kann sie aendern: NexLootDB.choices)
for _, r in ipairs(RESPONSES) do NL.RESP_DEF[r.key] = { label = r.label, color = r.color } end
NL.DECAY_HOUR, NL.DECAY_MIN = 5, 30 -- Uhrzeit des Coin-Verfalls (0.24: Mittwoch 5:30, wie die Datenbank)
NL.rankOf, NL.rankNames, NL.queued = {}, {}, {} -- Name -> Gildenrang, Rang -> Name, Items vor dem Session-Start
NL.queuedOwner = {} -- 0.51: Item-ID -> wer es in der Tasche hat (eingereihte Items aus dem Loot-Tracker)
NL.guildOnline = {} -- 0.23: wer aus der Gilde gerade online ist (Ersatzbank)
NL.rawName = {} -- 0.30: Name, wie ihn die Gildenliste schreibt ("Vorname-Nachname"; zum Einladen)
NL.versions, NL.classOf, NL.wq, NL.tradeLeft, NL.warned, NL.seen = {}, {}, {}, {}, {}, {} -- Versionen, Klassen, Fluestern, Handelszeit

---------------------------------------------------------------
-- Namen in WoW Forever
--  * Jeder Charakter hat Vor- und Nachnamen ("Anna Smith"); der Vorname allein
--    ist NICHT eindeutig ("Anna Smith" und "Anna Berg" sind zwei Spieler).
--  * Addon-Nachrichten kommen mit "Vorname Nachname" als Absender an,
--    UnitName()/UnitFullName() liefern Vorname und Nachname getrennt.
--  NexLoot verwendet deshalb ueberall den vollen Namen "Vorname Nachname".
---------------------------------------------------------------
function Plain(v) -- "Secret Values" (Kampf in Instanzen) nicht anfassen
  if v == nil then return nil end
  if issecretvalue and issecretvalue(v) then return nil end
  return v
end

-- Beliebige Schreibweise -> "Vorname Nachname" ("Anna-Smith", "Anna Smith-Realm", ...)
function Canon(n)
  n = Plain(n)
  if not n then return nil end
  n = tostring(n):gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s+", " ")
  local base = n:match("^(%S+ %S+)%-")
  if base then return base end
  if not n:find(" ", 1, true) then n = n:gsub("%-", " ", 1) end
  return n
end
short = Canon

-- Voller Name einer Einheit ("player", "raid3", "party1")
function UnitKey(unit)
  local first, second = UnitName(unit)
  first, second = Plain(first), Plain(second)
  if not first or first == "" or first == UNKNOWNOBJECT or first == "Unknown" then return nil end
  if second and second ~= "" then return first .. " " .. second end
  local full = GetUnitName and Plain(GetUnitName(unit, true))
  if full and full ~= "" then return Canon(full) end
  return first
end

-- Eigener voller Name
UpdateME = function()
  local function PlayerKey()
    local first, second
    if UnitFullName then first, second = UnitFullName("player") end
    first, second = Plain(first), Plain(second)
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()
    if first and first ~= "" and first ~= UNKNOWNOBJECT and first ~= "Unknown"
       and second and second ~= "" and second ~= realm then
      return first .. " " .. second
    end
    return UnitKey("player")
  end
  local k = PlayerKey()
  if k then ME = k end
end
function say(text)
  if NL.quiet then return end -- (0.62.11: eine Nachricht wird nur noch einmal angewendet, siehe NL.SnapEnd)
  print("|cff66ccffNexLoot:|r " .. T(text))
end

-- Item-Namen merken (nur lokal; die Companion-App braucht sie fuer Webapp und Discord-Posts)
function RememberItem(id)
  if not (id and NexLootDB) then return end
  NexLootDB.items = NexLootDB.items or {}
  if NexLootDB.items[id] then return end
  local name, _, quality = GetInfo(id)
  if name and name ~= "" then NexLootDB.items[id] = { n = name, q = quality } end
end

-- Steht der Spieler auf der Liste ALWAYS_ALLOWED?
IsAlwaysAllowed = nil
do
  local function NormName(n) return (tostring(n or ""):lower():gsub("[%s%-']", "")) end
  local ALLOWED = {}
  for _, n in ipairs(ALWAYS_ALLOWED) do ALLOWED[NormName(n)] = true end
  IsAlwaysAllowed = function(name)
    local k = Canon(name)
    if not (k ~= nil and k ~= "" and ALLOWED[NormName(k)] == true) then return false end
    -- 0.23: nur fuer Mitglieder der eigenen Gilde (fuer andere Gilden mit dem Addon gilt das nicht)
    return k == ME or NL.rankOf[k] ~= nil
  end
end

---------------------------------------------------------------
-- Datenbank (wird an alle synchronisiert)
--   NexLootDB.coins   = { [Name] = Anzahl }
--   NexLootDB.history = { {t=, name=, id=, cost=, key=}, ... }  (alt -> neu)
--   NexLootDB.rev     = Versionsnummer
---------------------------------------------------------------
function Coins(name)
  if TEST.on and TEST.coins[name] then return TEST.coins[name] end
  return (NexLootDB and NexLootDB.coins[name]) or 0
end

function ApplyOp(op)
  local t = { strsplit(",", op) }
  local db = NexLootDB
  if t[1] == "B" and t[2] and tonumber(t[3]) then
    local v = math.floor(tonumber(t[3])) -- Minus nur durch Eingabe von Hand (Verfall/Gewinn bleiben >= 0)
    db.coins[t[2]] = v
  elseif t[1] == "H" and tonumber(t[2]) and t[3] and tonumber(t[4]) and tonumber(t[5]) and t[6] then
    if t[6] == "V" and NL.HasDecayAt(tonumber(t[2])) then return end -- denselben Verfall nicht doppelt eintragen
    db.history[#db.history + 1] = {
      t = tonumber(t[2]), name = t[3], id = tonumber(t[4]), cost = tonumber(t[5]), key = t[6], s = tonumber(t[7]),
      why = (t[8] and t[8] ~= "") and t[8] or nil,
    }
    -- 0.65.0: ein alter Eintrag (in der Webapp geaendert) kommt an die Stelle, an die er nach der Zeit gehoert - eine neue Vergabe immer ans Ende
    local v, at = db.history[#db.history - 1], tonumber(t[2])
    if v and time() - at > 600 and (v.t or 0) - at > 600 then NL.HistInsert(table.remove(db.history)) end
  elseif t[1] == "HX" then -- 0.65.1: eine der letzten Vergaben noch einmal (NL.WithLast)
    NL.HistMissing(t)
  elseif t[1] == "RX" and tonumber(t[2]) and t[4] then -- 0.65.1: zurueckgenommene Vergabe noch einmal: RX,<Zeit>,<Name>,<Item>
    local key = t[2] .. "," .. t[3] .. "," .. t[4]
    local i = math.abs(time() - tonumber(t[2])) < 12 * 3600 and NL.HistKeyFind(key)
    if i then NL.histGone[key] = true; table.remove(db.history, i) end
  elseif t[1] == "Q" then -- 0.23: Wipe-Passwort (nur vom Gildenmeister): Q,<Stand>,<Pruefsumme>,<Name>,<Zeit>
    NL.ApplyWipePw(t)
  elseif t[1] == "K" then -- 0.25: Namen und Farben der Auswahl (aeltere Versionen ignorieren "K")
    NL.ApplyChoicesOp(t)
  elseif t[1] == "P" then -- 0.22: wer hat "Coins fuer die Gruppe" bekommen? P,<zeit>,<kosten>,<Name/Name/...>
    NL.AttachPlayers(db.history, t)
  elseif t[1] == "S" then
    NL.ApplySessionOp(t)
  elseif t[1] == "SM" then -- 0.50: wer bei einer Session dabei war (Council.lua)
    NL.ApplyMemberOp(t)
  elseif t[1] == "J" then -- 0.50: Beitritt zur Gilde - Anwesenheit ab da (Council.lua)
    NL.ApplyJoinOp(t)
  elseif t[1] == "AF" then -- 0.50: Anwesenheit von Hand geaendert
    NL.ApplyFixOp(t)
  elseif t[1] == "MV" then -- 0.50: Reroll - alter Charakter zaehlt fuer den neuen
    NL.ApplyMoveOp(t)
  elseif t[1] == "RT" then -- 0.65.0: Text beim Bereitschaftscheck (ConsReady.lua)
    NL.ApplyRcText(t)
  elseif t[1] == "R" and tonumber(t[2]) then
    local i = NL.HistFind(tonumber(t[2]), tonumber(t[3]), t[4], tonumber(t[5])) -- 0.62.11: genau der gemeinte Eintrag
    if tonumber(t[3]) then NL.histGone[t[3] .. "," .. tostring(t[4]) .. "," .. tostring(t[5])] = true end
    if i then NL.histGone[NL.HistKey(db.history[i])] = true; table.remove(db.history, i) end
  elseif t[1] == "X" then -- 0.66.0: Session geloescht (Marker, Coins.lua). Aeltere Versionen kennen "X" nur aus dem Abgleich (NL.SendMerge)
    NL.TakeWipe(NL.ParseWipe(t))
    NL.PruneWipedSessions()
  elseif t[1] == "W" and tonumber(t[2]) then
    db.lastDecay = math.max(db.lastDecay or 0, tonumber(t[2])) -- nie zurueck (sonst kaeme der Verfall ein zweites Mal)
  end
end

function Chunks(ops)
  local list, chunk = {}, ""
  for _, op in ipairs(ops) do
    if chunk ~= "" and #chunk + #op + 1 > 200 then
      list[#list + 1] = chunk
      chunk = ""
    end
    chunk = (chunk == "") and op or (chunk .. ";" .. op)
  end
  if chunk ~= "" then list[#list + 1] = chunk end
  return list
end

---------------------------------------------------------------
-- Kommunikation
---------------------------------------------------------------
function GroupChannel()
  local inst = LE_PARTY_CATEGORY_INSTANCE
    or (Enum and Enum.PartyCategory and Enum.PartyCategory.Instance)
  if inst and IsInGroup(inst) then return "INSTANCE_CHAT" end
  if IsInRaid() then return "RAID" end
  if IsInGroup() then return "PARTY" end
end

-- WoW erlaubt pro Prefix 10 Nachrichten am Stueck, danach 1 pro Sekunde.
-- Gedrosselte Nachrichten bleiben in der Warteschlange und werden spaeter erneut gesendet.
-- queue = Loot/Coins (eilig), midQueue = Wiederherstellung nach Disconnect, lowQueue = Datenbank-Abgleich
queue, midQueue, lowQueue, ticker = {}, {}, {}, nil
SAMR = Enum and Enum.SendAddonMessageResult
RETRY = {
  [(SAMR and SAMR.AddonMessageThrottle) or 3] = true,
  [(SAMR and SAMR.ChannelThrottle) or 8] = true,
  [(SAMR and SAMR.AddOnMessageLockdown) or 11] = true,
}
pauseUntil = 0
LOCKDOWN = (SAMR and SAMR.AddOnMessageLockdown) or 11 -- 0.60.1
function Pump()
  local group = GroupChannel()
  if not group then -- nicht (mehr) in einer Gruppe: Gruppen-Nachrichten verwerfen, Gilden-Nachrichten bleiben
    for _, q in ipairs({ queue, midQueue, lowQueue }) do
      for i = #q, 1, -1 do if not q[i].ch then table.remove(q, i) end end
    end
  end
  if GetTime() >= pauseUntil then
    local q = (#queue > 0) and queue or ((#midQueue > 0) and midQueue or lowQueue) -- Loot hat immer Vorrang
    -- 0.54.2: waehrend der Abstimmung wartet der Datenabgleich - WoW laesst pro Addon nur 10 Nachrichten am Stueck durch,
    -- danach 1 pro Sekunde; die Antworten (BiS, Upgrade ...) sollen nicht dahinter warten
    if q == lowQueue and NL.VoteOpen and NL.VoteOpen() then q = {} end
    local m = q[1]
    if m then
      if m.build then -- 0.60.1: Text erst jetzt bauen (z. B. „seit dem Pull“ stimmt dann auch nach einer Wartezeit)
        local ok, s = pcall(m.build)
        if ok and type(s) == "string" and #s <= 255 then m.msg = s end
        if ok and s == false then table.remove(q, 1) return end -- 0.62.11: ueberholt (z. B. Stand einer beendeten Session) - weglassen
      end
      local res = C_ChatInfo.SendAddonMessage(PREFIX, m.msg, m.ch or group)
      -- 0.60.1: Sperre im Bosskampf (AddOnMessageLockdown) zaehlt nicht als Versuch - abwarten (hoechstens 15 Minuten) statt die
      -- Nachricht nach 2 Minuten wegzuwerfen
      if res == LOCKDOWN then m.lock = (m.lock or 0) + 1 else m.tries = m.tries + 1 end
      if (RETRY[res] or res == false) and m.tries < 120 and (m.lock or 0) < 900 then
        pauseUntil = GetTime() + 1
      else
        table.remove(q, 1)
      end
    end
  end
  if #queue == 0 and #midQueue == 0 and #lowQueue == 0 and ticker then
    ticker:Cancel()
    ticker = nil
  end
end

-- low = true: Datenbank-Abgleich (darf warten), low = "mid": Wiederherstellung nach Disconnect
-- ch = "GUILD": an die Gilde statt an die Gruppe (Abgleich ohne Gruppe)
-- build (0.60.1): Funktion, die den Text beim Senden neu baut (msg ist dann nur der erste Stand)
-- who, n (0.66.0): Teil eines Abgleichs fuer diesen Spieler aus n Nachrichten - so laesst sich der Rest wieder herausnehmen, und kurze ueberholen lange
function Send(msg, low, ch, build, who, n)
  if type(msg) ~= "string" or #msg > 255 then return end -- 0.60: WoW nimmt hoechstens 255 Zeichen - eine laengere Nachricht nicht in die Warteschlange
  if not ch and not GroupChannel() then
    OnAddonMsg(PREFIX, msg, "LOCAL", ME) -- Solo-Test
    return
  end
  local q = (low == "mid") and midQueue or (low and lowQueue or queue)
  q[#q + 1] = { msg = msg, tries = 0, ch = ch, build = build, z = who, n = n }
  if not ticker then
    ticker = C_Timer.NewTicker(0.25, Pump)
    Pump()
  end
end

-- 0.54.2: eilige Nachricht, die eine noch wartende mit demselben Anfang ersetzt (z. B. "RESP\t3\t": umgeklickt - nur die
-- letzte Wahl geht raus). Eine gedrosselte, noch nicht gesendete Nachricht darf auch ersetzt werden.
function SSendLatest(msg, key)
  if TEST.on or not GroupChannel() then return SSend(msg) end
  for _, m in ipairs(queue) do
    if not m.ch and m.msg:sub(1, #key) == key then
      m.msg, m.tries = msg, 0
      return
    end
  end
  Send(msg)
end
function NL.VoteOpen()
  for _, it in pairs(session.items or {}) do if it.state == "vote" then return true end end
  return false
end

-- Session-Nachrichten (Items, Stimmen, Ergebnisse): im Testmodus nur lokal
function SSend(msg)
  if TEST.on then
    OnAddonMsg(PREFIX, msg, "LOCAL", ME)
    return
  end
  Send(msg)
end

-- 0.56.6: Chat senden. WoW Forever hat dafuer C_ChatInfo.SendChatMessage - SendChatMessage gibt es dort nur, wenn im Spiel
-- "loadDeprecationFallbacks" an ist (sonst gab es beim Klick einen Fehler). true = abgeschickt
-- 0.62.11: Im Bosskampf laesst WoW Forever Addons nicht in den Chat schreiben (C_ChatInfo.InChatMessagingLockdown) - die Nachricht (Loot-Ansage,
-- Fluestern wegen der Handelszeit ...) geht dann raus, sobald es wieder geht (hoechstens 15 Minuten spaeter)
function NL.ChatLocked()
  local f = C_ChatInfo and C_ChatInfo.InChatMessagingLockdown
  if not f then return false end
  local ok, v = pcall(f)
  return ok and Plain(v) and true or false
end
NL.chatQ = {}
function NL.ChatFlush()
  if NL.ChatLocked() then C_Timer.After(3, NL.ChatFlush) return end
  local m = table.remove(NL.chatQ, 1)
  if m and GetTime() - m.at < 900 and (m[2] == "WHISPER" or m[2] == "GUILD" or GroupChannel()) then NL.ChatSend(m[1], m[2], m[3], m[4], true) end
  if #NL.chatQ > 0 then C_Timer.After(0.6, NL.ChatFlush) else NL.chatWait = nil end
end
function NL.ChatSend(msg, chatType, lang, target, now)
  local send = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
  if not send then return false end
  if not now and (NL.chatWait or NL.ChatLocked()) then
    if #NL.chatQ < 40 then NL.chatQ[#NL.chatQ + 1] = { msg, chatType, lang, target, at = GetTime() } end
    if not NL.chatWait then NL.chatWait = true; C_Timer.After(3, NL.ChatFlush) end
    return true
  end
  send(msg, chatType, lang, target)
  return true
end
function Announce(text)
  text = T(text)
  if TEST.on then
    say("|cffff6060[Test]|r " .. text)
    return
  end
  local ch = GroupChannel()
  if not (ch and NL.ChatSend(text, ch)) then say(text) end
end

-- Sicherheitsnetz: eine eigene Nachricht mit Zufallswert senden; kommt sie zurueck,
-- steht im Absender genau der Name, unter dem uns die anderen sehen.
idToken, idConfirmed, idSentAt = nil, false, -1000
function SendIdentityCheck()
  if idConfirmed or GetTime() - idSentAt < 60 then return end
  if not (C_ChatInfo and C_ChatInfo.SendAddonMessage) then return end
  local ch = GroupChannel() or ((IsInGuild and IsInGuild()) and "GUILD" or nil)
  if not ch then return end
  idSentAt = GetTime()
  idToken = tostring(math.random(100000, 999999)) .. tostring(math.floor(GetTime() * 1000) % 100000)
  C_ChatInfo.SendAddonMessage(PREFIX, "ID\t" .. idToken, ch)
end

-- Gruppen-Einheiten ("player", "raid1".., "party1"..)
function GroupUnits()
  local units = { "player" }
  if IsInRaid() then
    for i = 1, GetNumGroupMembers() do units[#units + 1] = "raid" .. i end
  elseif IsInGroup() then
    for i = 1, GetNumSubgroupMembers() do units[#units + 1] = "party" .. i end
  end
  return units
end

function IsMe(unit)
  return unit == "player" or (UnitIsUnit and UnitIsUnit(unit, "player")) and true or false
end

-- Einheit eines Gruppenmitglieds anhand des vollen Namens
function UnitOf(key)
  key = Canon(key)
  if not key then return nil end
  if key == ME then return "player" end
  for _, u in ipairs(GroupUnits()) do
    if not IsMe(u) and UnitKey(u) == key then return u end
  end
end

-- Raidleiter/Assistent? (geprueft ueber die Gruppen-Einheit, nicht ueber den Namen)
function CanHost(sender)
  local key = Canon(sender)
  if not IsInGroup() then return key == ME end
  if IsAlwaysAllowed(key) then return true end
  if NL.Has(key, "H") then return true end -- Rang mit Recht "Session leiten"
  local u = UnitOf(key)
  if not u then return false end
  return (UnitIsGroupLeader(u) or UnitIsGroupAssistant(u)) and true or false
end

officers = {}
-- officers = alle mit dem Recht "Verwaltung" (Gildenrang oder einzeln, siehe /nex rechte)
function UpdateOfficers()
  wipe(officers)
  wipe(NL.rankOf)
  wipe(NL.guildOnline)
  NL.gm = nil
  if not (IsInGuild and IsInGuild() and GetNumGuildMembers and GetGuildRosterInfo) then return end
  for i = 1, GetNumGuildMembers() do
    local name, rankName, rankIndex, _, _, _, _, _, online, _, classFile = GetGuildRosterInfo(i)
    local k = name and Canon(name)
    if k and classFile and classFile ~= "" then
      NL.classOf[k] = classFile
      if NexLootDB and NexLootDB.classes then NexLootDB.classes[k] = classFile end
    end
    if k then NL.guildOnline[k], NL.rawName[k] = online and true or nil, Plain(name) end
    if k and rankIndex then
      NL.rankOf[k] = rankIndex
      if rankName and rankName ~= "" then NL.rankNames[rankIndex] = rankName end
      if rankIndex == 0 then NL.gm = k end
      if NL.RankFlags(rankIndex):find("E", 1, true) then officers[k] = true end
    end
  end
  local pu = NexLootDB and NexLootDB.perm and NexLootDB.perm.u -- 0.26: einzelne Spieler
  if type(pu) == "table" then for n, f in pairs(pu) do if type(f) == "string" and f:find("E", 1, true) then officers[n] = true end end end
  if NL.pendingQ and next(NL.rankOf) then -- 0.23: Wipe-Passwort kam, bevor die Gildenliste geladen war
    local q = NL.pendingQ
    NL.pendingQ = nil
    NL.ApplyWipePw(q)
  end
  if NL.pendingK and next(NL.rankOf) then -- 0.25: Auswahl-Namen kamen, bevor die Gildenliste geladen war
    local k = NL.pendingK
    NL.pendingK = nil
    NL.ApplyChoicesOp(k)
  end
  if NL.pendingPerm and next(NL.rankOf) then -- Rechte kamen, bevor die Gildenliste geladen war
    local p = NL.pendingPerm
    NL.pendingPerm = nil
    for _, x in pairs(p) do NL.ReceivePerm(x[1], x[2], x[3], x[4], x[5], x[6]) end -- (0.64.1: von jedem Absender die letzte)
  end
  if NL.consUsePend and next(NL.rankOf) then -- 0.61.1: NexLoot im Raid an/aus (CR) kam, bevor die Gildenliste geladen war
    local p = NL.consUsePend
    NL.consUsePend = nil
    for who, x in pairs(p) do
      if type(x) == "table" and time() - (tonumber(x.at) or 0) < 900 and NL.ConsOnUse then pcall(NL.ConsOnUse, who, false, x.msg) end
    end
  end
end

function RequestGuildRoster()
  if not (IsInGuild and IsInGuild()) then return end
  if C_GuildInfo and C_GuildInfo.GuildRoster then
    C_GuildInfo.GuildRoster()
  elseif GuildRoster then
    GuildRoster()
  end
end

-- Darf dieser Spieler Coins/Historie aendern? (Recht "Verwaltung": Rang oder einzeln, 0.26)
function CanEditDB(name)
  if IsAlwaysAllowed(name) then return true end
  if not RESTRICT_TO_OFFICERS then return true end
  name = Canon(name)
  if name == ME and IsGuildLeader and IsGuildLeader() then return true end
  return (officers[name] or (NL.UserHas and NL.UserHas(name, "E"))) and true or false
end

function Roster()
  local set = { [ME] = true }
  if TEST.on then -- im Testmodus: nur du + Testspieler
    for _, pl in ipairs(TEST.players) do set[pl.name] = true end
    return set
  end
  for _, u in ipairs(GroupUnits()) do
    local k = IsMe(u) and ME or UnitKey(u)
    if k then set[k] = true end
  end
  return set
end

-- Getippten Namen einem bekannten Spieler zuordnen:
-- "anna smith" / "Anna-Smith" -> "Anna Smith", "Anna" -> "Anna Smith" (wenn eindeutig)

function ResolveName(input)
  local function KnownNames()
    local set = Roster()
    for n in pairs(NexLootDB.coins) do set[n] = true end
    for n in pairs(officers) do set[n] = true end
    if IsInGuild and IsInGuild() and GetNumGuildMembers and GetGuildRosterInfo then
      for i = 1, GetNumGuildMembers() do
        local n = Canon((GetGuildRosterInfo(i)))
        if n then set[n] = true end
      end
    end
    return set
  end
  local n = Canon(input)
  if not n or n == "" then return nil, T("Name fehlt.") end
  local low, known = n:lower(), KnownNames()
  for k in pairs(known) do
    if k:lower() == low then return k end
  end
  if not n:find(" ", 1, true) then
    local hits = {}
    for k in pairs(known) do
      if (k:lower():match("^(%S+)")) == low then hits[#hits + 1] = k end
    end
    table.sort(hits)
    if #hits == 1 then return hits[1] end
    if #hits > 1 then
      return nil, T("'%s' ist nicht eindeutig (%s) - bitte Vor- und Nachnamen angeben.", n, table.concat(hits, ", "))
    end
    return nil, T("Spieler '%s' unbekannt - bitte Vor- und Nachnamen angeben (z. B. Anna Smith).", n)
  end
  return (n:gsub("(%S)(%S*)", function(a, b) return a:upper() .. b:lower() end))
end

---------------------------------------------------------------
-- 0.62.11: Zwei tragen gleichzeitig etwas ein (z. B. der Host teilt zu, ein Offizier ausserhalb des Raids meldet einen Beitritt): beide
-- Aenderungen haben dieselbe Nummer (rev). Bisher galt bei jedem nur die, die zuerst ankam - in einem Teil der Datenbanken fehlte dann ein
-- Item. Jetzt merkt sich NexLoot die letzten Aenderungen mit Text und ergaenzt, was fehlt (MergeD). Jede Aenderung kommt ueber die Gruppe
-- und die Gilde - derselbe Text ist nur die zweite Kopie.
-- Geloescht wird mit "R,<Nr.>,<Zeit>,<Name>,<Item>": die Nummer allein (aeltere Versionen) traf nach so etwas den falschen Eintrag.
---------------------------------------------------------------
NL.dlog, NL.dAlt, NL.histGone = {}, {}, {}
function NL.HistKey(h) return format("%s,%s,%s", tostring(h.t), tostring(h.name), tostring(h.id)) end
-- Eintrag an die Stelle, an die er nach der Zeit gehoert (bei allen dieselbe Reihenfolge)
function NL.HistLess(a, b)
  if a.t ~= b.t then return (a.t or 0) < (b.t or 0) end
  if a.name ~= b.name then return tostring(a.name) < tostring(b.name) end
  return (a.id or 0) < (b.id or 0)
end
function NL.HistInsert(e)
  local h = NexLootDB.history
  local p = #h
  while p >= 1 and NL.HistLess(e, h[p]) do p = p - 1 end
  table.insert(h, p + 1, e)
end
function NL.HistRemOp(i)
  local h = NexLootDB.history[i]
  if not h then return "R," .. i end
  return format("R,%d,%d,%s,%d", i, h.t or 0, h.name or "", h.id or 0)
end
function NL.HistFind(i, t, name, id)
  local h = NexLootDB.history
  if not (t and name and id) then return h[i] and i or nil end
  local function Is(x) return x and x.t == t and x.name == name and x.id == id end
  if Is(h[i]) then return i end
  for k = #h, 1, -1 do if Is(h[k]) then return k end end
  return nil
end
function NL.LogD(rev, text)
  NL.dlog[rev] = NL.dlog[rev] or {}
  NL.dlog[rev][text or ""] = true
  NL.dlog[rev - 300] = nil
end
-- sure: wir kennen eine andere Aenderung mit derselben Nummer. Sonst (gerade eingeloggt oder ganzen Stand geholt) koennte es auch eine
-- spaete Kopie von etwas sein, das wir schon haben und das seitdem geloescht wurde: dann nur, was juenger ist als unser Stand (dbBase)
NL.dbBase = 0
function NL.MergeOp(op, sure)
  local t = { strsplit(",", op) }
  if t[1] == "H" then
    local at, name, id = tonumber(t[2]), t[3], tonumber(t[4])
    if not (at and name and id) or NL.histGone[t[2] .. "," .. name .. "," .. t[4]] or NL.HistFind(0, at, name, id) then return end
    if not sure and at <= NL.dbBase then return end
    local n = #NexLootDB.history
    ApplyOp(op)
    if #NexLootDB.history > n then NL.HistInsert(table.remove(NexLootDB.history)) end
  elseif t[1] == "R" then
    if tonumber(t[3]) then ApplyOp(op) end
  elseif t[1] ~= "B" then
    ApplyOp(op) -- (Beitritte, Sessions, Teilnehmer ...: doppelt schadet nicht, der neuere Stand gewinnt)
  end
end
function NL.MergeD(rev, text)
  local l = NL.dlog[rev]
  if l and l[text or ""] then return end
  NL.LogD(rev, text)
  for op in string.gmatch(text or "", "[^;]+") do NL.MergeOp(op, l ~= nil) end
end

-- Ganzen Stand uebernehmen (SE), wenn er neuer ist. 0.62.11:
--  * die eigenen Eintraege der letzten 10 Minuten kommen danach wieder dazu (bisher gingen sie verloren, wenn der Absender sie nicht kannte)
--  * ist unsere Nummer waehrend des Abgleichs genauso hoch geworden (selbst etwas eingetragen, oder die naechste Aenderung kam an),
--    fehlte bisher fuer immer, was die anderen in unserer Abwesenheit eingetragen hatten. Jetzt wird es ergaenzt.
NL.ownD, NL.reqRev, NL.reqAt = {}, nil, 0
function NL.TakeSync(p)
  local db, now = NexLootDB, time()
  local own = {}
  for _, o in ipairs(NL.ownD) do if now - o.at < 600 then own[#own + 1] = o end end
  local behind, asked = p.newer, NL.reqRev and p.rev > NL.reqRev and now - NL.reqAt < 900
  if asked then for _, o in ipairs(own) do if o.at >= NL.reqAt then behind = true end end end
  if p.force or p.rev > db.rev then
    db.coins, db.history = p.coins, p.hist
    db.rev = p.rev
    NL.zReq, NL.zIn = nil, {} -- 0.66.0: eine Antwort, die noch unterwegs ist, passt nicht mehr
    if p.decay and p.decay > 0 then db.lastDecay = math.max(db.lastDecay or 0, p.decay) end
    NL.dlog, NL.dbBase, NL.reqRev = {}, p.at or now, nil
    if p.force then NL.ownD, seenRev = {}, p.rev return end
    for _, o in ipairs(own) do for op in o.text:gmatch("[^;]+") do NL.MergeOp(op, true) end end
  elseif behind or asked then
    local has, mine = {}, {}
    for _, x in ipairs(p.hist) do has[NL.HistKey(x)] = true end
    for i = behind and #db.history or 0, 1, -1 do -- aus der Zeit vor dem Einloggen und dort nicht mehr dabei: inzwischen geloescht
      local x = db.history[i]
      if (x.t or 0) <= NL.dbBase and not has[NL.HistKey(x)] then table.remove(db.history, i) end
    end
    for _, x in ipairs(db.history) do mine[NL.HistKey(x)] = true end
    for _, x in ipairs(p.hist) do
      local k = NL.HistKey(x)
      if not NL.histGone[k] and not mine[k] then mine[k] = true; NL.HistInsert(x) end
    end
    NL.reqRev = nil
  end
end

-- 0.65.1: Mit jeder Vergabe gehen die letzten der Session noch einmal mit, soweit Platz ist, am Ende der Session die letzten sechs (HX: eintragen, wenn
-- sie fehlen). Davor, was wir zuletzt zurueckgenommen haben (RX: entfernen, wenn es noch da ist).
-- Ging eine Nachricht verloren (Verbindung weg, Ladebildschirm) und hat gleichzeitig der andere Raid etwas vergeben, fehlte der Eintrag sonst
-- fuer immer: beide hatten danach dieselbe Stand-Nummer, und niemand fragte mehr nach.
NL.ownR = {}
function NL.WithLast(chunks, ops)
  local sid, has, n, fin, now = nil, {}, #chunks, false, time()
  for _, op in ipairs(ops) do
    local t = { strsplit(",", op) }
    if t[1] == "H" then sid = tonumber(t[7]) or sid; has[t[2] .. "," .. tostring(t[3]) .. "," .. tostring(t[4])] = true
    elseif t[1] == "S" then sid, fin = tonumber(t[2]) or sid, true
    elseif t[1] == "R" and tonumber(t[3]) and t[5] then
      local key = t[3] .. "," .. t[4] .. "," .. t[5]
      has[key] = true
      table.insert(NL.ownR, { key = key, at = now })
      if #NL.ownR > 10 then table.remove(NL.ownR, 1) end
    end
  end
  if not sid or n == 0 then return chunks end
  local function Add(op) -- false: kein Platz mehr
    if #chunks[n] + #op + 1 <= 240 then chunks[n] = chunks[n] .. ";" .. op
    elseif fin then n = n + 1; chunks[n] = op
    else return false end
    return true
  end
  local h, k, r = NexLootDB.history, 0, 0
  for i = #NL.ownR, 1, -1 do
    local x = NL.ownR[i]
    if r >= (fin and 4 or 2) or now - x.at > 6 * 3600 then break end
    if not has[x.key] and not NL.HistKeyFind(x.key) then
      if not Add("RX," .. x.key) then return chunks end
      r = r + 1
    end
  end
  for i = #h, 1, -1 do
    local x = h[i]
    if k >= (fin and 6 or 3) or now - (x.t or 0) > 6 * 3600 then break end
    if x.s == sid and not has[NL.HistKey(x)] then
      if not Add("HX" .. NL.HistOp(x.t, x.name, x.id, x.cost, x.key, x.s, x.why):sub(2)) then break end
      k = k + 1
    end
  end
  return chunks
end
function NL.HistKeyFind(key)
  local t, name, id = strsplit(",", key)
  return NL.HistFind(0, tonumber(t), name, tonumber(id))
end
function NL.HistMissing(t) -- HX,... (wie H): nur eintragen, wenn es fehlt und nicht geloescht wurde
  local at, name, id, cost = tonumber(t[2]), t[3], tonumber(t[4]), tonumber(t[5])
  if not (at and name and name ~= "" and id and cost and t[6]) or math.abs(time() - at) > 12 * 3600 then return end
  if NL.histGone[t[2] .. "," .. name .. "," .. t[4]] or NL.HistFind(0, at, name, id) then return end
  NL.HistInsert({ t = at, name = name, id = id, cost = cost, key = t[6], s = tonumber(t[7]), why = (t[8] and t[8] ~= "") and t[8] or nil })
end

function Commit(ops)
  if TEST.on then -- Testmodus: nur Test-Coins aendern, nichts speichern oder senden
    for _, op in ipairs(ops) do
      local t = { strsplit(",", op) }
      if t[1] == "B" and tonumber(t[3]) then TEST.coins[t[2]] = tonumber(t[3]) end
    end
    Refresh()
    RefreshVote()
    return
  end
  for _, op in ipairs(ops) do ApplyOp(op) end
  local guild = IsInGuild and IsInGuild()
  for _, chunk in ipairs(NL.WithLast(Chunks(ops), ops)) do
    NexLootDB.rev = NexLootDB.rev + 1
    seenRev = math.max(seenRev, NexLootDB.rev)
    NL.LogD(NexLootDB.rev, chunk) -- 0.62.11
    NL.ownD[#NL.ownD + 1] = { at = time(), text = chunk }
    if #NL.ownD > 60 then table.remove(NL.ownD, 1) end
    local msg = format("D\t%d\t%s", NexLootDB.rev, chunk)
    if GroupChannel() or not guild then Send(msg) end -- an die Gruppe (allein: nur lokal)
    -- und an die ganze Gilde, damit alle Online-Spieler aktuell bleiben. 0.65.1: mittlere Warteschlange - in der hinteren wartete die Vergabe, solange
    -- noch eine Abstimmung lief. Laufen zwei Raids gleichzeitig, fehlte sie dann manchmal jemandem, der dazwischen eingeloggt hat.
    if guild then Send(msg, "mid", "GUILD") end
  end
  if next(dBuffer) then DrainBuffer() end -- 0.66.0: war gerade eine Luecke, kommt jetzt dazu, was danach schon da war (sonst blieb es liegen)
  RefreshDB()
  Refresh()
end

-- Der ganze Stand: seit 0.66.0 nur noch fuer aeltere Versionen und nach dem Loeschen von Daten (sonst siehe NL.ZStart)
-- ch = "GUILD" + target: gezielter Abgleich ueber die Gilde (nur target uebernimmt ihn)
NL.syncSentTo = {} -- 0.22: gezielter Abgleich (ueber die Gilde) an wen, wann
function FullSync(force, ch, target)
  target = (target and target ~= "") and Canon(target) or nil
  if target then
    NL.syncSentTo[target] = GetTime()
    Send(format("ZA\t%d\t%s", NexLootDB.rev, target), nil, ch, nil, target) -- 0.66.0: die anderen Offiziere muessen nicht auch noch
  else lastFullSync = GetTime() end
  local db = NexLootDB
  local ops = {}
  for n, c in pairs(db.coins) do ops[#ops + 1] = format("B,%s,%d", n, c) end
  for _, h in ipairs(db.history) do
    ops[#ops + 1] = NL.HistOp(h.t, h.name, h.id, h.cost, h.key, h.s, h.why)
    if type(h.p) == "table" and #h.p > 0 then for _, op in ipairs(NL.PlayerOps(h.t, h.cost, h.p)) do ops[#ops + 1] = op end end
  end
  ops[#ops + 1] = format("W,%d", db.lastDecay or 0)
  for _, m in ipairs(NL.Wipes()) do ops[#ops + 1] = NL.WipeOp(m) end -- 0.20 (aeltere Versionen ignorieren "X")
  if type(db.wpw) == "table" and db.wpw.h then ops[#ops + 1] = NL.WipePwOp(db.wpw) end -- 0.23
  if type(db.choices) == "table" and tonumber(db.choices.rev) then ops[#ops + 1] = NL.ChoicesOp(db.choices) end -- 0.25
  for _, op in ipairs(NL.SessionOps()) do ops[#ops + 1] = op end
  for _, op in ipairs(NL.AllMemberOps()) do ops[#ops + 1] = op end -- 0.50: Anwesenheit
  for _, op in ipairs(NL.AllJoinOps()) do ops[#ops + 1] = op end -- 0.50: Beitritte
  for _, op in ipairs(NL.AllMoveOps()) do ops[#ops + 1] = op end -- 0.50: Rerolls
  ops[#ops + 1] = NL.RcTextOp() -- 0.65.0: Text beim Bereitschaftscheck (nil: keiner)
  local chunks = Chunks(ops)
  NL.SendPerm(ch)
  Send(format("SB\t%d\t%d\t%d\t%s", db.rev, force and 1 or 0, #chunks, target or ""), true, ch, nil, target, #chunks)
  for i, chunk in ipairs(chunks) do
    Send(format("SD\t%d\t%s", i, chunk), true, ch, nil, target, #chunks)
  end
  Send(format("SE\t%d", db.rev), true, ch, nil, target, #chunks)
end

-- Aenderungen (D), die vor einem laufenden Abgleich ankommen, merken statt verwerfen
dBuffer, dBufferCount = {}, 0
function DrainBuffer()
  -- 0.65.1: was waehrend des Abgleichs ankam und laut Nummer schon drin sein muesste, nicht wegwerfen, sondern ergaenzen, was fehlt: Der
  -- Absender des Abgleichs hat vielleicht selbst etwas verpasst
  local old = {}
  for r in pairs(dBuffer) do if r <= NexLootDB.rev then old[#old + 1] = r end end
  table.sort(old)
  for _, r in ipairs(old) do
    local l = NL.dAlt[r] or {}
    table.insert(l, 1, dBuffer[r])
    dBuffer[r], NL.dAlt[r] = nil, nil
    dBufferCount = dBufferCount - 1
    for _, x in ipairs(l) do NL.MergeD(r, x) end
  end
  while dBuffer[NexLootDB.rev + 1] do
    local r = NexLootDB.rev + 1
    for op in string.gmatch(dBuffer[r], "[^;]+") do ApplyOp(op) end
    NL.LogD(r, dBuffer[r]) -- 0.62.11
    dBuffer[r] = nil
    dBufferCount = dBufferCount - 1
    NexLootDB.rev = r
    for _, x in ipairs(NL.dAlt[r] or {}) do NL.MergeD(r, x) end
    NL.dAlt[r] = nil
  end
end

lastReq = 0
-- Wo fragen: in der Gilde, ausserhalb einer Gilde in der Gruppe. Haben alle Offiziere, die online sind, noch eine aeltere Version, in der Gruppe auch dort
-- (die schicken alles, und so bekommen es alle zusammen). 0.66.0: bisher in einer Gruppe immer dort - war kein Offizier dabei, kam nichts.
function NL.SyncChannel()
  local guild = (IsInGuild and IsInGuild()) and "GUILD" or nil
  if not guild or not IsInGroup() or NL.NewOfficer() then return guild end
  for n in pairs(Roster()) do if n ~= ME and CanEditDB(n) then return nil end end
  return guild
end
function RequestSync()
  local ch = NL.SyncChannel()
  if not ch and not IsInGroup() then return end
  if GetTime() - lastReq < 60 or NL.Syncing() then return end
  if ch and not next(NL.rankOf) and (NL.reqWait or 0) < 5 then -- die Gildenliste ist noch nicht da: wir wuessten nicht, wer Offizier ist
    NL.reqWait = (NL.reqWait or 0) + 1
    C_Timer.After(3, RequestSync)
    return
  end
  for _, m in ipairs(lowQueue) do if m.msg:sub(1, 4) == "REQ\t" then return end end -- (die letzte Frage ist noch nicht einmal raus)
  lastReq = GetTime()
  local first = NL.loginRev ~= nil -- (gerade eingeloggt)
  -- 0.62.11 (siehe NL.TakeSync): die erste Anfrage nach dem Einloggen nennt den Stand vom Einloggen - auch wenn wir seitdem schon selbst
  -- etwas eingetragen haben (sonst saehe es so aus, als waeren wir auf dem neuesten Stand)
  local base, at = NexLootDB.rev, time()
  if NL.loginRev and NL.loginRev < base then base, at = NL.loginRev, NL.dbLogin or at end
  NL.loginRev = nil
  if NL.gap and NL.gap <= base then base, at = NL.gap, NL.gapAt end -- 0.66.0
  if not NL.reqRev or time() - NL.reqAt > 900 then NL.reqRev, NL.reqAt = base, at end
  local z = { id = NL.ZEnc(math.random(0, 16777212)):sub(2), base = base, first = first, gap = NL.gap ~= nil } -- 0.66.0: mit Pruefsummen, was wir schon haben
  NL.zReq = z
  Send("REQ\t" .. base .. "\t" .. NL.PermRev(), true, ch, function() return NL.ZReqText(z) end)
end

---------------------------------------------------------------
-- 0.66.0: Abgleich nur mit dem, was fehlt. Bisher bekam jeder, der etwas verpasst hatte, den ganzen Stand: Anfang 2027 rund 85 Nachrichten, nach
-- einem halben Jahr waeren es ueber 700 gewesen - und WoW laesst von jedem Spieler nur eine je Sekunde durch.
--   Jeder Eintrag (Vergabe, Beitritt, Session ...) hat eine Pruefsumme, 4 Zeichen. Nach dem Alter liegen die Eintraege in Faechern (NL.Z_AGE), je Fach
--   zaehlt die Summe. Ist sie gleich, ist das ganze Fach gleich. Sonst fragt der Offizier nach den einzelnen Pruefsummen und schickt den Rest.
--   Die erste Anfrage nach dem Einloggen beantwortet auch, wer dieselbe Nummer hat und trotzdem etwas anderes (NL.OnSyncReq: same): Sessions,
--   Beitritte, Marker. Das fehlt sonst, wenn zwei gleichzeitig etwas eintragen und eine Nachricht verloren geht. An der Historie aendert das nichts.
--     REQ  <Stand> <Stand der Rechte> <Summen>              Anfrage (aeltere Versionen ueberlesen das letzte Feld und schicken alles)
--     SB   <Stand> 0 0 <wer>                                 "das mache ich" an die anderen Offiziere (auch aeltere verstehen es)
--     ZQ   <Kennung> <wer> <Faecher>                         Rueckfrage: was hast du in diesen Faechern?
--     ZK   <Kennung> <Nr> <Anzahl> <Pruefsummen>             die Antwort
--     ZB   <Kennung> <wer> <Stand> <Anzahl ZD> <Faecher> <Operationen>     je Fach: 0 = gleich, 1 = kommt ganz, 2 = nur der Unterschied
--     ZD   <Kennung> <Nr> <Operationen>                      der Rest davon
--     ZA   <Stand> <wer>                                     wie SB oben, wenn <wer> eine aeltere Version hat und alles bekommt
--   Operationen wie in FullSync, dazu kurze (Namen, Wahl und Grund stehen nur einmal da, 2 Zeichen sind ihre Nummer):
--     N,<Wort>,<Wort>...   h,<Session>,<13 Zeichen je Vergabe>   m,<Session>,<Host>,<Teilnehmer>,<Ersatzbank>   ZX,<Pruefsummen> = gibt es nicht mehr
---------------------------------------------------------------
NL.Z_AGE = { 1, 2, 4, 8, 24, 48, 72, 96, 120, 144, 168 } -- Stunden: heute fein, die letzte Woche nach Tagen ...
for d = 14, 182, 7 do NL.Z_AGE[#NL.Z_AGE + 1] = d * 24 end -- ... ein halbes Jahr nach Wochen ...
for d = 224, 392, 42 do NL.Z_AGE[#NL.Z_AGE + 1] = d * 24 end -- ... danach je sechs Wochen, und ein Fach fuer alles Aeltere
for i, h in ipairs(NL.Z_AGE) do if h <= 35 * 24 then NL.Z_YOUNG = i end end -- bis hierhin mit Teilnehmern und Aenderungen der Anwesenheit (fuenf Wochen)
NL.Z_REST = #NL.Z_AGE + 2 -- Loeschmarker, Rerolls, Texte
NL.Z_COIN, NL.Z_PERM = NL.Z_REST + 1, NL.Z_REST + 2 -- alte Coins, Rechte
NL.SYNC_WAIT = 150 -- so lange (Sekunden) darf beim Abgleich nichts kommen, dann noch einmal fragen
NL.syncIn, NL.zIn, NL.zOut = {}, {}, {} -- kommt gerade an (ganz / nur der Unterschied, je Absender); wir warten auf ZK von
local ZC, ZM, ZV = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_", 16777213, {}
for i = 1, 64 do ZV[ZC:byte(i)] = i - 1 end
function NL.ZNum(n, k) -- Zahl mit k Zeichen
  local s = ""
  for _ = 1, k do
    local d = n % 64
    s, n = ZC:sub(d + 1, d + 1) .. s, (n - d) / 64
  end
  return s
end
function NL.ZVal(s)
  local n = 0
  for i = 1, #s do n = n * 64 + (ZV[s:byte(i)] or 0) end
  return n
end
function NL.ZEnc(n)
  local a, b, c, d = math.floor(n / 262144), math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
  return ZC:sub(a + 1, a + 1) .. ZC:sub(b + 1, b + 1) .. ZC:sub(c + 1, c + 1) .. ZC:sub(d + 1, d + 1)
end
function NL.ZHash(s)
  local h = #s
  for i = 1, #s do h = (h * 1009 + s:byte(i)) % ZM end
  local q = h * h % ZM
  return (q * q % ZM) * h % ZM -- (hoch 5: sonst gaebe „A bekommt 1, B bekommt 2“ dieselbe Summe wie umgekehrt)
end
NL.zH = setmetatable({}, { __mode = "k" }) -- gemerkt je Eintrag der Historie (die aendern sich nie, sie kommen nur dazu oder weg)
function NL.ZHist(h)
  local c = NL.zH[h]
  if not c then
    c = NL.ZHash(format("%s,%s,%s,%s,%s", tostring(h.t), tostring(h.name), tostring(h.id), tostring(h.key), tostring(h.s or "")))
    NL.zH[h] = c
  end
  return c
end
-- Session: nur, was bei allen gleich sein muss (Beginn und Ende merkt sich jeder nach seiner eigenen Uhr)
function NL.ZSess(e, young)
  local s = format("S,%s,%s,%d,%s", tostring(e.sid), tostring(e.host), e.stop and 1 or 0, NL.CleanName(e.name or ""))
  if young then
    s = format("%s,%d;%s", s, (type(e.members) == "table" and next(e.members)) and 1 or 0, table.concat(NL.FixOps(e), ";"))
  end
  return NL.ZHash(s)
end
function NL.RestOps() -- (Passwort und Knoepfe nur, wenn die anderen sie auch annehmen)
  local db, ops = NexLootDB, {}
  for _, m in ipairs(NL.Wipes()) do ops[#ops + 1] = NL.WipeOp(m) end
  if type(db.wpw) == "table" and db.wpw.h and NL.IsGM(db.wpw.by) then ops[#ops + 1] = NL.WipePwOp(db.wpw) end
  local k = db.choices
  if type(k) == "table" and tonumber(k.rev) and (NL.IsGM(k.by) or NL.Has(k.by, "R")) then ops[#ops + 1] = NL.ChoicesOp(k) end
  for _, op in ipairs(NL.AllMoveOps()) do ops[#ops + 1] = op end
  ops[#ops + 1] = NL.RcTextOp()
  return ops
end
-- Fach zu einer Zeit; h0 = Stunde der Anfrage (die Uhren gehen verschieden, deshalb nennt der Fragende sie)
function NL.ZFach(h0)
  local age, n, k = NL.Z_AGE, #NL.Z_AGE, 1
  return function(t)
    local a = h0 - math.floor((tonumber(t) or 0) / 3600)
    while k > 1 and a <= age[k - 1] do k = k - 1 end
    while k <= n and a > age[k] do k = k + 1 end
    return k
  end
end
-- alle Eintraege: fn(Fach, Pruefsumme, Art, Eintrag oder Operation)
function NL.ZEach(h0, fn)
  local db, Fach = NexLootDB, NL.ZFach(h0)
  for i = #db.history, 1, -1 do local h = db.history[i]; fn(Fach(h.t), NL.ZHist(h), "H", h) end
  for _, op in ipairs(NL.AllJoinOps()) do fn(Fach(op:match(",(%d+)$")), NL.ZHash(op), "J", op) end
  for _, e in ipairs(NL.Sessions()) do
    if e.sid and e.host then
      local f = Fach(e.sid)
      fn(f, NL.ZSess(e, f <= NL.Z_YOUNG), "S", e)
    end
  end
  for _, op in ipairs(NL.RestOps()) do fn(NL.Z_REST, NL.ZHash(op), "O", op) end
  for n, c in pairs(db.coins) do local op = format("B,%s,%d", n, c); fn(NL.Z_COIN, NL.ZHash(op), "B", op) end
end
function NL.ZSums(h0)
  local s = {}
  for i = 1, NL.Z_PERM do s[i] = 0 end
  NL.ZEach(h0, function(f, h) s[f] = (s[f] + h) % ZM end)
  s[NL.Z_PERM] = NL.ZHash(NL.PermSig() or "")
  for i = 1, NL.Z_PERM do s[i] = NL.ZEnc(s[i]) end
  return s
end
function NL.ZReqText(z) -- (erst beim Senden gebaut)
  z.t = time()
  z.h0 = math.floor(z.t / 3600) + 1
  return format("REQ\t%d\t%d\t%d%s%06d%s", z.base, NL.PermRev(), z.first and 2 or 1, z.id, z.h0, table.concat(NL.ZSums(z.h0)))
end
function NL.ZRead(fp)
  if type(fp) ~= "string" or not fp:find("^[12]") or #fp ~= 10 + 4 * NL.Z_PERM then return nil end -- (1 = spaeter, 2 = gerade eingeloggt)
  local z = { first = fp:sub(1, 1) == "2", id = fp:sub(2, 4), h0 = tonumber(fp:sub(5, 10)), sum = {} }
  for i = 1, NL.Z_PERM do z.sum[i] = fp:sub(7 + 4 * i, 10 + 4 * i) end
  return z.h0 and z or nil
end

function NL.VerOf(n) -- seine Version als Zahl (0.66.0 = 66000), 0 = nicht bekannt
  local v = NL.versions[n] or (type(NexLootDB.vers) == "table" and NexLootDB.vers[n])
  return type(v) == "table" and NL.VerNum(v.v) or 0
end
-- Ist ein anderer Offizier online, der nur schickt, was fehlt?
function NL.NewOfficer()
  for n in pairs(officers) do if n ~= ME and NL.guildOnline[n] and NL.VerOf(n) >= 66000 then return true end end
  return false
end
-- Wer antwortet zuerst? Die Offiziere, die online sind, der Reihe nach (0, 1, 2 ...), bei jedem Fragenden faengt ein anderer an. So antworten nicht
-- mehrere zugleich, und es verteilt sich. Wer nur ueber /nex rechte Offizier ist, kommt danach (nicht jeder kennt die Rechte schon), und wer noch eine
-- aeltere Version hat, zaehlt nicht (der wuerde alles schicken).
function NL.SyncTurn(who)
  local l, pos = {}, 0
  for n in pairs(officers) do
    local v = NL.VerOf(n)
    if n ~= ME and n ~= who and NL.guildOnline[n] and NL.BaseTrusted(n) and (v == 0 or v >= 66000) then l[#l + 1] = n end
  end
  local other = #l > 0 -- (gibt es ausser uns jemanden?)
  if not NL.BaseTrusted(ME) then return math.min(#l + 2, 6) + math.random() * 2, other end
  l[#l + 1] = ME
  table.sort(l)
  for i, n in ipairs(l) do if n == ME then pos = i end end
  return math.min((pos + NL.ZHash(who)) % #l, 8), other
end
-- Offizier: jemand fragt nach dem Stand (REQ). rev, prev = sein Stand und der seiner Rechte, fp = seine Summen (ab 0.66.0)
function NL.OnSyncReq(who, rev, prev, fp, ch)
  local z = NL.ZRead(fp)
  if rev > NexLootDB.rev and CanEditDB(who) then
    -- Er ist weiter als wir: selbst fragen, Offiziere zuerst (dann koennen mehrere antworten). Hat er eine aeltere Version, schickt er jedem alles:
    -- dann fragen nur die Offiziere gleich, und wir spaeter bei ihnen. Ist keiner mit der neuen Version da, bleibt es wie frueher (bis zur
    -- naechsten Aenderung oder bis zum Raid).
    if CanEditDB(ME) then seenRev = math.max(seenRev, rev); NL.AskSoon(1 + math.random() * 4)
    elseif z then seenRev = math.max(seenRev, rev); NL.AskSoon(4 + math.random() * 8)
    elseif NL.NewOfficer() then seenRev = math.max(seenRev, rev); NL.AskSoon(30 + math.random() * 45) end
  end
  if not CanEditDB(ME) then return end
  if NexLootDB.rev > rev or (z and z.first and NexLootDB.rev == rev) then
    -- Wer schon viel zu schicken hat, im Bosskampf oder in einer Abstimmung ist, laesst den anderen den Vortritt
    local asked, turn, other = GetTime(), NL.SyncTurn((z or ch) and who or "") -- (aeltere Version in der Gruppe: eine Antwort gilt fuer alle dort)
    local n = other and math.min(#midQueue + #lowQueue, 60) / 20 or 0
    local busy = other and ((NL.EncounterOn and NL.EncounterOn()) or (NL.VoteOpen and NL.VoteOpen())) and 4 or 0
    C_Timer.After((z and 0.2 or 1) + turn * (z and 0.6 or 1.5) + n + busy, function()
      -- nur antworten, wenn seit der Anfrage kein anderer Offizier (oder wir selbst) schon gesendet hat
      if lastFullSync < asked and (not (ch or z) or (NL.syncSentTo[who] or 0) < asked) then
        if z then
          z.same = NexLootDB.rev == rev
          NL.ZStart(who, z, prev, ch)
        elseif not (ch and NL.ZSending(who)) then FullSync(false, ch, ch and who or nil) end -- (sonst ist sein Stand noch unterwegs)
      else NL.PermHelp(asked, prev, ch) end -- 0.64.1
    end)
  elseif NL.PermRev() > prev then
    C_Timer.After((NL.BaseTrusted(ME) and 1 or 4.5) + math.random() * 3, function() NL.SendPerm(ch) end)
  end
end
-- wartet der ganze Stand fuer ihn noch komplett in der Schlange?
function NL.ZSending(who)
  for _, m in ipairs(lowQueue) do if m.z == who and m.msg:sub(1, 3) == "SB\t" then return true end end
  return false
end
function NL.ZDrop(who)
  NL.zOut[who] = nil
  for _, q in ipairs({ queue, midQueue, lowQueue }) do
    for i = #q, 1, -1 do if q[i].z == who then table.remove(q, i) end end
  end
end
-- Ein anderer Offizier (by, mindestens so weit wie wir) kuemmert sich um who. Haben beide zugleich angefangen, macht es einer: wer weiter ist,
-- sonst der alphabetisch erste. Ist unsere Ansage noch nicht raus, immer der andere.
function NL.ZYield(who, by, rev)
  local early = false
  for _, m in ipairs(queue) do if m.z == who then early = true end end
  if early or rev > NexLootDB.rev or by < ME then NL.ZDrop(who) end
end
-- Was in den Faechern liegt, in denen er etwas anderes hat (oder nach denen wir gefragt haben): [Fach] = { len = ungefaehr so viele Zeichen,
-- { h = Pruefsumme, k = Art, x = Eintrag }, ... }
function NL.ZParts(z)
  local mine, parts = NL.ZSums(z.h0), {}
  for i = 1, NL.Z_COIN do if mine[i] ~= z.sum[i] or (z.ask and z.ask[i]) then parts[i] = { len = 0 } end end
  NL.ZEach(z.h0, function(f, h, kind, x)
    local p = parts[f]
    if not p then return end
    p.len = p.len + ((kind == "H" and (z.same and 0 or 25)) or (kind == "S" and 130) or #x + 1)
    p[#p + 1] = { h = NL.ZEnc(h), k = kind, x = x }
  end)
  return parts, mine[NL.Z_PERM]
end
-- die Operationen dazu, Vergaben und Teilnehmer in der kurzen Form
function NL.ZPack()
  local words, num, ops, packs, sids = { "" }, { [""] = 0 }, {}, {}, {}
  local function W(s)
    if not num[s] then num[s] = #words; words[#words + 1] = s end
    return NL.ZNum(num[s], 2)
  end
  local P = {}
  function P.Add(kind, x, young)
    if kind == "H" then
      local dt = type(x.s) == "number" and (x.t or 0) - x.s or -1
      if dt >= 0 and dt < 262144 and (x.cost or 0) == 0 and (x.id or -1) >= 0 and x.id < 16777216 and type(x.p) ~= "table" and #words < 4000 then
        if not packs[x.s] then packs[x.s] = {}; sids[#sids + 1] = x.s end
        table.insert(packs[x.s], NL.ZNum(dt, 3) .. W(x.name) .. NL.ZNum(x.id, 4) .. W(x.key) .. W(NL.CleanWhy(x.why)))
      else
        ops[#ops + 1] = NL.HistOp(x.t, x.name, x.id, x.cost, x.key, x.s, x.why)
        for _, op in ipairs(type(x.p) == "table" and NL.PlayerOps(x.t, x.cost, x.p) or {}) do ops[#ops + 1] = op end
      end
    elseif kind == "S" then
      ops[#ops + 1] = NL.SessionOp(x.sid, x.host, x.start, x.stop, x.name, x.at or x.start)
      if not young then return end
      local a, b = {}, {}
      for _, op in ipairs(NL.MemberOps(x)) do
        for n in (op:match("^SM,[^,]*,[^,]*,(.*)$") or ""):gmatch("[^/]+") do
          if n:sub(1, 1) == "+" then b[#b + 1] = W(n:sub(2)) else a[#a + 1] = W(n) end
        end
      end
      for i = 1, math.max(#a, #b), 45 do
        ops[#ops + 1] = format("m,%d,%s,%s,%s", x.sid, x.host, table.concat(a, "", i, math.min(i + 44, #a)), table.concat(b, "", i, math.min(i + 44, #b)))
      end
      for _, op in ipairs(NL.FixOps(x)) do ops[#ops + 1] = op end
    else ops[#ops + 1] = x end
  end
  function P.Done()
    local out, cur = {}, "N"
    for i = 2, #words do
      if #cur + #words[i] + 1 > 230 then out[#out + 1] = cur; cur = "N" end
      cur = cur .. "," .. words[i]
    end
    if cur ~= "N" then out[#out + 1] = cur end
    for _, s in ipairs(sids) do
      for i = 1, #packs[s], 16 do out[#out + 1] = format("h,%d,%s", s, table.concat(packs[s], "", i, math.min(i + 15, #packs[s]))) end
    end
    for _, op in ipairs(ops) do if #op <= 236 then out[#out + 1] = op end end
    return out
  end
  return P
end
function NL.ZStart(who, z, prev, ch)
  for n, o in pairs(NL.zOut) do if GetTime() - o.at > 300 then NL.zOut[n] = nil end end
  NL.ZDrop(who) -- (er fragt neu: was noch unterwegs war, kann er nicht mehr brauchen)
  local parts, perm = NL.ZParts(z)
  if z.same and not next(parts) and perm == z.sum[NL.Z_PERM] then return end -- gleiche Nummer, alles gleich
  NL.syncSentTo[who] = GetTime()
  z.who, z.prev, z.ch, z.at = who, prev, ch, GetTime()
  Send(format("SB\t%d\t0\t0\t%s", NexLootDB.rev, who), nil, ch, nil, who)
  -- Rueckfrage nur, wenn sie etwas spart: bei leeren Faechern (neu installiert, Abend verpasst) und bei wenigen Eintraegen gleich alles
  local ask, n, m = {}, 0, {}
  for i, p in pairs(parts) do
    if i ~= NL.Z_COIN and z.sum[i] ~= "AAAA" and p.len > 60 then ask[i] = true; n = n + p.len end
  end
  if n <= 300 then NL.ZSend(z) return end
  z.ask, z.got, z.n = ask, {}, 0
  NL.zOut[who] = z
  for i = 1, NL.Z_COIN do m[i] = ask[i] and "2" or "0" end
  Send(format("ZQ\t%s\t%s\t%s", z.id, who, table.concat(m)), "mid", ch, nil, who)
end
-- set (nach der Rueckfrage) = was er hat: [Pruefsumme] = wie oft
function NL.ZSend(z, set)
  local parts, perm = NL.ZParts(z)
  local mask, gone, who, pack = {}, {}, z.who, NL.ZPack()
  if NL.PermRev() > z.prev or (NL.PermRev() == z.prev and perm ~= z.sum[NL.Z_PERM]) then NL.SendPerm(z.ch) end
  for i = 1, NL.Z_COIN do
    local p, diff = parts[i], set and z.ask[i]
    mask[i] = ((not p or z.same) and "0") or (diff and "2") or "1"
    for _, r in ipairs(p or {}) do
      if diff and (set[r.h] or 0) > 0 then set[r.h] = set[r.h] - 1
      elseif not (z.same and (r.k == "H" or r.k == "B")) then pack.Add(r.k, r.x, i <= NL.Z_YOUNG) end
    end
  end
  for h, n in pairs(not z.same and set or {}) do for _ = 1, n do gone[#gone + 1] = h end end -- hat nur er
  table.sort(gone)
  for i = 1, #gone, 50 do pack.Add("O", "ZX," .. table.concat(gone, "", i, math.min(i + 49, #gone))) end
  -- so viel wie moeglich gleich in die erste Nachricht
  local head = format("ZB\t%s\t%s\t%d\t", z.id, who, NexLootDB.rev)
  local list, cur, max = {}, "", 240 - #head - #mask
  for _, op in ipairs(pack.Done()) do
    if #cur + #op + 1 > max then list[#list + 1] = cur; cur, max = "", 238 end
    cur = (cur == "") and op or (cur .. ";" .. op)
  end
  list[#list + 1] = cur
  Send(head .. format("%d\t%s\t%s", #list - 1, table.concat(mask), list[1]), "mid", z.ch, nil, who)
  for i = 2, #list do Send(format("ZD\t%s\t%d\t%s", z.id, i - 1, list[i]), true, z.ch, nil, who, #list) end
  -- kurze Antworten ueberholen lange (neu installiert, aeltere Version): vor den ersten Teil einer laengeren
  local pos, mine = nil, {}
  for i, m in ipairs(lowQueue) do if (m.n or 0) > #list then pos = i break end end
  if not pos then return end
  for i = #lowQueue, pos, -1 do if lowQueue[i].z == who then table.insert(mine, 1, table.remove(lowQueue, i)) end end
  for i, m in ipairs(mine) do table.insert(lowQueue, pos + i - 1, m) end
end

-- Wir bekommen etwas
function NL.Syncing() return next(NL.syncIn) ~= nil or next(NL.zIn) ~= nil end
-- Fehlt uns etwas? Es gibt einen neueren Stand (seenRev), oder uns ist eine Aenderung entgangen (NL.gap = bis dahin ist unser Stand vollstaendig; auch
-- wenn wir die Nummer inzwischen selbst vergeben haben)
function NL.SyncNeed() return seenRev > NexLootDB.rev or NL.gap ~= nil end
-- In sec Sekunden fragen, bei keiner Antwort bis zu dreimal noch einmal
function NL.AskSoon(sec)
  if not NL.SyncNeed() then return end
  if NL.askRev ~= seenRev then NL.askRev, NL.askN = seenRev, 0 end
  local now = GetTime()
  local at = now + math.max(sec, 61 - (now - lastReq))
  if NL.askN >= 4 or (NL.askAt and NL.askAt <= at) then return end -- (oder wir fragen ohnehin schon frueher)
  NL.askAt = at
  C_Timer.After(at - now, function()
    if NL.askAt ~= at then return end
    NL.askAt = nil
    if not NL.SyncNeed() or NL.Syncing() then return end -- (danach sieht NL.SyncDone noch einmal nach)
    NL.askN = (NL.askRev == seenRev and NL.askN or 0) + 1
    NL.askRev = seenRev
    RequestSync()
    NL.AskSoon(75)
  end)
end
-- Kommt nichts mehr (Offizier ausgeloggt, Nachricht verloren): noch einmal fragen
function NL.SyncWatch()
  if NL.syncW then return end
  NL.syncW = true
  C_Timer.After(30, function()
    NL.syncW = nil
    local now, fight, lost = GetTime(), NL.EncounterOn and NL.EncounterOn(), false
    for _, l in ipairs({ NL.syncIn, NL.zIn }) do
      for who, p in pairs(l) do
        -- (erst angesagt und noch nichts da: nach einer Minute - diese Nachrichten warten auch in einer Abstimmung nicht)
        if fight then p.seen = now elseif now - p.seen > (p.hist and NL.SYNC_WAIT or 60) then l[who] = nil; lost = true end
      end
    end
    if NL.Syncing() then NL.SyncWatch() elseif lost then NL.AskSoon(1) end
  end)
end
-- Ist sein Stand (rev) neuer als unserer? Auch, wenn uns eine Aenderung entgangen ist und die Nummer seitdem durch andere genauso hoch wurde
function NL.SyncNewer(rev)
  local z = NL.zReq
  return rev > NexLootDB.rev or (z ~= nil and z.gap and rev > z.base)
end
function NL.ZTold(who, rev) -- SB ... 0 0 <wir>: who kuemmert sich
  if not NL.zReq then return end
  seenRev = math.max(seenRev, rev)
  NL.zIn[who] = NL.zIn[who] or { seen = GetTime(), rev = rev }
  NL.SyncWatch()
end
-- Operationen eines Abgleichs sammeln (SD, ZB, ZD); angewendet werden sie erst am Ende (NL.SyncDone)
function NL.TakeOps(p, text)
  for op in string.gmatch(text or "", "[^;]+") do
    local t = { strsplit(",", op) }
    if t[1] == "B" and tonumber(t[3]) then
      p.coins[t[2]] = tonumber(t[3])
    elseif t[1] == "H" and tonumber(t[2]) and tonumber(t[4]) and tonumber(t[5]) and t[6] then
      p.hist[#p.hist + 1] = {
        t = tonumber(t[2]), name = t[3], id = tonumber(t[4]), cost = tonumber(t[5]), key = t[6], s = tonumber(t[7]),
        why = (t[8] and t[8] ~= "") and t[8] or nil, -- Grund auch beim Voll-Abgleich behalten
      }
    elseif t[1] == "W" and tonumber(t[2]) then
      p.decay = tonumber(t[2])
    elseif t[1] == "S" then
      p.sess[#p.sess + 1] = t
    elseif t[1] == "X" then
      local m = NL.ParseWipe(t)
      if m then p.wipes[#p.wipes + 1] = m end
    elseif t[1] == "P" then
      p.pl = p.pl or {}
      p.pl[#p.pl + 1] = t
    elseif t[1] == "Q" then
      p.q = t
    elseif t[1] == "K" then -- 0.25: Namen/Farben der Auswahl
      p.k = t
    elseif t[1] == "ZX" and p.drop then -- 0.66.0: die kurzen Operationen (siehe NL.ZPack)
      for h in (t[2] or ""):gmatch("....") do p.drop[h] = (p.drop[h] or 0) + 1 end
    elseif t[1] == "N" and p.words then
      for i = 2, #t do p.words[#p.words + 1] = t[i] end
    elseif t[1] == "h" and p.words then
      local sid, s, V, W = tonumber(t[2]), t[3] or "", NL.ZVal, p.words
      for i = 1, sid and #s - 12 or 0, 13 do
        local name, key, why = W[V(s:sub(i + 3, i + 4)) + 1], W[V(s:sub(i + 9, i + 10)) + 1], W[V(s:sub(i + 11, i + 12)) + 1]
        if name and key then
          p.hist[#p.hist + 1] = { t = sid + V(s:sub(i, i + 2)), name = name, id = V(s:sub(i + 5, i + 8)), cost = 0, key = key, s = sid,
            why = why ~= "" and why or nil }
        end
      end
    elseif t[1] == "m" and p.words then
      local l = {}
      for k = 4, 5 do
        for x in (t[k] or ""):gmatch("..") do
          local n = p.words[NL.ZVal(x) + 1]
          if n then l[#l + 1] = (k == 5 and "+" or "") .. n end
        end
      end
      NL.PendingOp(p, { "SM", t[2], t[3], table.concat(l, "/") })
    else
      NL.PendingOp(p, t) -- 0.50: SM (wer bei einer Session dabei war)
    end
  end
end
function NL.SyncDone(p) -- alles da: uebernehmen
  NL.TakeSync(p) -- (0.62.11)
  for _, t in ipairs(p.pl or {}) do NL.AttachPlayers(NexLootDB.history, t) end -- Spielerlisten ergaenzen
  if p.q then NL.ApplyWipePw(p.q) end -- Wipe-Passwort (neuer Stand gewinnt)
  if p.k then NL.ApplyChoicesOp(p.k) end -- 0.25: Namen/Farben der Auswahl (neuer Stand gewinnt)
  for _, m in ipairs(p.wipes) do NL.TakeWipe(m) end -- Wipe-Marker immer zusammenfuehren
  NL.PruneWipedSessions()
  for _, t in ipairs(p.sess) do NL.ApplySessionOp(t) end -- Sessions immer zusammenfuehren
  NL.FinishPending(p) -- 0.50: Teilnehmer der Sessions
  if NL.gap and p.rev > NL.gap then NL.gap = nil end
  DrainBuffer()
  NL.AskSoon(2 + math.random() * 3) -- (gibt es noch etwas Neueres?)
end
function NL.ZDone(p)
  NL.zIn = {}
  for i = 0, p.expect do NL.TakeOps(p, p.text[i]) end
  local hist, own, Fach = {}, {}, NL.ZFach(p.h0)
  for _, h in ipairs(NexLootDB.history) do
    local f = Fach(h.t)
    local m = p.mask:sub(f, f)
    if m == "2" then
      local c = NL.ZEnc(NL.ZHist(h))
      if (p.drop[c] or 0) > 0 then p.drop[c] = p.drop[c] - 1 else hist[#hist + 1] = h; own[NL.HistKey(h)] = true end
    elseif m ~= "1" then hist[#hist + 1] = h end
  end
  for _, h in ipairs(p.hist) do if not own[NL.HistKey(h)] then hist[#hist + 1] = h end end -- (kam es inzwischen schon an: nicht doppelt)
  table.sort(hist, NL.HistLess)
  p.hist = hist
  if p.mask:sub(NL.Z_COIN, NL.Z_COIN) ~= "1" then p.coins = NexLootDB.coins end
  NL.SyncDone(p)
  Refresh()
  RefreshVote()
  RefreshDB()
end
NL.ANY_MSG = NL.ANY_MSG or {}
NL.ANY_MSG.ZA = function(who, mine, msg)
  local _, rev, target = strsplit("\t", msg)
  target = Canon(target)
  if mine or not target or target == ME or not NL.BaseTrusted(who) or (tonumber(rev) or 0) < NexLootDB.rev then return end
  NL.syncSentTo[target] = GetTime()
  -- (eine aeltere Version hoert nur auf den, der zuletzt angefangen hat: wer schon angefangen hat, macht zu Ende)
  if who < ME and NL.ZSending(target) then NL.ZDrop(target) end
end
NL.ANY_MSG.ZQ = function(who, mine, msg, channel)
  local _, id, target, mask = strsplit("\t", msg)
  local z, s = NL.zReq, {}
  if mine or Canon(target) ~= ME or not (z and z.h0 and z.id == id and mask) or not CanEditDB(who) then return end
  NL.zIn[who] = NL.zIn[who] or { rev = 0 }
  NL.zIn[who].seen = GetTime()
  NL.SyncWatch()
  if z.told then return end -- (die Antwort von eben hat er mitgehoert)
  z.told = true
  NL.ZEach(z.h0, function(f, h) if mask:sub(f, f) == "2" then s[#s + 1] = NL.ZEnc(h) end end)
  local n = math.max(1, math.ceil(#s / 58))
  for i = 1, n do
    Send(format("ZK\t%s\t%d\t%d\t%s", id, i, n, table.concat(s, "", i * 58 - 57, math.min(i * 58, #s))), "mid", channel == "GUILD" and channel or nil)
  end
end
NL.ANY_MSG.ZK = function(who, mine, msg)
  local _, id, i, n, data = strsplit("\t", msg)
  local z, set = NL.zOut[who], {}
  if mine or not (z and z.id == id and tonumber(n)) or z.got[i] then return end
  z.got[i], z.n = data or "", z.n + 1
  if z.n < tonumber(n) then return end
  NL.zOut[who] = nil
  for _, s in pairs(z.got) do for h in s:gmatch("....") do set[h] = (set[h] or 0) + 1 end end
  NL.ZSend(z, set)
end
NL.ANY_MSG.ZB = function(who, mine, msg)
  local _, id, target, rev, n, mask, ops = strsplit("\t", msg)
  local z = NL.zReq
  rev, n = tonumber(rev), tonumber(n)
  if mine or Canon(target) ~= ME or not (z and z.h0 and z.id == id and rev and n and n >= 0 and mask) or not CanEditDB(who) then return end
  local p = { at = z.t, seen = GetTime(), newer = NL.SyncNewer(rev), from = who, rev = rev, coins = {}, hist = {}, sess = {}, wipes = {},
    drop = {}, words = { "" }, text = { [0] = ops or "" }, id = id, h0 = z.h0, mask = mask, expect = n, count = 0 }
  seenRev = math.max(seenRev, rev)
  if n == 0 then NL.ZDone(p) return end
  NL.zIn[who] = p
  NL.SyncWatch()
end
NL.ANY_MSG.ZD = function(who, mine, msg)
  local _, id, i, ops = strsplit("\t", msg)
  local p = NL.zIn[who]
  i = tonumber(i)
  if mine or not (p and p.id == id and i) or p.text[i] then return end
  p.text[i], p.count, p.seen = ops or "", p.count + 1, GetTime()
  if p.count >= p.expect then NL.ZDone(p) end
end
-- An alle: nur ergaenzen (Loeschmarker, Sessions ...). Stand 0, damit sonst nichts uebernommen wird - das verstehen auch aeltere Versionen.
function NL.SendMerge(ops)
  if #ops == 0 then return end
  local ch, chunks = (IsInGuild and IsInGuild()) and "GUILD" or nil, Chunks(ops)
  Send(format("SB\t0\t0\t%d\t", #chunks), true, ch)
  for i, c in ipairs(chunks) do Send(format("SD\t%d\t%s", i, c), true, ch) end
  Send("SE\t0", true, ch)
end

