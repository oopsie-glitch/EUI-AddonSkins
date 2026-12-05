local ADDON, ns = ...
local function DefineSkin()

local function GUI() return _G.AtlasLoot and _G.AtlasLoot.GUI end
local function Classic()
    local gui = GUI()
    -- 13014 builds the Classic controls first, then applies either navigation
    -- look. GetStyle/GetLook are saved choices, not the UI currently displayed.
    return type(gui) == "table" and gui.frame ~= nil and not (gui.Nav and gui.Nav.active)
end
local function Favourites()
    local atlas = _G.AtlasLoot
    local addons = atlas and atlas.Addons
    if addons and type(addons.GetAddon) == "function" then return addons:GetAddon("Favourites") end
    return atlas and atlas.Favourites
end

-- Repaint only 13014's owned cosmetic layers; maps/models/item art never pass
-- through these helpers. Native alpha choices remain read-only.
local function Alpha(group, fallback)
    return group and group.bgColor and group.bgColor.a or fallback
end
local function Backdrop(C, f, alpha, noFill)
    local H, S = C.H, C.S
    if not H.Allowed(f) or not f.GetBackdrop or not f:GetBackdrop() or not S.GetPanelColor then return end
    H.ThinBackdrop(f)
    local backdrop = f:GetBackdrop()
    local fill = not noFill and "Interface/Buttons/WHITE8X8" or nil
    if backdrop.bgFile ~= fill then
        -- Keep the native bounds. Remove only the old tooltip/stone fill.
        backdrop.bgFile = fill
        f:SetBackdrop(backdrop)
    end
    local r,g,b,a = S.GetPanelColor()
    a = alpha or a
    local cr,cg,cb,ca = f:GetBackdropColor()
    if cr ~= r or cg ~= g or cb ~= b or ca ~= a then f:SetBackdropColor(r,g,b,a) end
    local br,bg,bb,ba = f:GetBackdropBorderColor()
    if br ~= .055 or bg ~= .055 or bb ~= .055 or ba ~= 1 then
        f:SetBackdropBorderColor(.055,.055,.055,1)
    end
end
local function Solid(C, texture, alpha, dirty, reading)
    if not C.H.Texture(texture) or not C.S.GetPanelColor then return end
    local r,g,b,a = C.S.GetPanelColor()
    a = alpha or a
    -- A quiet 6.5% neutral lift of the current EUI tone, not another fill
    -- layer or independent palette. Native opacity still applies once.
    if reading then r,g,b = r+(1-r)*.065,g+(1-g)*.065,b+(1-b)*.065 end
    if dirty or texture.euiAtlasR ~= r or texture.euiAtlasG ~= g
        or texture.euiAtlasB ~= b or texture.euiAtlasA ~= a then
        texture:SetColorTexture(r,g,b,a)
        texture.euiAtlasR,texture.euiAtlasG,texture.euiAtlasB,texture.euiAtlasA = r,g,b,a
    end
end

local function Outer(C, frame, alpha)
    local shell = frame.euiAtlasOuter
    if not shell and C.S.Shell then
        -- A dedicated cosmetic host protects native logo/art from Shell's
        -- region stripping. Below the native frame level, BACKGROUND-only, no mouse input.
        shell = CreateFrame("Frame", nil, frame)
        shell.euiAtlasCosmetic = true
        shell:SetAllPoints(frame)
        if shell.SetFrameLevel and frame.GetFrameLevel then shell:SetFrameLevel(math.max(0, frame:GetFrameLevel()-1)) end
        shell:EnableMouse(false)
        C.S.Shell(shell, {noAccent=true,noTopBar=true,noBorder=true})
        frame.euiAtlasOuter = shell
    end
    if shell and shell:GetAlpha() ~= (alpha or 1) then shell:SetAlpha(alpha or 1) end
    return shell ~= nil
end
local function BottomAccent(C, frame, anchor)
    if not C.H.Allowed(frame) or not C.H.Texture(anchor) and anchor ~= frame then return end
    local bar = frame.euiAtlasBottom
    if not bar then
        bar = frame:CreateTexture(nil, "OVERLAY")
        bar:SetPoint("BOTTOMLEFT", anchor, "BOTTOMLEFT")
        bar:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT")
        bar:SetHeight(1)
        frame.euiAtlasBottom = bar
    end
    local r,g,b
    if ns.AccentBarColor then r,g,b = ns.AccentBarColor(C.S) else r,g,b = C.S.GetAccentColor() end
    local a = (not ns.AccentBarShown or ns.AccentBarShown()) and .3 or 0
    if bar.euiR ~= r or bar.euiG ~= g or bar.euiB ~= b or bar.euiA ~= a then
        bar:SetColorTexture(r,g,b,a)
        bar.euiR,bar.euiG,bar.euiB,bar.euiA = r,g,b,a
    end
end

local function Surfaces(C)
    local gui = GUI()
    local frame = gui and gui.frame
    if not frame then return end
    local db = _G.AtlasLoot.db and _G.AtlasLoot.db.GUI or {}
    local outer = Outer(C, frame, Alpha(db.mainFrame))
    Backdrop(C, frame, Alpha(db.mainFrame), outer)
    Backdrop(C, frame.titleFrame, Alpha(db.mainFrame and db.mainFrame.title))
    local content = frame.contentFrame
    if content then
        Solid(C, content.topBG, Alpha(db.contentTopBar), C.surfaceDirty)
        Solid(C, content.downBG, Alpha(db.contentBottomBar), C.surfaceDirty)
        BottomAccent(C, content, content.downBG)
        -- Background images are optional native content, not obsolete decoration.
        if not (db.content and db.content.showBgImage and gui.curBgInfo and gui.curBgInfo[2]) then
            Solid(C, content.itemBG, Alpha(db.content), C.surfaceDirty, true)
        end
    end
    C.surfaceDirty = nil
end


-- Full-width native entries are rows, not independently framed buttons.
-- Retain the native hover/checked regions and mouse lifecycle.
local function RowColor(H, texture, r,g,b,a)
    if not H.Texture(texture) then return end
    if texture.euiAtlasR~=r or texture.euiAtlasG~=g or texture.euiAtlasB~=b or texture.euiAtlasA~=a then
        texture:SetColorTexture(r,g,b,a)
        texture.euiAtlasR,texture.euiAtlasG,texture.euiAtlasB,texture.euiAtlasA=r,g,b,a
    end
end
local function Row(C, f, selected, checkButton, difficulty)
    local H,S=C.H,C.S
    if not f.euiAtlasSelection then
        f.euiAtlasSelection=f:CreateTexture(nil,"BACKGROUND")
        f.euiAtlasSelection:SetAllPoints(f)
    end
    local disabled=f.IsEnabled and not f:IsEnabled()
    local r,g,b=S.GetAccentColor()
    RowColor(H,f.euiAtlasSelection,r,g,b,selected and not difficulty and (disabled and .06 or .14) or 0)
    local hover=f.GetHighlightTexture and H.Texture(f:GetHighlightTexture())
    if hover then
        if not hover.euiAtlasHover then
            hover:SetBlendMode("BLEND")
            hover.euiAtlasHover=true
        end
        RowColor(H,hover,1,1,1,.08)
    end
    local checked=checkButton and f.GetCheckedTexture and H.Texture(f:GetCheckedTexture())
    if checked then
        if not checked.euiAtlasIndicator then
            checked:ClearAllPoints()
            checked:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT")
            checked:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT")
            checked:SetHeight(1)
            checked.euiAtlasIndicator=true
        end
        local ar,ag,ab=r,g,b
        if ns.AccentBarColor then ar,ag,ab=ns.AccentBarColor(S) end
        RowColor(H,checked,ar,ag,ab,(not ns.AccentBarShown or ns.AccentBarShown()) and (disabled and .35 or .65) or 0)
    end
    -- Any native container backdrop is distinct from these borderless rows.
    if f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
    H.Font(f.label)
end

-- The public ScrollBar helper targets MinimalScrollBar, not this legacy Slider.
-- Keep the native full-size thumb/hit area, paint a narrow grip following it.
local function LegacyListScroll(C, f)
    local H,S=C.H,C.S
    local thumb=f.GetThumbTexture and H.Texture(f:GetThumbTexture())
    if not thumb then return end
    if not f.euiAtlasGrip then
        for _,t in ipairs(H.Regions(f)) do
            if H.Texture(t) and t:GetAlpha()~=0 then t:SetAlpha(0) end
        end
        local track=f:CreateTexture(nil,"BACKGROUND")
        track:SetPoint("TOP",f,"TOP");track:SetPoint("BOTTOM",f,"BOTTOM");track:SetWidth(2)
        f.euiAtlasTrack=track
        local grip=f:CreateTexture(nil,"OVERLAY")
        grip:SetPoint("TOP",thumb,"TOP");grip:SetPoint("BOTTOM",thumb,"BOTTOM");grip:SetWidth(4)
        f.euiAtlasGrip=grip
    end
    if thumb:GetAlpha()~=0 then thumb:SetAlpha(0) end
    local br,bg,bb=S.GetPanelColor()
    local r,g,b=S.GetAccentColor()
    RowColor(H,f.euiAtlasTrack,br+(1-br)*.1,bg+(1-bg)*.1,bb+(1-bb)*.1,.5)
    RowColor(H,f.euiAtlasGrip,br+(r-br)*.35,bg+(g-bg)*.35,bb+(b-bb)*.35,.8)
    local name=f.GetName and f:GetName()
    local up=f.ScrollUpButton or name and _G[name.."ScrollUpButton"]
    local down=f.ScrollDownButton or name and _G[name.."ScrollDownButton"]
    -- Native state visibility changes without changing these texture definitions.
    -- Revisit their artwork only on a theme change or a new arrow instance.
    if f.euiArrowBaseR==br and f.euiArrowBaseG==bg and f.euiArrowBaseB==bb
        and f.euiArrowUp==up and f.euiArrowDown==down then return end
    f.euiArrowBaseR,f.euiArrowBaseG,f.euiArrowBaseB=br,bg,bb
    f.euiArrowUp,f.euiArrowDown=up,down
    local function Arrow(button, up)
        if not H.Allowed(button) then return end
        -- Same installed EUI arrow artwork used by the public PageButton helper.
        -- Reuse native state textures so pressing/disabling remains native.
        for _,key in ipairs({"GetNormalTexture","GetPushedTexture","GetDisabledTexture"}) do
            local t=button[key] and H.Texture(button[key](button))
            if t then
                if not t.euiAtlasScrollArrow then
                    t:SetTexture("Interface\\AddOns\\EllesmereUI\\media\\icons\\eui-arrow-left.png")
                    t:SetTexCoord(0,1,0,1)
                    t:ClearAllPoints();t:SetPoint("CENTER",button,"CENTER");t:SetSize(10,10)
                    t:SetRotation(up and -math.pi/2 or math.pi/2)
                    t.euiAtlasScrollArrow=true
                end
                local mix=key=="GetDisabledTexture" and .3 or key=="GetPushedTexture" and .9 or .7
                local ar,ag,ab=br+(1-br)*mix,bg+(1-bg)*mix,bb+(1-bb)*mix
                if t.euiArrowR~=ar or t.euiArrowG~=ag or t.euiArrowB~=ab then
                    t:SetVertexColor(ar,ag,ab,1);t.euiArrowR,t.euiArrowG,t.euiArrowB=ar,ag,ab
                end
            end
        end
        local hover=button.GetHighlightTexture and H.Texture(button:GetHighlightTexture())
        if hover then
            if not hover.euiAtlasScrollHover then
                hover:SetBlendMode("BLEND");hover.euiAtlasScrollHover=true
            end
            RowColor(H,hover,1,1,1,.08)
        end
    end
    Arrow(up,true)
    Arrow(down,false)
end

local function DropdownSelected(f)
    -- 13014 reparents pooled rows into a category below dropdown.frame.
    -- Match its native selected ID, never text color or a retained old owner.
    local category=f.cat
    local field=category and category.GetParent and category:GetParent()
    local owner=field and field.par
    return owner and owner.selectable and f.id~=nil and f.id==owner.selectedId
end

-- A public EUI primitive can add its own raised border/mask subtree.
-- It is decoration, not another AtlasLoot panel for the recursive visitor.
local function DecorationBoundary(C)
    local S,H=C.S,C.H
    for _,name in ipairs({"Shell","Panel","Button","SoftPageButton","CloseButton",
        "EditBox","Dropdown","Checkbox","ScrollBar"}) do
        local primitive=S[name]
        if primitive then
            local seen=setmetatable({},{__mode="k"})
            S[name]=function(frame,...)
                if seen[frame] or not H.Allowed(frame) then return primitive(frame,...) end
                local before={}
                for _,child in ipairs(H.Children(frame)) do before[child]=true end
                local function Complete(...)
                    seen[frame]=true
                    for _,child in ipairs(H.Children(frame)) do
                        if not before[child] and H.Allowed(child) and child:GetParent()==frame then
                            C.decorations[child]=true
                        end
                    end
                    return ...
                end
                return Complete(primitive(frame,...))
            end
        end
    end
end

local Visit
local function DropdownMenus(C, owner, refresh)
    if InCombatLockdown and InCombatLockdown() then refresh(); return end
    if not C.H.Allowed(owner) then return end
    -- Categories are pooled, but belong exclusively to AtlasLoot. Style them
    -- synchronously after its click handler, before their first rendered frame.
    for _, child in ipairs(C.H.Children(owner)) do
        local name = child.GetName and child:GetName() or ""
        if name:match("^AtlasLoot%-DropDown%-CatFrame") then
            Backdrop(C, child)
            C.H.Scan(child, refresh, function(f, kind) return Visit(C, f, kind, refresh) end, nil, C.decorationScan)
        end
    end
end

Visit = function(C, f, kind, refresh)
    local H, S = C.H, C.S
    if f.euiAtlasCosmetic then return true end
    local name = f.GetName and f:GetName() or ""
    if GUI() and f == GUI().frame then
        -- The expansion logo is a foreground Texture on the main window itself.
        -- Retain that artwork while using EUI's fill, border and accent colours.
        H.ThinBackdrop(f)
        if f.SetBackdropBorderColor then f:SetBackdropBorderColor(0.055, 0.055, 0.055, 1) end
        C.borderLock = C.borderLock or {}
        H.Hook(f, "SetBackdropBorderColor", function(_, r, g, b)
            if C.borderLock[f] or r == 0.055 and g == 0.055 and b == 0.055 then return end
            if InCombatLockdown and InCombatLockdown() then refresh(); return end
            C.borderLock[f] = true
            f:SetBackdropBorderColor(0.055, 0.055, 0.055, 1)
            C.borderLock[f] = false
        end)
        Surfaces(C)
        ns.AttachAccent(S, f)
        if H.Allowed(f.CloseButton) then S.CloseButton(f.CloseButton) end
        return true
    end
    if GUI() and GUI().frame and f == GUI().frame.titleFrame then
        for _, region in ipairs(H.Regions(f)) do H.Font(region) end
        return true -- Keep the native title opacity; do not stack a generic panel.
    end
    if kind == "Slider" then
        if f.obj and f.obj.frame and f.obj.frame.scrollbar==f then
            LegacyListScroll(C,f)
            return true
        end
        H.LegacySlider(f)
        H.Script(f, "OnValueChanged", refresh)
        return true
    end
    if name:match("^AtlasLoot%-DropDown%-%d+$") then
        -- One native arrow button: avoid a second arrow on the field itself.
        BottomAccent(C, f, f)
        S.Button(f, {"label", "title", "euiAtlasBottom"})
        if f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
        if H.Allowed(f.button) then
            S.SoftPageButton(f.button, "v")
        end
        if f.par then
            H.Hook(f.par, "SetSelected", refresh)
            H.Hook(f.par, "SetData", refresh)
            H.Hook(f.par, "Toggle", function() DropdownMenus(C, f, refresh); refresh() end)
        end
        local function Open() DropdownMenus(C, f, refresh); refresh() end
        H.Script(f, "OnClick", Open)
        H.Script(f.button, "OnClick", Open)
        DropdownMenus(C, f, refresh)
        H.Font(f.label); H.Font(f.title)
        return true
    end
    if name:match("^AtlasLoot%-DropDown%-CatFrame") then Backdrop(C, f); return true end
    if name:match("^AtlasLoot%-DropDown%-Button") then
        Row(C,f,DropdownSelected(f),false)
        if H.Texture(f.check) then
            local r,g,b=S.GetAccentColor()
            if f.check.euiR~=r or f.check.euiG~=g or f.check.euiB~=b then
                f.check:SetVertexColor(r,g,b)
                f.check.euiR,f.check.euiG,f.check.euiB=r,g,b
            end
        end
        return true
    end
    if kind == "CheckButton" and f.obj and f.obj.frame == f:GetParent() and f.label then
        -- info is nil while pooled rows are cleared/first populated. Ownership
        -- survives that transition; never let the generic Checkbox painter in.
        Row(C,f,f:GetChecked(),true,GUI() and GUI().frame and f.obj==GUI().frame.difficulty)
        H.Hook(f,"SetChecked",refresh)
        return true
    end
    if kind == "ScrollFrame" and f.obj and f.obj.frame == f then
        Backdrop(C, f)
        H.Hook(f.obj, "Update", refresh); H.Hook(f.obj, "SetSelected", refresh)
    end
    local content=GUI() and GUI().frame and GUI().frame.contentFrame
    if content and f==content.searchBox then
        -- Public Button accepts frames. Use the same matte/hover treatment as
        -- the adjacent footer actions, without EditBox's fixed black fill.
        S.Button(f,{"SearchIcon","searchIcon","Instructions","euiAtlasBottom"})
        if f.GetBackdrop and f:GetBackdrop() then f:SetBackdrop(nil) end
        H.Font(f)
        return true
    end
    if kind == "Button" then
        if f.className then
            S.Button(f, {"text"}); H.Font(f.text)
            return true
        end
        if H.Icon(f) and f.overlay then
            -- Item-quality, completion, favourite and phase overlays carry data.
            -- Keep them, the item counts and AtlasLoot's item actions unchanged.
            for _, region in ipairs(H.Regions(f)) do H.Font(region) end
            return true
        end
        if name:match("%-nextPageButton$") then S.SoftPageButton(f, ">"); return true end
        if name:match("%-prevPageButton$") then S.SoftPageButton(f, "<"); return true end
        H.Resize(f)
    end
    local widget = f.obj
    if widget and widget.frame == f then
        if widget.closebtn and H.Allowed(widget.closebtn) then H.Action(widget.closebtn) end
        if widget.sizer_se then H.Resize(widget.sizer_se, true) end
        if widget.type == "TabGroup" then
            for _, tab in pairs(widget.tabs or {}) do
                if H.Allowed(tab) then H.Tab(tab, tab.selected and true or false) end
            end
            H.Hook(widget, "SelectTab", refresh)
        end
    end
end

ns.RegisterScopedSkin("AtlasLootContinued", "AtlasLootClassic Continued", {
    softBorders = true,
    active = Classic,
    scanOptions = function(C)
        C.decorations=setmetatable({},{__mode="k"})
        C.decorationScan={skip=function(f) return f.euiAtlasCosmetic or C.decorations[f] end}
        return C.decorationScan
    end,
    setup = function(C, refresh)
        DecorationBoundary(C)
        local gui = GUI()
        C.H.Hook(gui, "Create", refresh)
        C.H.Hook(gui and gui.Nav, "Revert", refresh)
    end,
    available = function() return type(GUI()) == "table" end,
    preserveTextColors = true,
    roots = function(C)
        local roots = {}
        local function Add(frame, mode)
            if C.H.Allowed(frame) then roots[#roots + 1] = {frame = frame, mode = mode} end
        end
        Add(GUI() and GUI().frame, "controls")
        local favourites = Favourites()
        local favGUI = favourites and favourites.GUI
        -- A late-created Favourites window can use the pending navigation
        -- choice even while the main window still displays Classic.
        if not (favGUI and favGUI.NavStyle and favGUI.NavStyle.applied) then
            Add(favGUI and favGUI.frame)
        end
        if LibStub then
            local dialog = LibStub("AceConfigDialog-3.0", true)
            local widget = dialog and dialog.OpenFrames and dialog.OpenFrames.AtlasLoot
            Add(widget and widget.frame)
        end
        return roots
    end,
    hooks = function(C, refresh)
        local H, gui = C.H, GUI()
        for _, name in ipairs({"Create", "Toggle", "RefreshStyle", "RefreshFonts", "ForceUpdate", "RefreshButtons"}) do
            H.Hook(gui, name, refresh)
        end
        H.Hook(gui, "RefreshContentBackGround", function()
            C.surfaceDirty = true
            refresh()
        end)
        H.Hook(gui, "RefreshMainFrame", refresh)
        H.Hook(gui and gui.ItemFrame, "Refresh", refresh)
        H.Hook(gui and gui.SoundFrame, "Show", refresh)
        local atlas = _G.AtlasLoot
        local favourites = Favourites()
        local favGUI = favourites and favourites.GUI
        local function ClassicFavourites()
            return favGUI and not (favGUI.NavStyle and favGUI.NavStyle.applied)
        end
        H.Hook(favGUI, "Create", function() if ClassicFavourites() then refresh() end end)
        if favGUI and favGUI.frame and ClassicFavourites() then
            for _, name in ipairs({"Toggle", "UpdateStyle", "UpdateDropDown", "ItemListUpdate", "SelectSlot"}) do
                H.Hook(favGUI, name, function() if ClassicFavourites() then refresh() end end)
            end
        end
        H.Hook(atlas and atlas.Options, "Show", refresh)
        H.Hook(atlas and atlas.Options, "ShowAddon", refresh)
        if LibStub then
            local dialog = LibStub("AceConfigDialog-3.0", true)
            H.Hook(dialog, "FeedGroup", function(_, name) if name == "AtlasLoot" then refresh() end end)
        end
    end,
    visit = Visit,
})

end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition("AtlasLootContinued", DefineSkin)
else DefineSkin() end
