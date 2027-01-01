-- Reuse the production adapter fixture and extend only its Gargul section.
local file=assert(io.open('tests/legacy_controls_spec.lua','r'))
local original=file:read('*a');file:close()
local prefix=assert(original:find('-- Exercise the adapters, not just utility primitives.',1,true))
local start=assert(original:find("local fills = 0; S.ApplyBarFill",1,true))
local finish=assert(original:find("combat = true\nlocal late = frame('Button', 'Attune_Node_43'",start,true))
local code=original:sub(1,prefix-1)..[[
S.GetPanelColor=function()return .08,.08,.09 end
local modules={}
function ns.RegisterModule(id,_,available,install)modules[id]={available=available,install=install}end
assert(loadfile('EUIAddonSkins/Scoped.lua'))('EUIAddonSkins',ns)
local function flush()while #timers>0 do local batch=timers;timers={};for _,fn in ipairs(batch)do fn()end end end
]]..original:sub(start,finish-1)
code=code:gsub("function t:GetParent%(%) return self.parent end",[[function t:GetParent() return self.parent end
    function t:SetJustifyH(v) self.justifyH=v end]])
code=code:gsub("function t:SetAllPoints%(%) end","function t:SetAllPoints(target) self.allPoints=target end")
code=code:gsub("function f:SetWidth%(w%) self.width = w end",[[function f:SetWidth(w) self.width = w end
    function f:SetHeight(h) self.height=h end
    function f:RegisterForClicks(...) self.registeredClicks={...} end]])
local setup=[==[

-- Reproduce lib-st's actual ownership: labels on rows; clickable cells above.
do
    function gs.players:SetHeight() self.frame:SetHeight((self.displayRows or 0)*(self.rowHeight or 15)) end
    gs.players.frame.name='GargulContrastTable';_G[gs.players.frame.name]=gs.players.frame
    gs.players.frame:SetFrameLevel(20)
    local source=os.getenv('GARGUL_CONTRAST_NATIVE')
    local native
    if source then native=assert(loadfile(source))()
    else
        native={}
        function native.SetDisplayRows(self,num,height)
            self.rows=self.rows or {};self.displayRows,self.rowHeight=num,height
            for i=1,num do
                local row=self.rows[i]
                if not row then row=CreateFrame('Button','ContrastRow'..i,self.frame);row.cols={};self.rows[i]=row end
                row:SetHeight(height)
                for j,colmeta in ipairs(self.cols)do
                    local col=row.cols[j]
                    if not col then
                        col=CreateFrame('Button','ContrastCell'..i..'_'..j,row)
                        col.text=row:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall');row.cols[j]=col
                    end
                    col:SetPoint('LEFT',row,'LEFT',(j-1)*20,0);col:SetHeight(height);col:SetWidth(colmeta.width)
                    col.text:SetPoint('TOP',col,'TOP');col.text:SetPoint('BOTTOM',col,'BOTTOM')
                    col.text:SetWidth(colmeta.width-4)
                end
            end
            self:SetHeight()
        end
        function native.DoCellUpdate(rowFrame,cell,data,cols,row,real,column,show,owner)
            if show then
                local value=data[real].cols[column];cell.text:SetText(value.value)
                local c=value.color or cols[column].color or {r=1,g=1,b=1,a=1}
                cell.text:SetTextColor(c.r,c.g,c.b,c.a)
            else cell.text:SetText('')end
        end
    end
    gs.contrastNative=native
    gs.players.offset=0;gs.players.filtered={1,2,3};gs.players.fSelect=false
    gs.players.data={}
    function gs.players:GetRow(i)return self.data[i]end
    function gs.players:GetCell(row,col)return row.cols[col]end
    function gs.players:FireUserEvent(_,_,handler,...)return handler(...)end
    gs.players.events={OnClick=function()gs.lootClicks=(gs.lootClicks or 0)+1 end,
        OnEnter=function()gs.lootHovered=true end,OnLeave=function()gs.lootHovered=false end}
    gs.players.SetDisplayRows=native.SetDisplayRows
    function gs.Populate()
        for i,row in ipairs(gs.players.rows)do
            row:SetFrameLevel(gs.players.frame:GetFrameLevel()+1)
            for j,col in ipairs(row.cols)do
                col:SetFrameLevel(row:GetFrameLevel()+1);col.contrastCell=true
                -- Only this fixture's source-constructed cells need width metrics.
                col.GetWidth=function(self)return self.width end
                col.GetHeight=function(self)return self.height end
                col.CreateTexture=function(self,_,layer)
                    local t=texture(nil,self);t.layer=layer;self.regions[#self.regions+1]=t;return t
                end
                if j==10 then
                    col.Texture=col.Texture or col:CreateTexture(nil,'ARTWORK');col.Texture:SetTexture('native-equipment-icon')
                end
                col:SetScript('OnClick',function()gs.lootClicks=(gs.lootClicks or 0)+1 end)
                col:SetScript('OnEnter',function()gs.lootHovered=true end)
                col:SetScript('OnLeave',function()gs.lootHovered=false end)
            end
        end
    end
    gs.players.cols[10].DoCellUpdate=function()end
    gs.players:SetDisplayRows(2,15);gs.Populate()
    local applySource=os.getenv('GARGUL_CONTRAST_EUI')
    local actualApply
    if applySource then
        local factory=assert(loadfile(applySource))()
        actualApply=factory({bgR=.08,bgG=.08,bgB=.09,bgA=.92},
            function(f,keep)for _,r in ipairs(f.regions)do if r.kind=='Texture'and not keep[r]then r:SetAlpha(0)end end end,
            function()end,function()end,function()end)
    end
    gs.contrastPrimitive=S.Button
    local visual=setmetatable({},{__mode='k'})
    S.Button=function(f,keep)
        if not f.contrastCell then return gs.contrastPrimitive(f,keep)end
        local d=visual[f]
        if not d then d={};visual[f]=d end
        if actualApply then actualApply(f,d,keep)
        else
            if not d.bg then d.bg=f:CreateTexture(nil,'BACKGROUND');d.bg:SetColorTexture(.08,.08,.09,.92);d.bg:SetAllPoints(f)end
        end
        f.contrastFill=d.bg
    end
end

]==]
local assertions=[==[

do
    local bench=os.getenv('GARGUL_CONTRAST_BENCH')=='1'
    local players=gs.players
    local class={r=.768627,g=.117647,b=.227451,a=1}
    local gray={r=.5,g=.5,b=.5,a=.65}
    local blue={r=.25,g=.78,b=.92,a=1}
    local function Refresh(which)
        for i,row in ipairs(players.rows)do
            players.data[i]={cols={}}
            for j,cell in ipairs(row.cols)do
                local c=(which and i%2==0)and gray or (which and blue or class)
                players.data[i].cols[j]={value=j==1 and ('Player'..i)or tostring(j),color=c}
                gs.contrastNative.DoCellUpdate(row,cell,players.data,players.cols,i,i,j,true,players)
            end
        end
        return 'refresh-native',nil,17
    end
    Refresh()
    local first=players.rows[1].cols[1]
    local row=players.rows[1]
    assert(first.text:GetParent()==row and first:GetParent()==row and first:GetFrameLevel()>row:GetFrameLevel(),
        'native source did not construct the parent-row text / raised hit-cell contract')
    local before={first.width,first.height,#first.points,first.text.width,#first.text.points}
    local function Visible()
        for _,r in ipairs(players.rows)do for j,c in ipairs(r.cols)do
            if not bench and not players.cols[j].DoCellUpdate then
                local fill=c.contrastFill
                local covers=fill and fill:GetAlpha()>0 and fill.allPoints==c
                    and fill.layer=='BACKGROUND'and fill.color and fill.color[4]>0
                    and c:GetFrameLevel()>c.text:GetParent():GetFrameLevel()
                assert(not covers,'GARGUL_ROW_TEXT_OCCLUDED: raised cell fill covers parent-row text')
            end
            assert(c.text:GetParent()==r and c:GetParent()==r,'row ownership was changed')
            if j==10 then assert(c.Texture:GetAlpha()==1 and c.Texture:GetTexture()=='native-equipment-icon','equipment art changed')end
        end end
    end
    Visible()
    gs.contrastNative.DoCellUpdate(row,first,players.data,players.cols,1,1,1,false,players)
    assert(first.text.text=='','empty cell did not clear natively');Refresh()
    local nativeColor={first.text:GetTextColor()}
    assert(nativeColor[1]==class.r and nativeColor[2]==class.g and nativeColor[3]==class.b and nativeColor[4]==1,
        'native player class colour was replaced')
    first.hooks.OnEnter(first);assert(gs.lootHovered);Visible()
    first.hooks.OnClick(first);assert(gs.lootClicks==1);flush();Visible()
    first.hooks.OnLeave(first);assert(not gs.lootHovered)
    first:Disable();if first.hooks.OnDisable then first.hooks.OnDisable(first)end;flush();Refresh(true);Visible()
    local c={players.rows[2].cols[1].text:GetTextColor()};assert(c[1]==gray.r and c[4]==gray.a,'disabled data tint/alpha changed')
    first:Enable();if first.hooks.OnEnable then first.hooks.OnEnable(first)end;flush();Refresh();Visible()
    for _,fn in ipairs(gs.looks)do fn()end;flush();Visible()
    c={first.text:GetTextColor()};assert(c[1]==class.r and c[2]==class.g and c[4]==1,'theme replaced semantic class colour')
    assert(first.width==before[1]and first.height==before[2]and #first.points==before[3]
        and first.text.width==before[4]and #first.text.points==before[5],'cell/text geometry changed')
    local function Count()
        local f,t,fonts=0,0,0
        local function Walk(x)
            f=f+1;for _,r in ipairs(x.regions)do if r.kind=='FontString'then fonts=fonts+1 else t=t+1 end end
            for _,child in ipairs(x.children)do Walk(child)end
        end
        Walk(gs.organizer);return f,t,fonts
    end
    local function Sample(fn,n)
        collectgarbage('collect');local retained=collectgarbage('count');collectgarbage('stop')
        local f,t,fonts=Count();local h=hooksCreated;local scans=auditScans[gs.organizer]or 0
        local start=os.clock()
        for i=1,n do fn(i)end
        local ms=(os.clock()-start)*1000;local churn=collectgarbage('count')-retained
        local ff,tt,fo=Count()
        assert(ff==f and tt==t and fo==fonts and hooksCreated==h,'warm row refresh grew objects/hooks')
        collectgarbage('restart');collectgarbage('collect')
        return {ms=ms,churn_KiB=churn,retained_KiB=collectgarbage('count')-retained,
            frames=ff-f,textures=tt-t,fonts=fo-fonts,hooks=hooksCreated-h,scans=(auditScans[gs.organizer]or 0)-scans}
    end
    gs.contrastResults={}
    gs.contrastResults.native_refresh=Sample(function(i)local a,b,c=Refresh(i%2==0);assert(a=='refresh-native'and b==nil and c==17)end,1000)
    assert(gs.contrastResults.native_refresh.scans==0,'native row/data updates gained skin traversal')
    gs.contrastResults.refresh=Sample(function()modules.Gargul.refresh();flush()end,1000)
    gs.contrastResults.theme=Sample(function()for _,fn in ipairs(gs.looks)do fn()end;flush()end,1000)
    Visible()
    -- Late rows and reused content are recognized at the next existing owned refresh.
    players:SetDisplayRows(3,15);gs.Populate();players.filtered={1,2,3};Refresh(true)
    modules.Gargul.refresh();flush();Visible()
    local nativeChild=frame('Button',nil,players.rows[3].cols[1])
    nativeChild.label=nativeChild:CreateFontString(nil,'OVERLAY','GameFontNormal');nativeChild.label:SetText('Native child action')
    modules.Gargul.refresh();flush();assert(nativeChild.button,'bypass stopped legitimate native-child traversal')
    local foreign=frame('Button',nil,gs.organizer)
    foreign.text=foreign:CreateFontString(nil,'OVERLAY','GameFontNormal');foreign.text:SetText('Ordinary own label')
    modules.Gargul.refresh();flush();assert(foreign.button,'ordinary labelled control was blanket-excluded')
    local unrelated=frame('Button',nil,gs.organizer)
    unrelated.text=players.rows[1]:CreateFontString(nil,'OVERLAY','GameFontNormal')
    unrelated.text:SetText('Not in the native column registry')
    modules.Gargul.refresh();flush();assert(unrelated.button,'non-member control was incorrectly excluded')
    local oldParent=first.parent
    first.parent=gs.organizer;modules.Gargul.refresh();flush();assert(first.contrastFill,'reparented cell retained stale exclusion')
    first.parent=oldParent
    -- Fresh objects model disable/enable and cold combat; no old fill is hidden by a timing trick.
    enabled=false
    players:SetDisplayRows(4,15);gs.Populate();Refresh(true)
    local protectedCell=players.rows[4].cols[2];protectedCell.protected=true
    modules.Gargul.refresh();flush();local late=players.rows[4].cols[1]
    assert(not late.contrastFill,'disabled adapter applied cell cosmetics')
    enabled=true;combat=true;modules.Gargul.refresh();flush();assert(not late.contrastFill)
    combat=false
    for _,e in ipairs(events)do if e.events and e.events.PLAYER_REGEN_ENABLED then e.hooks.OnEvent(e,'PLAYER_REGEN_ENABLED')end end
    flush();assert(not late.contrastFill or bench,'combat recovery added a cell covering fill')
    local p=players.rows[4].cols[2];p.protected=true
    modules.Gargul.refresh();flush();assert(not p.contrastFill,'protected control was painted');p.protected=false
    -- Original read-only cells never receive keyboard scripts or input state.
    assert(first.hooks.OnEditFocusGained==nil and first.hooks.OnTextChanged==nil,'loot cell was converted into an edit field')
    local results={}
    for name,sample in pairs(gs.contrastResults)do
        local values={};for key,value in pairs(sample)do values[#values+1]=string.format('"%s":%.6f',key,value)end
        results[#results+1]='"'..name..'":{'..table.concat(values,',')..'}'
    end
    GARGUL_CONTRAST_RESULT='{'..table.concat(results,',')..'}'
    print('PASS Gargul row ownership/layer ordering, class/status colours, actions, theme, lazy cells, native children, disabled/combat and warm resources')
    S.Button=gs.contrastPrimitive
end

]==]
local needle="modules.Gargul.install(S, modules.Gargul); flush()"
local at=assert(code:find(needle,1,true))
code=code:sub(1,at-1)..setup..code:sub(at)
local finishNeedle="    S.Button,S.EditBox,S.Panel,S.Dropdown=gs.methods.Button"
at=assert(code:find(finishNeedle,1,true))
code=code:sub(1,at-1)..assertions..code:sub(at)
assert(load(code,'@gargul_contrast_generated'))()
