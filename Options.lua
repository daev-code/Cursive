local _, C = ...
local controls={}
local function inCombat() return InCombatLockdown and InCombatLockdown() end
local function change(key,value,requiresReload)
 C.saved[key]=value
 if requiresReload then C.Print("Saved. /reload to apply this aura layout change."); return end
 if inCombat() then C.pendingApply=true; C.Print("Saved. Layout will apply after combat."); return end
 C.ApplyChanges()
end
local function sync()
 for _,c in ipairs(controls) do c.update() end
end
local function build()
 local f=CreateFrame("Frame","CursiveForeverOptions",UIParent,"BackdropTemplate"); C.options=f; f:SetSize(500,590); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",edgeSize=14,insets={left=3,right=3,top=3,bottom=3}}); f:SetBackdropColor(.045,.045,.045,.97); f:SetBackdropBorderColor(.65,.55,.31,1)
 local title=f:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOPLEFT",16,-15); title:SetText("Cursive |cffa0a0a0Forever|r")
 local close=CreateFrame("Button",nil,f,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-4,-4)
 local sub=f:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); sub:SetPoint("TOPLEFT",16,-42); sub:SetText("Native aura display • * requires /reload • v"..C.version)
 local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",15,-64); scroll:SetPoint("BOTTOMRIGHT",-32,51)
 local body=CreateFrame("Frame",nil,scroll); body:SetSize(447,1250); scroll:SetScrollChild(body)
 local y=-4
 local function heading(label)
  local t=body:CreateFontString(nil,"OVERLAY","GameFontNormal"); t:SetPoint("TOPLEFT",3,y); t:SetText(label); y=y-24
 end
 local function check(key,label,reload)
  local b=CreateFrame("CheckButton",nil,body,"UICheckButtonTemplate"); b:SetPoint("TOPLEFT",0,y); b:SetSize(24,24)
  local t=body:CreateFontString(nil,"OVERLAY","GameFontHighlight"); t:SetPoint("LEFT",b,"RIGHT",3,0); t:SetText(label..(reload and " *" or "")); y=y-27
  b:SetScript("OnClick",function(self) change(key,self:GetChecked() and true or false,reload) end)
  controls[#controls+1]={update=function() b:SetChecked(C.saved[key]) end}
 end
 local function slider(key,label,min,max,step,reload)
  local t=body:CreateFontString(nil,"OVERLAY","GameFontHighlight"); t:SetPoint("TOPLEFT",5,y); y=y-21
  local b=CreateFrame("Slider",nil,body,"BackdropTemplate"); b:SetPoint("TOPLEFT",7,y); b:SetSize(380,14); b:SetOrientation("HORIZONTAL"); b:SetMinMaxValues(min,max); b:SetValueStep(step); b:SetObeyStepOnDrag(true); b:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal"); b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); b:SetBackdropColor(.22,.22,.22,1); y=y-27
  local updating=false
  local function labelValue(v) t:SetText(label..(reload and " *" or "")..": "..(step<1 and string.format("%.2f",v) or tostring(math.floor(v+.5)))) end
  b:SetScript("OnValueChanged",function(_,v) labelValue(v); if not updating then C.saved[key]=v; if not reload then if inCombat() then C.pendingApply=true else C.ApplyChanges() end end end end)
  controls[#controls+1]={update=function() updating=true; b:SetValue(C.saved[key]); labelValue(C.saved[key]); updating=false end}
 end
 heading("General & display")
 check("enabled","Enable Cursive"); check("locked","Lock tracker position"); check("clickthrough","Click-through (use /cursive to open options)"); check("showtitle","Show title and Options button"); check("showbackdrop","Show tracker background"); check("showtargetindicator","Highlight current target"); check("showraidicons","Show raid markers"); check("showhealthbar","Show health bar"); check("showunitname","Show unit name"); check("showelitedragon","Show elite decoration"); check("modernhealth","Flat modern health texture"); check("healthborder","Health bar border"); check("auraborder","Aura icon border",true); check("invertbars","Place aura icons before health bar"); check("expandupwards","Reverse row order"); check("showgcdbar","Best-effort readable global cooldown bar")
 slider("scale","Tracker scale",.5,2,.05); slider("healthwidth","Health bar width",60,300,5); slider("height","Health bar height",12,60,1); slider("textsize","Unit name font size",8,24,1); slider("gcdbarwidth","GCD width",60,500,5); slider("gcdbarheight","GCD height",2,12,1)
 heading("Debuffs and rows")
 check("showothers","Show all casters' harmful auras",true); check("sortlatest","Reverse expiration sorting",true); check("lockedspells","Only display the spell IDs below",true)
 local txt=body:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); txt:SetPoint("TOPLEFT",6,y); txt:SetText("Spell IDs (comma-separated, all desired ranks) *"); y=y-21
 local edit=CreateFrame("EditBox",nil,body,"InputBoxTemplate"); edit:SetPoint("TOPLEFT",8,y); edit:SetSize(410,24); edit:SetAutoFocus(false); edit:SetMaxLetters(2000); y=y-34
 edit:SetScript("OnEnterPressed",function(self) local v=self:GetText(); if v:match("^[%d,%s]*$") then change("spellids",v,true); self:ClearFocus() else C.Print("Enter numeric spell IDs separated by commas.") end end); edit:SetScript("OnEscapePressed",function(self) self:SetText(C.saved.spellids); self:ClearFocus() end)
 controls[#controls+1]={update=function() edit:SetText(C.saved.spellids) end}
 slider("curseiconsize","Aura icon size",12,64,1,true); slider("cursetimersize","Aura timer font size",8,24,1,true); slider("spacing","Spacing",0,20,1,true); slider("maxcurses","Maximum debuffs per unit",1,16,1,true); slider("maxrow","Maximum rows per column",1,20,1); slider("maxcol","Maximum columns",1,3,1)
 heading("Unit visibility")
 check("alwaysshowcurrenttarget","Always show eligible current target"); check("showfocus","Show focus target"); check("showpettarget","Show pet target"); check("shownameplates","Track enemies with active nameplates"); check("filterincombat","Only show units in combat (except target/focus)"); check("filterattackable","Only attackable units"); check("filterhostile","Only hostile units"); check("filterraidmark","Only raid-marked units (except target/focus)"); check("filterignored","Apply ignore list"); check("ignorelistuseregex","Use Lua patterns for ignore list")
 local note=body:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); note:SetPoint("TOPLEFT",6,y); note:SetText("Ignore list (comma-separated names; Enter saves)"); y=y-21
 local ignore=CreateFrame("EditBox",nil,body,"InputBoxTemplate"); ignore:SetPoint("TOPLEFT",8,y); ignore:SetSize(410,24); ignore:SetAutoFocus(false); ignore:SetMaxLetters(500); y=y-36
 ignore:SetScript("OnEnterPressed",function(self) local t={} for v in self:GetText():gmatch("[^,]+") do v=v:match("^%s*(.-)%s*$"); if v~="" then t[#t+1]=v end end; change("ignorelist",t); self:ClearFocus() end); ignore:SetScript("OnEscapePressed",function(self) self:SetText(table.concat(C.saved.ignorelist,", ")); self:ClearFocus() end)
 controls[#controls+1]={update=function() local vals={} for _,v in ipairs(C.saved.ignorelist) do if type(v)=="string" then vals[#vals+1]=v end end; ignore:SetText(table.concat(vals,", ")) end}
 body:SetHeight(-y+15)
 local function btn(text,x,width,fn) local b=CreateFrame("Button",nil,f,"UIPanelButtonTemplate"); b:SetSize(width,25); b:SetPoint("BOTTOMLEFT",x,13); b:SetText(text); b:SetScript("OnClick",fn); return b end
 btn("Test Mode",14,105,function() C.SetTestMode(not C.testMode) end)
 btn("Reset position",124,114,function() if inCombat() then C.Print("Reset position after combat."); return end; C.saved.anchor="CENTER"; C.saved.x=-240; C.saved.y=120; C.ApplyChanges() end)
 btn("Reload UI",243,100,function() if not inCombat() then ReloadUI() else C.Print("Reload after combat.") end end)
 btn("Close",348,100,function() f:Hide() end)
 f:Hide()
end
function C.ToggleOptions()
 if not C.options then build() end
 if C.options:IsShown() then C.options:Hide() else sync(); C.options:Show() end
end
local mini
local function createMini()
 if not Minimap then return end
 mini=CreateFrame("Button","CursiveForeverMinimapButton",Minimap); mini:SetSize(30,30); mini:SetPoint("TOPRIGHT",Minimap,"TOPRIGHT",0,-8); mini:SetFrameLevel(8)
 local icon=mini:CreateTexture(nil,"ARTWORK"); icon:SetPoint("CENTER"); icon:SetSize(20,20); icon:SetTexture(136139); icon:SetTexCoord(.07,.93,.07,.93)
 local ring=mini:CreateTexture(nil,"OVERLAY"); ring:SetSize(50,50); ring:SetPoint("TOPLEFT"); ring:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
 mini:SetScript("OnClick",C.ToggleOptions); mini:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_LEFT"); GameTooltip:SetText("Cursive"); GameTooltip:AddLine("Click to open options",1,1,1); GameTooltip:Show() end); mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
end
local f=CreateFrame("Frame"); f:RegisterEvent("PLAYER_LOGIN"); f:RegisterEvent("PLAYER_REGEN_ENABLED"); f:SetScript("OnEvent",function(_,e) if e=="PLAYER_LOGIN" then createMini() elseif C.pendingApply then C.pendingApply=nil; C.ApplyChanges() end end)
SLASH_CURSIVE1="/cursive"; SLASH_CURSIVE2="/cur"
SlashCmdList.CURSIVE=function(msg)
 if not C.saved then return end
 local cmd,rest=msg:match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
 if cmd=="" or cmd=="options" or cmd=="config" then C.ToggleOptions()
 elseif cmd=="help" then C.Print("/cursive [options|on|off|lock|unlock|test|status|resetpos|ignore <name>|unignore <name>|clearignore]. Legacy automated cast/target commands are unavailable on Forever.")
 elseif cmd=="on" or cmd=="off" or cmd=="enable" or cmd=="disable" then change("enabled",cmd=="on" or cmd=="enable")
 elseif cmd=="lock" or cmd=="unlock" then change("locked",cmd=="lock")
 elseif cmd=="test" or cmd=="testmode" then C.SetTestMode(rest=="on" or (rest~="off" and not C.testMode))
 elseif cmd=="status" then C.Print("Version "..C.version.."; native aura API: "..(C.auraError and "error: "..C.auraError or "initialized").."; rows: "..#C.rows.."; visible unit tokens: "..#C.candidates()..(C.NeedsReload() and "; reload required" or ""))
 elseif cmd=="resetpos" then if inCombat() then C.Print("Reset position after combat."); return end; C.saved.anchor="CENTER"; C.saved.x=-240; C.saved.y=120; C.ApplyChanges()
 elseif cmd=="ignore" and rest~="" then local t={} for _,v in ipairs(C.saved.ignorelist) do t[#t+1]=v end; t[#t+1]=rest; change("ignorelist",t)
 elseif cmd=="unignore" and rest~="" then local t={} for _,v in ipairs(C.saved.ignorelist) do if v~=rest then t[#t+1]=v end end; change("ignorelist",t)
 elseif cmd=="clearignore" then change("ignorelist",{})
 elseif cmd=="curse" or cmd=="multicurse" or cmd=="target" or cmd=="multitarget" then C.Print("Automated cast/target commands cannot operate on Forever. Use standard /cast macros or action bars.")
 else C.Print("Unknown command. /cursive help") end
end
