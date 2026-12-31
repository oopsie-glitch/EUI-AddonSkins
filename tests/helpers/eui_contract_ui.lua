-- Native services for pinned engine contracts, not a rendering/taint simulator.
local UI = {objects = {}, counts = {}, seen = {}, errors = {}, fail = nil, secret = {}}
local unpack = table.unpack or unpack
function UI.hit(method, object)
    UI.counts[method] = (UI.counts[method] or 0) + 1
    UI.seen[method] = (UI.seen[method] or 0) + 1
    local f = UI.fail
    if f and f.method == method and (not f.object or f.object == object)
        and (f.every or UI.seen[method] == f.at) and f.remaining > 0 then
        f.remaining = f.remaining - 1
        error('CONTRACT_FAULT:' .. method, 0)
    end
end
function UI.fault(method, at, remaining, object)
    UI.seen = {}; UI.fail = {method=method, at=at or 1, remaining=remaining or 1, object=object}
end
function UI.clear() UI.fail = nil; UI.seen = {} end
local region, frame = {}, {}
function region:GetObjectType() return self.kind end
function region:IsObjectType(kind) return self.kind == kind end
function region:IsForbidden() return self.forbidden or false end
function region:IsProtected() return self.protected or false end
function region:GetParent() return self.parent end
function region:GetName() return self.name end
function region:GetAlpha() return self.alpha end
function region:SetAlpha(a) UI.hit('SetAlpha',self); self.alpha=a end
function region:SetShown(v) self.shown=v end
function region:IsShown() return self.shown end
function region:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function region:Show() self.shown=true; if self.scripts and self.scripts.OnShow then self.scripts.OnShow(self) end end
function region:Hide() self.shown=false; if self.scripts and self.scripts.OnHide then self.scripts.OnHide(self) end end
function region:SetTexture(v) UI.hit('SetTexture',self); self.texture=v end
function region:GetTexture() return self.texture end
function region:SetAtlas(v) UI.hit('SetAtlas',self); self.atlas=v end
function region:GetAtlas() return self.atlas end
function region:SetColorTexture(...) UI.hit('SetColorTexture',self); self.color={...} end
function region:SetVertexColor(...) UI.hit('SetVertexColor',self); self.color={...} end
function region:GetVertexColor() return unpack(self.color or {1,1,1,1}) end
function region:SetBlendMode(v) self.blend=v end
function region:SetDrawLayer(l,s) self.layer,self.sublevel=l,s end
function region:GetDrawLayer() return self.layer,self.sublevel end
function region:SetTexCoord(...) UI.hit('SetTexCoord',self); self.uv={...} end
function region:GetTexCoord() return unpack(self.uv or {0,1,0,1}) end
function region:ClearAllPoints() self.points={} end
function region:SetPoint(...) UI.hit('SetPoint',self); self.points[#self.points+1]={...} end
function region:SetAllPoints(target) UI.hit('SetAllPoints',self); self.allPoints=target end
function region:GetPoint(i) return unpack(self.points[i or 1] or {}) end
function region:GetNumPoints() return #self.points end
function region:SetWidth(v) self.width=v end
function region:SetHeight(v) self.height=v end
function region:SetSize(w,h) self.width,self.height=w,h end
function region:GetWidth() return self.width end
function region:GetHeight() return self.height end
function region:GetSize() return self.width,self.height end
function region:GetEffectiveScale() return 1 end
function region:SetFont(...) self.font={...} end
function region:GetFont() return unpack(self.font or {'native',12,''}) end
function region:SetTextColor(...) self.textColor={...} end
function region:GetTextColor() return unpack(self.textColor or {1,1,1,1}) end
function region:SetText(text) self.text=text end
function region:GetText() return self.text end
setmetatable(frame,{__index=region})
function frame:GetRegions() return unpack(self.regions) end
function frame:GetChildren() return unpack(self.children) end
function frame:GetNumRegions() return #self.regions end
function frame:GetNumChildren() return #self.children end
function frame:CreateTexture(_,layer,_,sublevel)
    UI.hit('CreateTexture',self)
    local t=UI.object('Texture',self);t.layer,t.sublevel=layer,sublevel
    self.regions[#self.regions+1]=t; return t
end
function frame:CreateFontString(_,layer)
    local t=UI.object('FontString',self);t.layer=layer
    self.regions[#self.regions+1]=t; return t
end
function frame:GetFrameLevel() return self.level end
function frame:SetFrameLevel(v) self.level=v end
function frame:HookScript(name,fn)
    UI.hit('HookScript',self)
    local old=self.scripts[name]
    self.scripts[name]=function(...) if old then old(...) end;return fn(...) end
end
function frame:SetScript(name,fn) UI.hit('SetScript',self);self.scripts[name]=fn end
function frame:HasScript() return true end
function frame:RegisterEvent(name) self.events[name]=true end
function frame:UnregisterEvent(name) self.events[name]=nil end
function frame:EnableMouse(v) self.mouse=v end
function frame:GetBackdrop() return self.backdrop end
function frame:SetBackdrop(value) UI.hit('SetBackdrop',self);self.backdrop=value end
function frame:GetFontString() return self.label end
function UI.object(kind,parent,name)
    local isRegion=kind=='Texture' or kind=='FontString'
    local f=setmetatable({kind=kind or 'Frame',parent=parent,name=name,alpha=1,shown=true,
        width=300,height=200,level=parent and parent.level and parent.level+1 or 1,
        points={},children={},regions={},scripts={},events={}}, {__index=isRegion and region or frame})
    UI.objects[#UI.objects+1]=f
    if parent and not isRegion then parent.children[#parent.children+1]=f end
    return f
end
function UI.CreateFrame(kind,name,parent)
    UI.hit('CreateFrame',parent)
    return UI.object(kind,parent,name)
end
function UI.total(kind)
    local n=0;for _,o in ipairs(UI.objects)do if not kind or o.kind==kind then n=n+1 end end;return n
end
function UI.install()
    UI.globalNames={'CreateFrame','InCombatLockdown','issecretvalue','geterrorhandler','hooksecurefunc'}
    UI.previous={};for _,name in ipairs(UI.globalNames)do UI.previous[name]=rawget(_G,name)end
    CreateFrame=UI.CreateFrame
    InCombatLockdown=function()return UI.combat or false end
    issecretvalue=function(x)return x==UI.secret end
    geterrorhandler=function()return function(err)UI.errors[#UI.errors+1]=err end end
    hooksecurefunc=function(object,key,callback)
        UI.hit('hooksecurefunc',object);local original=object[key]
        object[key]=function(...)
            local out=table.pack(original(...));callback(...);return unpack(out,1,out.n)
        end
    end
end
function UI.restore()
    for _,name in ipairs(UI.globalNames or {})do _G[name]=UI.previous[name]end
end
return UI
