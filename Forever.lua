-- Cursive Forever adaptation of the 1.6 OEVG fork. No legacy client hooks.
local addon, C = ...
_G.Cursive = C
C.version = "1.6.1-forever-alpha1-mod.1"
local defaults = {enabled=true, anchor="CENTER", x=-240, y=120, scale=1, showtitle=true,
 showbackdrop=false, clickthrough=false, showtargetindicator=true, showraidicons=true,
 showhealthbar=true, showunitname=true, showelitedragon=false, modernhealth=false,
 healthborder=false, auraborder=false, classicmenu=false, menuopacity=100,
 healthwidth=120, height=22, curseiconsize=24, spacing=4, maxcurses=8, maxrow=10,
 maxcol=1, textsize=11, cursetimersize=11, invertbars=false, expandupwards=false,
 filterincombat=true, filterhostile=true, filterattackable=true, filterraidmark=false,
 alwaysshowcurrenttarget=true, filterignored=true, ignorelist={}, ignorelistuseregex=false,
 showothers=false, showfocus=true, showpettarget=true, shownameplates=true,
 showgcdbar=false, gcdbarheight=3, gcdbarwidth=200, gcdbarcolor={r=1,g=.85,b=.1},
 locked=false, sortlatest=false, lockedspells=false, spellids=""}
C.defaults=defaults
local function public(v) return not (issecretvalue and issecretvalue(v)) end
C.public=public
local function clone(t) local n={} for k,v in pairs(t) do n[k]=type(v)=="table" and clone(v) or v end return n end
local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
local limits={scale={.5,2},healthwidth={60,300},height={12,60},curseiconsize={12,64},spacing={0,20},maxcurses={1,16},maxrow={1,20},maxcol={1,3},textsize={8,24},cursetimersize={8,24},menuopacity={20,100},gcdbarheight={2,12},gcdbarwidth={60,500}}
function C.LoadDB()
 local old=type(CursiveDB)=="table" and CursiveDB or {}
 local p=old.forever
 if type(p)~="table" then
  p={}
  local profile=type(old.profile)=="table" and old.profile or nil
  if not profile and type(old.profiles)=="table" and type(old.profiles.Default)=="table" then profile=old.profiles.Default end
  if profile then for k,v in pairs(defaults) do if type(profile[k])==type(v) then p[k]=clone({v=profile[k]}).v end end end
  old.forever=p
 end
 -- local change: always list the target, as in the 1.12 version. Set once; the options still change it.
 if not p.asbefore then p.asbefore=true; p.filterincombat=true; p.filterhostile=false; p.alwaysshowcurrenttarget=true end
 for k,v in pairs(defaults) do if type(p[k])~=type(v) then p[k]=type(v)=="table" and clone(v) or v end end
 for k,r in pairs(limits) do p[k]=clamp(p[k],r[1],r[2]); if k~="scale" then p[k]=math.floor(p[k]+.5) end end
 local anchors={CENTER=true,TOP=true,BOTTOM=true,LEFT=true,RIGHT=true,TOPLEFT=true,TOPRIGHT=true,BOTTOMLEFT=true,BOTTOMRIGHT=true}
 if not anchors[p.anchor] then p.anchor="CENTER" end
 CursiveDB=old; C.db={profile=p}; C.saved=p; C.p=clone(p)
end
function C.Print(s) DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00Cursive:|r "..s) end
local function font(fs,size) fs:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF",size,"OUTLINE") end
local function tex(parent,layer,r,g,b,a) local t=parent:CreateTexture(nil,layer); t:SetColorTexture(r,g,b,a); return t end
local function border(parent,r,g,b,a)
 local t={}; for i=1,4 do t[i]=tex(parent,"OVERLAY",r,g,b,a) end
 t[1]:SetPoint("TOPLEFT"); t[1]:SetPoint("TOPRIGHT"); t[1]:SetHeight(1)
 t[2]:SetPoint("BOTTOMLEFT"); t[2]:SetPoint("BOTTOMRIGHT"); t[2]:SetHeight(1)
 t[3]:SetPoint("TOPLEFT"); t[3]:SetPoint("BOTTOMLEFT"); t[3]:SetWidth(1)
 t[4]:SetPoint("TOPRIGHT"); t[4]:SetPoint("BOTTOMRIGHT"); t[4]:SetWidth(1)
 return t
end
local function showBorder(t,on) for _,v in ipairs(t) do v:SetShown(on) end end
local function call(fn,...) if not fn then return false end return pcall(fn,...) end
local function isTrue(v) return public(v) and not not v end
local function same(a,b)
 if a==b then return true end
 local ok,v=call(UnitIsUnit,a,b); return ok and isTrue(v)
end
local function eligible(unit,force)
 local p=C.p
 if not isTrue(UnitExists(unit)) or isTrue(UnitIsDeadOrGhost(unit)) then return false end
 if p.filterattackable and not isTrue(UnitCanAttack("player",unit)) then return false end
 if p.filterhostile and not isTrue(UnitIsEnemy("player",unit)) then return false end
 if p.filterignored then
  local name=UnitName(unit)
  if public(name) and type(name)=="string" then
   for _,pattern in ipairs(p.ignorelist) do
    if type(pattern)=="string" and pattern~="" then
     local ok,v=pcall(string.find,name:lower(),pattern:lower(),1,not p.ignorelistuseregex)
     if ok and v then return false end
    end
   end
  end
 end
 if force then return true end
 if p.filterraidmark and not isTrue(GetRaidTargetIndex(unit)) then return false end
 -- local change, as in the 1.12 version: the combat filter only applies while you are fighting yourself
 if p.filterincombat and isTrue(UnitAffectingCombat("player")) and not isTrue(UnitAffectingCombat(unit)) then return false end
 return true
end
C.eligible=eligible
local plates={}; C.plates=plates
local function candidates()
 local p=C.p; local out,known={},{}
 local function add(unit,force)
  if #out>=p.maxrow*p.maxcol or not eligible(unit,force) then return end
  local ok,guid=call(UnitGUID,unit)
  if ok and public(guid) and type(guid)=="string" then if known[guid] then return end else guid=nil end
  for _,u in ipairs(out) do if same(u,unit) then return end end
  out[#out+1]=unit; if guid then known[guid]=true end
 end
 add("target",p.alwaysshowcurrenttarget)
 if p.showfocus then add("focus",true) end
 if p.showpettarget then add("pettarget",false) end
 if p.shownameplates then
  local keys={} for unit in pairs(plates) do keys[#keys+1]=unit end
  table.sort(keys,function(a,b) return (tonumber(a:match("%d+")) or 0)<(tonumber(b:match("%d+")) or 0) end)
  for _,unit in ipairs(keys) do add(unit,false) end
 end
 return out
end
C.candidates=candidates
local rows={}; C.rows=rows
local function layoutSignature(p)
 return table.concat({p.curseiconsize,p.cursetimersize,p.maxcurses,p.spacing,tostring(p.auraborder),tostring(p.sortlatest),tostring(p.showothers),tostring(p.lockedspells),p.spellids},":")
end
local function makeAura(row)
 local p=C.p
 local ok,a=pcall(CreateFrame,"AuraContainer",nil,row,"CustomAuraContainerTemplate")
 if not ok then C.auraError=tostring(a); return end
 local iconSize,timerSize,outline=p.curseiconsize,p.cursetimersize,p.auraborder
 local ids={} for id in p.spellids:gmatch("%d+") do ids[tonumber(id)]=true end
 local options={maxFrameCount=p.maxcurses,
  layout={elementSpacing=p.spacing,lineSpacing=p.spacing,elementWidth=iconSize,elementHeight=iconSize},
  initializeFrame=function(button)
   button:SetSize(iconSize,iconSize)
   button:EnableMouse(true)
   if button.SetTooltipAnchorPoint then button:SetTooltipAnchorPoint("ANCHOR_BOTTOMLEFT",0,0) end
   local icon=button:CreateTexture(nil,"ARTWORK"); icon:SetAllPoints(); icon:SetTexCoord(.07,.93,.07,.93); button:SetIcon(icon)
   local timer=button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); timer:SetPoint("BOTTOM",button,"BOTTOM",0,1); font(timer,timerSize); button:SetDurationText(timer)
   if button.SetApplicationCount then
    local count=button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); count:SetPoint("TOPRIGHT",button,"TOPRIGHT",-1,-1); font(count,math.max(8,timerSize-2)); button:SetApplicationCount(count)
   end
   if outline then border(button,.45,.45,.45,1) end
  end}
 if AuraContainerSortMethod then options.sortMethod=AuraContainerSortMethod.ExpirationOnly end
 if AuraContainerSortDirection then options.sortDirection=p.sortlatest and AuraContainerSortDirection.Reverse or AuraContainerSortDirection.Normal end
 if p.lockedspells and next(ids) then options.candidateFilters={includeSpellIDs=ids} end
 local success,err=pcall(function()
  a:SetSize(p.maxcurses*(iconSize+p.spacing),iconSize)
  if a.SetFlowLayoutAnchorPoint then a:SetFlowLayoutAnchorPoint("TOPLEFT") end
  if a.SetFlowLayoutMaximumLineSize then a:SetFlowLayoutMaximumLineSize(p.maxcurses*(iconSize+p.spacing)) end
  if a.SetFlowLayoutGrowthDirection then a:SetFlowLayoutGrowthDirection(1,-1) end
  if a.SetFlowLayoutAxis and AnchorUtil and AnchorUtil.FlowLayoutAxis then a:SetFlowLayoutAxis(AnchorUtil.FlowLayoutAxis.Horizontal) end
  a:AddAuraGroup("debuffs",p.showothers and "HARMFUL" or "HARMFUL|PLAYER",options)
 end)
 if not success then a:Hide(); C.auraError=tostring(err); return end
 row.aura=a
end
local function makeRow(parent)
 local row=CreateFrame("Frame",nil,parent); row:Hide()
 row.bar=CreateFrame("StatusBar",nil,row); row.bar:SetMinMaxValues(0,1); row.bar:SetValue(1)
 row.bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar"); row.bar:SetStatusBarColor(.22,.62,.22)
 row.bg=tex(row.bar,"BACKGROUND",.12,.12,.12,.9); row.bg:SetAllPoints()
 row.name=row.bar:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); row.name:SetJustifyH("LEFT"); row.name:SetPoint("LEFT",4,0); row.name:SetPoint("RIGHT",-3,0); row.name:SetWordWrap(false)
 row.mark=row:CreateTexture(nil,"OVERLAY"); row.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
 row.arrow=row:CreateFontString(nil,"OVERLAY","GameFontNormal"); row.arrow:SetText("›"); row.arrow:SetTextColor(1,.82,.1)
 row.elite=row:CreateTexture(nil,"OVERLAY"); row.elite:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Elite"); row.elite:SetTexCoord(.45,.98,.03,.35)
 row.highlight=border(row,1,.77,.1,.9); row.barborder=border(row.bar,.42,.42,.42,1)
 row.preview={}
 makeAura(row)
 return row
end
local function configureRow(row,index)
 local p=C.p; local h=math.max(p.height,p.curseiconsize,p.showraidicons and 16 or 0)
 local markWidth=p.showraidicons and (h+p.spacing) or 0
 local arrowWidth=p.showtargetindicator and 10 or 0
 local hpWidth=p.healthwidth
 local iconWidth=p.maxcurses*(p.curseiconsize+p.spacing)
 local width=arrowWidth+markWidth+hpWidth+p.spacing+iconWidth
 row:SetSize(width,h)
 row:ClearAllPoints()
 local col=math.floor((index-1)/p.maxrow); local line=(index-1)%p.maxrow
 row:SetPoint(p.expandupwards and "BOTTOMLEFT" or "TOPLEFT",C.body,p.expandupwards and "BOTTOMLEFT" or "TOPLEFT",col*(width+12),(p.expandupwards and 1 or -1)*line*(h+p.spacing))
 row.bar:ClearAllPoints(); row.bar:SetSize(hpWidth,p.height)
 local hpX=p.invertbars and iconWidth+p.spacing or arrowWidth+markWidth
 row.bar:SetPoint("LEFT",row,"LEFT",hpX,0)
 row.bar:SetStatusBarTexture(p.modernhealth and "Interface\\Buttons\\WHITE8X8" or "Interface\\TargetingFrame\\UI-StatusBar")
 row.bar:GetStatusBarTexture():SetAlpha(p.showhealthbar and 1 or 0); row.bg:SetShown(p.showhealthbar)
 row.name:SetShown(p.showunitname); font(row.name,p.textsize)
 row.arrow:ClearAllPoints(); row.arrow:SetPoint("LEFT",row,"LEFT",p.invertbars and iconWidth+hpWidth+p.spacing+markWidth or 0,0)
 row.mark:ClearAllPoints(); row.mark:SetSize(h,h); row.mark:SetPoint("LEFT",row,"LEFT",p.invertbars and iconWidth+hpWidth+p.spacing or arrowWidth,0)
 row.elite:SetSize(22,12); row.elite:ClearAllPoints(); row.elite:SetPoint("BOTTOMRIGHT",row.bar,"TOPRIGHT",1,-3)
 showBorder(row.barborder,p.healthborder)
 if row.aura then row.aura:ClearAllPoints(); row.aura:SetPoint("TOPLEFT",row,"LEFT",p.invertbars and 0 or hpX+hpWidth+p.spacing,p.curseiconsize/2) end
 return width,h
end
local previewIcons={136139,136118,135817,136188,136121,136116,136169,136197}
local function renderPreview(row,i)
 if row.aura then row.aura:Hide() end
 row.bar:GetStatusBarTexture():SetAlpha(C.p.showhealthbar and 1 or 0)
 row.bar:SetMinMaxValues(0,100); row.bar:SetValue(math.max(10,100-i*11)); row.name:SetText(({"Elite target","Rare elite","Training dummy","Enemy"})[(i-1)%4+1]); row.bar:SetStatusBarColor(.25,.65,.25)
 local p=C.p; row.arrow:SetShown(i==1 and p.showtargetindicator); showBorder(row.highlight,i==1 and p.showtargetindicator)
 row.mark:SetShown(p.showraidicons); if p.showraidicons and SetRaidTargetIconTexture then SetRaidTargetIconTexture(row.mark,(i-1)%8+1) end
 row.elite:SetShown(p.showelitedragon and i<=2); row.elite:SetDesaturated(i==2)
 for j=1,p.maxcurses do
  local icon=row.preview[j]
  if not icon then icon=CreateFrame("Frame",nil,row); row.preview[j]=icon; icon.tex=icon:CreateTexture(nil,"ARTWORK"); icon.tex:SetAllPoints(); icon.time=icon:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); icon.time:SetPoint("BOTTOM",0,1) end
  icon:SetSize(p.curseiconsize,p.curseiconsize); icon:ClearAllPoints(); icon:SetPoint("LEFT",row,"LEFT",(p.invertbars and 0 or ((p.showtargetindicator and 10 or 0)+(p.showraidicons and (math.max(p.height,p.curseiconsize,16)+p.spacing) or 0)+p.healthwidth+p.spacing))+(j-1)*(p.curseiconsize+p.spacing),0)
  icon.tex:SetTexture(previewIcons[(j-1)%#previewIcons+1]); font(icon.time,p.cursetimersize); icon.time:SetText(tostring(2+j*3-math.floor(GetTime()%3))); icon:SetShown(j<=math.min(p.maxcurses,2+i))
 end
 for j=p.maxcurses+1,#row.preview do row.preview[j]:Hide() end
end
local function renderUnit(row,unit)
 local p=C.p
 for _,v in ipairs(row.preview) do v:Hide() end
 if row.aura then
  if row.unit~=unit or row.boundRevision~=C.tokenRevision then
   local ok,err=pcall(row.aura.SetUnit,row.aura,unit)
   if not ok then C.auraError=tostring(err); row.aura:Hide(); row.unit=nil else row.unit=unit; row.boundRevision=C.tokenRevision; row.aura:Show() end
  else row.aura:Show() end
 end
 local ok=pcall(function() row.bar:SetMinMaxValues(0,UnitHealthMax(unit)); row.bar:SetValue(UnitHealth(unit)) end)
 if not ok then row.bar:SetMinMaxValues(0,1); row.bar:SetValue(0) end
 row.bar:GetStatusBarTexture():SetAlpha(ok and p.showhealthbar and 1 or 0)
 row.bar:SetStatusBarColor(.23,.58,.23)
 -- SetText is a display sink; never concatenate, measure or compare a restricted name.
 local name=UnitName(unit); if public(name) and name==nil then name=unit end
 if not pcall(row.name.SetText,row.name,name) then row.name:SetText(unit) end
 local target=same(unit,"target"); row.arrow:SetShown(p.showtargetindicator and target); showBorder(row.highlight,p.showtargetindicator and target)
 local mark=GetRaidTargetIndex(unit); local hasMark=p.showraidicons and public(mark) and type(mark)=="number" and mark>=1 and mark<=8
 row.mark:SetShown(hasMark); if hasMark and SetRaidTargetIconTexture then SetRaidTargetIconTexture(row.mark,mark) end
 local class=UnitClassification(unit); local elite=public(class) and (class=="elite" or class=="rareelite" or class=="worldboss")
 row.elite:SetShown(p.showelitedragon and elite); row.elite:SetDesaturated(public(class) and class=="rareelite")
end
function C.Refresh()
 if not C.root then return end
 local p=C.p
 if not p.enabled then C.root:Hide(); return end
 local units=C.testMode and {} or candidates()
 local n=C.testMode and math.min(4,p.maxrow*p.maxcol) or #units
 local w,h=1,1
 for i=1,math.max(n,1) do
  local row=rows[i]; if not row then row=makeRow(C.body); rows[i]=row end
  if row.layoutRevision~=C.layoutRevision then row.w,row.h=configureRow(row,i); row.layoutRevision=C.layoutRevision end
  w,h=row.w,row.h
  if i<=n then if C.testMode then renderPreview(row,i) else renderUnit(row,units[i]) end; row:Show() else row:Hide() end
 end
 for i=n+1,#rows do rows[i]:Hide() end
 local cols=math.max(1,math.ceil(n/p.maxrow)); local lines=math.max(1,math.min(n,p.maxrow))
 local bw,bh=cols*w+(cols-1)*12,lines*(h+p.spacing)-p.spacing
 local rw,rh=math.max(200,bw)+8,bh+(p.showtitle and 26 or 4)+(p.showgcdbar and p.gcdbarheight+4 or 0)
 if C.lastW~=rw or C.lastH~=rh or C.lastBW~=bw or C.lastBH~=bh then
  C.body:SetSize(bw,bh); C.root:SetSize(rw,rh); C.lastW,C.lastH,C.lastBW,C.lastBH=rw,rh,bw,bh
 end
 C.empty:SetShown(n==0 and (C.auraError~=nil or not p.locked and not p.clickthrough)); C.empty:SetText(C.auraError and "Aura API unavailable: /cursive status" or "No visible enemies")
 C.root:Show()
end
function C.Apply()
 if not C.root then return end
 local p=C.p; C.layoutRevision=(C.layoutRevision or 0)+1; C.root:SetScale(p.scale); C.root:ClearAllPoints(); C.root:SetPoint(p.anchor,UIParent,p.anchor,p.x,p.y)
 C.title:SetShown(p.showtitle); C.gear:SetShown(p.showtitle and not p.clickthrough); C.bg:SetShown(p.showbackdrop); C.root:EnableMouse(not p.locked and not p.clickthrough)
 C.body:ClearAllPoints(); C.body:SetPoint("TOPLEFT",C.root,"TOPLEFT",4,p.showtitle and -24 or -2)
 C.gcd:SetSize(p.gcdbarwidth,p.gcdbarheight); C.gcd:SetShown(p.showgcdbar); if not p.showgcdbar then C.gcdEnd=nil end
 local color=p.gcdbarcolor; C.gcd:SetStatusBarColor(tonumber(color.r) or 1,tonumber(color.g) or .85,tonumber(color.b) or .1)
 C.Refresh()
end
function C.SetTestMode(v) C.testMode=not not v; C.Refresh() end
function C.UpdateGCD()
 if not C.gcd or not C.p.showgcdbar then return end
 local ok,d=call(C_Spell and C_Spell.GetSpellCooldown,61304)
 if not ok or not public(d) or type(d)~="table" or not public(d.startTime) or not public(d.duration) or type(d.startTime)~="number" or type(d.duration)~="number" then C.gcdEnd=nil; C.gcd:SetValue(0); return end
 if d.duration<=0 or d.duration>2.5 then C.gcdEnd=nil; C.gcd:SetValue(0); return end
 C.gcdDuration=d.duration; C.gcdEnd=d.startTime+d.duration
end
function C.Initialize()
 C.LoadDB(); local p=C.p
 if C_AddOns and C_AddOns.LoadAddOn then pcall(C_AddOns.LoadAddOn,"Blizzard_AuraContainer") end
 local root=CreateFrame("Frame","CursiveForeverTracker",UIParent); C.root=root; root:SetClampedToScreen(true); root:SetMovable(true); root:RegisterForDrag("LeftButton")
 root:SetScript("OnDragStart",function(self) if not C.p.locked and not C.p.clickthrough then self:StartMoving() end end)
 root:SetScript("OnDragStop",function(self) self:StopMovingOrSizing(); local point,_,_,x,y=self:GetPoint(); C.p.anchor=point; C.p.x=x; C.p.y=y; C.saved.anchor=point; C.saved.x=x; C.saved.y=y end)
 local bg=tex(root,"BACKGROUND",.025,.025,.025,.75); bg:SetAllPoints(); C.bg=bg
 local title=root:CreateFontString(nil,"OVERLAY","GameFontNormal"); title:SetPoint("TOPLEFT",4,-5); title:SetText("Cursive"); C.title=title
 local gear=CreateFrame("Button",nil,root,"UIPanelButtonTemplate"); gear:SetSize(64,20); gear:SetPoint("TOPRIGHT",-3,-2); gear:SetText("Options"); gear:SetScript("OnClick",function() if C.ToggleOptions then C.ToggleOptions() end end); C.gear=gear
 C.body=CreateFrame("Frame",nil,root); C.empty=C.body:CreateFontString(nil,"OVERLAY","GameFontDisableSmall"); C.empty:SetPoint("TOPLEFT",3,-2)
 C.gcd=CreateFrame("StatusBar",nil,root); C.gcd:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8"); C.gcd:SetMinMaxValues(0,1); C.gcd:SetValue(0); C.gcd:SetPoint("BOTTOMLEFT",4,2)
 C.activeSignature=layoutSignature(p); C.layoutRevision=0
 -- Build all configured rows before combat; the native container owns its buttons.
 for i=1,p.maxrow*p.maxcol do rows[i]=makeRow(C.body) end
 C.Apply(); C.UpdateGCD(); C.Print("Forever alpha loaded. /cursive for options; /cursive help for commands.")
end
local events=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_TARGET_CHANGED","PLAYER_FOCUS_CHANGED","UNIT_TARGET","UNIT_HEALTH","UNIT_MAXHEALTH","NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","SPELL_UPDATE_COOLDOWN","RAID_TARGET_UPDATE"}) do pcall(events.RegisterEvent,events,event) end
events:SetScript("OnEvent",function(_,event,unit)
 if event=="PLAYER_LOGIN" then C.Initialize(); return end
 if not C.root then return end
 if event=="PLAYER_TARGET_CHANGED" or event=="PLAYER_FOCUS_CHANGED" or event=="NAME_PLATE_UNIT_ADDED" or event=="NAME_PLATE_UNIT_REMOVED" or event=="UNIT_TARGET" or event=="PLAYER_ENTERING_WORLD" then C.tokenRevision=(C.tokenRevision or 0)+1 end
 if event=="NAME_PLATE_UNIT_ADDED" and public(unit) and type(unit)=="string" then plates[unit]=true end
 if event=="NAME_PLATE_UNIT_REMOVED" and public(unit) and type(unit)=="string" then plates[unit]=nil end
 if event=="PLAYER_ENTERING_WORLD" then
  for k in pairs(plates) do plates[k]=nil end
  for i=1,40 do local token="nameplate"..i; if isTrue(UnitExists(token)) then plates[token]=true end end
 end
 if event=="SPELL_UPDATE_COOLDOWN" or event=="PLAYER_REGEN_ENABLED" then C.UpdateGCD() end
 C.dirty=true
end)
local elapsed=0
 events:SetScript("OnUpdate",function(_,dt)
 if not C.root then return end
 if C.gcdEnd then local left=math.max(0,C.gcdEnd-GetTime()); C.gcd:SetValue(left/C.gcdDuration); if left==0 then C.gcdEnd=nil end end
 elapsed=elapsed+dt; if elapsed>=.25 then elapsed=0; if C.p.enabled then C.Refresh() end; C.dirty=false end
end)
local reloadKeys={curseiconsize=true,cursetimersize=true,maxcurses=true,spacing=true,auraborder=true,sortlatest=true,showothers=true,lockedspells=true,spellids=true}
function C.ApplyChanges()
 for k,v in pairs(C.saved) do if not reloadKeys[k] then C.p[k]=type(v)=="table" and clone(v) or v end end
 C.Apply(); C.UpdateGCD()
end
function C.NeedsReload() return C.activeSignature~=layoutSignature(C.saved) end
