-- Offline behavioral smoke test; run with Lua 5.1+ or texlua.
local frames, messages={},{}
local methods={}
function methods:SetScript(event,fn) self.scripts[event]=fn end
function methods:RegisterEvent(event) self.events[event]=true end
function methods:CreateTexture() return newFrame() end
function methods:CreateFontString() return newFrame() end
function methods:SetShown(v) self.shown=not not v end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:IsShown() return self.shown end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text or "" end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:SetValue(v) self.value=v end
function methods:SetMinMaxValues(a,b) self.min,self.max=a,b end
function methods:SetPoint(...) self.point={...} end
function methods:GetStatusBarTexture() return self.texture or newFrame() end
function methods:SetStatusBarTexture() self.texture=newFrame() end
function methods:SetUnit(v) self.unit=v end
function methods:AddAuraGroup(k,f,o) self.group={k,f,o}; local b=newFrame(); o.initializeFrame(b) end
function newFrame() return setmetatable({scripts={},events={},shown=true},{__index=function(_,k) return methods[k] or function() end end}) end
function CreateFrame(kind,name,parent,template) local f=newFrame(); f.kind=kind; frames[#frames+1]=f; return f end
UIParent=newFrame(); Minimap=newFrame(); DEFAULT_CHAT_FRAME={AddMessage=function(_,m) messages[#messages+1]=m end}; SlashCmdList={}
local units={target={id="A",hp=50,name="Target",combat=true},nameplate1={id="A",hp=50,name="Target",combat=true},nameplate2={id="B",hp=70,name="Enemy",combat=true},nameplate3={id="C",hp=80,name="Passive",combat=false}}
function UnitExists(u) return units[u]~=nil end
function UnitIsDeadOrGhost() return false end
function UnitCanAttack(_,u) return UnitExists(u) end
function UnitIsEnemy(_,u) return UnitExists(u) end
function UnitAffectingCombat(u) return units[u] and units[u].combat end
function UnitName(u) return units[u] and units[u].name end
function UnitGUID(u) return units[u] and units[u].id end
function UnitIsUnit(a,b) return units[a] and units[b] and units[a].id==units[b].id end
function UnitHealthMax() return 100 end
function UnitHealth(u) return units[u].hp end
function UnitClassification() return "normal" end
function GetRaidTargetIndex() return nil end
function GetTime() return 10 end
function issecretvalue(v) return type(v)=="table" and v.secret end
local combat=false; function InCombatLockdown() return combat end
AuraContainerSortMethod={ExpirationOnly=1}; AuraContainerSortDirection={Normal=1,Reverse=2}
CursiveDB={profiles={Default={healthwidth=135,enabled=true}}}
local C={}; assert(loadfile("Forever.lua"))("Cursive",C); assert(loadfile("Options.lua"))("Cursive",C)
local function fire(e,u) for _,f in ipairs(frames) do if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f,e,u) end end end
fire("PLAYER_LOGIN"); fire("PLAYER_ENTERING_WORLD"); C.Refresh()
assert(C.p.healthwidth==135 and C.saved~=C.p)
assert(#C.candidates()==2 and C.rows[1].unit=="target" and C.rows[2].unit=="nameplate2")
assert(C.rows[1].aura.group[2]=="HARMFUL|PLAYER")
assert(C.rows[1].bar.value==50)
SlashCmdList.CURSIVE("ignore Enemy"); assert(#C.candidates()==1)
SlashCmdList.CURSIVE("clearignore"); assert(#C.candidates()==2)
C.saved.maxcurses=4; C.ApplyChanges(); assert(C.p.maxcurses==8 and C.NeedsReload())
SlashCmdList.CURSIVE("test on"); assert(C.testMode and C.rows[4].shown)
SlashCmdList.CURSIVE("test off"); assert(not C.testMode and not C.rows[4].shown)
combat=true; SlashCmdList.CURSIVE("off"); assert(C.p.enabled and not C.saved.enabled); combat=false; fire("PLAYER_REGEN_ENABLED"); assert(not C.p.enabled and not C.root.shown)
SlashCmdList.CURSIVE("on"); assert(C.root.shown)
SlashCmdList.CURSIVE(""); assert(C.options:IsShown())
SlashCmdList.CURSIVE("status"); assert(#messages>0)
-- A restricted GUID/name must not be used as a table key or compared as an identity.
units.target.id={secret=true}; units.target.name={secret=true}; C.Refresh(); assert(C.rows[1].name.text.secret)
print("PASS: initialization, aura config, profile migration, deduplication, filters, settings, preview, secret identity display and combat-deferred layout")
