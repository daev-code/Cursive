"""Which nearby enemies are listed, in and out of combat."""
import lupa.lua51 as lupa; from pathlib import Path
T=Path(__file__).resolve().parent; L=lupa.LuaRuntime(encoding='utf-8')
L.execute(r'''
U={player={friend=true},target={},nameplate1={enemy=true},nameplate2={},nameplate3={combat=true},nameplate4={enemy=true,dead=true},nameplate5={friend=true}}
for k,u in pairs(U) do u.guid=k end
function UnitExists(u) return U[u]~=nil end function UnitIsDeadOrGhost(u) return U[u].dead or false end
function UnitCanAttack(_,u) return not U[u].friend end function UnitIsEnemy(_,u) return U[u].enemy or false end
function UnitAffectingCombat(u) return U[u].combat or false end function UnitName(u) return u end function UnitGUID(u) return U[u].guid end
function UnitIsUnit(a,b) return a==b end function GetRaidTargetIndex() end
function CreateFrame() return setmetatable({},{__index=function() return function() end end}) end
''')
L.execute((T/'saved/Cursive.lua').read_text(encoding='utf-8')); C=L.eval('{}')
L.eval('function(s,c) assert(loadstring(s))("Cursive",c) end')((T.parent/'Cursive/Forever.lua').read_text(encoding='utf-8'),C)
C.LoadDB()
for i in range(1,6): C.plates['nameplate%d'%i]=True
get=lambda: list(C.candidates().values())
got=get(); print('out of combat',got); assert got==['target','nameplate1','nameplate2','nameplate3']
L.execute('U.player.combat=true'); got=get(); print('fighting',got); assert got==['target','nameplate3']
C.saved.filterincombat=False; C.LoadDB(); assert not C.p.filterincombat; print('own choice kept')
