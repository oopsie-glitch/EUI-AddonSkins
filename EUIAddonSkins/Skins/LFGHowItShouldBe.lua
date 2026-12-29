local _, ns = ...
local function Forever()
    return WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
end
local function App()
    local a = _G.LFGEnhanced
    if type(a) == "table" and type(a.GetTutorialContext) == "function"
        and a.Options and type(a.Options.Show) == "function" then return a end
end
local function DefineSkin()
ns.RegisterModule("LFGHowItShouldBe", "LFG - How It Should Be", function()
    return Forever() and App() ~= nil
end, function(S, module)
    local app = App()
    local H = ns.CreateSkinHelper(S, module)
    local soft = ns.CreateSoftSkin(S, module)
    local roots, states, art = setmetatable({}, {__mode="k"}), setmetatable({}, {__mode="k"}), setmetatable({}, {__mode="k"})
    local excluded = setmetatable({}, {__mode="k"})
    local generation, pending, headerFound, excludedRaid = 1, false, false, nil
    local panels=setmetatable({}, {__mode="k"})
    local sides, rows, sorts = setmetatable({}, {__mode="k"}),
        setmetatable({}, {__mode="k"}), setmetatable({}, {__mode="k"})
    local Walk, Discover, Refresh, ChromeGroup, Creation, Who
    local creationButtons=setmetatable({}, {__mode="k"})
    local creationEpoch=0
    local filterChoices=setmetatable({}, {__mode="k"})
    local menuOptions = {compactChecks=true, modernChecks=true}
    local function Ready()
        if not ns.IsEnabled(module) then return false end
        if InCombatLockdown and InCombatLockdown() then pending=true; return false end
        return true
    end
    local function Safe(f) return H.Allowed(f) end
    -- Renderer-returned coordinates/sizes can differ by <0.001 UI units.
    -- This is numerical tolerance only; owner, asset, layer and anchor IDs stay exact.
    local function Near(value,expected)
        if issecretvalue and issecretvalue(value) then return false end
        return type(value)=="number" and math.abs(value-expected)<=0.001
    end
    local function Visible(f)
        return f and (f.IsVisible and f:IsVisible() or not f.IsVisible and f:IsShown())
    end
    local function Native(f)
        if f == _G.LFGParentFrame or f == _G.LFGBrowseFrame or f == _G.LFGListingFrame
            or f == _G.LFGWhoListFrame or f == _G.LFGInvitePopup then return true end
        local name = f.GetName and f:GetName()
        return type(name) == "string" and name:match("^StaticPopup") ~= nil
    end
    local function Owned(f)
        for _=1,24 do
            if not Safe(f) or Native(f) then return false end
            if roots[f] then return true end
            f=f:GetParent()
        end
        return false
    end
    local function Texture(t) return H.Texture(t) end
    local function Fade(state,t)
        if not Texture(t) then return end
        local alpha=t:GetAlpha()
        if issecretvalue and issecretvalue(alpha) then return end
        if state.alpha[t] == nil then state.alpha[t]=alpha end
        if state.hidden and state.hidden[t]~=nil then
            local shown=t:IsShown()
            if issecretvalue and issecretvalue(shown) then return end
            if not shown then return end -- already suppressed; no failed rewrite
        end
        if alpha~=0 then t:SetAlpha(0) end
        -- The live client reports SetAlpha(0) -> GetAlpha()==1 for qualified
        -- decorative gradients. Do not assume the opacity write took effect.
        -- Hide only this already-selected texture, never its frame/control.
        local after=t:GetAlpha()
        if not (issecretvalue and issecretvalue(after)) and after~=0 then
            local shown=t:IsShown()
            if issecretvalue and issecretvalue(shown) then return end
            state.hidden=state.hidden or {}
            if state.hidden[t]==nil then state.hidden[t]=shown end
            if shown then t:Hide() end
        end
    end
    local function RestoreHidden(state)
        for t,shown in pairs(state.hidden or {}) do
            if Texture(t) then t:SetShown(shown) end
        end
        if state.hidden then wipe(state.hidden) end
    end
    local function Chrome(f,state,all)
        for _,t in ipairs({f:GetRegions()}) do
            if Texture(t) and t ~= state.hover and t~=f.euiAddonSkinsUnreadGlow and not art[t] then
                local layer=t:GetDrawLayer()
                if all or layer=="BACKGROUND" or layer=="BORDER" then Fade(state,t) end
            end
        end
    end
    local function Backdrop(f,state)
        if f.GetBackdrop and f.SetBackdrop then
            local old=f:GetBackdrop()
            if old then
                if not state.backdrop then state.backdrop={value=old,color={f:GetBackdropColor()},border={f:GetBackdropBorderColor()}} end
                f:SetBackdrop(nil)
            end
        end
    end
    local function ShowOpaque(t)
        -- Repainting a solid image is not a region-opacity restoration.
        -- Only our own opaque matte fills use this, never native/semantic art.
        if t:GetAlpha()~=1 then t:SetAlpha(1) end
        if not t:IsShown() then t:Show() end
    end
    local function Surface(f,state,kind)
        if kind=="panel" or kind=="window" or kind=="header" then
            -- Browse's source backing covers native results at THIS level.
            -- Moving that fill to a lower child breaks the masking contract.
            if not state.fill then
                -- BuildPanel's upper slice originally covers native host art
                -- at OVERLAY/7. A lower replacement lets that art show through.
                local upper=kind=="header" and roots[f]=="header"
                state.fill=f:CreateTexture(nil,upper and "OVERLAY" or "BACKGROUND",nil,upper and 7 or -8)
                state.fill:SetAllPoints(f);art[state.fill]=true
            end
            local r,g,b = S.GetPanelColor()
            if kind=="header" and panels[f]=="header" then
                r,g,b=math.min(1,r*1.16),math.min(1,g*1.16),math.min(1,b*1.16)
                if not state.rule then
                    state.rule=f:CreateTexture(nil,"BORDER",nil,1);art[state.rule]=true
                    state.rule:SetPoint("BOTTOMLEFT");state.rule:SetPoint("BOTTOMRIGHT");state.rule:SetHeight(1)
                end
                local ar,ag,ab=S.GetAccentColor()
                state.rule:SetColorTexture(ar,ag,ab,.22);state.rule:Show()
            end
            state.fill:SetColorTexture(r,g,b,1);ShowOpaque(state.fill)
            return
        end
        if not state.host then
            local host=CreateFrame("Frame",nil,f)
            art[host]=true
            host:EnableMouse(false); host:SetAllPoints(f)
            host:SetFrameLevel(math.max(0,f:GetFrameLevel()-(kind=="header" and 0 or 1)))
            if kind=="input" then S.EditBox(host)
            else S.Panel(host,{noBorder=kind=="panel" or kind=="header"}) end
            state.host=host
        end
        if not state.host:IsShown() then state.host:Show() end
    end
    local function Text(f)
        for _,key in ipairs({"Text","text","label","caption"}) do
            local t=f[key]
            if Safe(t) and t:GetObjectType()=="FontString" then return t end
        end
        local t=f.GetFontString and f:GetFontString()
        if Safe(t) and t:GetObjectType()=="FontString" then return t end
        for _,r in ipairs({f:GetRegions()}) do
            if Safe(r) and r:GetObjectType()=="FontString" then return r end
        end
    end
    local function MenuDescription(owner,description)
        if Ready() and Owned(owner) and ns.PreparePopupDescription then
            ns.PreparePopupDescription(S,module,owner,description,menuOptions)
        end
    end
    local function Primitive(f,state,method,...)
        if not soft[method] then return end
        local before={}
        for _,c in ipairs({f:GetChildren()}) do before[c]=true end
        for _,t in ipairs({f:GetRegions()}) do before[t]=true end
        soft[method](f,...)
        state.added=state.added or {}
        for _,c in ipairs({f:GetChildren()}) do
            if not before[c] then art[c]=true;state.added[#state.added+1]=c end
        end
        for _,t in ipairs({f:GetRegions()}) do
            if not before[t] then art[t]=true;state.added[#state.added+1]=t end
        end
    end
    local function Paint(f,state,kind)
        for _,t in ipairs(state.added or {}) do if not t:IsShown() then t:Show() end end
        if kind=="dropdown" then
            Backdrop(f,state);Chrome(f,state)
            Fade(state,f.Background);Fade(state,f.Arrow)
            if not state.dropdown then Primitive(f,state,"Dropdown");state.dropdown=true end
            if not state.menu then
                state.menu=true;H.Hook(f,"RegisterMenu",MenuDescription)
            end
            if f.GetMenuDescription then MenuDescription(f,f:GetMenuDescription()) end
        elseif kind=="check" or kind=="rolecheck" then
            -- Existing shared primitive owns only this addon-owned native check.
            if not state.check then
                local native={}
                for _,child in ipairs({f:GetChildren()}) do native[child]=true end
                for _,t in ipairs({f:GetRegions()}) do native[t]=true end
                S.Checkbox(f,{borderInset=4,stockCheck=kind=="rolecheck",hover=kind=="rolecheck" and .18 or nil})
                -- Children created synchronously by this call are EUI decoration.
                -- Existing native children remain eligible for normal discovery.
                state.checkArt={}
                for _,child in ipairs({f:GetChildren()}) do
                    if not native[child] then art[child]=true;state.checkArt[#state.checkArt+1]=child end
                end
                for _,t in ipairs({f:GetRegions()}) do
                    if not native[t] then art[t]=true;state.checkArt[#state.checkArt+1]=t end
                end
                state.check=true
            end
            local size=math.min(14,f:GetWidth(),f:GetHeight())
            if kind~="rolecheck" and state.checkSize~=size then
                state.checkSize=size
                for _,t in ipairs(state.checkArt) do t:ClearAllPoints();t:SetPoint("CENTER",f,"CENTER");t:SetSize(size,size) end
                for _,getter in ipairs({"GetCheckedTexture","GetDisabledCheckedTexture"}) do
                    local t=f[getter] and f[getter](f)
                    if Texture(t) then t:ClearAllPoints();t:SetPoint("CENTER",f,"CENTER");t:SetSize(size-4,size-4) end
                end
            end
            local mark=f.GetCheckedTexture and f:GetCheckedTexture()
            if Texture(mark) then
                mark:SetVertexColor(1,1,1,1)
                if kind~="rolecheck" then mark:SetColorTexture(S.GetAccentColor()) end
            end
        elseif kind=="input" then
            Backdrop(f,state);Chrome(f,state);Surface(f,state,"input")
        elseif kind=="scroll" then
            local thumb=f:GetThumbTexture()
            if Texture(thumb) then
                Chrome(f,state,true)
                for _,button in ipairs({f.ScrollUpButton,f.ScrollDownButton}) do
                    if Safe(button) then
                        excluded[button]=true
                        for _,t in ipairs({button:GetRegions()}) do Fade(state,t) end
                    end
                end
                if not state.scrollThumb then
                    local t=f:CreateTexture(nil,"ARTWORK")
                    t:SetPoint("TOP",thumb,"TOP");t:SetPoint("BOTTOM",thumb,"BOTTOM");t:SetWidth(5)
                    t:SetColorTexture(.45,.45,.45,.9)
                    state.scrollThumb=t;art[t]=true
                end
                state.scrollThumb:Show()
            end
        elseif kind=="button" then
            Backdrop(f,state);Chrome(f,state)
            for _,t in ipairs({f:GetRegions()}) do
                if Texture(t) and not art[t] and t~=state.hover and t:GetDrawLayer()=="HIGHLIGHT" then Fade(state,t) end
            end
            for _,getter in ipairs({"GetNormalTexture","GetPushedTexture","GetDisabledTexture"}) do
                if f[getter] then
                    local t=f[getter](f)
                    if not art[t] then Fade(state,t) end
                end
            end
            if not state.button then
                Primitive(f,state,"Button",{"Icon","icon","IconMask","euiAddonSkinsRefreshIcon","euiAddonSkinsUnreadGlow"})
                state.button=true
            end
            if not S.Button and not state.hover then
                state.hover=f:CreateTexture(nil,"HIGHLIGHT")
                state.hover:SetAllPoints(f);state.hover:SetColorTexture(1,1,1,.07)
                art[state.hover]=true
            end
            if state.hover then state.hover:Show() end
        elseif kind=="strip" then
            Backdrop(f,state);Chrome(f,state,true)
        elseif kind=="sort" then
            Backdrop(f,state);Chrome(f,state)
            if type(f.SetupMenu)=="function" and not state.menu then
                state.menu=true;H.Hook(f,"RegisterMenu",MenuDescription)
                if f.GetMenuDescription then MenuDescription(f,f:GetMenuDescription()) end
            end
        elseif kind=="panel" or kind=="window" or kind=="header" then
            Backdrop(f,state);Chrome(f,state,kind=="header");Surface(f,state,kind)
        end
    end
    local function Semantic(f)
        if excluded[f] or art[f] then return true end
        -- Listing rows and icon controls keep native class, status and action art.
        if type(f.ActivateListing)=="function" and type(f.OpenContextMenu)=="function" then return true end
        if Texture(f.preview) or f.Unearned and f.Earned or Texture(f.fill) and Texture(f.border) then return true end
    end
    local function Row(f)
        if not Safe(f) or not Owned(f) or not Ready() then return end
        local state=rows[f]
        if state and state.generation==generation then return end
        if not state then state={colors={}};rows[f]=state end
        for _,t in ipairs({f:GetRegions()}) do
            if Texture(t) and t~=f.selection and t~=f.marker then
                local layer=t:GetDrawLayer()
                if layer=="HIGHLIGHT" and not f.unreadGradient then
                    if not state.colors[t] then state.colors[t]={t:GetVertexColor()} end
                    -- Preserve the native hover texture and activation logic.
                    t:SetVertexColor(.65,.65,.65,1)
                elseif layer=="BACKGROUND" then
                    if not state.colors[t] then state.colors[t]={t:GetVertexColor()} end
                    t:SetVertexColor(.6,.6,.6,1)
                end
            end
        end
        state.generation=generation
    end
    local function NeutralBorder(f,state)
        local border=f.border
        if not border.SetDesaturated or not border.IsDesaturated then return end
        if state.borderDesaturated==nil then state.borderDesaturated=border:IsDesaturated() end
        local function Apply(neutral)
            if border:IsDesaturated()~=neutral then border:SetDesaturated(neutral) end
        end
        if not state.borderHook then
            state.borderHook=true
            -- Only this verified owned filter's solid edge. Neutral decorations
            -- lose their warm hue; include/exclude colors remain native.
            H.Hook(border,"SetColorTexture",function(_,r,g,b)
                if not Ready() or not Owned(f) then return end
                if issecretvalue and (issecretvalue(r) or issecretvalue(g) or issecretvalue(b)) then return end
                local c=app.Theme and app.Theme.colors and app.Theme.colors.inputBorder
                local nr,ng,nb=.54,.42,.29
                if type(c)=="table" then nr,ng,nb=c[1],c[2],c[3] end
                Apply(Near(r,nr) and Near(g,ng) and Near(b,nb))
            end)
        end
        local choice=filterChoices[f]
        if choice then
            local db=choice.who and app.WhoList.view.classes or _G.LFGEnhancedCharacterDB
            local values=choice.who and db or db and db[choice.setting]
            Apply(not values or values[choice.key]==nil)
        elseif f.isClassFilter and Texture(f.classIcon) and f.classIcon.GetAtlas then
            local atlas=f.classIcon:GetAtlas()
            if not (issecretvalue and issecretvalue(atlas)) and type(atlas)=="string" then
                local key=atlas:match("^groupfinder%-icon%-class%-(%a+)$")
                local db=_G.LFGEnhancedCharacterDB
                if key then Apply(not db or not db.classFilters or db.classFilters[key:upper()]==nil) end
            end
        end
    end
    Walk = function(f,depth)
        depth=depth or 0
        if depth>20 or not Safe(f) or Native(f) then return end
        if type(f.ActivateListing)=="function" and type(f.OpenContextMenu)=="function" then Row(f);return end
        if Semantic(f) then
            if not art[f] and Texture(f.border) and Texture(f.fill) then
                local state=states[f]
                if not state then state={alpha={}};states[f]=state end
                if state.generation~=generation then
                    state.borderColor=state.borderColor or {f.border:GetVertexColor()}
                    f.border:SetVertexColor(.45,.45,.45,1)
                    -- Exact MakeClassBar / MakeRoleBar controls. Keep the
                    -- native state-coloured border and slash/check indicators;
                    -- replace only their brown centre and decorative hover.
                    local filter=f.isClassFilter==true and Texture(f.classIcon)
                        or Texture(f.icon) and Texture(f.disabledSlash)
                    if filter and Owned(f) then
                        NeutralBorder(f,state)
                        Fade(state,f.fill)
                        for _,t in ipairs({f:GetRegions()}) do
                            if Texture(t) and not art[t] and t:GetDrawLayer()=="HIGHLIGHT" then Fade(state,t) end
                        end
                        if not state.filterFill then
                            state.filterFill=f:CreateTexture(nil,"BACKGROUND",nil,2);art[state.filterFill]=true
                            state.filterFill:SetAllPoints(f.fill)
                            state.filterHover=f:CreateTexture(nil,"HIGHLIGHT");art[state.filterHover]=true
                            state.filterHover:SetAllPoints(f)
                            state.added={state.filterFill,state.filterHover}
                        end
                        local r,g,b=S.GetPanelColor()
                        state.filterFill:SetColorTexture(r,g,b,1);state.filterFill:Show()
                        state.filterHover:SetColorTexture(1,1,1,.06);state.filterHover:Show()
                    end
                    state.generation=generation
                end
            end
            return
        end
        local state=states[f]
        if state and state.generation==generation then return end
        local kind=f:GetObjectType()
        if kind=="GameTooltip" or kind=="PlayerModel" or kind=="ModelScene" then return end
        -- Snapshot before styling; never discover our own EUI decoration children.
        local children={f:GetChildren()}
        if f.header and type(f.SetListings)=="function" then
            panels[f.header]="header"
            if f.filterBar then panels[f.filterBar]="panel" end
            for _,c in ipairs({f.header:GetChildren()}) do
                if c:GetObjectType()=="Button" or type(c.SetupMenu)=="function" then sorts[c]=true end
            end
        end
        if type(f.SetNote)=="function" and type(f.RefreshNote)=="function" and not roots[f] then
            roots[f]="panel"
            H.Script(f,"OnShow",function()if Ready()then Walk(f)end end)
        end
        if not state then state={alpha={}};states[f]=state end
        if roots[f]=="window" then
            ChromeGroup(f.NineSlice,state);ChromeGroup(f.Border,state)
            if f==_G.LFGHowItShouldBeTutorialBubble then
                for _,position in ipairs({"TopLeft","TopRight","BottomLeft","BottomRight","Top","Bottom","Left","Right"}) do
                    Fade(state,f["Glow"..position]);Fade(state,f["Shadow"..position])
                end
            end
        end
        local style
        if panels[f] then style=panels[f]
        elseif sorts[f] then style="sort"
        elseif type(f.SetupMenu)=="function" and type(f.GetMenuDescription)=="function" then style="dropdown"
        elseif kind=="CheckButton" then style="check"
        elseif kind=="EditBox" then style="input"
        elseif kind=="Slider" and f.GetThumbTexture then style="scroll"
        elseif kind=="Button" and Text(f) then style="button"
        elseif roots[f] then style=roots[f]
        elseif f.GetBackdrop then
            local bg=f:GetBackdrop()
            if ns.HasPanelBackground(bg) then style="panel"
            elseif bg and bg.bgFile==nil and bg.edgeSize==1 then
                -- Options.Card uses a separate, inset, full-card solid fill.
                -- An empty bgFile or border-edge texture is never panel evidence.
                for _,t in ipairs({f:GetRegions()}) do
                    if Texture(t) and t:GetDrawLayer()=="BACKGROUND" and t:GetNumPoints()==2
                        and not t:GetTexture() and not (t.GetAtlas and t:GetAtlas()) then
                        local p,r,to,x,y=t:GetPoint(1)
                        local bp,br,bt,bx,by=t:GetPoint(2)
                        if p=="TOPLEFT" and r==f and Near(x,3) and Near(y,-3)
                            and bp=="BOTTOMRIGHT" and br==f and Near(bx,-3) and Near(by,3) then style="panel";break end
                    end
                end
            end
        end
        if style then Paint(f,state,style) end
        state.generation=generation
        for _,child in ipairs(children) do
            if child:GetParent()==f then Walk(child,depth+1) end
        end
    end
    local function Observe(f,kind)
        if not Safe(f) or Native(f) then return end
        if not roots[f] then
            roots[f]=kind or "window"
            H.Script(f,"OnShow",function()if Ready() then Walk(f) end end)
        end
        if Ready() then Walk(f) end
    end
    local function Explicit(f,kind)
        -- Native finder dropdowns carry secure search/listing state. Their
        -- descriptions must never be enrolled in our owned-menu callbacks.
        if not Safe(f) or kind=="dropdown" and not Owned(f) then return end
        local state=states[f]
        if not state then state={alpha={}};states[f]=state end
        if state.generation==generation then return end
        Paint(f,state,kind);state.generation=generation
    end
    ChromeGroup = function(f,state)
        if Texture(f) then Fade(state,f);return end
        if not Safe(f) or not f.GetRegions then return end
        for _,t in ipairs({f:GetRegions()}) do Fade(state,t) end
        -- NineSlice pieces can be keyed regions rather than GetRegions().
        for _,key in ipairs({"TopLeftCorner","TopRightCorner","BottomLeftCorner","BottomRightCorner",
            "TopEdge","BottomEdge","LeftEdge","RightEdge","Center","Bg","Background"}) do Fade(state,f[key]) end
    end
    local function Inside(f,parent)
        for _=1,16 do
            if not Safe(f) then return false end
            if f==parent then return true end
            f=f:GetParent()
        end
        return false
    end
    local function InsetArt(t,f)
        if not Texture(t) or t:GetNumPoints()~=2 then return false end
        local p,r,to,x,y=t:GetPoint(1)
        local bp,br,bt,bx,by=t:GetPoint(2)
        if issecretvalue and (issecretvalue(x) or issecretvalue(y) or issecretvalue(bx) or issecretvalue(by)) then return false end
        return p=="TOPLEFT" and r==f and to=="TOPLEFT" and (Near(x,0) or Near(x,3)) and Near(y,-x)
            and bp=="BOTTOMRIGHT" and br==f and bt=="BOTTOMRIGHT" and Near(bx,-x) and Near(by,x)
    end
    local function CreationEdge(child,parent)
        if not Safe(child) or art[child] or not child.GetBackdrop or child:GetParent()~=parent then return end
        local bg=child:GetBackdrop()
        if issecretvalue and issecretvalue(bg) then return end
        if type(bg)~="table" then return end
        if issecretvalue and (issecretvalue(bg.bgFile) or issecretvalue(bg.edgeFile) or issecretvalue(bg.edgeSize)) then return end
        if bg.bgFile~=nil and bg.bgFile~="" or bg.edgeFile~="Interface\\Tooltips\\UI-Tooltip-Border" or bg.edgeSize~=8 then return end
        local p,r=child:GetPoint(1);local bp,br=child:GetPoint(2)
        if not (child:GetNumPoints()==2 and p=="TOPLEFT" and r==parent and bp=="BOTTOMRIGHT" and br==parent
            or child:GetNumPoints()==1 and p=="CENTER" and r==parent) then return end
        local cs=states[child];if not cs then cs={alpha={}};states[child]=cs end
        Backdrop(child,cs)
    end
    local function AtlasArt(t,parent,atlas)
        if not Texture(t) or t:GetParent()~=parent or not t.GetAtlas then return false end
        local value=t:GetAtlas()
        if issecretvalue and issecretvalue(value) then return false end
        return type(value)=="string" and value:lower()==atlas
    end
    local function MatchedFill(f,state,key,source)
        Fade(state,source)
        local fill=state[key]
        if not fill then
            local layer,sub=source:GetDrawLayer()
            fill=f:CreateTexture(nil,layer,nil,sub);fill:SetAllPoints(source)
            art[fill]=true;state[key]=fill
            state.added=state.added or {};state.added[#state.added+1]=fill
        end
        local r,g,b=S.GetPanelColor();fill:SetColorTexture(r,g,b,1);ShowOpaque(fill)
    end
    Who = function()
        if not Ready() then return end
        local view=app.WhoList and app.WhoList.view
        local page=_G.LFGWhoListFrame
        if not view or view.page~=page or not Safe(page) or not Safe(view.frame)
            or view.frame:GetParent()~=page then return end
        local title=view.playersHeader
        local header=Safe(title) and title:GetParent()
        if not Safe(header) or header:GetParent()~=page or not Safe(view.levelHeader)
            or view.levelHeader:GetParent()~=header then return end
        for key,f in pairs(view.classButtons or {}) do
            if Safe(f) and not filterChoices[f] then filterChoices[f]={who=true,key=key} end
        end
        Observe(view.frame,"panel")
        -- These are the source's sortable column labels, not action buttons.
        sorts[title]=true;sorts[view.levelHeader]=true
        panels[header]="header";Observe(header,"panel")
        local state=states[page]
        if not state then state={alpha={}};states[page]=state end
        if state.whoGeneration==generation and state.whoView==view then return end
        -- WhoList.Build paints this texture ON the native page, not on its tray.
        -- Qualify that source-owned region without traversing native controls.
        for _,t in ipairs({page:GetRegions()}) do
            if Texture(t) and not art[t] and t:GetDrawLayer()=="ARTWORK" and t:GetNumPoints()==2 then
                local p,r,to,x,y=t:GetPoint(1);local bp,br,bt,bx,by=t:GetPoint(2)
                if p=="TOPLEFT" and r==page and to=="TOPLEFT" and Near(x,4) and Near(y,-25)
                    and bp=="BOTTOMRIGHT" and br==view.frame and bt=="BOTTOMRIGHT" and Near(bx,4) and Near(by,0) then
                    MatchedFill(page,state,"whoHeaderFill",t);break
                end
            end
        end
        -- Exact, independently pinned native XML art slots. Never recurse the
        -- native page, enroll its dropdowns, or touch Who/Search responders.
        if AtlasArt(page.BackgroundArt,page,"groupfinder-background") then
            MatchedFill(page,state,"whoBodyFill",page.BackgroundArt)
        end
        for key,atlas in pairs({headerBackground="groupfinder-stat-stonebg",insideFrame="common-insideframe",
            BarTop="groupfinder-scrollline",BarMiddle="groupfinder-scrollline"}) do
            if AtlasArt(page[key],page,atlas) then Fade(state,page[key]) end
        end
        local search=page.WhoSearch
        if Safe(search) and search:GetParent()==page and AtlasArt(search.Icon,search,"common-icon-search") then
            local s=states[search];if not s then s={alpha={}};states[search]=s end
            for key,atlas in pairs({NormalTexture="common-button-tertiary-square-normal",
                PushedTexture="common-button-tertiary-square-pressed",HighlightTexture="common-button-tertiary-square-normal"}) do
                if AtlasArt(search[key],search,atlas) then Fade(s,search[key]) end
            end
            -- A texture-only matte surface: no Button primitive or script hook
            -- on the native search action. Its semantic icon stays unchanged.
            if not s.whoSearchFill then
                s.whoSearchFill=search:CreateTexture(nil,"BACKGROUND");s.whoSearchFill:SetAllPoints(search)
                s.whoSearchHover=search:CreateTexture(nil,"HIGHLIGHT");s.whoSearchHover:SetAllPoints(search)
                art[s.whoSearchFill]=true;art[s.whoSearchHover]=true
                s.added={s.whoSearchFill,s.whoSearchHover}
            end
            local r,g,b=S.GetPanelColor();s.whoSearchFill:SetColorTexture(r,g,b,1);ShowOpaque(s.whoSearchFill)
            s.whoSearchHover:SetColorTexture(1,1,1,.06);s.whoSearchHover:Show()
            local input=page.EditBox
            if Safe(input) and input:GetParent()==page and search:GetNumPoints()==1 then
                local p,relative,to,x,y=search:GetPoint(1)
                -- Native XML overlaps SearchBox by 6 units and makes the
                -- button taller. Align ONLY our paint to the actual input.
                if p=="LEFT" and relative==input and to=="RIGHT" and Near(x,-6) and Near(y,-1) then
                    local sr,ir,ss,es,w=search:GetRight(),input:GetRight(),search:GetEffectiveScale(),input:GetEffectiveScale(),search:GetWidth()
                    if not (issecretvalue and (issecretvalue(sr) or issecretvalue(ir) or issecretvalue(ss) or issecretvalue(es) or issecretvalue(w)))
                        and type(sr)=="number" and type(ir)=="number" and type(ss)=="number" and ss>0
                        and type(es)=="number" and es>0 and type(w)=="number" then
                        local delta=sr-ir*es/ss
                        if delta>0 and delta<=w and (s.whoPaintDelta~=delta or s.whoPaintInput~=input) then
                            for _,t in ipairs({s.whoSearchFill,s.whoSearchHover}) do
                                t:ClearAllPoints();t:SetPoint("TOPLEFT",input,"TOPRIGHT",0,0)
                                t:SetPoint("BOTTOMRIGHT",input,"BOTTOMRIGHT",delta,0)
                            end
                            if not s.whoIconPoints then
                                s.whoIconPoints={}
                                for i=1,search.Icon:GetNumPoints() do s.whoIconPoints[i]={search.Icon:GetPoint(i)} end
                            end
                            search.Icon:ClearAllPoints();search.Icon:SetPoint("CENTER",s.whoSearchFill,"CENTER",0,0)
                            s.whoPaintDelta=delta;s.whoPaintInput=input
                        end
                    end
                end
            end
        end
        state.whoView=view;state.whoGeneration=generation
    end
    local function Points(t)
        local points={}
        for i=1,t:GetNumPoints() do points[i]={t:GetPoint(i)} end
        return points
    end
    local function RestoreCategory(state)
        local saved=state.categoryGeometry
        if not saved or not state.categoryAdjusted then return end
        if Texture(saved.texture) then
            saved.texture:ClearAllPoints()
            for _,p in ipairs(saved.points) do saved.texture:SetPoint(unpack(p)) end
            saved.texture:SetSize(unpack(saved.size));saved.texture:SetTexCoord(unpack(state.categoryNativeCoords or saved.coords))
        end
        if Safe(saved.label) then
            saved.label:ClearAllPoints()
            for _,p in ipairs(saved.labelPoints) do saved.label:SetPoint(unpack(p)) end
        end
        state.categoryAdjusted=nil
    end
    local function CategoryGeometry(f,state,label,w,h,scale)
        local image=state.categoryImage
        if not Texture(image) or image:GetParent()~=f then return end
        local atlas=image:GetAtlas()
        if issecretvalue and issecretvalue(atlas) or type(atlas)~="string" then return end
        local px=PixelUtil.GetNearestPixelSize(0,scale,1)
        if w<=2*px or h<=2*px then return end
        if state.categoryWidth~=w or state.categoryHeight~=h or state.categoryAtlas~=atlas or state.categoryImageScale~=scale or not state.categoryAdjusted then
            local ok,info=pcall(C_Texture.GetAtlasInfo,atlas)
            if not ok or issecretvalue and issecretvalue(info) or type(info)~="table" then return end
            local aw,ah=info.width,info.height
            if issecretvalue and (issecretvalue(aw) or issecretvalue(ah)) then return end
            if type(aw)~="number" or type(ah)~="number" or aw<=0 or ah<=0 or aw~=aw or ah~=ah or aw==math.huge or ah==math.huge then return end
            if not state.categoryGeometry then
                state.categoryGeometry={texture=image,points=Points(image),size={image:GetSize()},coords={image:GetTexCoord()},
                    label=label,labelPoints=Points(label)}
            end
            -- Reset to the atlas's own UVs before cropping, never crop a crop.
            image:SetAtlas(atlas,false,"TRILINEAR")
            local uv={image:GetTexCoord()}
            local nativeUV=uv
            if #uv==4 then uv={uv[1],uv[3],uv[1],uv[4],uv[2],uv[3],uv[2],uv[4]} end
            if #uv~=8 then return end
            for _,v in ipairs(uv) do if issecretvalue and issecretvalue(v) or type(v)~="number" then return end end
            state.categoryNativeCoords=nativeUV
            local u,v=0,0
            local target=(w-2*px)/(h-2*px)
            if aw/ah>target then u=(1-target/(aw/ah))/2 else v=(1-(aw/ah)/target)/2 end
            local function Corner(x,y)
                return uv[1]*(1-x)*(1-y)+uv[3]*(1-x)*y+uv[5]*x*(1-y)+uv[7]*x*y,
                    uv[2]*(1-x)*(1-y)+uv[4]*(1-x)*y+uv[6]*x*(1-y)+uv[8]*x*y
            end
            local x1,y1=Corner(u,v);local x2,y2=Corner(u,1-v)
            local x3,y3=Corner(1-u,v);local x4,y4=Corner(1-u,1-v)
            image:SetTexCoord(x1,y1,x2,y2,x3,y3,x4,y4)
            image:ClearAllPoints();image:SetPoint("TOPLEFT",f,"TOPLEFT",px,-px);image:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-px,px)
            for _,t in ipairs({state.creationFill,state.creationHover}) do
                t:ClearAllPoints();t:SetPoint("TOPLEFT",f,"TOPLEFT",px,-px);t:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-px,px)
            end
            state.categoryWidth=w;state.categoryHeight=h;state.categoryAtlas=atlas;state.categoryAdjusted=true
            state.categoryImageScale=scale
        end
        local p,r,to,x,y=label:GetPoint(1)
        if p~="TOPLEFT" or r~=f or to~="TOPLEFT" or not Near(x,20) or not Near(y,0) then
            label:ClearAllPoints();label:SetPoint("TOPLEFT",f,"TOPLEFT",20,0);label:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-36,0)
        end
        if not state.categoryEdges then
            state.categoryEdges={}
            for i=1,4 do
                local t=f:CreateTexture(nil,"BORDER");art[t]=true
                state.categoryEdges[i]=t;state.added[#state.added+1]=t
            end
            local e=state.categoryEdges
            e[1]:SetPoint("TOPLEFT",f);e[1]:SetPoint("TOPRIGHT",f);e[1]:SetHeight(px)
            e[2]:SetPoint("BOTTOMLEFT",f);e[2]:SetPoint("BOTTOMRIGHT",f);e[2]:SetHeight(px)
            e[3]:SetPoint("TOPLEFT",f);e[3]:SetPoint("BOTTOMLEFT",f);e[3]:SetWidth(px)
            e[4]:SetPoint("TOPRIGHT",f);e[4]:SetPoint("BOTTOMRIGHT",f);e[4]:SetWidth(px)
            for _,t in ipairs(e) do t:SetColorTexture(.2,.2,.2,1) end
        end
        if state.categoryPixel~=px or state.creationGeneration~=generation then
            for i,t in ipairs(state.categoryEdges) do
                if state.categoryPixel~=px then if i<=2 then t:SetHeight(px) else t:SetWidth(px) end end
                ShowOpaque(t)
            end
        end
        state.categoryPixel=px
    end
    local function CreationButton(f,page)
        -- Exact native category/footer instances, with a separate caption
        -- created by Details.MakePanelButton. Never enroll these as menu owners.
        if not Safe(f) or not Inside(f,page) then return end
        local label=f.label
        if not Safe(label) or label:GetObjectType()~="FontString" or label:GetParent()~=f
            or f.GetFontString and label==f:GetFontString() then return end
        local state=states[f]
        if not state then state={alpha={}};states[f]=state end
        if state.caption and state.caption.label~=label then
            if Safe(state.caption.label) then state.caption.label:SetTextColor(unpack(state.caption.color)) end
            state.caption={label=label,color={label:GetTextColor()}}
            state.creationNeedsScan=true;state.creationGeneration=nil
        end
        local count=f:GetNumRegions()
        local children=f:GetNumChildren()
        local scale=f:GetEffectiveScale()
        if issecretvalue and issecretvalue(scale) then return end
        local category=page==_G.LFGListingFrame.CategoryView
        local width,height=f:GetSize()
        if issecretvalue and (issecretvalue(width) or issecretvalue(height)) then return end
        local lp,lr,lt,lx=label:GetPoint(1)
        local moved=category and (lp~="TOPLEFT" or lr~=f or lt~="TOPLEFT" or not Near(lx,20))
        local imageAtlas=state.categoryImage and state.categoryImage:GetAtlas()
        if issecretvalue and issecretvalue(imageAtlas) then return end
        creationButtons[f]=page;state.creationSeen=creationEpoch
        if state.creationGeneration==generation and state.regionCount==count and state.childCount==children
            and state.creationScale==scale and state.caption and state.caption.label==label
            and (not category or not moved and state.categoryWidth==width and state.categoryHeight==height
                and state.categoryAtlas==imageAtlas and state.categoryAdjusted) then return end
        if not state.creation or state.creationNeedsScan or state.regionCount~=count or state.childCount~=children then
            local paper
            for _,t in ipairs({f:GetRegions()}) do
                if Texture(t) and not art[t] and t~=f.Icon and t~=f.Cover and t~=f.HighlightTexture then
                    local layer,sub=t:GetDrawLayer()
                    if layer=="BACKGROUND" and sub==0 and InsetArt(t,f) then paper=t;Fade(state,t)
                    elseif category and layer=="BACKGROUND" and sub==1 and Texture(f.Icon) and t:GetAtlas()==f.Icon:GetAtlas() then
                        state.categoryImage=t
                    elseif layer=="HIGHLIGHT" and InsetArt(t,f) then Fade(state,t)
                    elseif page==_G.LFGListingFrame.CategoryView and layer=="BACKGROUND" and sub==2
                        and t:GetNumPoints()==2 then
                        local p,r=t:GetPoint(1);local bp,br=t:GetPoint(2)
                        if p=="TOPLEFT" and r==f and bp=="BOTTOMRIGHT" and br==f then Fade(state,t) end
                    elseif page==_G.LFGListingFrame.CategoryView and layer=="ARTWORK" and t:GetNumPoints()==1 then
                        local p,r,to,x,y=t:GetPoint(1)
                        if p=="RIGHT" and r==f and to=="RIGHT" and Near(x,-18) and Near(y,0) and not state.categoryArrow then
                            state.categoryArrow={texture=t,color={t:GetVertexColor()}}
                        end
                    end
                end
            end
            if not state.creation and not paper then return end
            if not state.creation then
                state.creation=true;state.added=state.added or {}
                state.creationFill=f:CreateTexture(nil,"BACKGROUND",nil,0);art[state.creationFill]=true
                state.creationFill:SetAllPoints(paper)
                state.creationHover=f:CreateTexture(nil,"HIGHLIGHT");art[state.creationHover]=true
                state.creationHover:SetAllPoints(paper)
                state.added[#state.added+1]=state.creationFill;state.added[#state.added+1]=state.creationHover
                state.caption={label=label,color={label:GetTextColor()}}
            end
            for _,getter in ipairs({"GetPushedTexture","GetDisabledTexture"}) do
                local t=f[getter] and f[getter](f)
                if InsetArt(t,f) then Fade(state,t) end
            end
            state.regionCount=f:GetNumRegions();state.childCount=f:GetNumChildren()
            state.creationNeedsScan=nil
        end
        -- Native StyleCategories can restore this edge after a scale/layout
        -- change. Check only the known button's direct decoration children.
        for _,child in ipairs({f:GetChildren()}) do CreationEdge(child,f) end
        if category and C_Texture and C_Texture.GetAtlasInfo then CategoryGeometry(f,state,label,width,height,scale) end
        state.regionCount=f:GetNumRegions()
        if state.creationGeneration~=generation then
            local r,g,b=S.GetPanelColor();state.creationFill:SetColorTexture(r,g,b,1)
            state.creationHover:SetColorTexture(1,1,1,.05)
            if category then label:SetTextColor(S.GetAccentColor()) else label:SetTextColor(1,1,1) end
            if state.categoryArrow then state.categoryArrow.texture:SetVertexColor(S.GetAccentColor()) end
            ShowOpaque(state.creationFill);state.creationHover:Show();state.creationGeneration=generation
        end
        state.creationScale=scale
    end
    Creation = function()
        if not Ready() then return end
        local f=_G.LFGListingFrame
        if not Safe(f) or f:GetParent()~=_G.LFGParentFrame or not app.CreateListing then return end
        local state=states[f]
        if not state then state={alpha={}};states[f]=state end
        -- This is CreateListing.Attach's own BACKGROUND/7 inset texture,
        -- not a claim on the native window's entire descendant tree.
        if not state.creationBacking then
            for _,t in ipairs({f:GetRegions()}) do
                if Texture(t) and not art[t] and t:GetNumPoints()==2 then
                    local layer,sub=t:GetDrawLayer()
                    local p,r,to,x,y=t:GetPoint(1);local bp,br,bt,bx,by=t:GetPoint(2)
                    if layer=="BACKGROUND" and sub==7 and p=="TOPLEFT" and r==f and to=="TOPLEFT" and Near(x,8) and Near(y,-25)
                        and bp=="BOTTOMRIGHT" and br==f and bt=="BOTTOMRIGHT" and Near(bx,-8) and Near(by,8) then
                        state.creationBacking=t;break
                    end
                end
            end
        end
        if not state.creationBacking then return end
        Fade(state,state.creationBacking)
        -- Pinned native XML decoration slots, not discovery/control ownership.
        -- The divider is on a raised frame; the page backing cannot cover it.
        local divider=f.DividerFrame
        if Safe(divider) and divider:GetParent()==f and AtlasArt(divider.Divider,divider,"common-framedivider") then
            Fade(state,divider.Divider)
        end
        local inset=f.Inset
        if Safe(inset) and inset:GetParent()==f and AtlasArt(inset.Border,inset,"common-insideframe") then Fade(state,inset.Border) end
        if not state.creationFill then
            state.creationFill=f:CreateTexture(nil,"BACKGROUND",nil,7);art[state.creationFill]=true
            state.creationFill:SetAllPoints(state.creationBacking)
            state.added=state.added or {};state.added[#state.added+1]=state.creationFill
        end
        if state.creationGeneration~=generation then
            local r,g,b=S.GetPanelColor();state.creationFill:SetColorTexture(r,g,b,1);ShowOpaque(state.creationFill)
            state.creationGeneration=generation
        end
        -- EUI retains the native role-header atlas and clips it at Inset.Top.
        -- The target disables RolesSection's BACKGROUND layer: use one owned
        -- atlas texture on the verified host, below all role-button children.
        local roles=f.RolesSection
        if Safe(roles) and roles:GetParent()==f and Safe(inset) and inset:GetParent()==f then
            if not state.roleHeader then
                for _,t in ipairs({roles:GetRegions()}) do
                    if AtlasArt(t,roles,"groupfinder-roles-background") then
                        local header=f:CreateTexture(nil,"BORDER",nil,-1);art[header]=true
                        header:SetAtlas("groupfinder-roles-background");header:SetDesaturated(true)
                        header:SetVertexColor(.65,.65,.65,1)
                        header:SetPoint("TOPLEFT",roles,"TOPLEFT",0,0)
                        header:SetPoint("RIGHT",roles,"RIGHT",0,0);header:SetPoint("BOTTOM",inset,"TOP",0,0)
                        local line=f:CreateTexture(nil,"BORDER",nil,0);art[line]=true
                        line:SetPoint("BOTTOMLEFT",header);line:SetPoint("BOTTOMRIGHT",header);line:SetHeight(1)
                        line:SetColorTexture(.2,.2,.2,1)
                        state.roleHeader=header;state.roleLine=line
                        state.added[#state.added+1]=header;state.added[#state.added+1]=line
                        break
                    end
                end
            end
            if state.roleHeader then ShowOpaque(state.roleHeader);ShowOpaque(state.roleLine) end
        end
        creationEpoch=creationEpoch+1
        for _,page in ipairs({f.CategoryView,f.ActivityView,f.LockedView}) do
            Explicit(page,"panel")
            if Safe(page) then
                local ps=states[page]
                if page==f.ActivityView then
                    for _,key in ipairs({"BarTop","BarMiddle"}) do
                        if AtlasArt(page[key],page,"groupfinder-scrollline") then Fade(ps,page[key]) end
                    end
                end
                local count,scale=page:GetNumChildren(),page:GetEffectiveScale()
                if ps.creationChildCount~=count or ps.creationScale~=scale or ps.creationEdgesGeneration~=generation then
                    for _,child in ipairs({page:GetChildren()}) do CreationEdge(child,page) end
                    ps.creationChildCount=count;ps.creationScale=scale;ps.creationEdgesGeneration=generation
                end
            end
        end
        for _,button in ipairs(f.CategoryView and f.CategoryView.CategoryButtons or {}) do CreationButton(button,f.CategoryView) end
        CreationButton(f.BackButton,f);CreationButton(f.PostButton,f)
        for button,page in pairs(creationButtons) do
            local s=states[button]
            if s and s.creationSeen~=creationEpoch and Safe(button) then
                for t,alpha in pairs(s.alpha) do if Safe(t) then t:SetAlpha(alpha) end end
                RestoreHidden(s)
                RestoreCategory(s)
                for _,t in ipairs(s.added or {}) do t:Hide() end
                if s.caption and Safe(s.caption.label) then s.caption.label:SetTextColor(unpack(s.caption.color)) end
                if s.categoryArrow and Safe(s.categoryArrow.texture) then s.categoryArrow.texture:SetVertexColor(unpack(s.categoryArrow.color)) end
                s.creationGeneration=nil;creationButtons[button]=nil
                s.creationNeedsScan=true;wipe(s.alpha)
            end
        end
        local page=f.CategoryView
        if Safe(page) and not state.creationBound then
            state.creationBound=true
            H.Script(page,"OnShow",Creation);H.Script(page,"OnSizeChanged",Creation)
        end
    end
    local function Side(f)
        if not Safe(f) or not Texture(f.Icon) then return end
        local state=states[f]
        if not state then state={alpha={}};states[f]=state end
        if not sides[f] then
            sides[f]=state
            state.sideChrome={}
            local seen={}
            local function Capture(t)
                if Texture(t) and t~=f.Icon and t~=f.IconMask and not seen[t] then
                    seen[t]=true;state.sideChrome[#state.sideChrome+1]=t;Fade(state,t)
                end
            end
            for _,t in ipairs({f:GetRegions()}) do Capture(t) end
            for _,key in ipairs({"Background","NormalTexture","SelectedTexture","HighlightTexture","PushedTexture"}) do Capture(f[key]) end
            ChromeGroup(f.Border,state)
            Surface(f,state,"button")
            state.bar=f:CreateTexture(nil,"OVERLAY")
            art[state.bar]=true;state.bar:SetHeight(1)
            state.bar:SetPoint("BOTTOMLEFT");state.bar:SetPoint("BOTTOMRIGHT")
            H.Hook(f,"SetChecked",function(_,checked)
                if not Ready() or issecretvalue and issecretvalue(checked) then return end
                for _,t in ipairs(state.sideChrome) do if t:GetAlpha()~=0 then t:SetAlpha(0) end end
                local show=checked==true
                if state.selected~=show then state.selected=show;state.bar:SetShown(show) end
            end)
        end
        if state.generation~=generation then
            if state.host and not state.host:IsShown() then state.host:Show() end
            state.bar:SetColorTexture(S.GetAccentColor())
            local checked=f.GetChecked and f:GetChecked()
            if not (issecretvalue and issecretvalue(checked)) then
                state.selected=checked==true;state.bar:SetShown(state.selected)
            end
            state.generation=generation
        end
    end
    local function Borrowed(panel)
        -- The addon takes over this exact native host. Never recurse its tree.
        local finder,browse=_G.LFGParentFrame,_G.LFGBrowseFrame
        if not Safe(finder) or not Safe(browse) or browse:GetParent()~=finder then return end
        local state=states[finder]
        if not state then state={alpha={}};states[finder]=state end
        local listing,who=_G.LFGListingFrame,_G.LFGWhoListFrame
        local activity=listing and listing.ActivityView
        if state.borrowedGeneration==generation and state.activity==activity
            and state.whoInput==(who and who.EditBox) and state.raidButton==panel.raidButton
            and state.languageRefresh==app.BrowseLanguageRefreshButton then return end
        state.borrowedGeneration=generation;state.activity=activity
        state.whoInput=who and who.EditBox;state.raidButton=panel.raidButton
        state.languageRefresh=app.BrowseLanguageRefreshButton
        if state.generation~=generation then
            Chrome(finder,state,true);Backdrop(finder,state)
            ChromeGroup(finder.NineSlice,state)
            ChromeGroup(finder.Border,state)
            ChromeGroup(finder.TitleContainer,state)
            ChromeGroup(finder.PortraitContainer,state)
            ChromeGroup(browse.NineSlice,state);ChromeGroup(browse.Inset,state)
            -- The animated portrait is also a native navigation/input control.
            -- Keep its art and hit area together; never leave an invisible button.
            if not state.shell then Primitive(finder,state,"Shell",{noAccent=true});state.shell=true end
            for _,t in ipairs(state.added or {}) do if not t:IsShown() then t:Show() end end
            state.generation=generation
        end
        local close=finder.CloseButton or _G.LFGParentFrameCloseButton
        if Safe(close) then
            local cs=states[close]
            if not cs then cs={alpha={}};states[close]=cs end
            if not cs.close then Primitive(close,cs,"CloseButton");cs.close=true end
            for _,t in ipairs(cs.added or {}) do if not t:IsShown() then t:Show() end end
        end
        for _,key in ipairs({"ListingTab","BrowsingTab","WhoListingTab"}) do Side(finder[key]) end
        Side(panel.raidButton)
        -- Category/activity fields and their regenerated menu descriptions stay
        -- wholly native; IsProtected() alone does not establish secure ownership.
        for _,f in ipairs({browse.RefreshButton,browse.OptionsButton}) do
            if Safe(f) then
                local s=states[f]
                if not s then s={alpha={}};states[f]=s end
                if s.generation~=generation then
                    Chrome(f,s);Backdrop(f,s);Surface(f,s,"button");s.generation=generation
                end
            end
        end
        local refresh=app.BrowseLanguageRefreshButton
        local stock=browse.RefreshButton
        if Safe(refresh) and Safe(stock) and refresh:GetParent()==stock:GetParent() then
            local p,r=refresh:GetPoint(1)
            local bp,br=refresh:GetPoint(2)
            if p=="TOPLEFT" and r==stock and bp=="BOTTOMRIGHT" and br==stock then
                if not refresh.euiAddonSkinsRefreshIcon then
                    for _,t in ipairs({refresh:GetRegions()}) do
                        if Texture(t) then
                            local layer,sub=t:GetDrawLayer()
                            if layer=="ARTWORK" and sub==5 and Near(t:GetWidth(),16) and Near(t:GetHeight(),16) then
                                refresh.euiAddonSkinsRefreshIcon=t;break
                            end
                        end
                    end
                end
                Explicit(refresh,"button")
                -- Preserving a texture in Button's keep list does not restore
                -- an icon already faded by an earlier styling pass.
                local icon=refresh.euiAddonSkinsRefreshIcon
                local rs=states[refresh]
                if Texture(icon) and rs and icon:GetAlpha()~=1 then
                    if rs.alpha[icon]==nil then rs.alpha[icon]=icon:GetAlpha() end
                    icon:SetAlpha(1)
                end
            end
        end
        if Safe(listing) and listing:GetParent()==finder then
            Explicit(listing,"panel")
            local a=listing.ActivityView
            if Safe(a) then
                local range=a.LevelRangesCheckbox
                if Safe(range) then Explicit(range.Checkbox or (range:GetObjectType()=="CheckButton" and range),"check") end
                if a.Comment then Explicit(a.Comment.EditBox,"input") end
            end
            local solo=listing.SoloRoleButtons
            if solo then for _,key in ipairs({"Tank","Healer","DPS"}) do Explicit(solo[key] and solo[key].CheckButton,"rolecheck") end end
            local friendly=listing.NewPlayerFriendlyButton
            Explicit(friendly and friendly.CheckButton,"rolecheck")
            Creation()
        end
        if Safe(who) and who:GetParent()==finder then
            Explicit(who.EditBox,"input")
        end
    end
    local names={"LFGEnhancedOptionsFrame","LFGEnhancedRaidCompFrame","LFGEnhancedWhatsNewFrame",
        "LFGHowItShouldBeControllerSettings","LFGHowItShouldBeControllerActions",
        "LFGHowItShouldBeControllerKeyboard","LFGHowItShouldBeBindingConflict","LFGHowItShouldBeTutorialBubble"}
    local function Exclusions()
        local raid=app.RaidComp
        if raid and raid.frame and raid.frame~=excludedRaid then
            excludedRaid=raid.frame
            for _,key in ipairs({"slots","specButtons","coverageRows"}) do
                for _,f in pairs(raid[key] or {}) do excluded[f]=true end
            end
            if raid.ghost then excluded[raid.ghost]=true end
        end
    end
    Discover = function()
        if not Ready() then return end
        Exclusions()
        local context=app.GetTutorialContext()
        local panel=context and context.panel
        if Safe(panel) and panel:GetParent()==_G.LFGBrowseFrame
            and panel.groups and type(panel.groups.SetListings)=="function"
            and panel.players and type(panel.players.SetListings)=="function" then
            local bar=panel.groups.filterBar
            for name,setting in pairs({tutorialHas="roles",tutorialNeeds="openings"}) do
                local controls=bar and bar[name] and bar[name].clicks
                for i,key in ipairs({"TANK","HEALER","DAMAGER"}) do
                    local f=controls and controls[i]
                    if Safe(f) and not filterChoices[f] then filterChoices[f]={setting=setting,key=key} end
                end
            end
            if panel.groups.header then panels[panel.groups.header]="header" end
            if panel.players.header then panels[panel.players.header]="header" end
            if Safe(panel.tutorialFilterTray) then panels[panel.tutorialFilterTray]="panel" end
            local whisper=panel.whispersButton
            if Safe(whisper) and not whisper.euiAddonSkinsUnreadGlow then
                for _,t in ipairs({whisper:GetRegions()}) do
                    local path=Texture(t) and t:GetTexture()
                    if type(path)=="string" and path:lower()=="interface\\addons\\lfg - how it should be\\whispersglow.tga" then
                        whisper.euiAddonSkinsUnreadGlow=t;break
                    end
                end
            end
            if Safe(panel.details) and type(panel.details.UpdateListing)=="function" then Observe(panel.details,"window") end
            if Safe(panel.whisperWindow) and panel.whispers and type(panel.whispers.SetListings)=="function" then Observe(panel.whisperWindow,"panel") end
            Observe(panel,"window")
            Borrowed(panel)
            if not headerFound then
                -- Exactly one source-owned sibling references the owned panel.
                -- No UIParent/native-host recursion; only these direct children.
                for _,f in ipairs({_G.LFGBrowseFrame:GetChildren()}) do
                    if f~=panel and Safe(f) and f:GetNumPoints()==2 then
                        local p,r,to,x,y=f:GetPoint(1)
                        local bp,br,bt=f:GetPoint(2)
                        if p=="TOPLEFT" and r==_G.LFGBrowseFrame and to=="TOPLEFT" and Near(x,4) and Near(y,-21)
                            and bp=="BOTTOMRIGHT" and br==panel and bt=="TOPRIGHT" then
                            Observe(f,"header");headerFound=true;break
                        end
                    end
                end
            end
        end
        for _,name in ipairs(names) do
            local f=_G[name]
            if Safe(f) and f:GetParent()==_G.UIParent then
                if name=="LFGEnhancedOptionsFrame" and not roots[f] then
                    for _,child in ipairs({f:GetChildren()}) do
                        if Safe(child) and child:GetNumPoints()==2 and child:GetHeight()==48 then
                            local p,r,to,x,y=child:GetPoint(1)
                            local bp,br,bt,bx,by=child:GetPoint(2)
                            if p=="TOPLEFT" and r==f and Near(x,8) and Near(y,-8)
                                and bp=="TOPRIGHT" and br==f and Near(bx,-8) and Near(by,-8) then panels[child]="header" end
                        end
                    end
                end
                Observe(f,"window")
            end
        end
        Who()
    end
    local function NewControl(_,f)
        if not Safe(f) or states[f] or not Owned(f) or not Ready() then return end
        -- Registered listing actions belong to semantic rows, not generic buttons.
        local parent=f:GetParent()
        if parent and type(parent.ActivateListing)=="function" then Row(parent);return end
        if parent and Semantic(parent) then return end
        Walk(f)
    end
    local function Restore()
        if InCombatLockdown and InCombatLockdown() then pending=true;return end
        local restoreListing=false
        for f,state in pairs(states) do
            for t,alpha in pairs(state.alpha) do if Safe(t) then t:SetAlpha(alpha) end end
            RestoreHidden(state)
            if state.categoryAdjusted then RestoreCategory(state);restoreListing=true end
            wipe(state.alpha)
            if state.backdrop and Safe(f) then
                local old=state.backdrop;f:SetBackdrop(old.value)
                f:SetBackdropColor(unpack(old.color));f:SetBackdropBorderColor(unpack(old.border));state.backdrop=nil
            end
            if state.host then state.host:Hide() end
            if state.hover then state.hover:Hide() end
            if state.arrow then state.arrow:Hide() end
            if state.scrollThumb then state.scrollThumb:Hide() end
            if state.fill then state.fill:Hide() end
            if state.rule then state.rule:Hide() end
            if state.bar then state.bar:Hide() end
            for _,t in ipairs(state.added or {}) do t:Hide() end
            if state.borderColor and Texture(f.border) then f.border:SetVertexColor(unpack(state.borderColor)) end
            if state.borderDesaturated~=nil and Texture(f.border) then f.border:SetDesaturated(state.borderDesaturated) end
            if state.caption and Safe(state.caption.label) then state.caption.label:SetTextColor(unpack(state.caption.color)) end
            if state.categoryArrow and Safe(state.categoryArrow.texture) then state.categoryArrow.texture:SetVertexColor(unpack(state.categoryArrow.color)) end
            if state.whoIconPoints and Texture(f.Icon) then
                f.Icon:ClearAllPoints()
                for _,point in ipairs(state.whoIconPoints) do f.Icon:SetPoint(unpack(point)) end
            end
            state.generation=nil
            state.borrowedGeneration=nil
            state.creationGeneration=nil
            state.whoGeneration=nil
            state.whoPaintDelta=nil
            if state.creation then state.creationNeedsScan=true end
        end
        for _,state in pairs(rows) do
            for t,color in pairs(state.colors) do t:SetVertexColor(unpack(color)) end
            state.generation=nil
        end
        -- Restore current native card sizing after a resize, through its public
        -- cosmetic refresh. The existing hook is gated off while disabled.
        if restoreListing and app.CreateListing and type(app.CreateListing.Refresh)=="function" then app.CreateListing:Refresh() end
    end
    Refresh = function()
        if not ns.IsEnabled(module) then Restore();return end
        if not Ready() then return end
        generation=generation+1;Discover()
        for root in pairs(roots) do if Visible(root) then Walk(root) end end
    end
    local function BindWho()
        local page=app.WhoList and app.WhoList.page
        if page==_G.LFGWhoListFrame and Safe(page) then
            H.Script(page,"OnShow",function()
                Who()
            end)
        end
    end
    local function Bind()
        H.Hook(app,"AttachFinderDragging",Discover)
        H.Hook(app,"AttachAutoSearch",Discover)
        H.Hook(app,"ToggleGroupFinder",Discover)
        for _,name in ipairs({"Toggle","Show","ShowTutorialSection"}) do H.Hook(app.Options,name,Discover) end
        if app.RaidComp then for _,name in ipairs({"Build","Show","Toggle"}) do H.Hook(app.RaidComp,name,Discover) end end
        if app.RaidComp then H.Hook(app.RaidComp,"ShowShareMenu",function()
            local menu=app.RaidComp.shareMenu
            local owner=menu and menu.GetOwnerRegion and menu:GetOwnerRegion()
            if Ready() and Owned(owner) and ns.BindPopupList then ns.BindPopupList(S,module,owner,menu,menuOptions) end
        end) end
        if app.CreateListing then
            H.Hook(app.CreateListing,"Attach",Creation)
            H.Hook(app.CreateListing,"Refresh",Creation)
        end
        if app.WhatsNew then H.Hook(app.WhatsNew,"TryShow",Discover) end
        if app.Gamepad then
            H.Hook(app.Gamepad,"RegisterControl",NewControl)
            H.Hook(app.Gamepad,"RegisterRoot",function(_,f,label,priority)
                if not Safe(f) then return end
                local parent=f:GetParent()
                if Owned(parent) then Observe(f,"panel")
                elseif type(app.InvitePopup)=="table"
                    and not (issecretvalue and (issecretvalue(label) or issecretvalue(priority)))
                    and label=="Group invitation" and priority==75 and Safe(parent) then
                    -- InvitePopup.CreateView registers its completed PRIVATE child,
                    -- never confer ownership on the native popup or secure buttons.
                    local name=parent.GetName and parent:GetName()
                    if parent==_G.LFGInvitePopup or type(name)=="string" and name:match("^StaticPopup[1-4]$") then
                        for _,child in ipairs({f:GetChildren()}) do
                            if Safe(child) and child.GetBackdrop and child:GetNumPoints()==2 then
                                local bg=child:GetBackdrop()
                                local p,r=child:GetPoint(1)
                                local bp,br=child:GetPoint(2)
                                if bg and not bg.bgFile and bg.edgeSize==12
                                    and bg.edgeFile=="Interface\\Tooltips\\UI-Tooltip-Border"
                                    and p=="TOPLEFT" and r==f and bp=="BOTTOMRIGHT" and br==f then panels[child]="strip" end
                            end
                        end
                        Observe(f,"window")
                    end
                end
            end)
            for _,name in ipairs({"ShowSettings","OpenKeyboard","ShowBindingConflict","ShowActions"}) do H.Hook(app.Gamepad,name,Discover) end
        end
        if app.Tutorial then for _,name in ipairs({"Start","Next","Back"}) do H.Hook(app.Tutorial,name,Discover) end end
        if app.WhoList then H.Hook(app.WhoList,"Attach",function()BindWho();Discover()end) end
        BindWho()
    end
    local events=CreateFrame("Frame")
    events:RegisterEvent("PLAYER_REGEN_ENABLED")
    events:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_REGEN_ENABLED" then if pending then pending=false;Refresh() end
        end
    end)
    if EventRegistry and EventRegistry.RegisterCallback then
        EventRegistry:RegisterCallback("MenuProxy.OnShow",function(_,menu)
            local owner=menu and menu.GetOwnerRegion and menu:GetOwnerRegion()
            if Owned(owner) and Ready() and ns.BindPopupList then ns.BindPopupList(S,module,owner,menu,menuOptions) end
        end,module)
    end
    module.refresh=Refresh
    if S.OnLooksChanged then S.OnLooksChanged(Refresh) end
    Bind();Discover()
end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("LFGHowItShouldBe",DefineSkin)
else DefineSkin() end
