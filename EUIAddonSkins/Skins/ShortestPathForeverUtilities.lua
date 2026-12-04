local _, ns = ...
local ID = "ShortestPathForeverUtilities"
local function DefineSkin()
    ns.RegisterModule(ID, "Shortest Path Forever - Journey Stops and Farming", function()
        local build = GetBuildInfo and select(4, GetBuildInfo())
        return not (issecretvalue and issecretvalue(build)) and type(build) == "number"
            and build >= 16000 and build < 20000
    end, function(S,module)
        local contexts = {
            {name="ShortestPathForeverJourneyStops",command="stops",buttons=10},
            {name="ShortestPathForeverFarming",command="farm",buttons=8},
        }
        local events=CreateFrame("Frame")
        local font=ns.CreateFontOverride()
        local bound, queued, recovering, apiBound = false,false,false,false
        local Discover, Bind
        local function Secret(v)
            return (canaccessvalue and not canaccessvalue(v)) or (issecretvalue and issecretvalue(v))
        end
        local function Number(v) return not Secret(v) and type(v)=="number" and v==v and math.abs(v)<math.huge end
        local function Allowed(f,kind,parent)
            if Secret(f) or (type(f)~="table" and type(f)~="userdata")
                or type(f.GetObjectType)~="function" or type(f.GetParent)~="function" then return false end
            local forbidden=f.IsForbidden and f:IsForbidden()
            local protected=f.IsProtected and f:IsProtected()
            if Secret(forbidden) or Secret(protected) or forbidden or protected then return false end
            local t,p=f:GetObjectType(),f:GetParent()
            return not Secret(t) and not Secret(p) and (t==kind or kind=="Button" and t=="EventButton" or kind=="Frame" and t=="EventFrame") and (parent==nil or p==parent)
        end
        local function Ready()
            if not ns.IsEnabled(module) then return false end
            if InCombatLockdown and InCombatLockdown() then
                if not recovering then recovering=true;events:RegisterEvent("PLAYER_REGEN_ENABLED") end
                return false
            end
            return true
        end
        local function Opacity()
            local db=EUIAddonSkinsDB and EUIAddonSkinsDB.shortestPathUtilities
            local v=type(db)=="table" and db.opacity
            return Number(v) and math.max(0,math.min(100,v)) or 100
        end
        local function Owns(c)
            return c.root==_G[c.name] and Allowed(c.root,"Frame",UIParent)
                and Allowed(c.inset,"Frame",c.root) and Allowed(c.scroll,"ScrollFrame",c.inset)
                and Allowed(c.list,"Frame",c.scroll) and c.scroll:GetScrollChild()==c.list
        end
        local function Regions(f,visit)
            if Secret(f) or (type(f)~="table" and type(f)~="userdata") or type(f.GetObjectType)~="function" then return end
            if not Allowed(f,f:GetObjectType()) then return end
            for _,r in ipairs({f:GetRegions()}) do
                if Allowed(r,"Texture",f) then visit(r) end
            end
        end
        local function HideArt(f)
            Regions(f,function(r) if r:GetAlpha()~=0 then r:SetAlpha(0) end end)
        end
        local function Piece(c,t,kind,alpha)
            local p={texture=t,kind=kind,alpha=alpha or 1}
            c.pieces[#c.pieces+1]=p
            return t
        end
        local function Fill(c,host,kind,alpha,layer,level)
            local t=host:CreateTexture(nil,layer or "BACKGROUND",nil,level or 0)
            t:SetAllPoints(host)
            return Piece(c,t,kind,alpha)
        end
        local function Edges(c,host,topAccent)
            for _,side in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
                local t=host:CreateTexture(nil,"OVERLAY")
                if side=="TOP" or side=="BOTTOM" then
                    t:SetPoint(side.."LEFT",host,side.."LEFT",0,0)
                    t:SetPoint(side.."RIGHT",host,side.."RIGHT",0,0);t:SetHeight(1)
                else
                    t:SetPoint("TOP"..side,host,"TOP"..side,0,0)
                    t:SetPoint("BOTTOM"..side,host,"BOTTOM"..side,0,0);t:SetWidth(1)
                end
                Piece(c,t,topAccent and side=="TOP" and "accent" or "border",topAccent and side=="TOP" and .65 or 1)
            end
        end
        local function Paint(c)
            if not Ready() or not Owns(c) then return end
            local pr,pg,pb,pa=S.GetPanelColor()
            local ar,ag,ab=S.GetAccentColor()
            if not (Number(pr) and Number(pg) and Number(pb) and Number(pa)
                and Number(ar) and Number(ag) and Number(ab)) then return end
            local opacity=Opacity()/100
            for _,p in ipairs(c.pieces) do
                local r,g,b,a=pr,pg,pb,p.alpha
                if p.kind=="window" then a=pa*opacity
                elseif p.kind=="header" then r,g,b,a=pr*.8,pg*.8,pb*.8,pa*opacity
                elseif p.kind=="list" then r,g,b=pr+(1-pr)*.025,pg+(1-pg)*.025,pb+(1-pb)*.025
                elseif p.kind=="row" then a=.35
                elseif p.kind=="border" then r,g,b=pr+(1-pr)*.15,pg+(1-pg)*.15,pb+(1-pb)*.15
                elseif p.kind=="accent" or p.kind=="highlight" then r,g,b=ar,ag,ab end
                if p.r~=r or p.g~=g or p.b~=b or p.a~=a then
                    p.texture:SetColorTexture(r,g,b,a);p.r,p.g,p.b,p.a=r,g,b,a
                end
            end
            local face,flags=S.GetFont()
            font(c.title,face,flags)
            local r,g,b,a=c.title:GetTextColor()
            if not (Number(r) and Number(g) and Number(b) and Number(a)) then return end
            if math.abs(r-ar)>.00001 or math.abs(g-ag)>.00001 or math.abs(b-ab)>.00001 or a~=1 then c.title:SetTextColor(ar,ag,ab,1) end
            c.dirty=false
        end
        local function TextButton(c,b,row)
            if not Allowed(b,"Button",row and c.list or c.root) then return end
            local label=b.GetFontString and b:GetFontString()
            if not Allowed(label,"FontString",b) then return end
            local left,center,right=b.Left,b.Center,b.Right
            if not (Allowed(left,"Texture",b) and Allowed(center,"Texture",b) and Allowed(right,"Texture",b)) then return end
            -- ThreeSliceButton.UpdateButton replaces atlases/coordinates, never alpha. Hide only its three slices.
            left:SetAlpha(0);center:SetAlpha(0);right:SetAlpha(0)
            Fill(c,b,row and "row" or "button")
            local highlight=b.GetHighlightTexture and b:GetHighlightTexture()
            if Allowed(highlight,"Texture",b) then
                highlight:SetBlendMode("BLEND")
                Piece(c,highlight,"highlight",row and .18 or .09)
            end
            -- Native normal/highlight/disabled FontObjects and PushedTextOffset retain state feedback.
            if not row then
                local bar=b:CreateTexture(nil,"ARTWORK")
                bar:SetPoint("BOTTOMLEFT",b,"BOTTOMLEFT",1,1);bar:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-1,1);bar:SetHeight(1)
                Piece(c,bar,"accent",.3)
            end
            return true
        end
        local function Check(c,b)
            if not Allowed(b,"CheckButton",c.list) or not Allowed(b.Label,"FontString",b) then return end
            local normal=b.GetNormalTexture and b:GetNormalTexture()
            local pushed=b.GetPushedTexture and b:GetPushedTexture()
            local hover=b.GetHighlightTexture and b:GetHighlightTexture()
            if not (Allowed(normal,"Texture",b) and Allowed(pushed,"Texture",b) and Allowed(hover,"Texture",b)) then return end
            for _,t in ipairs({normal,pushed,hover}) do
                if t.GetNumMaskTextures and not (Number(t:GetNumMaskTextures()) and t:GetNumMaskTextures()==0) then return end
            end
            for _,t in ipairs({normal,pushed,hover}) do
                t:ClearAllPoints();t:SetPoint("TOPLEFT",b,"TOPLEFT",4,-4);t:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-4,4)
                t:SetTexCoord(0,1,0,1)
            end
            normal:SetDrawLayer("BACKGROUND",0)
            hover:SetBlendMode("BLEND")
            Piece(c,normal,"border")
            Piece(c,pushed,"button")
            Piece(c,hover,"highlight",.09)
            local inside=b:CreateTexture(nil,"BACKGROUND",nil,1)
            inside:SetPoint("TOPLEFT",b,"TOPLEFT",5,-5);inside:SetPoint("BOTTOMRIGHT",b,"BOTTOMRIGHT",-5,5)
            Piece(c,inside,"button")
            -- Checked / DisabledChecked artwork, visibility, color, masks and native click state are untouched.
            return true
        end
        local function Rows(c,force)
            if not Ready() or not Owns(c) then return end
            local n=c.list:GetNumChildren()
            if not Number(n) or n<0 or n>2048 then return end
            -- Both verified sources append to their native row pool. Constant guard on ordinary completed refreshes.
            if not force and n==c.count then if c.dirty and c.root:IsShown() then Paint(c) end;return end
            c.count=n
            for _,b in ipairs({c.list:GetChildren()}) do
                if not c.rows[b] then
                    if c.command=="stops" then c.rows[b]=TextButton(c,b,true) else c.rows[b]=Check(c,b) end
                end
            end
            if c.root:IsShown() then Paint(c) else c.dirty=true end
        end
        local function Scroll(c)
            local bar=c.scroll.ScrollBar
            if not (Allowed(bar,"Frame",c.scroll) or Allowed(bar,"EventFrame",c.scroll) or Allowed(bar,"Slider",c.scroll)) then return end
            if bar.Track and Allowed(bar.Track,"Frame",bar) and Allowed(bar.Track.Thumb,"Button",bar.Track)
                and (not bar.Back or Allowed(bar.Back,"Button",bar)) and (not bar.Forward or Allowed(bar.Forward,"Button",bar)) and S.ScrollBar then
                S.ScrollBar(bar) -- same public 4-unit white/.3 grip used by approved SPF modules
            elseif bar.GetThumbTexture then
                local thumb=bar:GetThumbTexture()
                if not Allowed(thumb,"Texture",bar) then return end
                HideArt(bar)
                local grip=bar:CreateTexture(nil,"ARTWORK")
                grip:SetPoint("TOP",thumb,"TOP",0,0);grip:SetPoint("BOTTOM",thumb,"BOTTOM",0,0);grip:SetWidth(4)
                grip:SetColorTexture(1,1,1,.3)
                for _,key in ipairs({"ScrollUpButton","ScrollDownButton"}) do
                    local arrow=bar[key]
                    if Allowed(arrow,"Button") and (arrow:GetParent()==bar or arrow:GetParent()==c.scroll) then HideArt(arrow) end
                end
                -- The original thumb's geometry/binding remains the native drag target.
            end
        end
        local function Complete(c)
            local root=_G[c.name]
            if not Ready() or not Allowed(root,"Frame",UIParent) then return end
            if c.root then
                -- Bound windows complete every native OnShow through their owned list:SetHeight.
                -- Slash completion needs no second pool read or paint.
                if Owns(c) and c.dirty and root:IsShown() then Paint(c) end
                return
            end
            if root.layoutType~="PortraitFrameTemplate" or type(root.GetTitleText)~="function"
                or type(root.GetPortrait)~="function" or type(root.SetPortraitTextureSizeAndOffset)~="function" or type(root:GetScript("OnShow"))~="function"
                or type(root:GetScript("OnHide"))~="function" then return end
            local title=root:GetTitleText()
            local titleHost=root.TitleContainer
            local pc=root.PortraitContainer
            if not Allowed(titleHost,"Frame",root) or not Allowed(title,"FontString",titleHost)
                or not Allowed(pc,"Frame",root) or not Allowed(root:GetPortrait(),"Texture",pc) then return end
            local n=root:GetNumChildren()
            if not Number(n) or n>48 then return end
            local inset,scroll,list,found,buttons=nil,nil,nil,0,{}
            for _,child in ipairs({root:GetChildren()}) do
                if Allowed(child,"Button",root) and child.Left and child.Center and child.Right then buttons[#buttons+1]=child end
                if Allowed(child,"Frame",root) and child.layoutType=="InsetFrameTemplate" then
                    local count=child:GetNumChildren()
                    if Number(count) and count<=16 then
                        for _,candidate in ipairs({child:GetChildren()}) do
                            if Allowed(candidate,"ScrollFrame",child) and type(candidate.GetScrollChild)=="function" then
                                local body=candidate:GetScrollChild()
                                if Allowed(body,"Frame",candidate) then inset,scroll,list,found=child,candidate,body,found+1 end
                            end
                        end
                    end
                end
            end
            if found~=1 or #buttons<c.buttons then return end
            c.root,c.title,c.inset,c.scroll,c.list=root,title,inset,scroll,list
            c.pieces,c.rows,c.dirty={},setmetatable({},{__mode="k"}),true
            -- Only the verified template surfaces; preserve unrelated functional overlays.
            for _,key in ipairs({"Bg","TopTileStreaks"}) do if Allowed(root[key],"Texture",root) then root[key]:SetAlpha(0) end end
            if Allowed(root.NineSlice,"Frame",root) then S.FadeNineSlice(root.NineSlice) end
            Fill(c,root,"window",1,"BACKGROUND",-8)
            local header=Fill(c,root,"header",1,"BACKGROUND",-7)
            header:ClearAllPoints();header:SetPoint("TOPLEFT",root,"TOPLEFT");header:SetPoint("TOPRIGHT",root,"TOPRIGHT");header:SetHeight(26)
            Edges(c,root,true)
            if Allowed(inset.Bg,"Texture",inset) then inset.Bg:SetAlpha(0) end
            if Allowed(inset.NineSlice,"Frame",inset) then S.FadeNineSlice(inset.NineSlice) end
            Fill(c,inset,"list",1,"BACKGROUND",-6);Edges(c,inset)
            local portrait=root:GetPortrait()
            root:SetPortraitTextureSizeAndOffset(40,16,-34)
            local mask=pc.CircleMask
            if Allowed(mask,"MaskTexture",pc) and portrait.RemoveMaskTexture then portrait:RemoveMaskTexture(mask) end
            if portrait.GetNumMaskTextures and Number(portrait:GetNumMaskTextures()) and portrait:GetNumMaskTextures()==0 then portrait:SetTexCoord(.08,.92,.08,.92) end
            if Allowed(root.CloseButton,"Button",root) then S.CloseButton(root.CloseButton) end
            for _,button in ipairs(buttons) do TextButton(c,button,false) end
            Scroll(c)
            hooksecurefunc(list,"SetHeight",function() Rows(c,false) end)
            Rows(c,true)
        end
        Discover=function(command)
            if not Ready() then return end
            for _,c in ipairs(contexts) do if not command or command==c.command then Complete(c) end end
        end
        Bind=function()
            if not Ready() then return end
            if not bound and type(SlashCmdList)=="table" and type(SlashCmdList.SHORTESTPATHFOREVER)=="function"
                and _G.SLASH_SHORTESTPATHFOREVER1=="/path" then
                bound=true
                hooksecurefunc(SlashCmdList,"SHORTESTPATHFOREVER",function(message)
                    if not Secret(message) and (message=="stops" or message=="farm") then Discover(message) end
                end)
                if ns.SettingsAvailabilityChanged then ns.SettingsAvailabilityChanged(ID) end
            end
            local api=_G.ShortestPathForever and _G.ShortestPathForever.API
            if not apiBound and type(api)=="table" and type(api.Subscribe)=="function" then
                apiBound=true
                -- Journey Stops subscribes during OnShow, after Build assigned all controls/scripts.
                -- Its following native refresh completes rows through the already bound list setter.
                -- This observes subscriptions, never notifications or navigation ticks.
                hooksecurefunc(api,"Subscribe",function()
                    if not contexts[1].root then Complete(contexts[1]) end
                end)
            end
            Discover()
        end
        local function QueueBind()
            if queued then return end
            queued=true
            -- One completion boundary for the public Core-ready notification; never retries itself.
            C_Timer.After(0,function() queued=false;Bind() end)
        end
        events:RegisterEvent("PLAYER_ENTERING_WORLD")
        events:SetScript("OnEvent",function(_,event)
            events:UnregisterEvent(event)
            if event=="PLAYER_REGEN_ENABLED" then recovering=false end
            Bind()
            -- A known list may acquire rows while cosmetics are deferred in combat.
            if event=="PLAYER_REGEN_ENABLED" then
                for _,c in ipairs(contexts) do if c.root and Owns(c) then Rows(c,false) end end
            end
        end)
        local loader=_G.ForeverCoreLoader
        if loader and type(loader.OnReady)=="function" then loader.OnReady(QueueBind) end
        module.refresh=function()
            if not Ready() then return end
            Bind()
            for _,c in ipairs(contexts) do if c.root and Owns(c) then c.dirty=true;Rows(c,true) end end
        end
        module.settingsAppearance={
            get=function(key) if key=="opacity" then return Opacity() end end,
            set=function(key,value)
                if key~="opacity" or not Number(value) then return end
                value=math.max(0,math.min(100,math.floor(value+.5)))
                if value==Opacity() then return end
                EUIAddonSkinsDB=EUIAddonSkinsDB or {}
                EUIAddonSkinsDB.shortestPathUtilities=EUIAddonSkinsDB.shortestPathUtilities or {}
                EUIAddonSkinsDB.shortestPathUtilities.opacity=value
                for _,c in ipairs(contexts) do c.dirty=true;if c.root and c.root:IsShown() then Paint(c) end end
                if ns.SettingsPreferenceChanged then ns.SettingsPreferenceChanged(ID,key) end
            end,
            canOpen=function() return type(SlashCmdList)=="table" and type(SlashCmdList.SHORTESTPATHFOREVER)=="function" end,
            open=function(command)
                if command~="stops" and command~="farm" or not Ready() then return end
                Bind()
                if module.settingsAppearance.canOpen() then SlashCmdList.SHORTESTPATHFOREVER(command);Discover(command) end
            end,
        }
        if S.OnLooksChanged then S.OnLooksChanged(function()
            for _,c in ipairs(contexts) do c.dirty=true;if c.root and c.root:IsShown() then Paint(c) end end
        end) end
        Bind()
    end)
end
if ns.RegisterSkinDefinition then ns.RegisterSkinDefinition(ID,DefineSkin) else DefineSkin() end
