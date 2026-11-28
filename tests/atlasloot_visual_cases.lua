-- Cosmetic properties and native ownership, using the 13014 field layout.
return function(ctx)
    local frame,S,flush,m=ctx.frame,ctx.S,ctx.flush,ctx.module
    local old=AtlasLoot
    local root=frame('Frame','AtlasLoot_GUI-Frame')
    root:SetBackdrop({bgFile='native-fill',edgeFile='native-border',edgeSize=16})
    root.titleFrame=frame('Frame',nil,root)
    root.titleFrame:SetBackdrop({bgFile='native-fill',edgeFile='native-border',edgeSize=16})
    root.contentFrame=frame('Frame',nil,root)
    local c=root.contentFrame
    for _,key in ipairs({'topBG','itemBG','downBG'}) do
        c[key]=c:CreateTexture()
        c[key].layer='BACKGROUND'
        c[key]:SetColorTexture(0,0,.4,1)
        local original=c[key].SetColorTexture
        c[key].SetColorTexture=function(self,...)self.writes=(self.writes or 0)+1;original(self,...)end
    end
    c.map=c:CreateTexture();c.map.path='native-dungeon-map'
    local title=c:CreateFontString(nil,'ARTWORK','GameFontNormal')
    title:SetTextColor(.1,.7,.2,1)
    local search=frame('EditBox','AtlasLoot_GUI-ItemFrame-SearchBox',c)
    c.searchBox=search
    local next=frame('Button','AtlasLoot_GUI-ItemFrame-nextPageButton',c)
    root.width,root.height=920,600
    root:SetFrameLevel(5)
    local db={
        mainFrame={bgColor={a=.77},title={bgColor={a=.88}}},
        contentTopBar={bgColor={r=0,g=0,b=.4,a=.65}},contentBottomBar={bgColor={r=0,g=0,b=.4,a=.55}},
        content={bgColor={r=0,g=0,b=0,a=.45},showBgImage=false},
    }
    local function native()
        c.topBG:SetColorTexture(0,0,.4,db.contentTopBar.bgColor.a)
        c.downBG:SetColorTexture(0,0,.4,db.contentBottomBar.bgColor.a)
        if db.content.showBgImage then c.itemBG:SetTexture('native-lore-image')
        else c.itemBG:SetColorTexture(0,0,0,db.content.bgColor.a) end
    end
    local gui={frame=root,RefreshContentBackGround=native,RefreshMainFrame=function()end,curBgInfo={{0,0,.4},'native-lore-image'}}
    if ATLAS_SOURCE_SURFACE then ATLAS_SOURCE_SURFACE(gui,db) end
    AtlasLoot={GUI=gui,db={GUI=db}}
    local owner={}
    m.install(S,owner);flush()
    assert(c.topBG.color[1]==.02 and c.itemBG.color[4]==.45 and c.downBG.color[4]==.55,
        'Classic matte surfaces must use EUI RGB and preserve separate native opacity')
    assert(root.color[4]==.77 and root.titleFrame.color[4]==.88)
    assert(root.backdrop.bgFile==nil and root.backdrop.edgeSize==1)
    assert(root.euiAtlasOuter.shell and root.euiAtlasOuter:GetAlpha()==.77)
    assert(root.euiAtlasOuter.mouseEnabled==false and root.euiAtlasOuter.allPoints==root)
    assert(root.euiAtlasOuter:GetFrameLevel()==4 and root:GetFrameLevel()==5)
    assert(root.euiAtlasOuter.shellOptions.noBorder and root.euiAtlasOuter.shellOptions.noTopBar)
    assert(c.itemBG.color[1]==.02+(1-.02)*.065,'Reading surface must lift the theme tone, not use an independent palette')
    assert(c.euiAtlasBottom.color[4]==.3 and c.euiAtlasBottom.height==1)
    local outer=root.euiAtlasOuter
    local children=#root.children
    local oldShown,oldAccent=ctx.ns.AccentBarShown,ctx.ns.AccentBarColor
    ctx.ns.AccentBarShown=function()return false end
    owner.refresh();flush();assert(c.euiAtlasBottom.color[4]==0)
    ctx.ns.AccentBarShown=function()return true end
    ctx.ns.AccentBarColor=function()return .11,.22,.33 end
    owner.refresh();flush();assert(c.euiAtlasBottom.color[1]==.11 and c.euiAtlasBottom.color[4]==.3)
    ctx.ns.AccentBarShown,ctx.ns.AccentBarColor=oldShown,oldAccent
    owner.refresh();flush()
    assert(c.map.path=='native-dungeon-map' and title.textColor[2]==.7)
    assert(search.button and not search.input and next.glyph=='>' and root.width==920 and root.height==600)
    -- Real 13014 list shapes: rows keep native art and mouse handling.
    local list=frame('ScrollFrame','AtlasLoot-Select-Test',root)
    list:SetBackdrop({bgFile='native-fill',edgeFile='native-border',edgeSize=16})
    list.obj={frame=list,SetSelected=function()end,Update=function()end}
    local row=frame('CheckButton',nil,list)
    row.obj,row.info=list.obj,{id='boss'}
    row.label=row:CreateFontString(nil,'OVERLAY','GameFontNormal')
    row.label:SetTextColor(.7,.2,.8,1)
    row.coin=row:CreateTexture()
    row.highlight,row.checkedArt=row:CreateTexture(),row:CreateTexture()
    row.GetHighlightTexture=function(self)return self.highlight end
    row.GetCheckedTexture=function(self)return self.checkedArt end
    row.checked=true
    local field=frame('Button','AtlasLoot-DropDown-99',root)
    field.button=frame('Button',nil,field)
    field.par={selectable=true,selectedId='dungeon',SetSelected=function()end,Toggle=function()end}
    local popup=frame('Frame','AtlasLoot-DropDown-CatFrame99',field)
    popup:SetBackdrop({bgFile='native-fill',edgeFile='native-border',edgeSize=16})
    local entry=frame('Button','AtlasLoot-DropDown-Button99',popup)
    entry.cat,entry.id,entry.info=popup,'dungeon',{id='dungeon'}
    entry.label=entry:CreateFontString(nil,'ARTWORK','GameFontNormal')
    entry.label:SetTextColor(.3,.8,.1,1)
    entry.check=entry:CreateTexture()
    entry.highlight=entry:CreateTexture()
    entry.GetHighlightTexture=function(self)return self.highlight end
    row.info=nil
    owner.refresh();flush()
    assert(not row.checkbox,'AtlasLoot pooled row without info used generic Checkbox')
    row.info={id='boss'}
    owner.refresh();flush()
    assert(not row.button and not entry.button and not row:GetBackdrop() and not entry:GetBackdrop(),
        'Full-width rows must not use the framed Button primitive')
    assert(row.euiAtlasSelection.color[4]==.14 and entry.euiAtlasSelection.color[4]==.14)
    assert(row.highlight.color[4]==.08 and row.highlight.blendMode=='BLEND')
    assert(entry.highlight.color[4]==.08 and entry.highlight.blendMode=='BLEND')
    assert(row.checkedArt.height==1 and row.checkedArt.color[4]==.65)
    assert(row.label.textColor[3]==.8 and entry.label.textColor[2]==.8 and row.coin.alpha==1)
    local rowObjects=#row.regions+#entry.regions
    row:SetChecked(false);field.par.selectedId='other';field.par:SetSelected();flush()
    assert(row.euiAtlasSelection.color[4]==0 and entry.euiAtlasSelection.color[4]==0)
    row:SetChecked(true);row:Disable();owner.refresh();flush()
    assert(row.euiAtlasSelection.color[4]==.06 and row.checkedArt.color[4]==.35)
    row:Enable();row.info={id='recycled'};entry.id='other';owner.refresh();flush()
    assert(row.euiAtlasSelection.color[4]==.14 and entry.euiAtlasSelection.color[4]==.14)
    assert(#row.regions+#entry.regions==rowObjects,'Recycled rows allocated artwork')
    -- Difficulty is the same native selector, but its always-selected header
    -- should stay matte; selection remains visible in the native coin/underline.
    gui.frame.difficulty=list.obj
    owner.refresh();flush()
    assert(row.euiAtlasSelection.color[4]==0 and row.checkedArt.color[4]==.65)
    gui.frame.difficulty=nil
    owner.refresh();flush()
    local scrollbar=frame('Slider','AtlasLoot-Select-Test-scrollbar',list)
    list.scrollbar=scrollbar;scrollbar.obj=list.obj
    scrollbar.thumb=scrollbar:CreateTexture()
    scrollbar.thumb:SetSize(16,24)
    scrollbar.GetThumbTexture=function(self)return self.thumb end
    scrollbar.value,scrollbar.minimum,scrollbar.maximum=250,0,1000
    local nativeScroll=function()return 'native-scroll' end
    scrollbar:SetScript('OnValueChanged',nativeScroll)
    scrollbar.ScrollUpButton=frame('Button',nil,scrollbar)
    scrollbar.ScrollDownButton=frame('Button',nil,scrollbar)
    for _,button in ipairs({scrollbar.ScrollUpButton,scrollbar.ScrollDownButton})do
        button.normal,button.pushed,button.disabledArt,button.highlight=
            button:CreateTexture(),button:CreateTexture(),button:CreateTexture(),button:CreateTexture()
        button.GetPushedTexture=function(self)self.textureReads=(self.textureReads or 0)+1;return self.pushed end
        button.GetDisabledTexture=function(self)return self.disabledArt end
        button.GetHighlightTexture=function(self)return self.highlight end
    end
    owner.refresh();flush()
    assert(scrollbar.thumb.alpha==0 and scrollbar.thumb.width==16 and scrollbar.thumb.height==24)
    assert(scrollbar.euiAtlasGrip.width==4 and scrollbar.euiAtlasTrack.width==2)
    assert(scrollbar.hooks.OnValueChanged==nativeScroll and scrollbar.value==250 and scrollbar.maximum==1000)
    assert(not scrollbar.ScrollUpButton.glyph and not scrollbar.ScrollDownButton.glyph)
    assert(scrollbar.ScrollUpButton.normal.rotation==-math.pi/2 and scrollbar.ScrollDownButton.normal.rotation==math.pi/2)
    assert(scrollbar.ScrollUpButton.disabledArt.color[1]<scrollbar.ScrollUpButton.normal.color[1])
    local scrollRegions=#scrollbar.regions
    local scrollValueHook=scrollbar.hooks.OnValueChanged
    local arrowReads=scrollbar.ScrollUpButton.textureReads+scrollbar.ScrollDownButton.textureReads
    children=#root.children -- include newly constructed native rows before warm measurement
    local hooks,regions,writes=ctx.hooks(),#c.regions,c.topBG.writes+c.itemBG.writes+c.downBG.writes
    for _=1,100 do owner.refresh();flush()end
    assert(#scrollbar.regions==scrollRegions and scrollbar.hooks.OnValueChanged==scrollValueHook)
    assert(scrollbar.ScrollUpButton.textureReads+scrollbar.ScrollDownButton.textureReads==arrowReads, "Warm refresh reread immutable arrow artwork")
    assert(ctx.hooks()==hooks and #c.regions==regions and root.euiAtlasOuter==outer and #root.children==children)
    assert(c.topBG.writes+c.itemBG.writes+c.downBG.writes==writes,'Warm refresh rewrote unchanged surfaces')
    db.mainFrame.bgColor.a=0
    owner.refresh();flush();assert(root.euiAtlasOuter:GetAlpha()==0)
    db.mainFrame.bgColor.a=.77
    db.content.bgColor.a=0
    gui.RefreshContentBackGround();flush();assert(c.itemBG.color[4]==0,'Zero opacity must remain valid')
    db.content.showBgImage=true
    gui.RefreshContentBackGround();flush()
    assert(c.itemBG.path=='native-lore-image','Optional native artwork must survive')
    db.content.showBgImage=false
    gui.RefreshContentBackGround();flush();assert(c.itemBG.path=='solid')
    local oldColor=S.GetPanelColor
    S.GetPanelColor=function()return .09,.1,.11,.93 end
    owner.refresh();flush()
    assert(c.topBG.color[1]==.09 and c.itemBG.color[4]==0)
    S.GetPanelColor=oldColor
    ctx.combat(true)
    c.topBG:SetColorTexture(.7,.2,.3,.65)
    c.topBG.curColor=nil -- force native content-color invalidation in the exact source case
    gui.RefreshContentBackGround()
    assert(c.topBG.color[1]==0,'Native callback must run in combat')
    ctx.combat(false);owner.refresh();flush()
    assert(c.topBG.color[1]==.02)
    -- Existing hooks and queued paint are inert after a runtime navigation switch.
    gui.Nav={active=true,RefreshContent=function()native()end}
    gui.RefreshContentBackGround();owner.refresh();flush()
    assert(c.topBG.color[1]==0 and c.topBG.color[3]==.4)
    AtlasLoot=old
    print('PASS: Classic matte colors, native opacity/art, footer geometry, warm writes, combat and navigation isolation')
end
