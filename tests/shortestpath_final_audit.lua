-- Test-only audit over the complete, unchanged native ServicesPanel spec.
return function(C,env,ns,created,groups,places,pump,panel,search,scroll,tickers)
    local function settle()
        pump(); C.Flush()
        for i=#tickers,1,-1 do if tickers[i].cancelled then table.remove(tickers,i) end end
    end
    ns.NearbyServices.State=function() return "ready" end
    env.ForeverCore.QuestLogTabs.Select("services"); settle()
    search:SetText(""); ns.RefreshServiceFilters(); settle()
    local original=ns.NearbyServices.Sections
    local size=0
    ns.NearbyServices.Sections=function(world,query,collapsed,estimates)
        local sections=original(world,query,collapsed,estimates)
        for _,section in ipairs(sections) do section.collapsed=collapsed and collapsed[section.section]==true end
        for i=1,size do
            sections[#sections+1]={section="audit"..i,label="Audit",count=1,collapsed=false,
                rows={{id="audit"..i,group=groups[2],npc=places.bank[1]}}}
        end
        return sections
    end
    local function counts()
        return {frames=#created,textures=C.textureObjects or 0,fontstrings=C.fontObjects or 0,
            hooks=C.hooks,eventframes=C.skinFrames or 0,queue=#C.queue,tickers=#tickers,
            child=C.childReads,region=C.regionReads,font=C.fontWrites,color=C.colorWrites,
            alpha=C.alphaWrites,vertex=C.vertexWrites,texture=C.textureWrites,point=C.pointWrites,
            callbacks=C.callbacks}
    end
    local function emit(name,values)
        local fields={}
        for k,v in pairs(values) do fields[#fields+1]=k.."="..string.format("%.6f",v) end
        table.sort(fields); print("SPF_AUDIT "..name.." "..table.concat(fields," "))
    end
    local function measure(name,n,fn)
        for i=1,10 do fn(i); settle() end
        collectgarbage("collect"); local start=os.clock()
        for i=1,n do fn(i); settle() end
        emit(name,{ms=(os.clock()-start)*1000,iterations=n})
    end
    local function theme(i)
        if C.looks then C.accent[2]=i%2==0 and 0.6 or 0.7; C.looks() end
    end
    local function opacity(i)
        if C.looks then C.panel[4]=i%2==0 and 0.9 or 0.8; C.looks() end
    end
    if os.getenv("SPF_READ_PROFILE")=="1" then
        size=250; ns.RefreshServiceFilters(); settle()
        C.auditReads={}
        theme(1); settle()
        emit("profile_theme",C.auditReads)
        emit("profile_objects",counts())
        return
    end
    emit("cold",{activation_ms=C.activation or 0,first_open_ms=C.firstOpen or 0,discovery_ms=C.bootstrapMs or 0})
    for _,entry in ipairs({{"small",0},{"medium",25},{"large",250}}) do
        size=entry[2]
        collectgarbage("collect"); local start=os.clock()
        ns.RefreshServiceFilters(); settle()
        emit(entry[1].."_acquire",{ms=(os.clock()-start)*1000})
        local resources=counts(); emit(entry[1].."_pool",resources)
        measure(entry[1].."_refresh",1000,function() ns.RefreshServiceFilters() end)
        measure(entry[1].."_open",1000,function()
            ns.registered.spec.shown(false); panel:Hide()
            env.ForeverCore.QuestLogTabs.Select("services")
        end)
        measure(entry[1].."_search",1000,function(i) search:SetText(i%2==0 and "" or "bank") end)
        search:SetText(""); settle()
        local header
        for _,f in ipairs(created) do if f.CollapseButton and f.key=="vendors" then header=f; break end end
        assert(header and header.scripts.OnClick,"actual native category control")
        measure(entry[1].."_collapse",1000,function() header.scripts.OnClick() end)
        measure(entry[1].."_theme",entry[2]==250 and 1000 or 100,theme)
        measure(entry[1].."_opacity",100,opacity)
        -- Pool reuse must not create skin/native UI or hooks.
        local after=counts()
        for _,k in ipairs({"frames","textures","fontstrings","hooks","eventframes"}) do
            assert(after[k]==resources[k],"resource growth during "..entry[1].." "..k)
        end
    end
    -- A large retained pool with a small current display exercises hidden pooled rows.
    size=0; ns.RefreshServiceFilters(); settle()
    measure("pooled_small_theme",100,theme)
    ns.registered.spec.shown(false); panel:Hide(); settle()
    local before=counts()
    measure("hidden_refresh",1000,function() ns.RefreshServiceFilters(); panel.scripts.OnEvent(panel,"ZONE_CHANGED") end)
    measure("hidden_theme",1000,theme)
    local after=counts()
    for _,k in ipairs({"child","region","font","color","alpha","vertex","texture","hooks","frames","textures"}) do
        assert(after[k]==before[k],"closed-panel skin work "..k)
    end
    assert(#tickers==0 and #C.queue==0,"no hidden recurring native/skin jobs")
    emit("hidden_delta",{callbacks=after.callbacks-before.callbacks,reads=after.child-before.child,writes=after.color-before.color})
    env.ForeverCore.QuestLogTabs.Select("services"); settle()
    -- Background reapplication has its own owned hook; no list traversal.
    local bg=panel.regions[1]; local reads=C.childReads
    measure("background_reapply",1000,function() bg:SetAtlas("QuestLog-main-background") end)
    assert(C.childReads==reads,"background hook scans no list")
    -- Row/time painting is represented by the real ranking jobs in the native spec;
    -- its per-row setters must not invoke either adapter hook.
    local callbacks=C.callbacks
    for _,f in ipairs(created) do if f.Time and f.Label then
        for i=1,1000 do f.Time:SetText("0:31") end; break
    end end
    assert(C.callbacks==callbacks,"time paints must not call the adapter")
    -- Stop GC only for allocation churn, not retention. Same source work on each side.
    local function allocations(name,n,fn)
        settle(); collectgarbage("collect")
        collectgarbage("stop"); local start=collectgarbage("count")
        for i=1,n do fn(i); settle() end
        local allocated=collectgarbage("count")-start
        collectgarbage("restart"); collectgarbage("collect")
        emit(name,{allocation_KiB=allocated,iterations=n})
    end
    allocations("warm_allocation",1000,function() ns.RefreshServiceFilters() end)
    allocations("theme_allocation",10,theme)
    -- Preallocate samples before the reference collection; don't measure our sample array.
    local memory={0,0,0,0,0}
    for _=1,1000 do ns.RefreshServiceFilters(); settle() end
    collectgarbage("collect"); local mem=collectgarbage("count"); local resources=counts()
    for batch=1,5 do
        for i=1,1000 do ns.RefreshServiceFilters(); settle() end
        collectgarbage("collect"); memory[batch]=collectgarbage("count")-mem
    end
    emit("retained",{first_KiB=memory[1],last_KiB=memory[5],growth_KiB=memory[5]-memory[1]})
    for i=1,(os.getenv("SPF_AUDIT_STRESS")=="1" and 2000 or 0) do theme(i); settle() end
    assert(counts().frames==resources.frames and C.hooks==resources.hooks,"prolonged themes grow no objects/hooks")
    -- Deterministic complete fixture appearance: compare approved vs candidate,
    -- never compare the intentionally unskinned baseline to the EUI appearance.
    local hash=0
    local function add(v)
        local text=tostring(v)
        for i=1,#text do hash=(hash*131+text:byte(i))%2147483647 end
        hash=(hash*131+10)%2147483647
    end
    for _,f in ipairs(created) do
        add(f.frameType); add(f.width); add(f.height); add(f.face); add(f.size); add(f.flags); add(f.alpha)
        for _,r in ipairs(f.regions or {}) do
            add(r:GetObjectType()); add(r:GetAtlas()); add(r:GetTexture()); add(r:GetAlpha()); add(r:GetDrawLayer())
            add(r.face); add(r.size); add(r.flags)
            for _,values in ipairs({r.color,r.vertex,r.coords}) do for _,v in ipairs(values or {}) do add(v) end end
        end
    end
    emit("appearance",{hash=hash})
    emit("final",counts())
    if not C.baseline then
        C.enabled=false; C.looks(); settle()
        assert(search.Left:GetAlpha()==1 and C.ornament.Border:GetAlpha()==1,"disable restores known native art")
        local count=counts()
        for _=1,1000 do ns.RefreshServiceFilters(); settle() end
        local done=counts()
        for _,k in ipairs({"child","region","font","color","alpha","vertex","texture","frames","hooks"}) do
            assert(count[k]==done[k],"disabled skin work "..k)
        end
        emit("disabled",{callbacks=done.callbacks-count.callbacks,reads=done.child-count.child,writes=done.color-count.color})
        C.enabled=true; C.module.refresh(); settle()
        assert(search.Left:GetAlpha()==0 and C.ornament.Border:GetAlpha()==0,"reenable preserves approved art suppression")
    end
end
