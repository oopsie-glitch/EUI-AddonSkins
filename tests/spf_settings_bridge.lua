-- Test-only bridge: native settings widgets delegate to an activated actual SPF adapter.
return function(env,module,root,id)
 id=id or module.id
 local names={ShortestPathForeverTracker={"enabled","opacity"},ShortestPathForeverCompass={"enabled","opacity"},
  ShortestPathForeverUtilities={"opacity","open_stops","open_farm"}}
 local expected=assert(names[id],tostring(id))
 local original=env.EUIAddonSkinsDB
 env.EUIAddonSkinsDB=nil
 local rows,spec={}
 local E={IS_FOREVER=true}
 E.RegisterPlugin=function(_,v)spec=v;return true end
 E.IsPluginRegistered=function()return false end
 E.OpenPlugin=function()return true end
 E.GetPluginModuleKey=function(_,key)return key end
 E.GetActiveModule=function()end
 E.IsSearchPrebuild=function()return false end
 E.InvalidateModulePageCache=function()end
 E.RefreshPage=function()end
 E.Widgets={SectionHeader=function()return {},30 end,DualRow=function(_,_,_,cfg)rows[#rows+1]=cfg;return {},40 end}
 local front=setmetatable({EllesmereUI=E,SlashCmdList={},CreateFrame=function()
  return {RegisterEvent=function()end,UnregisterEvent=function()end,SetScript=function()end}
 end,C_AddOns={GetAddOnInfo=function(t)return t end,IsAddOnLoaded=function()return true end},
 InCombatLockdown=function()return false end},{__index=env})
 front._G=front
 local ns={modules={{id=id,active=true,settingsAppearance=module.settingsAppearance}},
  skinCatalogByID={[id]={targets={"ShortestPathForever"}}},IsEnabled=function()return true end,TargetEnabled=function()return true end}
 for _,name in ipairs({"DetailsSettings","SettingsUI","PluginSettings"})do
  local fn=assert(loadfile(root.."/EUIAddonSkins/"..name..".lua"))
  if setfenv then setfenv(fn,front)else fn=assert(loadfile(root.."/EUIAddonSkins/"..name..".lua","t",front))end
  fn("EUIAddonSkins",ns)
 end
 spec.modules[2].buildPage("Shortest Path Forever",{},-10)
 assert(#rows==#expected and env.EUIAddonSkinsDB==nil,"actual SPF bridge missing controls or wrote defaults")
 local provider=ns.GetAddonSettingsProviders()[id]
 for i,key in ipairs(expected)do assert(provider.options[i].key==key,"actual SPF option mapping")end
 local adapter=module.settingsAppearance
 local opacityIndex=id=="ShortestPathForeverUtilities"and 1 or 2
 assert(rows[opacityIndex].getValue()==(id=="ShortestPathForeverUtilities"and 100 or 0),"actual SPF default")
 for i,key in ipairs(expected)do
  if key=="enabled"then
   rows[i].setValue(false);assert(adapter.get(key)==false)
   assert(rows[opacityIndex].disabled(),"actual opacity dependency")
   rows[i].setValue(true);assert(adapter.get(key)==true and not rows[opacityIndex].disabled())
  elseif key=="opacity"then
   for _,v in ipairs({0,25,75,100})do
    rows[i].setValue(v);assert(adapter.get(key)==v and rows[i].getValue()==v,"actual SPF setter mismatch")
    local saved=env.EUIAddonSkinsDB
    rows={};spec.modules[2].buildPage("Shortest Path Forever",{},-10)
    assert(rows[i].getValue()==v and env.EUIAddonSkinsDB==saved,"actual stored SPF preference lost")
   end
  end
 end
 env.EUIAddonSkinsDB=original
 if module.refresh then module.refresh()end
 print("PASS actual SPF adapter/native settings bridge",id)
end
