-- Test-only contracts around pinned public EUI/client functions; no upstream code ships.
return function(C)
    local function Public(file,name)
        local input=assert(io.open(os.getenv("SPF_SOURCE").."/"..file)); local text=input:read("*a"); input:close()
        local a=assert(text:find("function "..name.."(",1,true),name)
        local b=assert(text:find("\nend",a,true))
        return text:sub(a,b+3)
    end
    function C.MakeHelpers()
        local WSkin,cache={},setmetatable({},{__mode="k"})
        local function GetFFD(host) cache[host]=cache[host] or {}; return cache[host] end
        local function SolidTex(host,layer,r,g,b,a)
            local tex=host:CreateTexture(nil,layer); tex:SetColorTexture(r,g,b,a); return tex
        end
        local function AddBorder(host)
            local border=C.makeFrame("Frame",nil,host); border:SetAllPoints(host)
            for _=1,4 do SolidTex(border,"BORDER",0.2,0.2,0.2,1) end
        end
        local env=setmetatable({WSkin=WSkin,GetFFD=GetFFD,
            SolidTex=SolidTex,AddBorder=AddBorder,EllesmereUI={}}, {__index=_G})
        -- Execute EUI's actual native-art fading functions, including the unknown
        -- EditBox region; do not model that behavior as an always-successful helper.
        for _,name in ipairs({"FadeTextures","FadeRegions"}) do
            setfenv(assert(loadstring(Public("eui-engine.lua",name))),env)()
        end
        for _,name in ipairs({"EditBox","ScrollBar"}) do
            setfenv(assert(loadstring(Public("eui-engine.lua","WSkin."..name))),env)()
        end
        C.helperData=cache
        return {
            EditBox=function(...) C.helperCalls=C.helperCalls+1; return WSkin.EditBox(...) end,
            ScrollBar=function(...) C.helperCalls=C.helperCalls+1; return WSkin.ScrollBar(...) end,
        }
    end
    function C.SearchFixture(search)
        local env=setmetatable({SOUNDKIT={IG_MAINMENU_OPTION_CHECKBOX_ON=1},PlaySound=function() end},{__index=_G})
        for _,name in ipairs({"InputBoxInstructions_OnTextChanged","SearchBoxTemplate_OnTextChanged",
            "SearchBoxTemplate_OnEditFocusGained","SearchBoxTemplate_OnEditFocusLost",
            "EditBox_ClearFocus","SearchBoxTemplate_ClearText","SearchBoxTemplateClearButton_OnClick"}) do
            setfenv(assert(loadstring(Public("InputBoxTemplates.lua",name))),env)()
        end
        search.insets={16,20,0,0}
        function search:GetTextInsets() return unpack(self.insets) end
        function search:HasFocus() return self.focused==true end
        function search:SetFocus() self.focused=true; self.scripts.OnEditFocusGained(self) end
        function search:ClearFocus() self.focused=false; self.scripts.OnEditFocusLost(self) end
        for key,name in pairs({OnTextChanged="SearchBoxTemplate_OnTextChanged",
            OnEditFocusGained="SearchBoxTemplate_OnEditFocusGained",OnEditFocusLost="SearchBoxTemplate_OnEditFocusLost",
            OnEnterPressed="EditBox_ClearFocus",OnEscapePressed="EditBox_ClearFocus"}) do
            search:SetScript(key,env[name])
        end
        search.clearButton:SetScript("OnClick",env.SearchBoxTemplateClearButton_OnClick)
        C.nativeInput={}
        for key,fn in pairs(search.scripts) do C.nativeInput[key]=fn end
    end
    function C.BorderFixture(frame)
        frame.observedFrameLevel=100 -- template declaration and the live ORN readout agree
        frame.Border=frame:CreateTexture(nil,"BORDER"); frame.Border:SetAtlas("questlog-frame")
        frame.TopDetail=frame:CreateTexture(nil,"ARTWORK"); frame.TopDetail:SetAtlas("questlog-frame-filigree")
        C.ornament=frame
    end
    function C.ScrollFixture(scroll)
        local bar=scroll.ScrollBar
        bar.kind,bar.frameType="Frame","Frame"
        local oribos=os.getenv("SPF_BAR")=="oribos"
        bar:SetSize(oribos and 10 or 8,560)
        local function child(kind,parent,w,h)
            local frame=C.makeFrame(kind,nil,parent); frame:SetSize(w,h); return frame
        end
        bar.Track=child("Frame",bar,oribos and 10 or 8,520)
        bar.Track.Thumb=child("Button",bar.Track,oribos and 16 or 8,100)
        bar.Back=child("Button",bar,oribos and 20 or 17,oribos and 15 or 11)
        bar.Forward=child("Button",bar,oribos and 20 or 17,oribos and 15 or 11)
        local function art(host,key,atlas,layer,alpha)
            local tex=host:CreateTexture(nil,layer or "ARTWORK"); tex:SetAtlas(atlas)
            if alpha then tex:SetAlpha(alpha) end
            if key then host[key]=tex end
            return tex
        end
        if os.getenv("SPF_BAR")=="oribos" then
            art(bar.Track,nil,"Soulbinds_Collection_Scrollbar_Background")
            for _,host in ipairs({bar.Back,bar.Forward,bar.Track.Thumb}) do
                local atlas=host==bar.Back and "Soulbinds_Collection_Scrollbar_Arrow_Up"
                    or host==bar.Forward and "Soulbinds_Collection_Scrollbar_Arrow_Down" or "Soulbinds_Collection_Scrollbar_Thumb"
                art(host,nil,atlas,"BACKGROUND")
                art(host,"Enter",atlas,"OVERLAY",0.3):Hide(); art(host,"Down",atlas,"OVERLAY",0.3):Hide()
            end
        else
            for _,key in ipairs({"Begin","Middle","End"}) do
                art(bar.Track,key,"minimal-scrollbar-track-"..key)
                art(bar.Track.Thumb,key,"minimal-scrollbar-small-thumb-"..key)
            end
            art(bar.Back,"Texture","minimal-scrollbar-arrow-top","BACKGROUND")
            art(bar.Forward,"Texture","minimal-scrollbar-arrow-bottom","BACKGROUND")
        end
        local env=setmetatable({ScrollBarMixin={},
            Clamp=function(v,a,b) return math.max(a,math.min(b,v)) end,
            PercentageBetween=function(v,a,b) return (v-a)/(b-a) end},{__index=_G})
        for _,name in ipairs({"GetTrack","GetThumb","ScrollWheelInDirection","ScrollStepInDirection","OnThumbMouseDown"}) do
            setfenv(assert(loadstring(Public("ScrollBar.lua","ScrollBarMixin:"..name))),env)()
            bar[name]=env.ScrollBarMixin[name]
        end
        bar.percent=0
        function bar:GetScrollPercentage() return self.percent end
        function bar:SetScrollPercentage(value) self.percent=math.max(0,math.min(1,value)); scroll:SetVerticalScroll(self.percent*1000) end
        function bar:GetWheelExtent() return 0.1 end
        function bar:GetPanExtentPercentage() return 0.05 end
        function bar:ScrollInDirection(extent,direction) self:SetScrollPercentage(self.percent+extent*direction) end
        function bar:GetTrackExtent() return self.Track.height end
        function bar:GetFrameExtent(frame) return frame.height end
        function bar:SelectCursorComponent() return C.cursor or 0 end
        function bar:CallInternalScope(fn,...) return fn(...) end
        function bar.Track.Thumb:RegisterCallback(event,fn) self.callbacks=self.callbacks or {}; self.callbacks[event]=fn end
        bar.onButtonMouseUp=function() bar:SetScript("OnUpdate",nil) end
        bar.Back:SetScript("OnMouseDown",function() bar:ScrollStepInDirection(-1) end)
        bar.Forward:SetScript("OnMouseDown",function() bar:ScrollStepInDirection(1) end)
        C.scrollBar,C.scrollFrame=bar,scroll
    end
end
